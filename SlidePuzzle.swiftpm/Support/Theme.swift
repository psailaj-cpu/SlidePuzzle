import SwiftUI

/// Design tokens for the "chunky arcade" skin imported from Claude Design.
/// A committed dark look: navy backgrounds, gold primary, near-black outlines
/// and hard offset shadows. Colors are the exact oklch values from the design,
/// converted to sRGB hex.
enum Theme {

    // MARK: Backgrounds
    static let bgBase = Color(hex: "#090B12")
    static let bgBody = Color(hex: "#0A0D16")
    static let glowBlue = Color(hex: "#192F46")
    static let glowRed = Color(hex: "#4E1921")

    // MARK: Surfaces
    static let card = Color(hex: "#13161E")            // raised cards
    static let raised = Color(hex: "#171A24")          // dark buttons / pills
    static let inset = Color(hex: "#050609")           // tracks / inset wells
    static let locked = Color(hex: "#1C1F27")          // locked level node
    static let secondaryButton = Color(hex: "#232630") // win-modal minor buttons
    static let toggleOff = Color(hex: "#27292E")       // toggle off track

    // MARK: Outline + shadow (the signature)
    static let outline = Color.black

    // MARK: Accents
    static let gold = Color(hex: "#DEB300")
    static let goldLight = Color(hex: "#F5CA00")
    static let red = Color(hex: "#F41755")
    static let blue = Color(hex: "#0072D5")
    static let green = Color(hex: "#00BA5D")

    // MARK: Text
    static let textPrimary = Color(hex: "#EFF2F9")
    static let textLight = Color(hex: "#DBDEE5")
    static let textSecondary = Color(hex: "#8A8F9C")
    static let textTertiary = Color(hex: "#616369")
    static let darkOnBright = Color(hex: "#04050D")    // number/text on bright tiles/buttons

    // MARK: Tile hue cycle (tile n → index (n-1) % 6)
    static let tileHues: [Color] = [
        Color(hex: "#CC9F00"), // amber
        Color(hex: "#FF637B"), // red
        Color(hex: "#11A8FF"), // blue
        Color(hex: "#00C769"), // green
        Color(hex: "#F269CB"), // pink
        Color(hex: "#00C6D5")  // cyan
    ]
    /// Fill for a 1-based tile number.
    static func tileColor(for n: Int) -> Color { tileHues[((n - 1) % tileHues.count + tileHues.count) % tileHues.count] }
    /// Fill for a 0-based index (level nodes, artwork swatches, logo cells).
    static func hueColor(_ i: Int) -> Color { tileHues[((i % tileHues.count) + tileHues.count) % tileHues.count] }

    // MARK: Radii
    static let tileRadius: CGFloat = 10
    static let pillRadius: CGFloat = 11
    static let cardRadius: CGFloat = 16
    static let boardRadius: CGFloat = 20

    // MARK: Fonts
    /// Display face (approximates "Righteous"): heavy + rounded.
    static func display(_ size: CGFloat, _ weight: Font.Weight = .black) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
    /// Body/label face (approximates "Manrope"): clean sans.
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
