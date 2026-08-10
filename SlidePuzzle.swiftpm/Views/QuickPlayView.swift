import SwiftUI

/// Free-choice play: pick mode, artwork, and difficulty, then start. Best scores
/// for the chosen combination are shown from `ScoreStore`.
struct QuickPlayView: View {
    private enum ModeChoice: String, CaseIterable, Identifiable {
        case numbers, picture
        var id: String { rawValue }
        var title: String { self == .numbers ? "Numbers" : "Picture" }
    }

    @Environment(ScoreStore.self) private var scoreStore
    @State private var modeChoice: ModeChoice = .numbers
    @State private var artwork: PuzzleArtwork = .default
    @State private var difficulty: Difficulty = .medium

    private var puzzleMode: PuzzleMode {
        modeChoice == .numbers ? .numbers : .image(artwork)
    }

    var body: some View {
        ZStack {
            AnimatedBackground()
            ScrollView {
                VStack(spacing: 20) {
                    section("Mode") {
                        Picker("Mode", selection: $modeChoice) {
                            ForEach(ModeChoice.allCases) { Text($0.title).tag($0) }
                        }
                        .pickerStyle(.segmented)
                    }
                    if modeChoice == .picture {
                        section("Picture") { artworkPicker }
                    }
                    section("Difficulty") {
                        Picker("Difficulty", selection: $difficulty) {
                            ForEach(Difficulty.allCases) { level in
                                Text("\(level.title) · \(level.gridLabel)").tag(level)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                    section("Your best") { bestScore }
                    playButton
                }
                .padding()
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
            }
        }
        .navigationTitle("Quick Play")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func section<Content: View>(_ title: String, @ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(Theme.rounded(15, .bold))
                .foregroundStyle(Theme.textSecondary)
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .card()
    }

    private var artworkPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(PuzzleArtwork.all) { art in
                    ArtworkSwatch(artwork: art, isSelected: art == artwork)
                        .onTapGesture { artwork = art }
                }
            }
            .padding(.vertical, 4)
        }
    }

    @ViewBuilder private var bestScore: some View {
        if let best = scoreStore.bestScore(mode: puzzleMode, difficulty: difficulty) {
            HStack(spacing: 12) {
                StatPill(icon: "arrow.up.arrow.down", label: "Moves", value: "\(best.fewestMoves)")
                StatPill(icon: "clock", label: "Time", value: best.fastestSeconds.asClock)
                Spacer()
            }
        } else {
            Text("No record yet — solve one to set it!")
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
        }
    }

    private var playButton: some View {
        NavigationLink(value: GameConfig(mode: puzzleMode, difficulty: difficulty)) {
            Label("Play", systemImage: "play.fill")
        }
        .buttonStyle(JuicyButtonStyle())
        .padding(.top, 4)
    }
}

/// A selectable artwork thumbnail in the picture picker.
private struct ArtworkSwatch: View {
    let artwork: PuzzleArtwork
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 6) {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(LinearGradient(
                    colors: [Color(hex: artwork.startHex), Color(hex: artwork.endHex)],
                    startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 64, height: 64)
                .overlay(
                    Image(systemName: artwork.symbolName)
                        .font(.system(size: 26, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.9))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(Theme.accent, lineWidth: isSelected ? 3 : 0)
                )
            Text(artwork.name)
                .font(.caption2)
                .foregroundStyle(isSelected ? Theme.textPrimary : Theme.textSecondary)
        }
    }
}
