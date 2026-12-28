import Foundation

struct SurahMeta: Decodable, Identifiable, Hashable {
    let n: Int
    let name: String
    let tname: String
    let ename: String
    let type: String
    let ayahs: Int
    let page: Int
    let basmala: Bool

    var id: Int { n }
    var typeArabic: String { type == "Meccan" ? "مكية" : "مدنية" }
}

struct Ayah: Decodable, Identifiable, Hashable {
    let s: Int
    let a: Int
    let t: String

    var id: String { "\(s):\(a)" }
}

struct MushafPage: Decodable, Identifiable, Hashable {
    let n: Int
    let juz: Int
    let h: Int
    let surahs: [Int]
    let ayahs: [Ayah]

    var id: Int { n }
}

struct QuranMeta: Decodable {
    let text: String
    let textUrl: String
    let pageMap: String
    let pageMapUrl: String
    let ayahCount: Int
    let pageCount: Int
    let generated: String
}

struct QuranFile: Decodable {
    let meta: QuranMeta
    let surahs: [SurahMeta]
    let pages: [MushafPage]
}

struct SearchHit: Identifiable, Hashable {
    let surah: Int
    let ayah: Int
    let page: Int
    let surahName: String
    let text: String

    var id: String { "\(surah):\(ayah)" }
}
