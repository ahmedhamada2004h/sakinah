import SwiftUI

struct QuranReaderView: View {
    @EnvironmentObject private var quran: QuranStore
    @EnvironmentObject private var router: AppRouter

    @State private var pageNumber: Int = 1
    @State private var showIndex = false
    @State private var showSearch = false
    @State private var fontSize: CGFloat = 25
    @State private var bookmarkedPage: Int = 0
    @State private var textMode = false
    @State private var zoom: CGFloat = 1
    @State private var lastZoom: CGFloat = 1
    @State private var pan: CGSize = .zero
    @State private var lastPan: CGSize = .zero
    @StateObject private var images = MushafImageStore()

    private let totalPages = 604

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                Theme.paper.ignoresSafeArea()
                pageLayer
                VStack(spacing: 0) {
                    headerOverlay
                    Spacer(minLength: 0)
                    footerOverlay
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

    // MARK: - Page, edge to edge

    private var pageLayer: some View {
        GeometryReader { geo in
            Group {
                if textMode || images.didFail(page: pageNumber) {
                    ScrollView(showsIndicators: false) {
                        textPage
                    }
                } else {
                    MushafPageImage(store: images, page: pageNumber) {
                        images.retry(page: pageNumber)
                    }
                    .scaleEffect(zoom)
                    .offset(pan)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .center)
            .clipped()
            .contentShape(Rectangle())
            .gesture(zoomGesture)
            .simultaneousGesture(swipeOrPanGesture)
            .onTapGesture(count: 2) {
                withAnimation(.easeInOut(duration: 0.2)) {
                    zoom = zoom > 1.05 ? 1 : 1.9
                    lastZoom = zoom
                    pan = .zero
                    lastPan = .zero
                }
            }
        }
        .ignoresSafeArea(edges: .bottom)
    }

    private var textPage: some View {
        VStack(spacing: 6) {
            if images.didFail(page: pageNumber) {
                Text("تعذّر تحميل صورة الصفحة — عرض نصي")
                    .font(Typo.regular(10))
                    .foregroundStyle(Theme.inkFaint)
                    .padding(.top, 44)
            }
            if let page = quran.page(pageNumber) {
                MushafPageText(page: page,
                               surahs: surahMap,
                               basmala: basmalaText,
                               fontSize: fontSize,
                               lineSpacing: fontSize * 0.55,
                               textColor: UIColor(Theme.ink),
                               accentColor: UIColor(Theme.gold))
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 14)
            }
        }
        .padding(.bottom, 90)
    }

    private var zoomGesture: some Gesture {
        MagnificationGesture()
            .onChanged { value in
                zoom = min(3.2, max(1, lastZoom * value))
            }
            .onEnded { _ in
                lastZoom = zoom
                if zoom <= 1.02 {
                    withAnimation(.easeOut(duration: 0.2)) {
                        zoom = 1
                        pan = .zero
                        lastPan = .zero
                    }
                }
            }
    }

    private var swipeOrPanGesture: some Gesture {
        DragGesture(minimumDistance: 16)
            .onChanged { value in
                guard zoom > 1.02 else { return }
                pan = CGSize(width: lastPan.width + value.translation.width,
                             height: lastPan.height + value.translation.height)
            }
            .onEnded { value in
                if zoom > 1.02 {
                    lastPan = pan
                    return
                }
                let dx = value.translation.width
                if dx < -60 {
                    goToPage(pageNumber + 1)
                } else if dx > 60 {
                    goToPage(pageNumber - 1)
                }
            }
    }

    // MARK: - Chrome that floats over the page

    private var headerOverlay: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Button { showIndex = true } label: {
                    Image(systemName: "square.grid.2x2")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Theme.gold)
                        .frame(width: 30, height: 30)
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
                        .frame(width: 28, height: 30)
                }

                Button { toggleBookmark() } label: {
                    Image(systemName: isBookmarked ? "bookmark.fill" : "bookmark")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.gold)
                        .frame(width: 28, height: 30)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 10)
            .padding(.bottom, 6)

            Rectangle()
                .fill(Theme.gold.opacity(0.22))
                .frame(height: 1)
                .padding(.horizontal, 10)
        }
        .padding(.top, 4)
        .background(
            LinearGradient(colors: [Theme.paper, Theme.paper.opacity(0.90), Theme.paper.opacity(0)],
                           startPoint: .top,
                           endPoint: .bottom)
                .ignoresSafeArea(edges: .top)
        )
    }

    private var footerOverlay: some View {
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
            .overlay(Capsule().stroke(Theme.gold.opacity(0.35), lineWidth: 1))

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
        .padding(.horizontal, 12)
        .padding(.top, 8)
        .padding(.bottom, 8)
        .background(
            LinearGradient(colors: [Theme.paper.opacity(0), Theme.paper.opacity(0.92), Theme.paper],
                           startPoint: .top,
                           endPoint: .bottom)
                .ignoresSafeArea(edges: .bottom)
        )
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
            zoom = 1
            lastZoom = 1
            pan = .zero
            lastPan = .zero
        }
        quran.markRead(page: target)
        images.load(page: target)
        images.prefetch(page: target + 1)
        images.prefetch(page: target - 1)
        Haptics.tap()
    }
}
