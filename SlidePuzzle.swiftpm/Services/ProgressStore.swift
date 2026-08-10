import Foundation
import Observation

/// Persists Adventure progress (stars, best moves/time/score per level) and
/// derives unlock state. Observable so the level map and banners refresh when a
/// level is recorded. Mirrors the `ScoreStore` UserDefaults-JSON pattern.
@Observable
final class ProgressStore {
    static let shared = ProgressStore()

    struct LevelProgress: Codable, Equatable {
        var stars: Int
        var bestMoves: Int
        var bestSeconds: Int
        var bestScore: Int
    }

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let storageKey = "slidepuzzle.progress.v1"

    private var entries: [Int: LevelProgress]

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([Int: LevelProgress].self, from: data) {
            entries = decoded
        } else {
            entries = [:]
        }
    }

    // MARK: Reads

    var totalStars: Int { entries.values.reduce(0) { $0 + $1.stars } }
    var totalScore: Int { entries.values.reduce(0) { $0 + $1.bestScore } }

    func entry(for id: Int) -> LevelProgress? { entries[id] }
    func stars(for id: Int) -> Int { entries[id]?.stars ?? 0 }
    func isCompleted(_ id: Int) -> Bool { (entries[id]?.stars ?? 0) >= 1 }

    /// A level is unlocked when it's the very first level, or when the previous
    /// level is completed **and** the player has met this world's star gate.
    func isUnlocked(_ level: Level) -> Bool {
        if level.id <= 1 { return true }
        return isCompleted(level.id - 1) && totalStars >= level.requiredStars
    }

    // MARK: Writes

    @discardableResult
    func record(level: Level, moves: Int, seconds: Int) -> LevelResult {
        let stars = StarRating.stars(moves: moves, seconds: seconds,
                                     parMoves: level.parMoves, parSeconds: level.parSeconds)
        let score = StarRating.score(moves: moves, seconds: seconds,
                                     parMoves: level.parMoves, parSeconds: level.parSeconds, stars: stars)

        let next = LevelCatalog.next(after: level)
        let nextWasUnlocked = next.map { isUnlocked($0) } ?? false

        let existing = entries[level.id]
        let newStarBest = stars > (existing?.stars ?? 0)
        let newScoreBest = score > (existing?.bestScore ?? 0)

        entries[level.id] = LevelProgress(
            stars: max(existing?.stars ?? 0, stars),
            bestMoves: min(existing?.bestMoves ?? moves, moves),
            bestSeconds: min(existing?.bestSeconds ?? seconds, seconds),
            bestScore: max(existing?.bestScore ?? 0, score)
        )
        persist()

        let nextNowUnlocked = next.map { isUnlocked($0) } ?? false
        return LevelResult(
            stars: stars,
            score: score,
            isNewStarBest: newStarBest,
            isNewScoreBest: newScoreBest,
            unlockedNext: nextNowUnlocked && !nextWasUnlocked,
            nextLevel: next
        )
    }

    func resetAll() {
        entries = [:]
        persist()
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(entries) {
            defaults.set(data, forKey: storageKey)
        }
    }
}
