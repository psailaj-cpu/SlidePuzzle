import Foundation

/// The grid sizes offered in v1. The associated `size` is the number of
/// tiles per row/column (an `size × size` board with one blank).
enum Difficulty: Int, CaseIterable, Identifiable, Codable {
    case easy = 3    // 3×3  (8-puzzle)
    case medium = 4  // 4×4  (classic 15-puzzle)
    case hard = 5    // 5×5  (24-puzzle)

    var id: Int { rawValue }

    /// Number of tiles per row/column.
    var size: Int { rawValue }

    /// Total number of cells on the board (tiles + the single blank).
    var cellCount: Int { size * size }

    var title: String {
        switch self {
        case .easy: return "Easy"
        case .medium: return "Medium"
        case .hard: return "Hard"
        }
    }

    /// A human-readable grid label, e.g. "3 × 3".
    var gridLabel: String { "\(size) × \(size)" }
}
