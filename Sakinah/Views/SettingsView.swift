import SwiftUI

struct CityPreset: Identifiable, Hashable {
    let id: String
    let name: String
    let latitude: Double
    let longitude: Double
}

enum CityPresets {
    static let all: [CityPreset] = [
        CityPreset(id: "cairo", name: "القاهرة", latitude: 30.0443879, longitude: 31.2357257),
        CityPreset(id: "giza", name: "الجيزة", latitude: 29.9870753, longitude: 31.2118063),
        CityPreset(id: "alex", name: "الإسكندرية", latitude: 31.1991806, longitude: 29.8951716),
        CityPreset(id: "mansoura", name: "المنصورة", latitude: 31.0375660, longitude: 31.3864900),
        CityPreset(id: "tanta", name: "طنطا", latitude: 30.7833666, longitude: 30.9982536),
        CityPreset(id: "assiut", name: "أسيوط", latitude: 27.1832822, longitude: 31.1853836),
        CityPreset(id: "luxor", name: "الأقصر", latitude: 25.7020960, longitude: 32.6471860),
        CityPreset(id: "aswan", name: "أسوان", latitude: 24.0910710, longitude: 32.8973060)
    ]
}

struct SettingsView: View {
    @EnvironmentObject private var settings: SettingsStore
    @EnvironmentObject private var prayer: PrayerService
    @Environment(\.dismiss) private var dismiss

    @State private var showPrayerTimes = false

