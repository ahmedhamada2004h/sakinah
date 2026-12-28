import SwiftUI

struct QuranReaderView: View {
    @EnvironmentObject private var quran: QuranStore
    @EnvironmentObject private var router: AppRouter

    @State private var pageNumber: Int = 1
    @State private var showIndex = false
    @State private var showSearch = false
    @State private var dragOffset: CGFloat = 0
    @State private var fontSize: CGFloat = 25
    @State private var bookmarkedPage: Int = 0
    @State private var textMode = false
    @StateObject private var images = MushafImageStore()

    private let totalPages = 604

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.paper.ignoresSafeArea()
                VStack(spacing: 0) {
                    header
                    divider
                    pageBody
                    footer
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 2)
                        .stroke(Theme.gold.opacity(0.18), lineWidth: 1)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 4)
                        .allowsHitTesting(false)
                )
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
                guard quran.isLoaded else { return }
                pageNumber = quran.lastReadPage
                bookmarkedPage = Store.int("bookmarkPage", default: 0)
                images.load(page: pageNumber)
                images.prefetch(pageNumber + 1)
            }
            .onChange(of: router.quranPage) { _, newValue in
                guard let newValue = newValue else { return }
                pageNumber = min(max(newValue, 1), totalPages)
                quran.markRead(page: pageNumber)
                images.load(page: pageNumber)
                router.quranPage = nil
            }
        }
    }

    // MARK: - Thin header row

    private var header: some View {
        HStack(spacing: 10) {
            Button { showIndex = true } label: {
                Image(systemName: "square.grid.2x2")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Theme.gold)
                    .frame(width: 28, height: 28)
            }
            .buttonStyle(.plain)

            Text(surahTitle)
                .font(Typo.semibold(15))
                .foregroundStyle(Theme.ink)
                .lineLimit(1)

            Spacer(minLength: 0)

            Text("الجزء \(ArabicNum.string(currentJuz))")
                .font(Typo.medium(12))
                .foregroundStyle(Theme.gold)

            Menu {
                Button("تكبير الخط") { fontSize = min(34, fontSize + 2) }
                Button("تصغير الخط") { fontSize = max(19, fontSize - 2) }
                Button("البحث في المصحف") { showSearch = true }
                Button(textMode ? "عرض صور المصحف" : "عرض نص الصفحة") { textMode.toggle() }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Theme.gold)
                    .frame(width: 26, height: 28)
            }

            Button { toggleBookmark() } label: {
                Image(systemName: isBookmarked ? "bookmark.fill" : "bookmark")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.gold)
                    .frame(width: 26, height: 28)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 14)
        .padding(.top, 8)
        .padding(.bottom, 6)
    }

    private var divider: some View {
        Rectangle()
            .fill(Theme.gold.opacity(0.28))
            .frame(height: 1)
            .padding(.horizontal, 12)
    }

    // MARK: - Page

    private var pageBody: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 8) {
                if textMode || images.didFail(page: pageNumber) {
                    if let page = quran.page(pageNumber) {
                        if images.didFail(page: pageNumber) {
                            Text("تعذّر تحميل صورة الصفحة — عرض نصي")
                                .font(Typo.regular(10))
                                .foregroundStyle(Theme.inkFaint)
                                .padding(.top, 6)
                        }
                        MushafPageText(page: page,
                                       surahs: surahMap,
                                       basmala: basmalaText,
                                       fontSize: fontSize,
                                       lineSpacing: fontSize * 0.55,
                                       textColor: UIColor(Theme.ink),
                                       accentColor: UIColor(Theme.gold))
                            .frame(maxWidth: .infinity)
                    }
                } else {
                    MushafPageImage(store: images, page: pageNumber) {
                        images.retry(page: pageNumber)
                    }
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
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
    }

    private var footer: some View {
        HStack(spacing: 10) {
            Button {
                goToPage(pageNumber - 1)
            } label: {
                Image(systemName: "chevron.forward")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(pageNumber > 1 ? Theme.gold : Theme.inkFaint.opacity(0.35))
                    .frame(width: 30, height: 26)
            }
            .buttonStyle(.plain)
            .disabled(pageNumber <= 1)

            HStack(spacing: 6) {
                Image(systemName: "circle.hexagonpath")
                    .font(.system(size: 9, weight: .semibold))
                Text("الحزب \(ArabicNum.string(currentHizb))")
                    .font(Typo.medium(10))
            }
            .foregroundStyle(Theme.gold)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .overlay(
                Capsule().stroke(Theme.gold.opacity(0.35), lineWidth: 1)
            )

            Spacer(minLength: 0)

            Text(ArabicNum.string(pageNumber))
                .font(Typo.semibold(11))
                .foregroundStyle(Theme.gold)

            Spacer(minLength: 0)

            Text("\(ArabicNum.string(pageNumber)) / \(ArabicNum.string(totalPages))")
                .font(Typo.regular(9))
                .foregroundStyle(Theme.inkFaint)

            Button {
                goToPage(pageNumber + 1)
            } label: {
                Image(systemName: "chevron.backward")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(pageNumber < totalPages ? Theme.gold : Theme.inkFaint.opacity(0.35))
                    .frame(width: 30, height: 26)
            }
            .buttonStyle(.plain)
            .disabled(pageNumber >= totalPages)
        }
        .padding(.horizontal, 14)
        .padding(.top, 6)
        .padding(.bottom, 10)
    }

    // MARK: - State helpers

    private var isBookmarked: Bool {
        bookmarkedPage == pageNumber
    }

    private func toggleBookmark() {
        if isBookmarked {
            bookmarkedPage = 0
            Store.set(0, for: "bookmarkPage")
        } else {
            bookmarkedPage = pageNumber
            Store.set(pageNumber, for: "bookmarkPage")
        }
        Haptics.bump()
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

    private var currentHizb: Int {
        quran.page(pageNumber)?.h ?? 1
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
        images.load(page: target)
        images.prefetch(page: target + 1)
        images.prefetch(page: target - 1)
        Haptics.tap()
    }
}
