import Foundation

/// The outcome of finishing an Adventure level, handed to the win overlay.
struct LevelResult: Equatable {
    let stars: Int
    let score: Int
    let isNewStarBest: Bool
    let isNewScoreBest: Bool
    let unlockedNext: Bool     // this solve is what unlocked the next level
    let nextLevel: Level?
}
