import SwiftUI
import CoreLocation

struct QiblaView: View {
    @EnvironmentObject private var prayer: PrayerService

    @StateObject private var qibla = QiblaProvider()

    var body: some View {
        NavigationStack {
            ZStack {
                ScreenBackground()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        header
                        compass
                        readout
                        hint
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 24)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .onAppear {
                qibla.coordinate = prayer.effectiveCoordinate
                qibla.start()
            }
            .onDisappear {
                qibla.stop()
            }
            .onChange(of: prayer.effectiveCoordinate.latitude) { _, _ in
                qibla.coordinate = prayer.effectiveCoordinate
            }
        }
    }

    private var header: some View {
        VStack(spacing: 6) {
            Text("القبلة")
                .font(Typo.bold(26))
                .foregroundStyle(Theme.ink)
            Text(prayer.locationName)
                .font(Typo.regular(12))
                .foregroundStyle(Theme.inkSoft)
        }
        .frame(maxWidth: .infinity)
    }

    private var compass: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            let radius = size / 2 - 14
            ZStack {
                Circle()
                    .fill(Theme.surface.opacity(0.55))
                Circle()
                    .stroke(Theme.gold.opacity(0.30), lineWidth: 1)
                Circle()
                    .stroke(Theme.gold.opacity(0.15), lineWidth: 1)
                    .padding(14)
                ticks(radius: radius)
                cardinalLabels(radius: radius)
                needle(radius: radius)
                Circle()
                    .fill(Theme.backgroundDeep)
                    .frame(width: 18, height: 18)
                    .overlay(Circle().stroke(Theme.gold, lineWidth: 2))
            }
            .rotationEffect(.degrees(-qibla.heading))
            .animation(.easeOut(duration: 0.15), value: qibla.heading)
            .frame(width: size, height: size)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .environment(\.layoutDirection, .leftToRight)
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(maxWidth: 340)
    }

    private func ticks(radius: CGFloat) -> some View {
        ForEach(0..<72) { index in
            Rectangle()
                .fill(index % 6 == 0 ? Theme.gold.opacity(0.85) : Theme.gold.opacity(0.22))
                .frame(width: index % 6 == 0 ? 1.6 : 1, height: index % 6 == 0 ? 14 : 7)
                .offset(y: -radius + 8)
                .rotationEffect(.degrees(Double(index) * 5))
        }
    }

    private func cardinalLabels(radius: CGFloat) -> some View {
        ZStack {
            cardinal("ش", angle: 0, radius: radius - 34)
            cardinal("ق", angle: 90, radius: radius - 34)
            cardinal("ج", angle: 180, radius: radius - 34)
            cardinal("غ", angle: 270, radius: radius - 34)
        }
    }

    private func cardinal(_ text: String, angle: Double, radius: CGFloat) -> some View {
        let radians = angle * .pi / 180
        return Text(text)
            .font(Typo.semibold(14))
            .foregroundStyle(Theme.gold)
            .offset(x: radius * CGFloat(sin(radians)), y: -radius * CGFloat(cos(radians)))
    }

    private func needle(radius: CGFloat) -> some View {
        ZStack {
            Capsule()
                .fill(LinearGradient(colors: [Theme.gold, Theme.gold.opacity(0.15)],
                                     startPoint: .top,
                                     endPoint: .bottom))
                .frame(width: 5, height: radius * 1.15)
                .offset(y: -radius * 0.575)
            Triangle()
                .fill(Theme.gold)
                .frame(width: 18, height: 24)
                .offset(y: -radius * 1.15)
            Text("🕋")
                .font(.system(size: 20))
                .offset(y: -radius * 1.15 - 22)
        }
        .rotationEffect(.degrees(qibla.bearing))
        .animation(.easeInOut(duration: 0.4), value: qibla.bearing)
    }

    private var delta: Double {
        var value = (qibla.bearing - qibla.heading).truncatingRemainder(dividingBy: 360)
        if value > 180 { value -= 360 }
        if value < -180 { value += 360 }
        return value
    }

    private var readout: some View {
        VStack(spacing: 12) {
            HStack(spacing: 0) {
                metric(title: "اتجاه القبلة", value: "\(ArabicNum.string(Int(qibla.bearing.rounded())))°")
                Divider().frame(height: 34).overlay(Theme.hairline)
                metric(title: "المسافة إلى مكة", value: distanceText)
                Divider().frame(height: 34).overlay(Theme.hairline)
                metric(title: "اتجاهك الآن", value: qibla.hasHeading ? "\(ArabicNum.string(Int(qibla.heading.rounded())))°" : "—")
            }
            Text(alignmentText)
                .font(Typo.medium(13))
                .foregroundStyle(abs(delta) < 5 ? Theme.gold : Theme.inkSoft)
                .multilineTextAlignment(.center)
        }
        .cardStyle()
    }

    private var distanceText: String {
        let km = qibla.distanceToKaaba / 1000
        return "\(ArabicNum.string(Int(km.rounded()))) كم"
    }

    private var alignmentText: String {
        guard qibla.hasHeading else {
            return "حرّك الجهاز على شكل رقم ٨ لمعايرة البوصلة"
        }
        if abs(delta) < 5 {
            return "أنت تواجه القبلة الآن"
        }
        let direction = delta > 0 ? "يمينًا" : "يسارًا"
        return "أدر الجهاز \(direction) بمقدار \(ArabicNum.string(Int(abs(delta).rounded()))) درجة"
    }

    private var hint: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("كيف تعمل")
                .font(Typo.semibold(12))
                .foregroundStyle(Theme.gold)
            Text(qibla.isCompassAvailable
                 ? "البوصلة تستخدم حساس الاتجاه في الجهاز مع موقعك الحالي؛ إذا كان الحسّاس غير معاير ستظهر لك رسالة المعايرة من النظام. في المحاكي لا تتوفر قراءة للاتجاه."
                 : "هذا الجهاز لا يوفّر قراءة بوصلة. استخدم الرقم أعلاه: اتجه بحيث يكون الشمال في الخلف بدرجة \(ArabicNum.string(Int(qibla.bearing.rounded()))) نحو القبلة.")
                .font(Typo.regular(11))
                .foregroundStyle(Theme.inkSoft)
                .lineSpacing(4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle(padding: 14)
    }

    private func metric(title: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(Typo.semibold(15))
                .foregroundStyle(Theme.ink)
            Text(title)
                .font(Typo.regular(10))
                .foregroundStyle(Theme.inkFaint)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
