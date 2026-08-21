import SwiftUI

/// Design tokens for the light "neubrutalist arcade" skin imported from Claude
/// Design (`Arcade Puzzle Screens`). Off-white paper, near-black ink outlines,
/// square corners, hard **downward** ink shadows, heavy grotesque type, and red
/// as the lead accent.
enum Theme {

    // MARK: Backgrounds  (flat off-white "paper")
    static let bgBase = Color(hex: "#f3f2f2")
    static let bgBody = Color(hex: "#f3f2f2")
    static let glowBlue = Color(hex: "#eae9e9")        // faint backdrop dots
    static let glowRed = Color(hex: "#eae9e9")

    // MARK: Surfaces
    static let card = Color(hex: "#f3f2f2")            // paper cards
    static let raised = Color(hex: "#f3f2f2")          // secondary (paper) buttons / pills
    static let inset = Color(hex: "#eae9e9")           // tracks / inset wells
    static let locked = Color(hex: "#eae9e9")          // locked level node
    static let secondaryButton = Color(hex: "#f3f2f2") // win-modal minor buttons
    static let toggleOff = Color(hex: "#eae9e9")       // toggle off track
    static let boardFrame = Color(hex: "#201e1d")      // dark board frame behind tiles
    static let blankTile = Color(hex: "#2f2c2b")       // empty slot on the board

    // MARK: Outline + shadow (the signature — near-black ink)
    static let outline = Color(hex: "#201e1d")

    // MARK: Accents
    static let gold = Color(hex: "#f2b71a")
    static let goldLight = Color(hex: "#ffcf3d")
    static let red = Color(hex: "#ec3013")
    static let blue = Color(hex: "#1a7ff2")
    static let green = Color(hex: "#12b45f")

    // MARK: Text
    static let textPrimary = Color(hex: "#201e1d")     // ink on paper
    static let textLight = Color(hex: "#f3f2f2")       // paper on ink / bright fills
    static let textSecondary = Color(hex: "#7a7776")   // muted labels
    static let textTertiary = Color(hex: "#a5a3a2")
    static let darkOnBright = Color(hex: "#201e1d")    // ink text on light tiles/buttons
    static let onRedMuted = Color(hex: "#ffc4b8")      // muted label on a red field

    // MARK: Tile hue cycle (tile n → index (n-1) % 6) — matches the mockup board
    static let tileHues: [Color] = [
        Color(hex: "#f2b71a"), // gold
        Color(hex: "#ec3013"), // red
        Color(hex: "#1a7ff2"), // blue
        Color(hex: "#12b45f"), // green
        Color(hex: "#f24aa1"), // pink
        Color(hex: "#14c4c4")  // teal
    ]
    /// Extra accent used in swatch rows (not part of the tile cycle).
    static let coral = Color(hex: "#ff9783")
    /// Hue indices whose fill is light enough to need **ink** text (gold, teal).
    private static let inkTextHues: Set<Int> = [0, 5]

    /// Fill for a 1-based tile number.
    static func tileColor(for n: Int) -> Color { tileHues[wrap(n - 1)] }
    /// Fill for a 0-based index (level nodes, artwork swatches, logo cells).
    static func hueColor(_ i: Int) -> Color { tileHues[wrap(i)] }
    /// Legible text color (ink vs paper) over `tileColor(for:)`.
    static func tileTextColor(for n: Int) -> Color { inkTextHues.contains(wrap(n - 1)) ? darkOnBright : textLight }
    /// Legible text color (ink vs paper) over `hueColor(_:)`.
    static func hueTextColor(_ i: Int) -> Color { inkTextHues.contains(wrap(i)) ? darkOnBright : textLight }

    private static func wrap(_ i: Int) -> Int { (i % tileHues.count + tileHues.count) % tileHues.count }

    // MARK: Radii — square (neubrutalist); genuine circles stay circles in-view
    static let tileRadius: CGFloat = 0
    static let pillRadius: CGFloat = 0
    static let cardRadius: CGFloat = 0
    static let boardRadius: CGFloat = 0

    // MARK: Fonts — heavy grotesque (approximates Archivo; system, not rounded)
    /// Display face: heavy/black grotesque for headings, numbers, buttons.
    static func display(_ size: CGFloat, _ weight: Font.Weight = .black) -> Font {
        .system(size: size, weight: weight, design: .default)
    }
    /// Body/label face: clean sans for small tracked labels.
    static func label(_ size: CGFloat, _ weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .default)
    }
}

// MARK: - Chunky container (fill + black border + hard offset shadow)

private struct Chunky: ViewModifier {
    var radius: CGFloat
    var depth: CGFloat
    var fill: Color
    var border: CGFloat
    func body(content: Content) -> some View {
        // The fill + border + hard shadow are cast by the SHAPE alone (inside
        // `.background`), so `content` (text) sits on top and is never included
        // in the offset shadow — otherwise the text would ghost/double.
        content
            .background(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(fill)
                    .overlay(
                        RoundedRectangle(cornerRadius: radius, style: .continuous)
                            .strokeBorder(Theme.outline, lineWidth: border)
                    )
                    .shadow(color: Theme.outline, radius: 0, x: 0, y: depth)   // radius 0 → hard "0 Npx 0" shadow
            )
    }
}

extension View {
    /// Wraps content in a filled, black-outlined box with a hard offset shadow —
    /// the design's signature tactile card/button/tile look.
    func chunky(radius: CGFloat = Theme.cardRadius, depth: CGFloat = 3,
                fill: Color = Theme.card, border: CGFloat = 2.5) -> some View {
        modifier(Chunky(radius: radius, depth: depth, fill: fill, border: border))
    }

    /// Hard (no-blur) offset text shadow for big display text (SLIDE / SOLVED!).
    func hardTextShadow(_ offset: CGFloat = 3) -> some View {
        shadow(color: Theme.outline, radius: 0, x: offset, y: offset)
    }
}
