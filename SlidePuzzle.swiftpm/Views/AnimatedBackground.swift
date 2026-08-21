import SwiftUI

/// The app backdrop from the design: flat off-white "paper" with a faint ink
/// dot-grid texture. Rendered statically (no per-frame animation) to match the
/// calm, poster-like neubrutalist design.
struct AnimatedBackground: View {
    var body: some View {
        ZStack {
            Theme.bgBody
            DotGrid()
        }
        .ignoresSafeArea()
    }
}

/// Subtle 1.5px ink dots on a 22pt grid (~5% opacity), drawn once.
private struct DotGrid: View {
    var body: some View {
        Canvas { context, size in
            let pitch: CGFloat = 22
            let dot = GraphicsContext.Shading.color(Theme.outline.opacity(0.05))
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