    var body: some View {
        NavigationStack {
            ZStack {
                ScreenBackground()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        appearanceCard
                        readingCard
                        locationCard
                        prayerCard
                        behaviourCard
                        aboutCard
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 14)
                }
            }
            .navigationTitle("الإعدادات")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("إغلاق") { dismiss() }
                        .font(Typo.medium(14))
                        .foregroundStyle(Theme.gold)
                }
            }
            .sheet(isPresented: $showPrayerTimes) {
                PrayerTimesView()
            }
        }
    }

    private var appearanceCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "المظهر")
            Picker("", selection: $settings.appearance) {
                ForEach(Appearance.allCases) { option in
                    Text(option.title).tag(option)
                }
            }
            .pickerStyle(.segmented)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private var readingCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "وضع القراءة", subtitle: settings.readingMode.subtitle)
            Picker("", selection: $settings.readingMode) {
                ForEach(ReadingMode.allCases) { mode in
                    Text(mode.title).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            Text("المصحف: صور صفحات المصحف المطبوع. قراءة: النص نفسه معاد تنسيقه ليملأ الشاشة.")
                .font(Typo.regular(10))
                .foregroundStyle(Theme.inkFaint)
                .lineSpacing(3)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private var locationCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "الموقع", subtitle: prayer.locationName)
            Button {
                settings.clearManual()
                prayer.location.requestPermission()
            } label: {
                HStack {
                    Image(systemName: "location.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Theme.gold)
                    Text("استخدام موقعي الحالي")
                        .font(Typo.medium(13))
                        .foregroundStyle(Theme.ink)
                    Spacer(minLength: 0)
                    if !settings.usesManualLocation {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(Theme.gold)
                    }
                }
                .padding(.vertical, 4)
            }
            .buttonStyle(.plain)

            Divider().overlay(Theme.hairline)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 96), spacing: 8)], spacing: 8) {
                ForEach(CityPresets.all) { city in
                    Button {
                        settings.setManual(latitude: city.latitude, longitude: city.longitude, label: "\(city.name)، مصر")
                        prayer.recompute(force: true)
                    } label: {
                        Text(city.name)
                            .font(Typo.medium(12))
                            .foregroundStyle(isSelected(city) ? Theme.background : Theme.inkSoft)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 9)
                            .background(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(isSelected(city) ? Theme.gold : Theme.surface.opacity(0.7))
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            Text("اختر مدينتك إذا لم ترد استخدام تحديد الموقع.")
                .font(Typo.regular(10))
                .foregroundStyle(Theme.inkFaint)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private func isSelected(_ city: CityPreset) -> Bool {
        guard settings.usesManualLocation,
              let lat = settings.manualLatitude,
              let lon = settings.manualLongitude else { return false }
        return abs(lat - city.latitude) < 0.001 && abs(lon - city.longitude) < 0.001
    }

    private var prayerCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "الصلاة", subtitle: settings.method.title)

            Toggle(isOn: Binding(
                get: { settings.notificationsEnabled },
                set: { newValue in
                    if newValue {
                        prayer.requestNotificationPermission()
                    } else {
                        settings.notificationsEnabled = false
                        prayer.scheduleNotifications()
                    }
                }
            )) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("تنبيهات الصلوات")
                        .font(Typo.medium(13))
                        .foregroundStyle(Theme.ink)
                    Text("إشعار محلي لكل صلاة مع صوت الأذان")
                        .font(Typo.regular(10))
                        .foregroundStyle(Theme.inkFaint)
                }
            }
            .tint(Theme.gold)

            Toggle(isOn: $settings.adhanInApp) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("الأذان داخل التطبيق")
                        .font(Typo.medium(13))
                        .foregroundStyle(Theme.ink)
                    Text("يعمل والتطبيق مفتوح فقط")
                        .font(Typo.regular(10))
                        .foregroundStyle(Theme.inkFaint)
                }
            }
            .tint(Theme.gold)

            Button {
                showPrayerTimes = true
            } label: {
                HStack {
                    Text("مواقيت الصلاة وطريقة الحساب")
                        .font(Typo.medium(13))
                        .foregroundStyle(Theme.ink)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.forward")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Theme.gold)
                }
                .padding(.vertical, 4)
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private var behaviourCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "التفاعل")
            Toggle(isOn: $settings.hapticsEnabled) {
                Text("الاهتزاز عند العد والتسبيح")
                    .font(Typo.medium(13))
                    .foregroundStyle(Theme.ink)
            }
            .tint(Theme.gold)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private var aboutCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: "عن التطبيق", subtitle: "سكينة — الإصدار ١.٠")
            sourceLine("نص القرآن", "تنزيل عثماني من tanzil.net (مع علامات الوقف)، ٦٢٣٦ آية.")
            sourceLine("ترقيم الصفحات", "المصحف المدني ٦٠٤ صفحة، من api.alquran.cloud.")
            sourceLine("وضع القراءة", "النص هو تنزيل tanzil.net العثماني نفسه، معاد تنسيقه ليملأ الشاشة؛ لم يُكتب أو يُعاد صياغة أي حرف في التطبيق.")
            sourceLine("الأذكار", "حصن المسلم للشيخ سعيد بن علي بن وهف القحطاني، عدّاد لكل ذكر.")
            sourceLine("صوت الأذان", "تسجيل أذان من مصر، ملكية عامة (Public Domain Mark 1.0) عبر archive.org.")
            sourceLine("خط المصحف", "KFGQPC Uthmanic Script HAFS من مجمع الملك فهد لطباعة المصحف الشريف، وهو الخط الذي يُطبع به مصحف المدينة؛ يُستخدم بترخيص المجمع (استخدام وتوزيع مجاني دون تعديل). والخط الاحتياطي Amiri Quran برخصة OFL.")
            sourceLine("واجهة التطبيق", "IBM Plex Sans Arabic، رخصة OFL.")
            sourceLine("مواقيت الصلاة", "حساب فلكي على الجهاز بطريقة الهيئة المصرية العامة للمساحة.")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private func sourceLine(_ title: String, _ body: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(Typo.semibold(11))
                .foregroundStyle(Theme.gold)
            Text(body)
                .font(Typo.regular(11))
                .foregroundStyle(Theme.inkSoft)
                .lineSpacing(3)
        }
        .padding(.vertical, 2)
    }
}
