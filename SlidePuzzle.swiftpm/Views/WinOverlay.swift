import SwiftUI

/// The celebratory panel shown when the puzzle is solved.
struct WinOverlay: View {
    let moves: Int
    let time: String
    let brokeMoves: Bool
    let brokeTime: Bool
    let onPlayAgain: () -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()

            VStack(spacing: 18) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 54))
                    .foregroundStyle(.tint)
                Text("Solved!")
                    .font(.largeTitle.bold())

                HStack(spacing: 16) {
                    StatPill(icon: "arrow.up.arrow.down", label: "Moves", value: "\(moves)", highlighted: brokeMoves)
                    StatPill(icon: "clock", label: "Time", value: time, highlighted: brokeTime)
                }

                if brokeMoves || brokeTime {
                    Label("New record!", systemImage: "trophy.fill")
                        .font(.headline)
                        .foregroundStyle(.yellow)
                }

                HStack(spacing: 12) {
                    Button { dismiss() } label: {
                        Label("Home", systemImage: "house").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)

                    Button { onPlayAgain() } label: {
                        Label("Play Again", systemImage: "arrow.clockwise").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding(28)
            .frame(maxWidth: 380)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 26))
            .padding(28)
        }
    }
}
