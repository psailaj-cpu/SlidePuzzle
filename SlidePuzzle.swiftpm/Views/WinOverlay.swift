import SwiftUI

/// The results screen (design 04): a full-bleed red takeover with SOLVED, a star
/// row, a paper score card, an "unlocked" banner, and Next/Retry/Map (Adventure)
/// or Play Again/Home (Quick Play). Confetti bursts behind it.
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
            Theme.red.ignoresSafeArea()
            ConfettiView().ignoresSafeArea()

            VStack(alignment: .leading, spacing: 22) {
                Text("SOLVED")
                    .font(Theme.display(64))
                    .foregroundStyle(Theme.textLight)
                    .tracking(-2)

                if let stars {
                    HStack(spacing: 8) {
                        ForEach(0..<3, id: \.self) { i in
                            Image(systemName: i < stars ? "star.fill" : "star")
                                .font(.system(size: 34, weight: .bold))
                                .foregroundStyle(i < stars ? Theme.gold : Theme.textLight)
                        }
                    }
                }

                scoreCard

                if unlockedNext {
                    HStack(spacing: 10) {
                        Image(systemName: "checkmark")
                            .font(.system(size: 15, weight: .black))
                        Text("LEVEL UNLOCKED").tracking(1)
                    }
                    .font(Theme.display(13))
                    .foregroundStyle(Theme.darkOnBright)
                    .padding(.horizontal, 16).padding(.vertical, 12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .chunky(radius: 0, depth: 0, fill: Theme.gold, border: 3)
                }

                Spacer(minLength: 8)
                buttons
            }
            .padding(.horizontal, 26)
            .padding(.top, 70)
            .padding(.bottom, 46)
            .frame(maxWidth: 460)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
    }

    private var scoreCard: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                Text("SCORE")
                    .font(Theme.label(11, .heavy)).tracking(2)
                    .foregroundStyle(Theme.textSecondary)
                Text(score != nil ? shownScore.formatted(.number) : "—")
                    .font(Theme.display(48))
                    .foregroundStyle(Theme.textPrimary)
                    .contentTransition(.numericText())
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(18)
            .overlay(alignment: .bottom) { Rectangle().fill(Theme.outline).frame(height: 3) }

            HStack(spacing: 0) {
                statCell("MOVES", "\(moves)")
                Rectangle().fill(Theme.outline).frame(width: 2)
                statCell("TIME", time)
            }
        }
        .frame(maxWidth: .infinity)
        .chunky(radius: 0, depth: 6, fill: Theme.card, border: 3)
        .onAppear {
            if let score { withAnimation(.easeOut(duration: 0.9)) { shownScore = score } }
        }
    }

    private func statCell(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label).font(Theme.label(10, .heavy)).tracking(1.5).foregroundStyle(Theme.textSecondary)
            Text(value).font(Theme.display(22)).foregroundStyle(Theme.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
    }

    @ViewBuilder private var buttons: some View {
        VStack(spacing: 10) {
            if let onNext {
                Button(action: onNext) { Label("NEXT LEVEL", systemImage: "arrow.right") }
                    .buttonStyle(ArcadeButtonStyle(kind: .gold, depth: 5, radius: 0, fontSize: 16))
                HStack(spacing: 10) {
                    Button(action: onRetry) { Label("RETRY", systemImage: "arrow.clockwise") }
                        .buttonStyle(ArcadeButtonStyle(kind: .red, depth: 5, radius: 0, fontSize: 13))
                    Button(action: onHome) { Label("MAP", systemImage: "square.grid.2x2.fill") }
                        .buttonStyle(ArcadeButtonStyle(kind: .red, depth: 5, radius: 0, fontSize: 13))
                }
            } else {
                Button(action: onRetry) { Label("PLAY AGAIN", systemImage: "arrow.clockwise") }
                    .buttonStyle(ArcadeButtonStyle(kind: .gold, depth: 5, radius: 0, fontSize: 16))
                Button(action: onHome) { Label("HOME", systemImage: "house.fill") }
                    .buttonStyle(ArcadeButtonStyle(kind: .red, depth: 5, radius: 0, fontSize: 13))
            }
        }
    }
}
