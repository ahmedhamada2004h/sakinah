import Foundation
import Combine
import CoreLocation
import UserNotifications
import UIKit

final class PrayerService: ObservableObject {
    @Published private(set) var times: [PrayerTime] = []
    @Published private(set) var tomorrowTimes: [PrayerTime] = []
    @Published private(set) var nextPrayer: PrayerTime?
    @Published private(set) var currentPrayer: PrayerTime?
    @Published private(set) var now = Date()
    @Published private(set) var notificationsGranted = false

    let location = LocationProvider()
    let adhan = AdhanPlayer()

    private let settings: SettingsStore
    private var cancellables = Set<AnyCancellable>()
    private var timer: Timer?
    private var firedPrayerKeys = Set<String>()
    private var lastDayStamp = ""

    init(settings: SettingsStore) {
        self.settings = settings
        location.objectWillChange
            .sink { [weak self] _ in DispatchQueue.main.async { self?.recompute() } }
            .store(in: &cancellables)
        settings.objectWillChange
            .sink { [weak self] _ in DispatchQueue.main.async { self?.recompute(force: true) } }
            .store(in: &cancellables)
        recompute(force: true)
    }

    // MARK: - Location

    var effectiveCoordinate: CLLocationCoordinate2D {
        if settings.usesManualLocation,
           let lat = settings.manualLatitude,
           let lon = settings.manualLongitude {
            return CLLocationCoordinate2D(latitude: lat, longitude: lon)
        }
        if let coordinate = location.coordinate { return coordinate }
        return CLLocationCoordinate2D(latitude: 30.0131, longitude: 31.2089) // Giza
    }

    var isUsingFallbackLocation: Bool {
        !settings.usesManualLocation && location.coordinate == nil
    }

    var locationName: String {
        if settings.usesManualLocation { return settings.locationLabel }
        return location.placeName ?? settings.locationLabel
    }

    // MARK: - Lifecycle

    func start() {
        location.start()
        startTimer()
        refreshNotificationStatus()
        if settings.notificationsEnabled { scheduleNotifications() }
    }

    private func startTimer() {
        guard timer == nil else { return }
        let newTimer = Timer(timeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.tick()
        }
        RunLoop.main.add(newTimer, forMode: .common)
        timer = newTimer
    }

    private func tick() {
        now = Date()
        if Store.dayStamp() != lastDayStamp {
            recompute(force: true)
        } else {
            updateCurrentAndNext()
        }
        checkAdhanTrigger()
    }

    func recompute(force: Bool = false) {
        let coordinate = effectiveCoordinate
        let calculator = PrayerCalculator(latitude: coordinate.latitude,
                                          longitude: coordinate.longitude,
                                          timeZone: TimeZone.current,
                                          method: settings.method,
                                          asrHanafi: settings.asrHanafi)
        times = calculator.times(for: Date())
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()
        tomorrowTimes = calculator.times(for: tomorrow)
        lastDayStamp = Store.dayStamp()
        now = Date()
        updateCurrentAndNext()
        if force { scheduleNotifications() }
    }

    private func updateCurrentAndNext() {
        let obligatory = times.filter { $0.isObligatory }
        guard !obligatory.isEmpty else { return }
        currentPrayer = obligatory.last { $0.date <= now }
        if let upcoming = obligatory.first(where: { $0.date > now }) {
            nextPrayer = upcoming
        } else if let fajr = tomorrowTimes.first(where: { $0.key == "fajr" }) {
            nextPrayer = fajr
        } else {
            nextPrayer = obligatory.first
        }
    }

    // MARK: - In-app adhan

    private func checkAdhanTrigger() {
        guard settings.adhanInApp, !adhan.isPlaying else { return }
        guard UIApplication.shared.applicationState == .active else { return }
        let stamp = Store.dayStamp()
        for prayer in times where prayer.isObligatory {
            let key = "\(stamp)-\(prayer.key)"
            if firedPrayerKeys.contains(key) { continue }
            if now >= prayer.date && now.timeIntervalSince(prayer.date) < 90 {
                firedPrayerKeys.insert(key)
                adhan.play()
            }
        }
    }

    func stopAdhan() {
        adhan.stop()
    }

    // MARK: - Notifications

    func refreshNotificationStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { [weak self] settings in
            DispatchQueue.main.async {
                let granted = settings.authorizationStatus == .authorized
                    || settings.authorizationStatus == .provisional
                self?.notificationsGranted = granted
            }
        }
    }

    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { [weak self] granted, _ in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.notificationsGranted = granted
                self.settings.notificationsEnabled = granted
                if granted { self.scheduleNotifications() }
            }
        }
    }

    func scheduleNotifications() {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: pendingIdentifiers())

        guard settings.notificationsEnabled else { return }

        let coordinate = effectiveCoordinate
        let calculator = PrayerCalculator(latitude: coordinate.latitude,
                                          longitude: coordinate.longitude,
                                          timeZone: TimeZone.current,
                                          method: settings.method,
                                          asrHanafi: settings.asrHanafi)
        let calendar = Calendar.current
        let name = locationName

        for offset in 0..<7 {
            guard let day = calendar.date(byAdding: .day, value: offset, to: Date()) else { continue }
            for prayer in calculator.times(for: day) where prayer.isObligatory {
                guard prayer.date > Date() else { continue }
                let content = UNMutableNotificationContent()
                content.title = "حان وقت \(prayer.name)"
                content.body = "\(name) — \(Clock.timeString(prayer.date))"
                content.sound = UNNotificationSound(named: UNNotificationSoundName(rawValue: "adhan_notify.caf"))
                content.threadIdentifier = "prayer"

                var comps = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: prayer.date)
                comps.second = 0
                let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
                let request = UNNotificationRequest(identifier: "prayer-\(offset)-\(prayer.key)",
                                                    content: content,
                                                    trigger: trigger)
                center.add(request, withCompletionHandler: nil)
            }
        }
    }

    private func pendingIdentifiers() -> [String] {
        var ids: [String] = []
        for offset in 0..<7 {
            for key in ["fajr", "dhuhr", "asr", "maghrib", "isha"] {
                ids.append("prayer-\(offset)-\(key)")
            }
        }
        return ids
    }

    // MARK: - Display helpers

    var nextPrayerCountdown: String {
        guard let next = nextPrayer else { return "" }
        return Clock.remaining(from: now, to: next.date)
    }

    var progressToNextPrayer: Double {
        guard let next = nextPrayer else { return 0 }
        let start = currentPrayer?.date ?? next.date.addingTimeInterval(-3 * 3600)
        let total = next.date.timeIntervalSince(start)
        guard total > 0 else { return 0 }
        let elapsed = now.timeIntervalSince(start)
        return min(max(elapsed / total, 0), 1)
    }
}
