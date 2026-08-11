import SwiftUI

/// The win panel (design screen 05): a chunky modal with SOLVED!, animated stars,
/// a rolling score, stat pills, and Next/Retry/Map (Adventure) or Play Again/Home
/// (Quick Play). Confetti bursts behind it.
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
            Color.black.opacity(0.68).ignoresSafeArea()
            ConfettiView().ignoresSafeArea()

            VStack(spacing: 14) {
                Text("SOLVED!")
                    .font(Theme.display(28))
                    .foregroundStyle(Theme.gold)
                    .hardTextShadow(2)

                if let stars {
                    StarRatingView(earned: stars, size: 30, spacing: 10, animated: true, playSound: true)
                }

                if let score {
                    VStack(spacing: 2) {
                        Text("SCORE")
                            .font(Theme.label(10, .heavy))
                            .foregroundStyle(Theme.textSecondary)
                            .tracking(2)
                        Text(shownScore.formatted(.number))
                            .font(Theme.display(34))
                            .foregroundStyle(Theme.gold)
                            .contentTransition(.numericText())
                    }
                    .onAppear { withAnimation(.easeOut(duration: 0.9)) { shownScore = score } }
                }

                HStack(spacing: 10) {
                    StatPill(dot: Theme.gold, label: "Moves", value: "\(moves)", compact: true)
                    StatPill(dot: Theme.blue, label: "Time", value: time, compact: true)
                }

                if unlockedNext {
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark")
                        Text("New level unlocked")
                    }
                    .font(Theme.label(12, .heavy))
                    .foregroundStyle(Theme.red)
                }

                buttons.padding(.top, 4)
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 26)
            .frame(maxWidth: 360)
            .chunky(radius: 22, depth: 10, fill: Theme.card, border: 3)
            .padding(28)
        }
    }

    @ViewBuilder private var buttons: some View {
        VStack(spacing: 9) {
            if let onNext {
                Button(action: onNext) { Label("Next Level", systemImage: "arrow.right") }
                    .buttonStyle(ArcadeButtonStyle(kind: .gold, depth: 4, radius: 14, fontSize: 14))
            } else {
                Button(action: onRetry) { Label("Play Again", systemImage: "arrow.clockwise") }
                    .buttonStyle(ArcadeButtonStyle(kind: .gold, depth: 4, radius: 14, fontSize: 14))
            }
            HStack(spacing: 9) {
                if onNext != nil {
                    Button(action: onRetry) { Label("Retry", systemImage: "arrow.clockwise") }
                        .buttonStyle(ArcadeButtonStyle(kind: .dark, depth: 4, radius: 14, fontSize: 13))
                }
                Button(action: onHome) {
                    Label(onNext == nil ? "Home" : "Map",
                          systemImage: onNext == nil ? "house.fill" : "square.grid.2x2.fill")
                }
                .buttonStyle(ArcadeButtonStyle(kind: .dark, depth: 4, radius: 14, fontSize: 13))
            }
        }
    }
}
