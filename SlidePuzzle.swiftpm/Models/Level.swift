import Foundation

/// One stage in the Adventure campaign.
struct Level: Identifiable, Hashable, Codable {
    let id: Int            // 1-based global index
    let world: Int         // 1-based
    let indexInWorld: Int  // 1-based position within its world
    let mode: PuzzleMode
    let difficulty: Difficulty
    let parMoves: Int      // target moves for 3 stars
    let parSeconds: Int    // target time for the time bonus / 3rd star
    let requiredStars: Int // cumulative stars needed to unlock this level's world
}

/// Par targets derived from grid size. Tunable in one place.
enum Par {
    static func moves(for difficulty: Difficulty) -> Int {
        switch difficulty {
        case .easy: return 25
        case .medium: return 80
        case .hard: return 170
        }
    }

    static func seconds(for difficulty: Difficulty) -> Int {
        switch difficulty {
        case .easy: return 30
        case .medium: return 100
        case .hard: return 220
        }
    }
}
