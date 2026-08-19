import SwiftUI

/// A Crossword Jam play session: grid on top, the forming-word banner, the letter
/// wheel, and a Shuffle button, with a win panel and word-result toasts.
struct CrosswordJamGameView: View {
    @Environment(CJProgressStore.self) private var progress
    @Environment(\.dismiss) private var dismiss

    @State private var index: Int
    @State private var vm: CrosswordJamViewModel
    @State private var toast: (text: String, color: Color)?

    /// When false (Adventure world), the win panel offers only "Back to Town"
    /// instead of advancing to the next Crossword Jam level in place.
    private let advanceInGame: Bool
    /// Called once when the level is solved (used by the Adventure world).
    private let onWin: (() -> Void)?

    init(index: Int, advanceInGame: Bool = true, onWin: (() -> Void)? = nil) {
        _index = State(initialValue: index)
        _vm = State(initialValue: CrosswordJamViewModel(level: CJLevelGenerator.generate(index: index)))
        self.advanceInGame = advanceInGame
        self.onWin = onWin
    }

    var body: some View {
        ZStack {
            AnimatedBackground()

            VStack(spacing: 12) {
                header
                CJGridView(vm: vm)
                    .frame(maxWidth: 520, maxHeight: 460)
                Spacer(minLength: 0)
                banner
                CJLetterWheel(vm: vm)
                    .frame(width: 210, height: 210)
                controls
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 12)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            if let toast {
                Text(toast.text)
                    .font(Theme.display(15))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16).padding(.vertical, 10)
                    .background(Capsule().fill(toast.color))
                    .overlay(Capsule().strokeBorder(Theme.outline, lineWidth: 2))
                    .transition(.opacity.combined(with: .scale))
                    .allowsHitTesting(false)
            }

            if vm.status == .won {
                CJWinView(level: index,
                          words: vm.totalTargetCount,
                          bonus: vm.foundBonus.count,
                          coins: progress.coins,
                          onNext: advanceInGame ? goToNext : nil,
                          onMap: { dismiss() })
                    .transition(.opacity.combined(with: .scale(scale: 0.94)))
            }

            if vm.status == .lost {
                CJLoseView(found: vm.foundTargetCount,
                           words: vm.totalTargetCount,
                           onRetry: retry,
                           onMap: { dismiss() })
                    .transition(.opacity.combined(with: .scale(scale: 0.94)))
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .animation(.spring(response: 0.35, dampingFraction: 0.82), value: vm.status)
        .onChange(of: vm.flash?.id) { _, _ in showToast() }
        .onChange(of: vm.status) { _, status in
            if status == .won { onWin?() }
        }
        .onAppear { vm.start() }
        .onDisappear { vm.stop() }
    }

    private var header: some View {
        ZStack {
            Text("Level \(index)")
                .font(Theme.display(17))
                .foregroundStyle(Theme.textPrimary)
                .frame(maxWidth: .infinity)
            HStack(spacing: 8) {
                ArcadeBackButton { dismiss() }
                Spacer()
                StatPill(dot: vm.timeRemaining <= 15 ? Theme.red : Theme.green,
                         label: "Time", value: vm.timeRemaining.asClock, compact: true)
                StatPill(dot: Theme.gold, label: "Coins", value: "\(progress.coins)", compact: true)
            }
        }
    }

    @ViewBuilder private var banner: some View {
        if !vm.selection.isEmpty {
            Text(vm.currentWord.uppercased())
                .font(Theme.display(22))
                .foregroundStyle(Theme.darkOnBright)
                .padding(.horizontal, 22).padding(.vertical, 8)
                .background(Capsule().fill(Theme.gold))
                .overlay(Capsule().strokeBorder(Theme.outline, lineWidth: 2.5))
                .frame(height: 44)
        } else {
            HStack(spacing: 10) {
                StatPill(dot: Theme.green, label: "Words",
                         value: "\(vm.foundTargetCount)/\(vm.totalTargetCount)", compact: true)
                if !vm.foundBonus.isEmpty {
                    StatPill(dot: Theme.blue, label: "Bonus", value: "\(vm.foundBonus.count)", compact: true)
                }
            }
            .frame(height: 44)
        }
    }

    private var controls: some View {
        HStack(spacing: 10) {
            Button { vm.shuffleWheel() } label: {
                Label("Shuffle", systemImage: "shuffle")
            }
            .buttonStyle(ArcadeButtonStyle(kind: .dark, depth: 4, radius: 14, fontSize: 14))

            Button { vm.hint() } label: {
                Label("Hint \(CrosswordJamViewModel.hintCost)", systemImage: "lightbulb.fill")
            }
            .buttonStyle(ArcadeButtonStyle(kind: .gold, depth: 4, radius: 14, fontSize: 14))
        }
        .frame(maxWidth: 290)
    }

    private func goToNext() {
        index += 1
        toast = nil
        vm = CrosswordJamViewModel(level: CJLevelGenerator.generate(index: index))
        vm.start()
    }

    private func retry() {
        toast = nil
        vm = CrosswordJamViewModel(level: CJLevelGenerator.generate(index: index))
        vm.start()
    }

    private func showToast() {
        guard let flash = vm.flash, flash.kind != .target else { return }
        let color: Color = flash.kind == .bonus ? Theme.blue : Theme.red
        let text: String
        switch flash.kind {
        case .bonus: text = "Bonus! +5"
        case .duplicate: text = "Already found"
        case .invalid: text = "Not a word"
        case .noCoins: text = "Need \(CrosswordJamViewModel.hintCost) coins"
        case .target: text = ""
        }
        withAnimation { toast = (text, color) }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
            withAnimation { toast = nil }
        }
    }
}

