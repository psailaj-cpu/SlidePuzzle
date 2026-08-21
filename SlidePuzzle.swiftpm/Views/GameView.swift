import SwiftUI
import UIKit

/// A single play session (design screen 04): header, HUD pills, board, and a
/// New Shuffle button, with a win overlay. Handles Quick Play and Adventure
/// (a `Level` with par/stars and an in-place "Next Level" flow).
struct GameView: View {
    @Environment(ProgressStore.self) private var progress
    @Environment(\.dismiss) private var dismiss

    @State private var config: GameConfig
    @State private var vm: GameViewModel
    @State private var pieces: [UIImage] = []
    @State private var fullImage: UIImage?

    /// Called once when the puzzle is solved (used by the Adventure world to award
    /// a stage star). Nil for standalone play.
    private let onWin: (() -> Void)?

    init(config: GameConfig, onWin: (() -> Void)? = nil) {
        _config = State(initialValue: config)
        _vm = State(initialValue: GameViewModel(config: config))
        self.onWin = onWin
    }

    var body: some View {
        ZStack {
            AnimatedBackground()

            VStack(spacing: 16) {
                header
                hud
                BoardView(board: vm.board, mode: vm.mode, pieces: pieces) { index in
                    vm.tapTile(at: index)
                }
                .frame(maxWidth: 560, maxHeight: 560)
                progressBar
                controls
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 16)
            .frame(maxWidth: 600)
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            if vm.status == .won {
                winOverlay
                    .transition(.opacity.combined(with: .scale(scale: 0.94)))
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .animation(.spring(response: 0.35, dampingFraction: 0.82), value: vm.status)
        .task(id: config) { buildPiecesIfNeeded() }
        .onChange(of: vm.status) { _, status in
            if status == .won { onWin?() }
        }
    }

    private var title: String {
        if let level = vm.level { return "World \(level.world) · Level \(level.indexInWorld)" }
        return "\(vm.mode.title) · \(vm.difficulty.gridLabel)"
    }

    private var header: some View {
        ZStack {
            Text(title)
                .font(Theme.display(15))
                .foregroundStyle(Theme.textPrimary)
                .frame(maxWidth: .infinity)
            HStack {
                ArcadeBackButton { dismiss() }
                Spacer()
                if let fullImage {
                    Image(uiImage: fullImage)
                        .resizable().scaledToFill()
                        .frame(width: 36, height: 36)
                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).strokeBorder(Theme.outline, lineWidth: 2))
                        .accessibilityLabel("Target picture")
                }
            }
        }
    }

    private var hud: some View {
        HStack(spacing: 8) {
            StatPill(dot: Theme.gold, label: "Moves", value: "\(vm.moveCount)", compact: true, stretch: true)
            StatPill(dot: Theme.blue, label: "Time", value: vm.formattedElapsed, compact: true, stretch: true)
            if let par = vm.parMoves {
                StatPill(dot: Theme.green, label: "Par", value: "\(par)", compact: true, stretch: true)
            }
        }
    }

    /// Fraction of tiles currently in their home position (0...1).
    private var solvedFraction: Double {
        let tiles = vm.board.tiles
        let total = tiles.count - 1
        guard total > 0 else { return 0 }
        var correct = 0
        for (i, v) in tiles.enumerated() where v != Board.blank && v == i { correct += 1 }
        return Double(correct) / Double(total)
    }

    private var progressBar: some View {
        HStack(spacing: 12) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Rectangle().fill(Theme.inset)
                    Rectangle().fill(Theme.red)
                        .frame(width: max(0, geo.size.width * solvedFraction))
                }
                .overlay(Rectangle().strokeBorder(Theme.outline, lineWidth: 2.5))
            }
            .frame(height: 16)
            .animation(.easeOut(duration: 0.25), value: solvedFraction)

            Text("\(Int(solvedFraction * 100))% SOLVED")
                .font(Theme.label(11, .heavy)).tracking(1)
                .foregroundStyle(Theme.textPrimary)
                .fixedSize()
        }
    }

    private var controls: some View {
        Button { vm.restart() } label: {
            Label("Shuffle", systemImage: "arrow.triangle.2.circlepath")
        }
        .buttonStyle(ArcadeButtonStyle(kind: .gold, depth: 4, radius: 14, fontSize: 14))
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
