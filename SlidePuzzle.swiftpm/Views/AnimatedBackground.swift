import SwiftUI

/// A slowly drifting, glowing gradient-blob backdrop drawn with `Canvas`, giving
/// the whole app a lively arcade feel with no image assets. iOS 17-safe (no
/// `MeshGradient`, which is iOS 18+).
struct AnimatedBackground: View {
    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                let t = timeline.date.timeIntervalSinceReferenceDate

                // Base vertical gradient.
                let rect = CGRect(origin: .zero, size: size)
                context.fill(
                    Path(rect),
                    with: .linearGradient(
                        Gradient(colors: [Theme.bg1, Theme.bg2]),
                        startPoint: CGPoint(x: 0, y: 0),
                        endPoint: CGPoint(x: 0, y: size.height)
                    )
                )

                // Additive glowing blobs.
                context.blendMode = .plusLighter
                blob(context, size, t, phase: 0, color: Theme.blobA, sx: 0.24, sy: 0.28, r: 0.55)
                blob(context, size, t, phase: 2.1, color: Theme.blobB, sx: 0.78, sy: 0.34, r: 0.48)
                blob(context, size, t, phase: 4.2, color: Theme.blobC, sx: 0.5, sy: 0.8, r: 0.52)
            }
        }
        .ignoresSafeArea()
    }

    private func blob(
        _ context: GraphicsContext,
        _ size: CGSize,
        _ t: TimeInterval,
        phase: Double,
        color: Color,
        sx: Double,
        sy: Double,
        r: Double
    ) {
        let w = size.width, h = size.height
        let cx = CGFloat(sx) * w + CGFloat(sin(t * 0.25 + phase)) * w * 0.12
        let cy = CGFloat(sy) * h + CGFloat(cos(t * 0.20 + phase)) * h * 0.12
        let radius = CGFloat(r) * min(w, h)
        let circle = Path(ellipseIn: CGRect(x: cx - radius, y: cy - radius,
                                            width: radius * 2, height: radius * 2))
        context.fill(
            circle,
            with: .radialGradient(
                Gradient(colors: [color.opacity(0.5), color.opacity(0.0)]),
                center: CGPoint(x: cx, y: cy),
                startRadius: 0,
                endRadius: radius
            )
        )
    }
}
