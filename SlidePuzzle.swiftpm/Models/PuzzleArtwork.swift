import Foundation

/// A description of a piece of puzzle artwork. The actual image is rendered
/// procedurally at runtime by `PuzzleImageFactory`, so the app ships with no
/// binary image assets. Each artwork is a diagonal gradient between two colors
/// with a large translucent SF Symbol motif, which gives the sliced tiles
/// plenty of visual variety to reassemble.
///
/// To use real photographs later, add them to an asset catalog and load a
/// `UIImage(named:)` instead — `ImageSlicer` works with any `UIImage`.
struct PuzzleArtwork: Identifiable, Equatable, Hashable, Codable {
    let id: String
    let name: String
    /// Start color of the diagonal gradient, as an `#RRGGBB` hex string.
    let startHex: String
    /// End color of the diagonal gradient, as an `#RRGGBB` hex string.
    let endHex: String
    /// SF Symbol drawn as a translucent motif over the gradient.
    let symbolName: String

    /// The curated set of artworks offered in v1.
    static let all: [PuzzleArtwork] = [
        PuzzleArtwork(id: "sunset",  name: "Sunset",  startHex: "#FF7E5F", endHex: "#FEB47B", symbolName: "sun.max.fill"),
        PuzzleArtwork(id: "ocean",   name: "Ocean",   startHex: "#2193B0", endHex: "#6DD5ED", symbolName: "water.waves"),
        PuzzleArtwork(id: "forest",  name: "Forest",  startHex: "#134E5E", endHex: "#71B280", symbolName: "leaf.fill"),
        PuzzleArtwork(id: "berry",   name: "Berry",   startHex: "#8E2DE2", endHex: "#DA22FF", symbolName: "sparkles"),
        PuzzleArtwork(id: "ember",   name: "Ember",   startHex: "#F00000", endHex: "#DC281E", symbolName: "flame.fill"),
        PuzzleArtwork(id: "mint",    name: "Mint",    startHex: "#00B09B", endHex: "#96C93D", symbolName: "drop.fill"),
        PuzzleArtwork(id: "twilight",name: "Twilight",startHex: "#4568DC", endHex: "#B06AB3", symbolName: "moon.stars.fill"),
        PuzzleArtwork(id: "candy",   name: "Candy",   startHex: "#FF5F6D", endHex: "#FFC371", symbolName: "star.fill")
    ]

    static let `default` = all[0]
}
