import Foundation
import Combine

struct TasbihSession: Codable, Identifiable, Hashable {
    let id: UUID
    let date: Date
    let count: Int
    let target: Int
}

final class TasbihStore: ObservableObject {
    @Published private(set) var count: Int
    @Published private(set) var total: Int
    @Published private(set) var sessions: [TasbihSession]
    @Published var target: Int {
        didSet {
            Store.set(target, for: "tasbihTarget")
            count = 0
            Store.set(count, for: "tasbihCount")
        }
    }

    private let sessionsKey = "tasbihSessions"

    init() {
        count = Store.int("tasbihCount", default: 0)
        total = Store.int("tasbihTotal", default: 0)
        let storedTarget = Store.int("tasbihTarget", default: 33)
        target = storedTarget == 0 ? 0 : storedTarget
        if let data = Store.string(sessionsKey)?.data(using: .utf8),
           let decoded = try? JSONDecoder().decode([TasbihSession].self, from: data) {
            sessions = decoded
        } else {
            sessions = []
        }
    }

    var isComplete: Bool {
        target > 0 && count >= target
    }

    var progress: Double {
        guard target > 0 else { return 0 }
        return min(1, Double(count) / Double(target))
    }

    @discardableResult
    func increment() -> Bool {
        if target > 0 && count >= target {
            return true
        }
        count += 1
        total += 1
        Store.set(count, for: "tasbihCount")
        Store.set(total, for: "tasbihTotal")
        if target > 0 && count >= target {
            Haptics.success()
            return true
        }
        Haptics.tap()
        return false
    }

    func saveSession() {
        guard count > 0 else { return }
        let session = TasbihSession(id: UUID(), date: Date(), count: count, target: target)
        sessions.insert(session, at: 0)
        if sessions.count > 30 {
            sessions = Array(sessions.prefix(30))
        }
        persistSessions()
        Haptics.bump()
    }

    func resetCount(save: Bool = false) {
        if save { saveSession() }
        count = 0
        Store.set(count, for: "tasbihCount")
        Haptics.bump()
    }

    func resetTotal() {
        total = 0
        Store.set(total, for: "tasbihTotal")
    }

    func clearSessions() {
        sessions = []
        persistSessions()
    }

    private func persistSessions() {
        if let data = try? JSONEncoder().encode(sessions),
           let text = String(data: data, encoding: .utf8) {
            Store.set(text, for: sessionsKey)
        }
    }
}
