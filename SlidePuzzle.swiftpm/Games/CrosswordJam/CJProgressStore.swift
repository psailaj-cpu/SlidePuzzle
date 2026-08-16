import Foundation
import Observation

/// Persists Crossword Jam progress: which levels are completed, which bonus words
/// were found, and total coins. Observable so the level map + coin banner refresh.
@Observable
final class CJProgressStore {
    static let shared = CJProgressStore()

    struct LevelProgress: Codable, Equatable {
        var completed: Bool
        var foundBonus: [String]
    }

    private struct Saved: Codable {
        var entries: [Int: LevelProgress]
        var coins: Int
    }

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let storageKey = "crosswordjam.progress.v1"

    private var entries: [Int: LevelProgress]
    private(set) var coins: Int

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: storageKey),
           let saved = try? JSONDecoder().decode(Saved.self, from: data) {
            entries = saved.entries
            coins = saved.coins
        } else {
            entries = [:]
            coins = 0
        }
    }

    // MARK: Reads
    func isCompleted(_ index: Int) -> Bool { entries[index]?.completed == true }
    func isUnlocked(_ index: Int) -> Bool { index <= 1 || isCompleted(index - 1) }
    func foundBonus(_ index: Int) -> Set<String> { Set(entries[index]?.foundBonus ?? []) }
    var completedCount: Int { entries.values.filter { $0.completed }.count }

    // MARK: Writes
    func recordBonus(level: Int, word: String) {
        var e = entries[level] ?? LevelProgress(completed: false, foundBonus: [])
        guard !e.foundBonus.contains(word) else { return }
        e.foundBonus.append(word)
        entries[level] = e
        coins += 5
        persist()
    }

    /// Deducts `amount` coins if affordable; returns whether the spend happened.
    @discardableResult
    func spendCoins(_ amount: Int) -> Bool {
        guard coins >= amount else { return false }
        coins -= amount
        persist()
        return true
    }

    func complete(level: Int) {
        var e = entries[level] ?? LevelProgress(completed: false, foundBonus: [])
        if !e.completed {
            e.completed = true
            coins += 20
        }
        entries[level] = e
        persist()
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(Saved(entries: entries, coins: coins)) {
            defaults.set(data, forKey: storageKey)
        }
    }
}
