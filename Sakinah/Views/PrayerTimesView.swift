import SwiftUI

struct PrayerTimesView: View {
    @EnvironmentObject private var prayer: PrayerService
    @EnvironmentObject private var settings: SettingsStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                ScreenBackground()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        headerCard
                        todayCard
                        tomorrowCard
                        settingsCard
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 14)
                }
            }
            .navigationTitle("مواقيت الصلاة")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("إغلاق") { dismiss() }
                        .font(Typo.medium(14))
                        .foregroundStyle(Theme.gold)
                }
            }
        }
    }

    private var headerCard: some View {
        VStack(spacing: 10) {
            Text(prayer.locationName)
                .font(Typo.semibold(18))
                .foregroundStyle(Theme.ink)
            Text(Hijri.longDate(Date()))
                .font(Typo.regular(12))
                .foregroundStyle(Theme.inkSoft)
            Ornament(width: 100)
            Text(settings.method.title)
                .font(Typo.regular(11))
                .foregroundStyle(Theme.gold)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .cardStyle()
    }

    private var todayCard: some View {
        VStack(spacing: 0) {
            ForEach(Array(prayer.times.enumerated()), id: \.element.id) { index, time in
                row(for: time, isNext: prayer.nextPrayer?.key == time.key)
                if index < prayer.times.count - 1 {
                    Divider().overlay(Theme.hairline)
                }
            }
        }
        .cardStyle(padding: 8)
    }

    private func row(for time: PrayerTime, isNext: Bool) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon(for: time.key))
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(isNext ? Theme.gold : Theme.inkFaint)
                .frame(width: 26)
            Text(time.name)
                .font(isNext ? Typo.semibold(16) : Typo.medium(15))
                .foregroundStyle(isNext ? Theme.ink : Theme.inkSoft)
            if !time.isObligatory {
                Text("(ليس صلاة)")
                    .font(Typo.regular(9))
                    .foregroundStyle(Theme.inkFaint)
            }
            Spacer(minLength: 0)
            Text(Clock.timeString(time.date))
                .font(isNext ? Typo.bold(17) : Typo.semibold(15))
                .foregroundStyle(isNext ? Theme.gold : Theme.inkSoft)
            Text(Clock.periodString(time.date))
                .font(Typo.regular(11))
                .foregroundStyle(Theme.inkFaint)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(isNext ? Theme.gold.opacity(0.10) : Color.clear)
        )
    }

    private func icon(for key: String) -> String {
        switch key {
        case "fajr": return "moon.stars.fill"
        case "sunrise": return "sunrise.fill"
        case "dhuhr": return "sun.max.fill"
        case "asr": return "sun.min.fill"
        case "maghrib": return "sunset.fill"
        default: return "moon.fill"
        }
    }

    private var tomorrowCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "غدًا", subtitle: "تقدير فلكي")
            HStack(spacing: 0) {
                ForEach(prayer.tomorrowTimes.filter { $0.isObligatory }) { time in
                    VStack(spacing: 4) {
                        Text(time.name)
                            .font(Typo.regular(10))
                            .foregroundStyle(Theme.inkSoft)
                        Text(Clock.timeString(time.date))
                            .font(Typo.medium(12))
                            .foregroundStyle(Theme.ink)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private var settingsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "طريقة الحساب")
            ForEach(CalculationMethod.allCases) { method in
                Button {
                    settings.method = method
                } label: {
                    HStack {
                        Text(method.title)
                            .font(Typo.regular(13))
                            .foregroundStyle(Theme.ink)
                            .multilineTextAlignment(.leading)
                        Spacer(minLength: 0)
                        if settings.method == method {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(Theme.gold)
                        }
                    }
                    .padding(.vertical, 6)
                }
                .buttonStyle(.plain)
            }
            Divider().overlay(Theme.hairline)
            Toggle(isOn: $settings.asrHanafi) {
                Text("العصر على المذهب الحنفي")
                    .font(Typo.regular(13))
                    .foregroundStyle(Theme.ink)
            }
            .tint(Theme.gold)
            Text("الحساب فلكي على الجهاز؛ قد يختلف دقيقة أو دقيقتين عن تقويم مسجدك.")
                .font(Typo.regular(10))
                .foregroundStyle(Theme.inkFaint)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }
}
