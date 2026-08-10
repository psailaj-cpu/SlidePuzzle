import SwiftUI

/// Design tokens for the V2 "juicy" arcade look. This is a committed vibrant
/// dark aesthetic — backgrounds and colors are painted explicitly rather than
/// following the system light/dark appearance, so the game looks the same on
/// every device.
enum Theme {

    // MARK: Palette
    static let bg1 = Color(hex: "#1B1035")          // deep indigo
    static let bg2 = Color(hex: "#2E1065")          // violet
    static let blobA = Color(hex: "#7C3AED")        // violet glow
    static let blobB = Color(hex: "#EC4899")        // pink glow
    static let blobC = Color(hex: "#22D3EE")        // cyan glow
    static let accent = Color(hex: "#FDE047")       // star / score yellow
    static let good = Color(hex: "#34D399")         // success green
    static let danger = Color(hex: "#FB7185")       // error / locked

    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.72)
    static let surface = Color.white.opacity(0.10)
    static let surfaceStrong = Color.white.opacity(0.16)
    static let hairline = Color.white.opacity(0.18)

    // MARK: Radii
    static let tileRadius: CGFloat = 16
    static let cardRadius: CGFloat = 24
    static let pillRadius: CGFloat = 14

    // MARK: Fonts (rounded, chunky)
    static func title(_ size: CGFloat) -> Font { .system(size: size, weight: .heavy, design: .rounded) }
    static func rounded(_ size: CGFloat, _ weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }

    // MARK: Gradients
    static var background: LinearGradient {
        LinearGradient(colors: [bg1, bg2], startPoint: .top, endPoint: .bottom)
    }
    static var primaryButton: LinearGradient {
        LinearGradient(colors: [Color(hex: "#8B5CF6"), Color(hex: "#EC4899")],
                       startPoint: .topLeading, endPoint: .bottomTrailing)
    }
    static var secondaryButton: LinearGradient {
        LinearGradient(colors: [Color.white.opacity(0.18), Color.white.opacity(0.10)],
                       startPoint: .topLeading, endPoint: .bottomTrailing)
    }
    /// A lively per-tile gradient derived from a hue in 0...1.
    static func tileGradient(hue: Double) -> LinearGradient {
        LinearGradient(
            colors: [
                Color(hue: hue, saturation: 0.68, brightness: 1.0),
                Color(hue: hue, saturation: 0.92, brightness: 0.76)
            ],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )
    }
    /// A soft top gloss overlay applied to tiles and cards.
    static var gloss: LinearGradient {
        LinearGradient(
            colors: [Color.white.opacity(0.45), Color.white.opacity(0.0)],
            startPoint: .top, endPoint: .center
        )
    }
}

/// A frosted card background used across the redesigned screens.
struct CardBackground: ViewModifier {
    var radius: CGFloat = Theme.cardRadius
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(Theme.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(Theme.hairline, lineWidth: 1)
            )
    }
}

extension View {
    func card(radius: CGFloat = Theme.cardRadius) -> some View {
        modifier(CardBackground(radius: radius))
    }
}
