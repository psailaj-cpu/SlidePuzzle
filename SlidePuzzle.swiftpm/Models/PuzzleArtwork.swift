import Foundation

/// A description of a piece of puzzle artwork. The image is rendered procedurally
/// at runtime by `PuzzleImageFactory` (a gradient between `startHex`/`endHex`
/// with a translucent SF Symbol), so the app ships with no binary image assets.
struct PuzzleArtwork: Identifiable, Equatable, Hashable, Codable {
    let id: String
    let name: String
    /// Start color of the diagonal gradient, `#RRGGBB` — also the swatch color.
    let startHex: String
    /// End color of the diagonal gradient, `#RRGGBB`.
    let endHex: String
    /// SF Symbol drawn as a translucent motif over the gradient.
    let symbolName: String

    /// The eight curated artworks (bright, on-brand colors matching the arcade skin).
    static let all: [PuzzleArtwork] = [
        PuzzleArtwork(id: "amber",  name: "Amber",  startHex: "#E7B84A", endHex: "#A67C10", symbolName: "sun.max.fill"),
        PuzzleArtwork(id: "coral",  name: "Coral",  startHex: "#FF6F61", endHex: "#C23A2E", symbolName: "flame.fill"),
        PuzzleArtwork(id: "rose",   name: "Rose",   startHex: "#FF6FA5", endHex: "#C23368", symbolName: "heart.fill"),
        PuzzleArtwork(id: "bloom",  name: "Bloom",  startHex: "#35C77B", endHex: "#12894C", symbolName: "leaf.fill"),
        PuzzleArtwork(id: "iris",   name: "Iris",   startHex: "#7C6BF0", endHex: "#4A3BB0", symbolName: "sparkles"),
        PuzzleArtwork(id: "dusk",   name: "Dusk",   startHex: "#2AB6C9", endHex: "#0E7C8C", symbolName: "moon.stars.fill"),
        PuzzleArtwork(id: "indigo", name: "Indigo", startHex: "#4F7BE8", endHex: "#274F9E", symbolName: "drop.fill"),
        PuzzleArtwork(id: "violet", name: "Violet", startHex: "#A85CE0", endHex: "#6E2FA0", symbolName: "star.fill")
    ]

    static let `default` = all[0]
}
