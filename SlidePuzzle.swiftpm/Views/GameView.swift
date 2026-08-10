import SwiftUI
import UIKit

/// A single play session: animated backdrop, HUD, board, controls, win overlay.
/// Handles both Quick Play and Adventure (a `Level` with par, stars, and a
/// "Next Level" flow that reloads this same view in place).
struct GameView: View {
    @Environment(ProgressStore.self) private var progress
    @Environment(\.dismiss) private var dismiss

    @State private var config: GameConfig
    @State private var vm: GameViewModel
    @State private var pieces: [UIImage] = []
    @State private var fullImage: UIImage?

    init(config: GameConfig) {
        _config = State(initialValue: config)
        _vm = State(initialValue: GameViewModel(config: config))
    }

    var body: some View {
        ZStack {
            AnimatedBackground()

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

            if vm.status == .won {
                winOverlay
                    .transition(.opacity.combined(with: .scale(scale: 0.94)))
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .animation(.spring(response: 0.35, dampingFraction: 0.82), value: vm.status)
        .task(id: config) { buildPiecesIfNeeded() }
    }

    private var title: String {
        if let level = vm.level { return "World \(level.world) · Level \(level.indexInWorld)" }
        return "\(vm.mode.title) · \(vm.difficulty.gridLabel)"
    }

    private var hud: some View {
        HStack(spacing: 10) {
            StatPill(icon: "arrow.up.arrow.down", label: "Moves", value: "\(vm.moveCount)")
            StatPill(icon: "clock", label: "Time", value: vm.formattedElapsed)
            if let par = vm.parMoves {
                StatPill(icon: "target", label: "Par", value: "\(par)")
            }
            Spacer()
            if let fullImage {
                Image(uiImage: fullImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 46, height: 46)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(Theme.hairline, lineWidth: 1))
                    .accessibilityLabel("Target picture")
            }
        }
        .frame(maxWidth: 620)
    }

    private var controls: some View {
        Button { vm.restart() } label: {
            Label("New Shuffle", systemImage: "shuffle")
        }
        .buttonStyle(JuicyButtonStyle(kind: .secondary))
        .frame(maxWidth: 620)
    }

    @ViewBuilder private var winOverlay: some View {
        let next = nextUnlockedLevel
        WinOverlay(
            stars: vm.isAdventure ? (vm.result?.stars ?? 0) : nil,
            score: vm.isAdventure ? vm.result?.score : nil,
            moves: vm.moveCount,
            time: vm.formattedElapsed,
            unlockedNext: vm.result?.unlockedNext ?? false,
            onRetry: { vm.restart() },
            onHome: { dismiss() },
            onNext: next.map { level in { goToNext(level) } }
        )
    }

    private var nextUnlockedLevel: Level? {
        guard let next = vm.result?.nextLevel else { return nil }
        return progress.isUnlocked(next) ? next : nil
    }

    /// Loads the next level into this same view (no navigation push).
    private func goToNext(_ level: Level) {
        let cfg = GameConfig(level: level)
        pieces = []
        fullImage = nil
        vm = GameViewModel(config: cfg)
        config = cfg   // triggers .task(id:) to rebuild image pieces
    }

    /// Builds and caches the sliced image pieces for picture mode.
    private func buildPiecesIfNeeded() {
        guard case let .image(art) = vm.mode else {
            pieces = []; fullImage = nil; return
        }
        if fullImage == nil { fullImage = PuzzleImageFactory.image(for: art) }
        if pieces.isEmpty, let full = fullImage {
            pieces = ImageSlicer.slice(full, into: vm.difficulty.size)
        }
    }
}
