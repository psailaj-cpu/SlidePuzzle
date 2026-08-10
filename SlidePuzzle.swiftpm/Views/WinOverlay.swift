import SwiftUI

/// The celebratory panel shown when a puzzle is solved. Adventure shows animated
/// stars + a rolling score + a Next Level button; Quick Play shows Play Again.
struct WinOverlay: View {
    let stars: Int?           // Adventure: 0...3; Quick Play: nil
    let score: Int?           // Adventure score; nil for Quick Play
    let moves: Int
    let time: String
    let unlockedNext: Bool
    let onRetry: () -> Void
    let onHome: () -> Void
    let onNext: (() -> Void)?

    @State private var shownScore = 0

    var body: some View {
        ZStack {
            Color.black.opacity(0.6).ignoresSafeArea()
            ConfettiView().ignoresSafeArea()

            VStack(spacing: 16) {
                Text("Solved!")
                    .font(Theme.title(40))
                    .foregroundStyle(.white)

                if let stars {
                    StarRatingView(earned: stars, size: 46, spacing: 14, animated: true, playSound: true)
                }

                if let score {
                    VStack(spacing: 2) {
                        Text("SCORE")
                            .font(Theme.rounded(12, .bold))
                            .foregroundStyle(Theme.textSecondary)
                        Text("\(shownScore)")
                            .font(Theme.title(34))
                            .monospacedDigit()
                            .foregroundStyle(Theme.accent)
                            .contentTransition(.numericText())
                    }
                    .onAppear {
                        withAnimation(.easeOut(duration: 0.9)) { shownScore = score }
                    }
                }

                HStack(spacing: 12) {
                    StatPill(icon: "arrow.up.arrow.down", label: "Moves", value: "\(moves)")
                    StatPill(icon: "clock", label: "Time", value: time)
                }

                if unlockedNext {
                    Label("New level unlocked!", systemImage: "lock.open.fill")
                        .font(Theme.rounded(15, .bold))
                        .foregroundStyle(Theme.good)
                }

                buttons
            }
            .padding(28)
            .frame(maxWidth: 420)
            .background(RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous).fill(Theme.bg2.opacity(0.97)))
            .overlay(RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous).strokeBorder(Theme.hairline, lineWidth: 1))
            .shadow(color: .black.opacity(0.5), radius: 30, y: 12)
            .padding(28)
        }
    }

    @ViewBuilder private var buttons: some View {
        VStack(spacing: 10) {
            if let onNext {
                Button(action: onNext) {
                    Label("Next Level", systemImage: "arrow.right.circle.fill")
                }
                .buttonStyle(JuicyButtonStyle())
            }
            HStack(spacing: 10) {
                Button(action: onRetry) {
                    Label("Retry", systemImage: "arrow.clockwise")
                }
                .buttonStyle(JuicyButtonStyle(kind: .secondary))
                Button(action: onHome) {
                    Label(onNext == nil ? "Home" : "Map",
                          systemImage: onNext == nil ? "house.fill" : "map.fill")
                }
                .buttonStyle(JuicyButtonStyle(kind: .secondary))
            }
        }
    }
}
