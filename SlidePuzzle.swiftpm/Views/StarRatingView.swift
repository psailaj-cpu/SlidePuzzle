import SwiftUI

/// Shows 0–3 stars in the design's gold-with-glow style. When `animated`, the
/// earned stars pop in one at a time (with a chime + haptic).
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
                    .foregroundStyle(filled ? Theme.gold : Color.white.opacity(0.15))
                    .shadow(color: filled ? Theme.gold.opacity(0.7) : .clear, radius: 10)
                    .scaleEffect(filled ? 1 : 0.85)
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
