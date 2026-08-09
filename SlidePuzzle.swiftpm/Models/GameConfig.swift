import Foundation

/// The selection carried from the home screen into a game session, and the
/// value type that drives navigation.
struct GameConfig: Hashable {
    let mode: PuzzleMode
    let difficulty: Difficulty
}
