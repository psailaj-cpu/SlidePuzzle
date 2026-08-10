import SwiftUI

/// Shows 0–3 stars. When `animated` is true the earned stars pop in one at a
/// time (with a bounce, a chime, and a haptic); otherwise the rating is shown
/// statically — used both in the win overlay and, small, on level nodes.
struct StarRatingView: View {
    let earned: Int
    var total: Int = 3
    var size: CGFloat = 44
    var spacing: CGFloat = 10
    var animated: Bool = false
    var playSound: Bool = false

    @State private var shown: Int = 0

    private var displayed: Int { animated ? shown : earned }

    var body: some View {
        HStack(spacing: spacing) {
            ForEach(0..<total, id: \.self) { i in
                let filled = i < displayed
                Image(systemName: filled ? "star.fill" : "star")
                    .font(.system(size: size))
                    .foregroundStyle(filled ? AnyShapeStyle(Theme.accent)
                                            : AnyShapeStyle(Color.white.opacity(0.22)))
                    .scaleEffect(filled ? 1 : 0.85)
                    .shadow(color: filled ? Theme.accent.opacity(0.6) : .clear, radius: 8)
                    .symbolEffect(.bounce, value: displayed == i + 1)
                    .animation(.spring(response: 0.3, dampingFraction: 0.5), value: displayed)
            }
        }
        .onAppear {
            guard animated, earned >= 1 else { return }
            for s in 1...earned {
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(s) * 0.45) {
                    shown = s
                    if playSound { AudioEngine.shared.playStar(index: s) }
                    Haptics.shared.star()
                }
            }
        }
    }
}
