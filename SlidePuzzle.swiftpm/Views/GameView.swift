import SwiftUI
import UIKit

/// A single play session: HUD, the board, and controls, with a win overlay.
/// Layout is intrinsically adaptive — the board sizes itself to the available
/// square via `BoardView`, so the same view works on iPhone and iPad in both
/// orientations and in Split View.
struct GameView: View {
    @State private var vm: GameViewModel
    @State private var pieces: [UIImage] = []
    @State private var fullImage: UIImage?

    init(config: GameConfig) {
        _vm = State(initialValue: GameViewModel(mode: config.mode, difficulty: config.difficulty))
    }

    var body: some View {
        VStack(spacing: 16) {
            hud
            BoardView(board: vm.board, mode: vm.mode, pieces: pieces) { index in
                vm.tapTile(at: index)
            }
            .frame(maxWidth: 620, maxHeight: 620)
            controls
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationTitle("\(vm.mode.title) · \(vm.difficulty.gridLabel)")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(trigger: vm.moveCount) { old, new in
            new > old ? .impact(flexibility: .soft) : nil   // only on real slides, not resets
        }
        .sensoryFeedback(trigger: vm.status) { _, new in
            new == .won ? .success : nil
        }
        .overlay {
            if vm.status == .won {
                WinOverlay(
                    moves: vm.moveCount,
                    time: vm.formattedElapsed,
                    brokeMoves: vm.recordsBroken.moves,
                    brokeTime: vm.recordsBroken.time,
                    onPlayAgain: { vm.restart() }
                )
                .transition(.opacity.combined(with: .scale(scale: 0.92)))
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.82), value: vm.status)
        .task { buildPiecesIfNeeded() }
    }

    private var hud: some View {
        HStack(spacing: 12) {
            StatPill(icon: "arrow.up.arrow.down", label: "Moves", value: "\(vm.moveCount)")
            StatPill(icon: "clock", label: "Time", value: vm.formattedElapsed)
            Spacer()
            if let fullImage {
                Image(uiImage: fullImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 46, height: 46)
                    .clipShape(RoundedRectangle(cornerRadius: 9))
                    .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(.secondary.opacity(0.4)))
                    .accessibilityLabel("Target picture")
            }
        }
        .frame(maxWidth: 620)
    }

    private var controls: some View {
        Button {
            vm.restart()
        } label: {
            Label("New Shuffle", systemImage: "shuffle")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
        }
        .buttonStyle(.bordered)
        .frame(maxWidth: 620)
    }

    /// Builds and caches the sliced image pieces once, for picture mode only.
    private func buildPiecesIfNeeded() {
        guard case let .image(art) = vm.mode else { return }
        if fullImage == nil {
            fullImage = PuzzleImageFactory.image(for: art)
        }
        if pieces.isEmpty, let full = fullImage {
            pieces = ImageSlicer.slice(full, into: vm.difficulty.size)
        }
    }
}
