import Foundation
import Observation

/// Persists the Adventure journey: how far the player has climbed (`clearedStages`),
/// unspent `stars`, and how many Arcade Town props are fixed (`completedTasks`).
/// Deliberately independent of the two games' own stores — a stage is "cleared"
/// when its hosted game reports a win, and the town is a separate reward track.
@Observable
final class AdventureStore {
    static let shared = AdventureStore()

    private struct Saved: Codable {
        var clearedStages: Int
        var stars: Int
        var completedTasks: Int
    }

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let storageKey = "adventure.progress.v1"

    private(set) var clearedStages: Int
    private(set) var stars: Int
    private(set) var completedTasks: Int

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: storageKey),
           let saved = try? JSONDecoder().decode(Saved.self, from: data) {
            clearedStages = saved.clearedStages
            stars = saved.stars
            completedTasks = saved.completedTasks
        } else {
            clearedStages = 0
            stars = 0
            completedTasks = 0
        }
    }

    // MARK: Reads

    /// The stage the player is about to play (1-based).
    var currentStage: Int { clearedStages + 1 }
    /// Whether the current stage is a slide puzzle (else Crossword Jam).
    var nextIsSlide: Bool { AdventureModels.stageIsSlide(currentStage) }
    /// The next town prop awaiting a fix, or nil when the town is complete.
    var nextTaskIndex: Int? { completedTasks < ArcadeTown.taskCount ? completedTasks : nil }
    var townComplete: Bool { completedTasks >= ArcadeTown.taskCount }

    // MARK: Writes

    /// Marks a stage cleared and awards a star. Idempotent: only the *current*
    /// stage can be cleared, so replaying an already-won stage never double-awards.
    func clearStage(_ stage: Int) {
        guard stage == currentStage else { return }
        clearedStages += 1
        stars += 1
        persist()
    }

    /// Spends one star to fix the next town prop, if affordable and any remain.
    @discardableResult
    func fixNextTask() -> Bool {
        guard stars > 0, completedTasks < ArcadeTown.taskCount else { return false }
        stars -= 1
        completedTasks += 1
        persist()
        return true
    }

    private func persist() {
        let saved = Saved(clearedStages: clearedStages, stars: stars, completedTasks: completedTasks)
        if let data = try? JSONEncoder().encode(saved) {
            defaults.set(data, forKey: storageKey)
        }
    }
}
