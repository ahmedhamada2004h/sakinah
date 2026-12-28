import Foundation
import SwiftUI

final class QuranStore: ObservableObject {
    @Published private(set) var pages: [MushafPage] = []
    @Published private(set) var surahs: [SurahMeta] = []
    @Published private(set) var meta: QuranMeta?
    @Published private(set) var isLoaded = false
    @Published private(set) var flatAyahs: [Ayah] = []
    @Published var lastReadPage: Int

    private var pageByAyah: [String: Int] = [:]
    private var searchCache: [(page: Int, surah: Int, ayah: Int, text: String, norm: String)] = []

    init() {
        let stored = Store.int("lastReadPage", default: 1)
        lastReadPage = min(max(stored, 1), 604)
        load()
    }

    private func load() {
        guard let url = Bundle.main.url(forResource: "quran", withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            return
        }
        guard let file = try? JSONDecoder().decode(QuranFile.self, from: data) else {
            return
        }
        pages = file.pages
        surahs = file.surahs
        meta = file.meta
        var map: [String: Int] = [:]
        for page in file.pages {
            for ayah in page.ayahs {
                map[ayah.id] = page.n
            }
        }
        pageByAyah = map
        var flat: [Ayah] = []
        flat.reserveCapacity(6236)
        for page in file.pages {
            flat.append(contentsOf: page.ayahs)
        }
        flatAyahs = flat
        isLoaded = true
    }

    func page(_ number: Int) -> MushafPage? {
        guard number >= 1, number <= pages.count else { return nil }
        return pages[number - 1]
    }

    func pageNumber(surah: Int, ayah: Int) -> Int {
        pageByAyah["\(surah):\(ayah)"] ?? 1
    }

    func surah(_ number: Int) -> SurahMeta? {
        surahs.first { $0.n == number }
    }

    func surahName(_ number: Int) -> String {
        surah(number)?.name ?? ""
    }

    func ayah(surah: Int, ayah: Int) -> Ayah? {
        guard let page = page(pageNumber(surah: surah, ayah: ayah)) else { return nil }
        return page.ayahs.first { $0.s == surah && $0.a == ayah }
    }

    func firstAyah(onPage pageNumber: Int) -> Ayah? {
        page(pageNumber)?.ayahs.first
    }

    func pageOfAyah(_ ayah: Ayah) -> Int {
        pageByAyah[ayah.id] ?? 1
    }

    static func key(_ ayah: Ayah) -> String { "\(ayah.s):\(ayah.a)" }

    func markRead(page: Int) {
        guard page >= 1, page <= 604 else { return }
        lastReadPage = page
        Store.set(page, for: "lastReadPage")
    }

    func pageForJuzStart(_ juz: Int) -> Int {
        for page in pages where page.juz == juz {
            return page.n
        }
        return 1
    }

    // MARK: - Search

    static func normalize(_ input: String) -> String {
        var out = String.UnicodeScalarView()
        for scalar in input.unicodeScalars {
            let v = scalar.value
            // Quranic marks, harakat, tatweel, small letters
            if (0x064B...0x065F).contains(v) || (0x0670...0x0670).contains(v)
                || (0x06D6...0x06ED).contains(v) || v == 0x0640
                || (0x08F0...0x08FF).contains(v) || v == 0x06E5 || v == 0x06E6 {
                continue
            }
            switch v {
            case 0x0623, 0x0625, 0x0622, 0x0671, 0x0672, 0x0673: // alef forms
                out.append(Unicode.Scalar(0x0627)!)
            case 0x0649: // alef maqsura
                out.append(Unicode.Scalar(0x064A)!)
            case 0x0629: // ta marbuta
                out.append(Unicode.Scalar(0x0647)!)
            case 0x0624:
                out.append(Unicode.Scalar(0x0648)!)
            case 0x0626:
                out.append(Unicode.Scalar(0x064A)!)
            case 0x0621:
                continue
            default:
                out.append(scalar)
            }
        }
        return String(out)
    }

    private func buildSearchCacheIfNeeded() {
        guard searchCache.isEmpty else { return }
        var cache: [(page: Int, surah: Int, ayah: Int, text: String, norm: String)] = []
        cache.reserveCapacity(6236)
        for page in pages {
            for ayah in page.ayahs {
                cache.append((page.n, ayah.s, ayah.a, ayah.t, QuranStore.normalize(ayah.t)))
            }
        }
        searchCache = cache
    }

    func search(_ query: String, limit: Int = 150) -> [SearchHit] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }
        buildSearchCacheIfNeeded()
        let tokens = QuranStore.normalize(trimmed)
            .split(separator: " ")
            .map { String($0) }
            .filter { !$0.isEmpty }
        guard !tokens.isEmpty else { return [] }

        var hits: [SearchHit] = []
        for entry in searchCache {
            var matchesAll = true
            for token in tokens {
                if !entry.norm.contains(token) {
                    matchesAll = false
                    break
                }
            }
            if matchesAll {
                hits.append(SearchHit(surah: entry.surah,
                                      ayah: entry.ayah,
                                      page: entry.page,
                                      surahName: surahName(entry.surah),
                                      text: entry.text))
                if hits.count >= limit { break }
            }
        }
        return hits
    }
}
