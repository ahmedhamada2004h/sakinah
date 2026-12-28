import SwiftUI

struct TasbihView: View {
    @EnvironmentObject private var tasbih: TasbihStore
    @EnvironmentObject private var settings: SettingsStore

    @State private var pulse = false

    private let targets: [Int] = [33, 99, 100, 0]

    var body: some View {
        NavigationStack {
            ZStack {
                ScreenBackground()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        header
                        counter
                        targetPicker
                        actions
                        sessionsCard
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 28)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var header: some View {
        VStack(spacing: 6) {
            Text("المسبحة")
                .font(Typo.bold(26))
                .foregroundStyle(Theme.ink)
            Text("اضغط في أي مكان في الدائرة للتسبيح")
                .font(Typo.regular(12))
                .foregroundStyle(Theme.inkSoft)
        }
    }

    private var counter: some View {
        Button {
            let completed = tasbih.increment()
            if completed && settings.hapticsEnabled {
                Haptics.success()
            }
            pulse = true
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                pulse = false
            }
        } label: {
            ZStack {
                Circle()
                    .fill(Theme.cardGradient)
                    .overlay(Circle().stroke(Theme.hairline, lineWidth: 1))
                    .shadow(color: Color.black.opacity(0.18), radius: 18, x: 0, y: 10)
                ProgressRing(progress: tasbih.target == 0 ? 0 : tasbih.progress, lineWidth: 10)
                    .padding(14)
                VStack(spacing: 6) {
                    Text(ArabicNum.string(tasbih.count))
                        .font(Typo.quran(76))
                        .foregroundStyle(Theme.ink)
                        .scaleEffect(pulse ? 1.06 : 1.0)
                    Text(tasbih.target == 0 ? "بلا هدف" : "من \(ArabicNum.string(tasbih.target))")
                        .font(Typo.regular(12))
                        .foregroundStyle(Theme.inkSoft)
                }
            }
            .frame(width: 280, height: 280)
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity)
    }

    private var targetPicker: some View {
        HStack(spacing: 10) {
            ForEach(targets, id: \.self) { value in
                Button {
                    tasbih.target = value
                } label: {
                    Text(value == 0 ? "∞" : ArabicNum.string(value))
                        .font(Typo.semibold(14))
                        .foregroundStyle(tasbih.target == value ? Theme.background : Theme.inkSoft)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(tasbih.target == value ? Theme.gold : Theme.surface.opacity(0.7))
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var actions: some View {
        HStack(spacing: 12) {
            SoftButton(title: "حفظ الجلسة", icon: "square.and.arrow.down") {
                tasbih.saveSession()
            }
            SoftButton(title: "تصفير", icon: "arrow.counterclockwise") {
                tasbih.resetCount(save: true)
            }
        }
    }

    private var sessionsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "الجلسات المحفوظة",
                          subtitle: "الإجمالي: \(ArabicNum.string(tasbih.total)) تسبيحة")
            if tasbih.sessions.isEmpty {
                Text("لا توجد جلسات بعد")
                    .font(Typo.regular(12))
                    .foregroundStyle(Theme.inkFaint)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 12)
            } else {
                ForEach(tasbih.sessions.prefix(8)) { session in
                    HStack(spacing: 10) {
                        Image(systemName: "circle.dashed")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Theme.gold)
                        Text("\(ArabicNum.string(session.count)) تسبيحة")
                            .font(Typo.medium(13))
                            .foregroundStyle(Theme.ink)
                        Spacer(minLength: 0)
                        Text(dateText(session.date))
                            .font(Typo.regular(10))
                            .foregroundStyle(Theme.inkFaint)
                    }
                    .padding(.vertical, 4)
                }
                if !tasbih.sessions.isEmpty {
                    Button {
                        tasbih.clearSessions()
                    } label: {
                        Text("حذف السجل")
                            .font(Typo.medium(12))
                            .foregroundStyle(Theme.danger)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private func dateText(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ar_EG")
        formatter.timeZone = TimeZone.current
        formatter.dateFormat = "d MMM · h:mm a"
        return formatter.string(from: date)
    }
}
