import Foundation

struct PrayerTime: Identifiable, Hashable {
    let key: String
    let name: String
    let date: Date

    var id: String { key }
    var isObligatory: Bool { key != "sunrise" }
}

enum CalculationMethod: String, CaseIterable, Identifiable {
    case egyptian
    case muslimWorldLeague
    case ummAlQura
    case karachi
    case dubai
    case northAmerica

    var id: String { rawValue }

    var title: String {
        switch self {
        case .egyptian: return "الهيئة المصرية العامة للمساحة"
        case .muslimWorldLeague: return "رابطة العالم الإسلامي"
        case .ummAlQura: return "أم القرى (مكة المكرمة)"
        case .karachi: return "جامعة العلوم الإسلامية بكراتشي"
        case .dubai: return "الإمارات"
        case .northAmerica: return "ISNA (أمريكا الشمالية)"
        }
    }

    var fajrAngle: Double {
        switch self {
        case .egyptian: return 19.5
        case .muslimWorldLeague: return 18.0
        case .ummAlQura: return 18.5
        case .karachi: return 18.0
        case .dubai: return 18.2
        case .northAmerica: return 15.0
        }
    }

    var ishaAngle: Double {
        switch self {
        case .egyptian: return 17.5
        case .muslimWorldLeague: return 17.0
        case .ummAlQura: return 0.0
        case .karachi: return 18.0
        case .dubai: return 18.2
        case .northAmerica: return 15.0
        }
    }

    /// Umm al-Qura fixes Isha 90 minutes after Maghrib.
    var ishaMinutesAfterMaghrib: Double? {
        self == .ummAlQura ? 90.0 : nil
    }
}

/// Port of the PrayTimes (Hamid Zarrabi-Zadeh) algorithm.
struct PrayerCalculator {
    var latitude: Double
    var longitude: Double
    var timeZone: TimeZone
    var method: CalculationMethod
    var asrHanafi: Bool

    private func dsin(_ d: Double) -> Double { sin(d * .pi / 180) }
    private func dcos(_ d: Double) -> Double { cos(d * .pi / 180) }
    private func dtan(_ d: Double) -> Double { tan(d * .pi / 180) }
    private func darcsin(_ x: Double) -> Double { asin(max(-1, min(1, x))) * 180 / .pi }
    private func darccos(_ x: Double) -> Double { acos(max(-1, min(1, x))) * 180 / .pi }
    private func darctan2(_ y: Double, _ x: Double) -> Double { atan2(y, x) * 180 / .pi }
    private func darccot(_ x: Double) -> Double { atan(1 / x) * 180 / .pi }

    private func fixAngle(_ a: Double) -> Double {
        var v = a - 360 * floor(a / 360)
        if v < 0 { v += 360 }
        return v
    }

    private func fixHour(_ a: Double) -> Double {
        var v = a - 24 * floor(a / 24)
        if v < 0 { v += 24 }
        return v
    }

    private func julian(_ year: Int, _ month: Int, _ day: Int) -> Double {
        var y = year
        var m = month
        if m <= 2 {
            y -= 1
            m += 12
        }
        let a = floor(Double(y) / 100.0)
        let b = 2 - a + floor(a / 4.0)
        return floor(365.25 * Double(y + 4716)) + floor(30.6001 * Double(m + 1)) + Double(day) + b - 1524.5
    }

    private func sunPosition(_ jd: Double) -> (decl: Double, eqt: Double) {
        let d = jd - 2451545.0
        let g = fixAngle(357.529 + 0.98560028 * d)
        let q = fixAngle(280.459 + 0.98564736 * d)
        let l = fixAngle(q + 1.915 * dsin(g) + 0.020 * dsin(2 * g))
        let e = 23.439 - 0.00000036 * d
        let ra = fixHour(darctan2(dcos(e) * dsin(l), dcos(l)) / 15.0)
        let eqt = q / 15.0 - ra
        let decl = darcsin(dsin(e) * dsin(l))
        return (decl, eqt)
    }

    private func midDay(_ jd: Double, _ t: Double) -> Double {
        let pos = sunPosition(jd + t)
        return fixHour(12 - pos.eqt)
    }

