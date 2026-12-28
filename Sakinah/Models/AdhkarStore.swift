import Foundation
import SwiftUI

final class AdhkarStore: ObservableObject {
    @Published private(set) var categories: [AdhkarCategory] = []
    @Published private(set) var meta: AdhkarMeta?
    @Published private(set) var progress: [String: Int] = [:]

    private let progressKey = "adhkarProgress"
    private let dayKey = "adhkarDay"

    init() {
        load()
        refreshDay()
    }

    private func load() {
        guard let url = Bundle.main.url(forResource: "adhkar", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return }
        guard let file = try? JSONDecoder().decode(AdhkarFile.self, from: data) else { return }
        categories = file.categories
        meta = file.meta
    }

    /// Counters reset at the start of each new day.
    func refreshDay() {
        let today = Store.dayStamp()
        let stored = Store.string(dayKey)
        if stored != today {
            progress = [:]
            Store.set([String: Int](), for: progressKey)
            Store.set(today, for: dayKey)
        } else {
            progress = Store.dictionary(progressKey)
        }
    }

    func category(_ id: String) -> AdhkarCategory? {
        categories.first { $0.id == id }
    }

    func count(for item: DhikrItem) -> Int {
        progress[item.id] ?? 0
    }

    func isDone(_ item: DhikrItem) -> Bool {
        count(for: item) >= item.target
    }

    @discardableResult
    func increment(_ item: DhikrItem) -> Bool {
        guard !isDone(item) else { return true }
        let next = count(for: item) + 1
        progress[item.id] = next
        Store.set(progress, for: progressKey)
        if next >= item.target {
            Haptics.success()
        } else {
            Haptics.tap()
        }
        return next >= item.target
    }

    func reset(_ item: DhikrItem) {
        progress[item.id] = 0
        Store.set(progress, for: progressKey)
        Haptics.bump()
    }

    func reset(_ category: AdhkarCategory) {
        for item in category.items { progress[item.id] = 0 }
        Store.set(progress, for: progressKey)
        Haptics.bump()
    }

    func completedCount(in category: AdhkarCategory) -> Int {
        category.items.filter { isDone($0) }.count
    }

    func fraction(in category: AdhkarCategory) -> Double {
        guard !category.items.isEmpty else { return 0 }
        return Double(completedCount(in: category)) / Double(category.items.count)
    }

    func allDoneToday() -> Bool {
        !categories.isEmpty && categories.allSatisfy { fraction(in: $0) >= 1.0 }
    }
}
