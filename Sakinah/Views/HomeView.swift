import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var prayer: PrayerService
    @EnvironmentObject private var quran: QuranStore
    @EnvironmentObject private var adhkar: AdhkarStore
    @EnvironmentObject private var settings: SettingsStore
    @EnvironmentObject private var router: AppRouter

    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            ZStack {
                ScreenBackground()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        header
                        nextPrayerCard
                        prayerStrip
                        continueCard
                        dailyAyahCard
                        quickActions
                        attribution
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 10)
                    .padding(.bottom, 30)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
        }
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "صباح الخير" }
        if hour < 17 { return "طاب نهارك" }
        return "مساء الخير"
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                Text(greeting)
                    .font(Typo.regular(13))
                    .foregroundStyle(Theme.inkSoft)
                Text(Hijri.longDate(Date()))
                    .font(Typo.semibold(18))
                    .foregroundStyle(Theme.ink)
                Text(Hijri.gregorian(Date()))
                    .font(Typo.regular(12))
                    .foregroundStyle(Theme.inkFaint)
            }
            Spacer(minLength: 0)
            HStack(spacing: 8) {
                Button {
                    showSettings = true
                } label: {
                    IconBadge(systemName: "gearshape.fill", size: 14)
                }
                .buttonStyle(.plain)

                HStack(spacing: 5) {
                    Image(systemName: "location.fill")
                        .font(.system(size: 10, weight: .semibold))
                    Text(prayer.locationName)
                        .font(Typo.medium(10))
                        .lineLimit(1)
                }
                .foregroundStyle(Theme.gold)
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(Capsule().fill(Theme.gold.opacity(0.12)))
            }
        }
    }

    private var nextPrayerCard: some View {
        HStack(spacing: 16) {
            ZStack {
                ProgressRing(progress: prayer.progressToNextPrayer, lineWidth: 9)
                    .frame(width: 98, height: 98)
                VStack(spacing: 2) {
                    Text(prayer.nextPrayerCountdown)
                        .font(Typo.semibold(14))
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)
                    Text("متبقٍ")
                        .font(Typo.regular(10))
                        .foregroundStyle(Theme.inkSoft)
                }
                .padding(10)
            }

            VStack(alignment: .leading, spacing: 5) {
                Text("الصلاة القادمة")
                    .font(Typo.regular(12))
                    .foregroundStyle(Theme.inkSoft)
                Text(prayer.nextPrayer?.name ?? "—")
                    .font(Typo.bold(26))
                    .foregroundStyle(Theme.ink)
                if let next = prayer.nextPrayer {
                    HStack(spacing: 6) {
                        Image(systemName: "clock")
                            .font(.system(size: 11, weight: .semibold))
                        Text(Clock.timeString(next.date))
                            .font(Typo.semibold(15))
                        Text(Clock.periodString(next.date))
                            .font(Typo.regular(12))
                    }
                    .foregroundStyle(Theme.gold)
                }
                if prayer.isUsingFallbackLocation {
                    Text("موقع تقريبي — يمكن ضبطه من الإعدادات")
                        .font(Typo.regular(10))
                        .foregroundStyle(Theme.inkFaint)
                }
            }
            Spacer(minLength: 0)
        }
        .cardStyle()
    }

    private var prayerStrip: some View {
        HStack(spacing: 0) {
            ForEach(prayer.times.filter { $0.isObligatory }) { time in
                let isNext = prayer.nextPrayer?.key == time.key
                VStack(spacing: 5) {
                    Text(time.name)
                        .font(Typo.medium(12))
                        .foregroundStyle(isNext ? Theme.gold : Theme.inkSoft)
                    Text(Clock.timeString(time.date))
                        .font(Typo.semibold(14))
                        .foregroundStyle(isNext ? Theme.ink : Theme.inkSoft)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(isNext ? Theme.gold.opacity(0.12) : Color.clear)
                )
            }
        }
        .cardStyle(padding: 8)
    }

    private var continueCard: some View {
        Button {
            router.openQuran(page: quran.lastReadPage)
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Theme.gold.opacity(0.12))
                        .frame(width: 46, height: 46)
                    Image(systemName: "book.closed.fill")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Theme.gold)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text("متابعة القراءة")
                        .font(Typo.regular(12))
                        .foregroundStyle(Theme.inkSoft)
                    Text(continueTitle)
                        .font(Typo.semibold(16))
                        .foregroundStyle(Theme.ink)
                    Text("صفحة \(ArabicNum.string(quran.lastReadPage))")
                        .font(Typo.regular(11))
                        .foregroundStyle(Theme.inkFaint)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.forward")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Theme.gold)
            }
            .cardStyle()
        }
        .buttonStyle(.plain)
    }

    private var continueTitle: String {
        guard let page = quran.page(quran.lastReadPage), let first = page.ayahs.first else {
            return "المصحف الشريف"
        }
        return "سورة \(quran.surahName(first.s))"
    }

    private var dailyAyahCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "آية اليوم", trailing: dailyAyahMeta)
            if let ayah = dailyAyah {
                Text(ayah.text)
                    .font(Typo.quran(24))
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                    .lineSpacing(10)
                    .environment(\.layoutDirection, .rightToLeft)
                Ornament(width: 90)
                    .frame(maxWidth: .infinity)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
        .onTapGesture {
            if let ayah = dailyAyah { router.openQuran(page: ayah.page) }
        }
    }

    private var dailyAyah: (text: String, page: Int, meta: String)? {
        guard quran.isLoaded else { return nil }
        let day = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        let pageNumber = (day * 7) % 604 + 1
        guard let page = quran.page(pageNumber), let first = page.ayahs.first else { return nil }
        let meta = "\(quran.surahName(first.s)) · \(ArabicNum.string(first.a))"
        return (first.t, pageNumber, meta)
    }

    private var dailyAyahMeta: String {
        dailyAyah?.meta ?? ""
    }

    private var quickActions: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                quickTile(title: "أذكار الصباح", icon: "sunrise.fill", tint: Theme.gold) {
                    router.openAdhkar("morning")
                }
                quickTile(title: "أذكار المساء", icon: "sunset.fill", tint: Theme.emerald) {
                    router.openAdhkar("evening")
                }
            }
            HStack(spacing: 12) {
                quickTile(title: "القبلة", icon: "location.north.line.fill", tint: Theme.emerald) {
                    router.tab = 3
                }
                quickTile(title: "المسبحة", icon: "circle.hexagongrid.fill", tint: Theme.gold) {
                    router.tab = 4
                }
            }
        }
    }

    private func quickTile(title: String, icon: String, tint: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(tint)
                Text(title)
                    .font(Typo.semibold(14))
                    .foregroundStyle(Theme.ink)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Theme.cardGradient)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(Theme.hairline, lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }

    private var attribution: some View {
        VStack(spacing: 4) {
            Ornament(width: 70)
            Text("نص القرآن: تنزيل عثماني من tanzil.net")
                .font(Typo.regular(10))
                .foregroundStyle(Theme.inkFaint)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 6)
    }
}
