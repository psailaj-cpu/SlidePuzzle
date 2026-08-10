import Foundation

/// The selection carried into a game session, and the value type that drives
/// navigation. Quick Play sets `level == nil`; Adventure carries a `Level`.
struct GameConfig: Hashable {
    let mode: PuzzleMode
    let difficulty: Difficulty
    let level: Level?

    /// Quick Play: free choice of mode + difficulty.
    init(mode: PuzzleMode, difficulty: Difficulty) {
        self.mode = mode
        self.difficulty = difficulty
        self.level = nil
    }

    /// Adventure: a specific campaign level.
    init(level: Level) {
        self.mode = level.mode
        self.difficulty = level.difficulty
        self.level = level
    }
}
