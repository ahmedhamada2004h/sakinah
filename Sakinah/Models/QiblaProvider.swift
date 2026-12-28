import Foundation
import CoreLocation
import Combine

final class QiblaProvider: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published private(set) var heading: Double = 0
    @Published private(set) var hasHeading = false
    @Published private(set) var headingAccuracy: Double = -1
    @Published var coordinate: CLLocationCoordinate2D

    private let manager = CLLocationManager()

    override init() {
        coordinate = CLLocationCoordinate2D(latitude: 30.0131, longitude: 31.2089)
        super.init()
        manager.delegate = self
    }

    var bearing: Double {
        Geo.bearing(to: Geo.kaaba, from: coordinate)
    }

    var distanceToKaaba: Double {
        Geo.distance(to: Geo.kaaba, from: coordinate)
    }

    var isCompassAvailable: Bool {
        CLLocationManager.headingAvailable()
    }

    func start() {
        guard CLLocationManager.headingAvailable() else { return }
        manager.headingFilter = 1
        manager.startUpdatingHeading()
    }

    func stop() {
        manager.stopUpdatingHeading()
    }

    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        headingAccuracy = newHeading.headingAccuracy
        let value = newHeading.trueHeading >= 0 ? newHeading.trueHeading : newHeading.magneticHeading
        heading = value
        hasHeading = true
    }

    func locationManagerShouldDisplayHeadingCalibration(_ manager: CLLocationManager) -> Bool {
        true
    }
}
