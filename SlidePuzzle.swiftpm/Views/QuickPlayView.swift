import SwiftUI

/// Free-choice play (design screen 03): mode, artwork, and difficulty pickers in
/// chunky cards, best score, and a red Play button.
struct QuickPlayView: View {
    private enum ModeChoice: String, CaseIterable, Identifiable {
        case numbers, picture
        var id: String { rawValue }
        var title: String { self == .numbers ? "Numbers" : "Picture" }
    }

    @Environment(ScoreStore.self) private var scoreStore
    @Environment(\.dismiss) private var dismiss

    @State private var modeChoice: ModeChoice = .numbers
    @State private var artwork: PuzzleArtwork = .default
    @State private var difficulty: Difficulty = .medium

    private var puzzleMode: PuzzleMode {
        modeChoice == .numbers ? .numbers : .image(artwork)
    }

    var body: some View {
        ZStack {
            AnimatedBackground()
            VStack(spacing: 0) {
                header
                ScrollView {
                    VStack(spacing: 16) {
                        LabeledCard(title: "Mode") {
                            ArcadeSegmented(options: ModeChoice.allCases, title: { $0.title }, selection: $modeChoice)
                        }
                        if modeChoice == .picture {
                            LabeledCard(title: "Picture") { artworkPicker }
                        }
                        LabeledCard(title: "Difficulty") {
                            ArcadeSegmented(options: Difficulty.allCases,
                                            title: { "\($0.title) · \($0.gridLabel)" },
                                            selection: $difficulty)
                        }
                        LabeledCard(title: "Your best") { bestScore }
                        playButton.padding(.top, 4)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                    .padding(.bottom, 24)
                    .frame(maxWidth: 520)
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var header: some View {
        HStack(spacing: 14) {
            ArcadeBackButton { dismiss() }
            Text("Quick Play").font(Theme.display(19)).foregroundStyle(Theme.textPrimary)
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 6)
    }

    private var artworkPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(PuzzleArtwork.all) { art in
                    let selected = art == artwork
                    VStack(spacing: 5) {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(Color(hex: art.startHex))
                            .frame(width: 54, height: 54)
                            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .strokeBorder(Theme.outline, lineWidth: 2.5))
                            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .strokeBorder(Theme.gold, lineWidth: selected ? 2.5 : 0)
                                .padding(-4))
                        Text(art.name)
                            .font(Theme.label(10, .semibold))
                            .foregroundStyle(selected ? Theme.textPrimary : Theme.textSecondary)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture { artwork = art; Haptics.shared.tap(); AudioEngine.shared.play(.tap) }
                }
            }
            .padding(.vertical, 4)
            .padding(.horizontal, 2)
        }
    }

    @ViewBuilder private var bestScore: some View {
        if let best = scoreStore.bestScore(mode: puzzleMode, difficulty: difficulty) {
            HStack(spacing: 10) {
                StatPill(dot: Theme.gold, label: "Moves", value: "\(best.fewestMoves)")
                StatPill(dot: Theme.blue, label: "Time", value: best.fastestSeconds.asClock)
                Spacer()
            }
        } else {
            Text("No record yet — solve one to set it!")
                .font(Theme.label(13, .semibold))
                .foregroundStyle(Theme.textSecondary)
        }
    }

    private var playButton: some View {
        NavigationLink(value: GameConfig(mode: puzzleMode, difficulty: difficulty)) {
            Label("Play", systemImage: "play.fill")
        }
        .buttonStyle(ArcadeButtonStyle(kind: .red))
    }
}
