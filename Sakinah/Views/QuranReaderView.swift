import SwiftUI

struct QuranReaderView: View {
    @EnvironmentObject private var quran: QuranStore
    @EnvironmentObject private var router: AppRouter
    @EnvironmentObject private var settings: SettingsStore

    @State private var pageNumber: Int = 1
    @State private var showIndex = false
    @State private var showSearch = false
    @State private var fontSize: CGFloat = 24
    @State private var bookmarkedPage: Int = 0
    @State private var zoom: CGFloat = 1
    @State private var lastZoom: CGFloat = 1
    @State private var pan: CGSize = .zero
    @State private var lastPan: CGSize = .zero
    @StateObject private var images = MushafImageStore()

    private let totalPages = 604

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.paper.ignoresSafeArea()
                if settings.readingMode == .mushaf {
                    mushafMode
                } else {
                    readingMode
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

    // MARK: - Mode: printed mushaf pages

    private var mushafMode: some View {
        VStack(spacing: 0) {
            mushafTopBand
            mushafPageLayer
            mushafBottomBand
        }
        .ignoresSafeArea(edges: .bottom)
    }

    private var mushafPageLayer: some View {
        GeometryReader { geo in
            Group {
                if images.didFail(page: pageNumber) {
                    fallbackText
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
    }

    private var mushafTopBand: some View {
        VStack(spacing: 5) {
            HStack(spacing: 10) {
                Button { showIndex = true } label: {
                    Image(systemName: "square.grid.2x2")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Theme.gold)
                        .frame(width: 28, height: 26)
                }
                .buttonStyle(.plain)

                Spacer(minLength: 0)

                readerMenu

                Button { toggleBookmark() } label: {
                    Image(systemName: isBookmarked ? "bookmark.fill" : "bookmark")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.gold)
                        .frame(width: 28, height: 26)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 12)

            HStack(spacing: 8) {
                Ornament(width: 34)
                Text("سورة \(surahNameForHeader)")
                    .font(Typo.semibold(12))
                    .foregroundStyle(Theme.gold)
                Ornament(width: 34)
            }
            Text("الجزء \(ArabicNum.string(currentJuz))")
                .font(Typo.regular(9))
                .foregroundStyle(Theme.inkFaint)
            Rectangle()
                .fill(Theme.gold.opacity(0.28))
                .frame(height: 1)
                .padding(.horizontal, 14)
        }
        .padding(.top, 6)
        .padding(.bottom, 6)
    }

    private var mushafBottomBand: some View {
        VStack(spacing: 5) {
            Rectangle()
                .fill(Theme.gold.opacity(0.28))
                .frame(height: 1)
                .padding(.horizontal, 14)
            HStack(spacing: 8) {
                Ornament(width: 34)
                Text("الحزب \(ArabicNum.string(currentHizb))")
                    .font(Typo.semibold(12))
                    .foregroundStyle(Theme.gold)
                Ornament(width: 34)
            }
            Text("صفحة \(ArabicNum.string(pageNumber)) من \(ArabicNum.string(totalPages))")
                .font(Typo.regular(9))
                .foregroundStyle(Theme.inkFaint)
            HStack {
                Button {
                    goToPage(pageNumber - 1)
                } label: {
                    Image(systemName: "chevron.forward")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(pageNumber > 1 ? Theme.gold : Theme.inkFaint.opacity(0.35))
                        .frame(width: 34, height: 24)
                }
                .buttonStyle(.plain)
                .disabled(pageNumber <= 1)

                Spacer(minLength: 0)

                Button {
                    goToPage(pageNumber + 1)
                } label: {
                    Image(systemName: "chevron.backward")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(pageNumber < totalPages ? Theme.gold : Theme.inkFaint.opacity(0.35))
                        .frame(width: 34, height: 24)
                }
                .buttonStyle(.plain)
                .disabled(pageNumber >= totalPages)
            }
            .padding(.horizontal, 14)
        }
        .padding(.top, 4)
        .padding(.bottom, 76)
    }

    // MARK: - Mode: phone-shaped reading page

    private var readingMode: some View {
        VStack(spacing: 0) {
            readingHeader
            ScrollView(showsIndicators: false) {
                if let page = quran.page(pageNumber) {
                    MushafPageText(page: page,
                                   surahs: surahMap,
                                   basmala: basmalaText,
                                   fontSize: fontSize,
                                   lineSpacing: fontSize * 0.75,
                                   textColor: UIColor(Theme.ink),
                                   accentColor: UIColor(Theme.gold))
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 14)
                        .padding(.top, 6)
                        .padding(.bottom, 96)
                }
            }
            .simultaneousGesture(swipeOrPanGesture)
        }
        .ignoresSafeArea(edges: .bottom)
    }

    private var readingHeader: some View {
        VStack(spacing: 6) {
            HStack(spacing: 10) {
                Button { showIndex = true } label: {
                    Image(systemName: "square.grid.2x2")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Theme.gold)
                        .frame(width: 28, height: 26)
                }
                .buttonStyle(.plain)

                Text("سورة \(surahNameForHeader)")
                    .font(Typo.semibold(14))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)

                Spacer(minLength: 0)

                Text("الجزء \(ArabicNum.string(currentJuz))")
                    .font(Typo.medium(11))
                    .foregroundStyle(Theme.gold)

                readerMenu

                Button { toggleBookmark() } label: {
                    Image(systemName: isBookmarked ? "bookmark.fill" : "bookmark")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.gold)
                        .frame(width: 28, height: 26)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 12)

            Rectangle()
                .fill(Theme.gold.opacity(0.22))
                .frame(height: 1)
                .padding(.horizontal, 12)

            HStack {
                Text("الحزب \(ArabicNum.string(currentHizb)) · صفحة \(ArabicNum.string(pageNumber))")
                    .font(Typo.regular(9))
                    .foregroundStyle(Theme.inkFaint)
                Spacer(minLength: 0)
                Text("\(ArabicNum.string(pageNumber)) / \(ArabicNum.string(totalPages))")
                    .font(Typo.regular(9))
                    .foregroundStyle(Theme.inkFaint)
            }
            .padding(.horizontal, 14)
            .padding(.top, 2)
        }
        .padding(.top, 6)
        .padding(.bottom, 4)
    }

    // MARK: - Shared controls

    private var readerMenu: some View {
        Menu {
            Button("تكبير الخط") { fontSize = min(40, fontSize + 2) }
            Button("تصغير الخط") { fontSize = max(17, fontSize - 2) }
            Divider()
            Button("وضع المصحف (صور الصفحات)") { settings.readingMode = .mushaf }
            Button("وضع القراءة (نص مطابق لعرض الشاشة)") { settings.readingMode = .text }
            Divider()
            Button("البحث في المصحف") { showSearch = true }
            Button("فهرس السور والأجزاء") { showIndex = true }
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.gold)
                .frame(width: 28, height: 26)
        }
    }

    private var fallbackText: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 6) {
                Text("تعذّر تحميل صورة الصفحة — عرض نصي")
                    .font(Typo.regular(10))
                    .foregroundStyle(Theme.inkFaint)
                    .padding(.top, 8)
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
    }

    // MARK: - Gestures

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

    private var surahNameForHeader: String {
        guard let page = quran.page(pageNumber) else { return "المصحف" }
        if let starting = page.surahs.first {
            return quran.surahName(starting)
        }
        if let first = page.ayahs.first {
            return quran.surahName(first.s)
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
