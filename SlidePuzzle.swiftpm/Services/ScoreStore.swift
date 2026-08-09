import Foundation
import Observation

/// Persists best scores per `mode × difficulty` in `UserDefaults`. Observable
/// so score displays refresh automatically when a new record is written.
@Observable
final class ScoreStore {
    static let shared = ScoreStore()

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let storageKey = "slidepuzzle.bestScores.v1"

    private var scores: [String: BestScore]

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([String: BestScore].self, from: data) {
            scores = decoded
        } else {
            scores = [:]
        }
    }

    private func key(mode: PuzzleMode, difficulty: Difficulty) -> String {
        "\(mode.persistenceKey)-\(difficulty.rawValue)"
    }

    func bestScore(mode: PuzzleMode, difficulty: Difficulty) -> BestScore? {
        scores[key(mode: mode, difficulty: difficulty)]
    }

    /// Records a finished game and returns which records (if any) it beat.
    @discardableResult
    func record(mode: PuzzleMode, difficulty: Difficulty, moves: Int, seconds: Int) -> (moves: Bool, time: Bool) {
        let k = key(mode: mode, difficulty: difficulty)
        if let existing = scores[k] {
            let result = existing.merging(moves: moves, seconds: seconds)
            scores[k] = result.score
            persist()
            return (result.brokeMoves, result.brokeTime)
        } else {
            scores[k] = BestScore(fewestMoves: moves, fastestSeconds: seconds)
            persist()
            return (true, true)   // first completion sets both records
        }
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(scores) {
            defaults.set(data, forKey: storageKey)
        }
    }
}
