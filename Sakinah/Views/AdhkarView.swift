import SwiftUI

struct AdhkarView: View {
    @EnvironmentObject private var adhkar: AdhkarStore
    @EnvironmentObject private var router: AppRouter

    @State private var selected: AdhkarCategory?

    var body: some View {
        NavigationStack {
            ZStack {
                ScreenBackground()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        header
                        ForEach(adhkar.categories) { category in
                            categoryCard(category)
                        }
                        note
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 10)
                    .padding(.bottom, 28)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $selected) { category in
                AdhkarCategoryView(category: category)
            }
            .onAppear {
                adhkar.refreshDay()
                consumeRoute()
            }
            .onChange(of: router.adhkarCategoryID) { _, _ in
                consumeRoute()
            }
        }
    }

    private func consumeRoute() {
        guard let id = router.adhkarCategoryID else { return }
        if let category = adhkar.category(id) {
            selected = category
        }
        router.adhkarCategoryID = nil
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("الأذكار")
                .font(Typo.bold(26))
                .foregroundStyle(Theme.ink)
            Text("أذكار الصباح والمساء من حصن المسلم، بعدّاد لكل ذكر")
                .font(Typo.regular(12))
                .foregroundStyle(Theme.inkSoft)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func categoryCard(_ category: AdhkarCategory) -> some View {
        Button {
            selected = category
        } label: {
            HStack(spacing: 16) {
                ZStack {
                    ProgressRing(progress: adhkar.fraction(in: category), lineWidth: 6)
                        .frame(width: 64, height: 64)
                    Image(systemName: category.id == "morning" ? "sunrise.fill" : "sunset.fill")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Theme.gold)
                }
                VStack(alignment: .leading, spacing: 5) {
                    Text(category.title)
                        .font(Typo.semibold(18))
                        .foregroundStyle(Theme.ink)
                    Text(category.subtitle)
                        .font(Typo.regular(11))
                        .foregroundStyle(Theme.inkFaint)
                    Text("\(ArabicNum.string(adhkar.completedCount(in: category))) من \(ArabicNum.string(category.items.count))")
                        .font(Typo.medium(11))
                        .foregroundStyle(Theme.gold)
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

    private var note: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("تنبيه")
                .font(Typo.semibold(12))
                .foregroundStyle(Theme.gold)
            Text("الأذكار منقولة من حصن المسلم بأسانيدها كما وردت فيه. ما اختلف أهل العلم في ثبوته بيّنّاه في موضعه بدل تقديمه كأنه ثابت.")
                .font(Typo.regular(11))
                .foregroundStyle(Theme.inkSoft)
                .lineSpacing(4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle(padding: 14)
    }
}
