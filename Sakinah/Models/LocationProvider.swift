import Foundation
import CoreLocation
import Combine

final class LocationProvider: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published private(set) var coordinate: CLLocationCoordinate2D?
    @Published private(set) var placeName: String?
    @Published private(set) var status: CLAuthorizationStatus = .notDetermined
    @Published private(set) var lastError: String?

    private let manager = CLLocationManager()
    private let geocoder = CLGeocoder()
    private var didRequest = false

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        status = manager.authorizationStatus
    }

    func requestPermission() {
        guard !didRequest else {
            manager.requestLocation()
            return
        }
        didRequest = true
        manager.requestWhenInUseAuthorization()
    }

    func requestOnce() {
        manager.requestLocation()
    }

    func start() {
        requestPermission()
        manager.startUpdatingLocation()
    }

    func stop() {
        manager.stopUpdatingLocation()
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        status = manager.authorizationStatus
        if status == .authorizedWhenInUse || status == .authorizedAlways {
            manager.requestLocation()
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        coordinate = location.coordinate
        lastError = nil
        geocoder.reverseGeocodeLocation(location) { [weak self] placemarks, _ in
            guard let self = self, let place = placemarks?.first else { return }
            let parts = [place.locality, place.administrativeArea, place.country].compactMap { $0 }
            var unique: [String] = []
            for part in parts where !unique.contains(part) {
                unique.append(part)
            }
            if !unique.isEmpty {
                self.placeName = unique.joined(separator: "، ")
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        lastError = error.localizedDescription
    }
}
