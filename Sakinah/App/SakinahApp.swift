import SwiftUI

@main
struct SakinahApp: App {
    @StateObject private var settings: SettingsStore
    @StateObject private var prayer: PrayerService
    @StateObject private var quran: QuranStore
    @StateObject private var adhkar: AdhkarStore
    @StateObject private var tasbih: TasbihStore
    @StateObject private var router = AppRouter()
    @Environment(\.scenePhase) private var scenePhase

    init() {
        AppFonts.registerIfNeeded()
        let settingsStore = SettingsStore()
        _settings = StateObject(wrappedValue: settingsStore)
        _prayer = StateObject(wrappedValue: PrayerService(settings: settingsStore))
        _quran = StateObject(wrappedValue: QuranStore())
        _adhkar = StateObject(wrappedValue: AdhkarStore())
        _tasbih = StateObject(wrappedValue: TasbihStore())
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(settings)
                .environmentObject(prayer)
                .environmentObject(quran)
                .environmentObject(adhkar)
                .environmentObject(tasbih)
                .environmentObject(router)
                .environment(\.layoutDirection, .rightToLeft)
                .environment(\.locale, Locale(identifier: "ar_EG"))
                .preferredColorScheme(settings.appearance.colorScheme)
                .tint(Theme.gold)
                .onAppear {
                    prayer.start()
                }
                .onChange(of: scenePhase) { _, phase in
                    if phase == .active {
                        adhkar.refreshDay()
                        prayer.recompute()
                        prayer.refreshNotificationStatus()
                    }
                }
        }
    }
}
