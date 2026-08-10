import SwiftUI

private struct Confetti {
    var x0: CGFloat, y0: CGFloat
    var vx: CGFloat, vy: CGFloat
    var rot0: Double, vrot: Double
    var size: CGFloat
    var color: Color

    static let palette: [Color] = [
        Theme.blobB, Theme.blobC, Theme.accent, Theme.good,
        Color(hex: "#8B5CF6"), Color(hex: "#F97316")
    ]

    static func random() -> Confetti {
        Confetti(
            x0: CGFloat.random(in: 0.3...0.7),
            y0: CGFloat.random(in: -0.05...0.10),
            vx: CGFloat.random(in: -0.35...0.35),
            vy: CGFloat.random(in: 0.05...0.35),
            rot0: Double.random(in: 0...(2 * .pi)),
            vrot: Double.random(in: -6...6),
            size: CGFloat.random(in: 7...13),
            color: palette.randomElement() ?? Theme.accent
        )
    }
}

/// A one-shot confetti burst drawn with `Canvas` — no image assets. Positions
/// are integrated from per-particle velocity + gravity against elapsed time.
struct ConfettiView: View {
    var count: Int = 90
    @State private var start = Date()
    @State private var pieces: [Confetti] = []

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                let t = CGFloat(timeline.date.timeIntervalSince(start))
                let gravity: CGFloat = 0.9   // fractions of height per second²
                for p in pieces {
                    let x = (p.x0 + p.vx * t) * size.width
                    let y = (p.y0 + p.vy * t + 0.5 * gravity * t * t) * size.height
                    if y > size.height + 40 { continue }
                    let alpha = max(0, 1 - Double(t) / 3.0)
                    if alpha <= 0 { continue }

                    var layer = context
                    layer.opacity = alpha
                    layer.translateBy(x: x, y: y)
                    layer.rotate(by: .radians(p.rot0 + p.vrot * Double(t)))
                    let rect = CGRect(x: -p.size / 2, y: -p.size / 2,
                                      width: p.size, height: p.size * 0.6)
                    layer.fill(Path(roundedRect: rect, cornerRadius: 2), with: .color(p.color))
                }
            }
        }
        .allowsHitTesting(false)
        .onAppear {
            start = Date()
            pieces = (0..<count).map { _ in Confetti.random() }
        }
    }
}
