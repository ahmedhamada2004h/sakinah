import Foundation
import UIKit
import CoreLocation

enum ArabicNum {
    private static let western = Array("0123456789")
    private static let eastern = Array("٠١٢٣٤٥٦٧٨٩")

    static func string(_ value: Int) -> String {
        var out = ""
        for ch in String(value) {
            if let i = western.firstIndex(of: ch) {
                out.append(eastern[i])
            } else {
                out.append(ch)
            }
        }
        return out
    }

    static func string(_ value: Double, decimals: Int = 0) -> String {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.maximumFractionDigits = decimals
        f.minimumFractionDigits = decimals
        f.locale = Locale(identifier: "en_US_POSIX")
        let s = f.string(from: NSNumber(value: value)) ?? String(value)
        return string(s)
    }

    /// Arabic-Indic digits for an already formatted latin string.
    static func string(_ latin: String) -> String {
        var out = ""
        for ch in latin {
            if let i = western.firstIndex(of: ch) {
                out.append(eastern[i])
            } else {
                out.append(ch)
            }
        }
        return out
    }
}

enum Clock {
    static func timeString(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ar_EG")
        f.timeZone = TimeZone.current
        f.dateFormat = "h:mm"
        return f.string(from: date)
    }

    static func periodString(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ar_EG")
        f.timeZone = TimeZone.current
        f.dateFormat = "a"
        return f.string(from: date)
    }

    /// "٣ س ٢٤ د" style countdown, minutes resolution.
    static func remaining(from now: Date, to target: Date) -> String {
        let seconds = max(0, Int(target.timeIntervalSince(now)))
        let h = seconds / 3600
        let m = (seconds % 3600) / 60
        if h > 0 {
            return "\(ArabicNum.string(h)) س \(ArabicNum.string(m)) د"
        }
        if m > 0 {
            return "\(ArabicNum.string(m)) د"
        }
        return "أقل من دقيقة"
    }
}

enum Hijri {
    static var calendar: Calendar {
        var cal = Calendar(identifier: .islamicCivil)
        cal.locale = Locale(identifier: "ar_EG")
        cal.timeZone = TimeZone.current
        return cal
    }

    static func longDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.calendar = calendar
        f.locale = Locale(identifier: "ar_EG")
        f.timeZone = TimeZone.current
        f.dateFormat = "d MMMM yyyy هـ"
        return f.string(from: date)
    }

    static func gregorian(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ar_EG")
        f.timeZone = TimeZone.current
        f.dateFormat = "EEEE d MMMM"
        return f.string(from: date)
    }
}

enum Geo {
    static let kaaba = CLLocationCoordinate2D(latitude: 21.4224779, longitude: 39.8251832)

    static func distance(to target: CLLocationCoordinate2D, from origin: CLLocationCoordinate2D) -> Double {
        let r = 6371000.0
        let dLat = (target.latitude - origin.latitude) * .pi / 180
        let dLon = (target.longitude - origin.longitude) * .pi / 180
        let a = sin(dLat / 2) * sin(dLat / 2)
            + cos(origin.latitude * .pi / 180) * cos(target.latitude * .pi / 180)
            * sin(dLon / 2) * sin(dLon / 2)
        return 2 * r * atan2(sqrt(a), sqrt(1 - a))
    }

    /// Initial bearing in degrees from north, clockwise.
    static func bearing(to target: CLLocationCoordinate2D, from origin: CLLocationCoordinate2D) -> Double {
        let lat1 = origin.latitude * .pi / 180
        let lat2 = target.latitude * .pi / 180
        let dLon = (target.longitude - origin.longitude) * .pi / 180
        let y = sin(dLon) * cos(lat2)
        let x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLon)
        let deg = atan2(y, x) * 180 / .pi
        return (deg + 360).truncatingRemainder(dividingBy: 360)
    }

    static func compassName(_ degrees: Double) -> String {
        let names = ["ش", "ش.ش", "ش.ق", "ق.ش", "ق", "ج.ق", "ج.ش", "ج", "ج.غ", "غ.ج", "غ", "ش.غ"]
        let index = Int((degrees + 11.25) / 22.5) % 12
        return names[index]
    }
}

enum Store {
    private static let defaults = UserDefaults.standard

    static func int(_ key: String, default fallback: Int = 0) -> Int {
        if defaults.object(forKey: key) == nil { return fallback }
        return defaults.integer(forKey: key)
    }

    static func set(_ value: Int, for key: String) {
        defaults.set(value, forKey: key)
    }

    static func string(_ key: String) -> String? {
        defaults.string(forKey: key)
    }

    static func set(_ value: String?, for key: String) {
        if let value = value {
            defaults.set(value, forKey: key)
        } else {
            defaults.removeObject(forKey: key)
        }
    }

    static func bool(_ key: String, default fallback: Bool) -> Bool {
        if defaults.object(forKey: key) == nil { return fallback }
        return defaults.bool(forKey: key)
    }

    static func set(_ value: Bool, for key: String) {
        defaults.set(value, forKey: key)
    }

    static func double(_ key: String) -> Double? {
        if defaults.object(forKey: key) == nil { return nil }
        return defaults.double(forKey: key)
    }

    static func set(_ value: Double, for key: String) {
        defaults.set(value, forKey: key)
    }

    static func dictionary(_ key: String) -> [String: Int] {
        (defaults.dictionary(forKey: key) as? [String: Int]) ?? [:]
    }

    static func set(_ value: [String: Int], for key: String) {
        defaults.set(value, forKey: key)
    }

    static func dayStamp(_ date: Date = Date()) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone.current
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }
}
