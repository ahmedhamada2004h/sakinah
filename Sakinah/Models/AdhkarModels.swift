import Foundation

struct DhikrItem: Decodable, Identifiable, Hashable {
    let id: String
    let text: String
    let count: Int
    let reference: String
    let note: String?

    var target: Int { max(1, count) }
}

struct AdhkarCategory: Decodable, Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let accent: String
    let items: [DhikrItem]
}

struct AdhkarMeta: Decodable {
    let book: String
    let dataSource: String
    let generated: String
}

struct AdhkarFile: Decodable {
    let meta: AdhkarMeta
    let categories: [AdhkarCategory]
}