/// Crossword Jam win panel.
private struct CJWinView: View {
    let level: Int
    let words: Int
    let bonus: Int
    let coins: Int
    let onNext: (() -> Void)?
    let onMap: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.68).ignoresSafeArea()
            ConfettiView().ignoresSafeArea()

            VStack(spacing: 16) {
                Text("SOLVED!")
                    .font(Theme.display(30))
                    .foregroundStyle(Theme.gold)
                    .hardTextShadow(2)

                HStack(spacing: 10) {
                    StatPill(dot: Theme.green, label: "Words", value: "\(words)", compact: true)
                    StatPill(dot: Theme.blue, label: "Bonus", value: "\(bonus)", compact: true)
                    StatPill(dot: Theme.gold, label: "Coins", value: "\(coins)", compact: true)
                }

                VStack(spacing: 10) {
                    if let onNext {
                        Button(action: onNext) { Label("Next Level", systemImage: "arrow.right") }
                            .buttonStyle(ArcadeButtonStyle(kind: .gold, depth: 4, radius: 14, fontSize: 14))
                        Button(action: onMap) { Label("Level Map", systemImage: "square.grid.2x2.fill") }
                            .buttonStyle(ArcadeButtonStyle(kind: .dark, depth: 4, radius: 14, fontSize: 13))
                    } else {
                        Button(action: onMap) { Label("Back to Town", systemImage: "building.2.fill") }
                            .buttonStyle(ArcadeButtonStyle(kind: .gold, depth: 4, radius: 14, fontSize: 14))
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 28)
            .frame(maxWidth: 360)
            .chunky(radius: 22, depth: 10, fill: Theme.card, border: 3)
            .padding(28)
        }
    }
}

/// Crossword Jam "out of time" panel.
private struct CJLoseView: View {
    let found: Int
    let words: Int
    let onRetry: () -> Void
    let onMap: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.68).ignoresSafeArea()

            VStack(spacing: 16) {
                Text("TIME'S UP!")
                    .font(Theme.display(30))
                    .foregroundStyle(Theme.red)
                    .hardTextShadow(2)

                StatPill(dot: Theme.green, label: "Words", value: "\(found)/\(words)", compact: true)

                VStack(spacing: 10) {
                    Button(action: onRetry) { Label("Try Again", systemImage: "arrow.clockwise") }
                        .buttonStyle(ArcadeButtonStyle(kind: .gold, depth: 4, radius: 14, fontSize: 14))
                    Button(action: onMap) { Label("Level Map", systemImage: "square.grid.2x2.fill") }
                        .buttonStyle(ArcadeButtonStyle(kind: .dark, depth: 4, radius: 14, fontSize: 13))
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 28)
            .frame(maxWidth: 360)
            .chunky(radius: 22, depth: 10, fill: Theme.card, border: 3)
            .padding(28)
        }
    }
}