    private func sunAngleTime(_ jd: Double, _ angle: Double, _ t: Double, counterClockwise: Bool) -> Double {
        let pos = sunPosition(jd + t)
        let noon = midDay(jd, t)
        let numerator = -dsin(angle) - dsin(pos.decl) * dsin(latitude)
        let denominator = dcos(pos.decl) * dcos(latitude)
        var ratio = numerator / denominator
        ratio = max(-1.0, min(1.0, ratio))
        let t2 = darccos(ratio) / 15.0
        return noon + (counterClockwise ? -t2 : t2)
    }

    private func asrTime(_ jd: Double, _ t: Double) -> Double {
        let pos = sunPosition(jd + t)
        let factor = asrHanafi ? 2.0 : 1.0
        let angle = -darccot(factor + dtan(abs(latitude - pos.decl)))
        return sunAngleTime(jd, angle, t, counterClockwise: false)
    }

    private func rawTimes(jd: Double) -> [String: Double] {
        var t: [String: Double] = [
            "fajr": 5.0 / 24.0,
            "sunrise": 6.0 / 24.0,
            "dhuhr": 12.0 / 24.0,
            "asr": 13.0 / 24.0,
            "maghrib": 18.0 / 24.0,
            "isha": 18.0 / 24.0
        ]
        let fajr = method.fajrAngle
        let isha = method.ishaAngle
        for _ in 0..<2 {
            let next: [String: Double] = [
                "fajr": sunAngleTime(jd + t["fajr"]!, fajr, t["fajr"]!, counterClockwise: true) / 24.0,
                "sunrise": sunAngleTime(jd + t["sunrise"]!, 0.833, t["sunrise"]!, counterClockwise: true) / 24.0,
                "dhuhr": midDay(jd + t["dhuhr"]!, t["dhuhr"]!) / 24.0,
                "asr": asrTime(jd + t["asr"]!, t["asr"]!) / 24.0,
                "maghrib": sunAngleTime(jd + t["maghrib"]!, 0.833, t["maghrib"]!, counterClockwise: false) / 24.0,
                "isha": sunAngleTime(jd + t["isha"]!, isha, t["isha"]!, counterClockwise: false) / 24.0
            ]
            t = next
        }
        return t
    }

    func times(for date: Date) -> [PrayerTime] {
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = timeZone
        let comps = gregorian.dateComponents([.year, .month, .day], from: date)
        guard let year = comps.year, let month = comps.month, let day = comps.day else { return [] }

        let jd = julian(year, month, day) - longitude / (15.0 * 24.0)
        var raw = rawTimes(jd: jd)

        let tzHours = Double(timeZone.secondsFromGMT(for: date)) / 3600.0
        // iterate over a copy: mutating the dictionary while its keys are being
        // iterated trips Swift's exclusivity check at runtime
        for key in Array(raw.keys) {
            raw[key] = fixHour(raw[key]! * 24.0 + tzHours - longitude / 15.0)
        }

        if let extra = method.ishaMinutesAfterMaghrib, let maghrib = raw["maghrib"] {
            raw["isha"] = fixHour(maghrib + extra / 60.0)
        }

        var startComps = DateComponents()
        startComps.year = year
        startComps.month = month
        startComps.day = day
        startComps.hour = 0
        startComps.minute = 0
        let startOfDay = gregorian.date(from: startComps) ?? date

        let names: [(String, String)] = [
            ("fajr", "الفجر"),
            ("sunrise", "الشروق"),
            ("dhuhr", "الظهر"),
            ("asr", "العصر"),
            ("maghrib", "المغرب"),
            ("isha", "العشاء")
        ]

        var result: [PrayerTime] = []
        for (key, name) in names {
            guard let hours = raw[key] else { continue }
            let totalMinutes = Int((hours * 60.0).rounded())
            var comps = DateComponents()
            comps.year = year
            comps.month = month
            comps.day = day
            comps.hour = totalMinutes / 60
            comps.minute = totalMinutes % 60
            comps.second = 0
            let moment = gregorian.date(from: comps) ?? startOfDay.addingTimeInterval(TimeInterval(totalMinutes * 60))
            result.append(PrayerTime(key: key, name: name, date: moment))
        }
        return result
    }
}
