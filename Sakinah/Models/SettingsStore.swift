import Foundation
import SwiftUI

enum Appearance: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: return "النظام"
        case .light: return "فاتح"
        case .dark: return "داكن"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

final class SettingsStore: ObservableObject {
    @Published var method: CalculationMethod {
        didSet { Store.set(method.rawValue, for: "prayerMethod") }
    }
    @Published var asrHanafi: Bool {
        didSet { Store.set(asrHanafi, for: "asrHanafi") }
    }
    @Published var adhanInApp: Bool {
        didSet { Store.set(adhanInApp, for: "adhanInApp") }
    }
    @Published var notificationsEnabled: Bool {
        didSet { Store.set(notificationsEnabled, for: "notificationsEnabled") }
    }
    @Published var hapticsEnabled: Bool {
        didSet { Store.set(hapticsEnabled, for: "hapticsEnabled") }
    }
    @Published var appearance: Appearance {
        didSet { Store.set(appearance.rawValue, for: "appearance") }
    }
    @Published var manualLatitude: Double? {
        didSet { Store.set(manualLatitude ?? 0, for: "manualLat") }
    }
    @Published var manualLongitude: Double? {
        didSet { Store.set(manualLongitude ?? 0, for: "manualLon") }
    }
    @Published var locationLabel: String {
        didSet { Store.set(locationLabel, for: "locationLabel") }
    }

    init() {
        let storedMethod = Store.string("prayerMethod").flatMap { CalculationMethod(rawValue: $0) }
        method = storedMethod ?? .egyptian
        asrHanafi = Store.bool("asrHanafi", default: false)
        adhanInApp = Store.bool("adhanInApp", default: true)
        notificationsEnabled = Store.bool("notificationsEnabled", default: false)
        hapticsEnabled = Store.bool("hapticsEnabled", default: true)
        appearance = Store.string("appearance").flatMap { Appearance(rawValue: $0) } ?? .system

        let lat = Store.double("manualLat")
        let lon = Store.double("manualLon")
        if let lat = lat, let lon = lon, lat != 0 || lon != 0 {
            manualLatitude = lat
            manualLongitude = lon
        } else {
            manualLatitude = nil
            manualLongitude = nil
        }
        locationLabel = Store.string("locationLabel") ?? "الجيزة، مصر"
    }

    var usesManualLocation: Bool { manualLatitude != nil && manualLongitude != nil }

    func setManual(latitude: Double, longitude: Double, label: String) {
        manualLatitude = latitude
        manualLongitude = longitude
        locationLabel = label
    }

    func clearManual() {
        manualLatitude = nil
        manualLongitude = nil
        Store.set(0, for: "manualLat")
        Store.set(0, for: "manualLon")
    }
}
