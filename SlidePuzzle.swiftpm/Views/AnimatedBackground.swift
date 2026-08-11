import SwiftUI

/// The app backdrop from the design: dark navy base, a blue glow top-left and a
/// red glow bottom-right, and a faint dot-grid texture. Rendered statically (no
/// per-frame animation) to match the calm, poster-like design.
struct AnimatedBackground: View {
    var body: some View {
        ZStack {
            Theme.bgBody
            RadialGradient(colors: [Theme.glowBlue.opacity(0.6), .clear],
                           center: UnitPoint(x: 0.15, y: 0.10), startRadius: 0, endRadius: 460)
            RadialGradient(colors: [Theme.glowRed.opacity(0.55), .clear],
                           center: UnitPoint(x: 0.85, y: 0.90), startRadius: 0, endRadius: 460)
            DotGrid()
        }
        .ignoresSafeArea()
    }
}

/// Subtle 1.5px white dots on a 14pt grid (~3% opacity), drawn once.
private struct DotGrid: View {
    var body: some View {
        Canvas { context, size in
            let pitch: CGFloat = 14
            let dot = GraphicsContext.Shading.color(.white.opacity(0.03))
            var y: CGFloat = 0
            while y < size.height {
                var x: CGFloat = 0
                while x < size.width {
                    context.fill(Path(ellipseIn: CGRect(x: x, y: y, width: 1.5, height: 1.5)), with: dot)
                    x += pitch
                }
                y += pitch
            }
        }
    }
}
