import SwiftUI

struct QuranReaderView: View {
    @EnvironmentObject private var quran: QuranStore
    @EnvironmentObject private var router: AppRouter

    @State private var pageNumber: Int = 1
    @State private var showIndex = false
    @State private var showSearch = false
    @State private var dragOffset: CGFloat = 0
    @State private var fontSize: CGFloat = 24

    private let totalPages = 604

    var body: some View {
        NavigationStack {
            ZStack {
                ScreenBackground()
                VStack(spacing: 0) {
                    topBar
                    content
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showIndex) {
                SurahIndexView { page in
                    showIndex = false
                    goToPage(page)
                }
            }
            .sheet(isPresented: $showSearch) {
                QuranSearchView { hit in
                    showSearch = false
                    goToPage(hit.page)
                }
            }
            .onAppear {
                if !quran.isLoaded { return }
                pageNumber = quran.lastReadPage
            }
            .onChange(of: router.quranPage) { _, newValue in
                guard let newValue = newValue else { return }
                pageNumber = min(max(newValue, 1), totalPages)
                quran.markRead(page: pageNumber)
                router.quranPage = nil
            }
        }
    }

    // MARK: - Header

    private var topBar: some View {
        HStack(spacing: 10) {
            Button { showIndex = true } label: {
                IconBadge(systemName: "list.bullet", size: 14)
            }
            .buttonStyle(.plain)

            Button { showSearch = true } label: {
                IconBadge(systemName: "magnifyingglass", size: 14)
            }
            .buttonStyle(.plain)

            Spacer(minLength: 0)

            VStack(spacing: 2) {
                Text(surahTitle)
                    .font(Typo.semibold(16))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                Text("الجزء \(ArabicNum.string(currentJuz)) · صفحة \(ArabicNum.string(pageNumber))")
                    .font(Typo.regular(10))
                    .foregroundStyle(Theme.inkFaint)
            }

            Spacer(minLength: 0)

            Menu {
                Button("تكبير الخط") { fontSize = min(34, fontSize + 2) }
                Button("تصغير الخط") { fontSize = max(18, fontSize - 2) }
            } label: {
                IconBadge(systemName: "textformat.size", size: 13)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 8)
    }

    private var surahTitle: String {
        guard let page = quran.page(pageNumber) else { return "المصحف" }
        if let starting = page.surahs.first {
            return "سورة \(quran.surahName(starting))"
        }
        if let first = page.ayahs.first {
            return "سورة \(quran.surahName(first.s))"
        }
        return "المصحف"
    }

    private var currentJuz: Int {
        quran.page(pageNumber)?.juz ?? 1
    }

    // MARK: - Page

    private var content: some View {
        VStack(spacing: 10) {
            pageCard
                .offset(x: dragOffset)
                .gesture(
                    DragGesture(minimumDistance: 20)
                        .onChanged { value in
                            dragOffset = max(-50, min(50, value.translation.width * 0.22))
                        }
                        .onEnded { value in
                            let dx = value.translation.width
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                                dragOffset = 0
                            }
                            if dx < -70 {
                                goToPage(pageNumber + 1)
                            } else if dx > 70 {
                                goToPage(pageNumber - 1)
                            }
                        }
                )
            pageControls
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }

    private var pageCard: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                pageHeader
                if let page = quran.page(pageNumber) {
                    MushafPageText(page: page,
                                   surahs: surahMap,
                                   basmala: basmalaText,
                                   fontSize: fontSize,
                                   lineSpacing: fontSize * 0.45,
                                   textColor: UIColor(Theme.ink),
                                   accentColor: UIColor(Theme.gold))
                        .frame(maxWidth: .infinity)
                }
                pageFooter
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 16)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Theme.paper)
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(Theme.gold.opacity(0.45), lineWidth: 1)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 19, style: .continuous)
                        .stroke(Theme.gold.opacity(0.18), lineWidth: 1)
                        .padding(6)
                )
                .shadow(color: Color.black.opacity(0.18), radius: 18, x: 0, y: 10)
        )
    }

    private var pageHeader: some View {
        HStack {
            Text("الجزء \(ArabicNum.string(currentJuz))")
                .font(Typo.medium(10))
                .foregroundStyle(Theme.gold)
            Spacer()
            Text(surahTitle)
                .font(Typo.medium(10))
                .foregroundStyle(Theme.gold)
        }
        .padding(.horizontal, 6)
        .padding(.bottom, 2)
    }

    private var pageFooter: some View {
        VStack(spacing: 6) {
            Ornament(width: 90)
            Text(ArabicNum.string(pageNumber))
                .font(Typo.semibold(11))
                .foregroundStyle(Theme.gold)
        }
        .padding(.top, 4)
    }

    private var pageControls: some View {
        HStack(spacing: 14) {
            Button {
                goToPage(pageNumber - 1)
            } label: {
                Image(systemName: "chevron.forward")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(pageNumber > 1 ? Theme.gold : Theme.inkFaint.opacity(0.4))
                    .frame(width: 44, height: 38)
                    .background(Capsule().fill(Theme.gold.opacity(0.10)))
            }
            .buttonStyle(.plain)
            .disabled(pageNumber <= 1)

            Text("\(ArabicNum.string(pageNumber)) / \(ArabicNum.string(totalPages))")
                .font(Typo.medium(12))
                .foregroundStyle(Theme.inkSoft)
                .frame(maxWidth: .infinity)

            Button {
                goToPage(pageNumber + 1)
            } label: {
                Image(systemName: "chevron.backward")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(pageNumber < totalPages ? Theme.gold : Theme.inkFaint.opacity(0.4))
                    .frame(width: 44, height: 38)
                    .background(Capsule().fill(Theme.gold.opacity(0.10)))
            }
            .buttonStyle(.plain)
            .disabled(pageNumber >= totalPages)
        }
    }

    private var surahMap: [Int: SurahMeta] {
        var map: [Int: SurahMeta] = [:]
        for surah in quran.surahs {
            map[surah.n] = surah
        }
        return map
    }

    private var basmalaText: String {
        quran.ayah(surah: 1, ayah: 1)?.t ?? ""
    }

    private func goToPage(_ number: Int) {
        let target = min(max(number, 1), totalPages)
        guard target != pageNumber else { return }
        withAnimation(.easeInOut(duration: 0.22)) {
            pageNumber = target
        }
        quran.markRead(page: target)
        Haptics.tap()
    }
}
