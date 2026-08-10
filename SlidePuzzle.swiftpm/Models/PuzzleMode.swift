import Foundation

/// What the tiles display.
///
/// - `.numbers`: the classic numbered sliding puzzle.
/// - `.image`: a picture is sliced into tiles; the referenced artwork is
///   produced procedurally by `PuzzleImageFactory` (see `PuzzleArtwork`),
///   so no bundled binary assets are required.
enum PuzzleMode: Equatable, Hashable, Codable {
    case numbers
    case image(PuzzleArtwork)

    /// A stable key used for scoreboard persistence. Image scores are grouped
    /// under a single "image" bucket so the best score reflects the mode, not
    /// one specific picture.
    var persistenceKey: String {
        switch self {
        case .numbers: return "numbers"
        case .image: return "image"
        }
    }

    var title: String {
        switch self {
        case .numbers: return "Numbers"
        case .image: return "Picture"
        }
    }

    var iconName: String {
        switch self {
        case .numbers: return "number"
        case .image: return "photo.fill"
        }
    }
}
