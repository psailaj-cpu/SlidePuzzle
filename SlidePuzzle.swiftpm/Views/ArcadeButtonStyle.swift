import SwiftUI

/// Lays out a button's icon + title with a clear gap (so the heavy display font
/// never crowds the glyph against the text).
struct ArcadeLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 14) {
            configuration.icon
                .imageScale(.small)
            configuration.title
        }
    }
}

/// A chunky arcade button: solid fill, thick black outline, and a hard offset
/// shadow it visibly "presses down" onto. Pressing also fires a tap sound +
/// haptic (both gated by the user's settings).
struct ArcadeButtonStyle: ButtonStyle {
    enum Kind { case gold, red, dark }

    var kind: Kind = .gold
    var depth: CGFloat = 5
    var radius: CGFloat = 16
    var fontSize: CGFloat = 16

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        let currentDepth: CGFloat = pressed ? 1 : depth
        return configuration.label
            .labelStyle(ArcadeLabelStyle())
            .font(Theme.display(fontSize, .heavy))
            .tracking(0.5)
            .foregroundStyle(textColor)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .padding(.horizontal, 20)
            // Shape casts the fill/border/hard shadow; the label sits on top and
            // is never shadowed (so the text doesn't ghost/double).
            // Square corners (neubrutalist): the `radius` param is kept for API
            // compatibility but the design uses hard 90° corners.
            .background(
                Rectangle()
                    .fill(fill)
                    .overlay(
                        Rectangle()
                            .strokeBorder(Theme.outline, lineWidth: 3)
                    )
                    .shadow(color: Theme.outline, radius: 0, x: 0, y: currentDepth)
            )
            .offset(y: depth - currentDepth)     // sink onto the shadow when pressed
            .animation(.easeOut(duration: 0.06), value: pressed)
            .onChange(of: pressed) { _, now in
                if now {
                    AudioEngine.shared.play(.tap)
                    Haptics.shared.tap()
                }
            }
    }

    // Design button roles (enum case names kept for call-site compatibility):
    //   .red  → primary red CTA (paper text)
    //   .gold → secondary "paper" button (ink text)
    //   .dark → ink button (paper text)
    private var fill: Color {
        switch kind {
        case .gold: return Theme.raised     // paper
        case .red: return Theme.red
        case .dark: return Theme.boardFrame // ink
        }
    }

    private var textColor: Color {
        switch kind {
        case .gold: return Theme.textPrimary  // ink on paper
        case .red: return Theme.textLight      // paper on red
        case .dark: return Theme.textLight     // paper on ink
        }
    }
}
