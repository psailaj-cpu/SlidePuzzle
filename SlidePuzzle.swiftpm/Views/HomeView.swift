import SwiftUI

/// The start screen: pick a mode, artwork (for picture mode), and difficulty,
/// see the best score for that combination, then Play.
struct HomeView: View {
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
        NavigationStack {
            ScrollView {
                VStack(spacing: 26) {
                    header
                    modeSection
                    if modeChoice == .picture { artworkSection }
                    difficultySection
                    bestScoreCard
                    playButton
                }
                .padding()
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)   // center the column on iPad
            }
            .navigationTitle("Slide Puzzle")
            .navigationDestination(for: GameConfig.self) { config in
                GameView(config: config)
            }
        }
    }

    private var header: some View {
        VStack(spacing: 8) {
            Image(systemName: "square.grid.3x3.fill")
                .font(.system(size: 52))
                .foregroundStyle(.tint)
            Text("Slide the tiles back into order.")
                .font(.headline)
                .foregroundStyle(.secondary)
        }
        .padding(.top, 8)
    }

    private var modeSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionTitle("Mode")
            Picker("Mode", selection: $modeChoice) {
                ForEach(ModeChoice.allCases) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
        }
    }

    private var artworkSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionTitle("Picture")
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
    }

    private var difficultySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionTitle("Difficulty")
            Picker("Difficulty", selection: $difficulty) {
                ForEach(Difficulty.allCases) { level in
                    Text("\(level.title) · \(level.gridLabel)").tag(level)
                }
            }
            .pickerStyle(.segmented)
        }
    }

    private var bestScoreCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionTitle("Your best")
            HStack(spacing: 16) {
                if let best = scoreStore.bestScore(mode: puzzleMode, difficulty: difficulty) {
                    StatPill(icon: "arrow.up.arrow.down", label: "Moves", value: "\(best.fewestMoves)")
                    StatPill(icon: "clock", label: "Time", value: best.fastestSeconds.asClock)
                } else {
                    Text("No record yet — solve one to set it!")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
        }
    }

    private var playButton: some View {
        NavigationLink(value: GameConfig(mode: puzzleMode, difficulty: difficulty)) {
            Text("Play")
                .font(.title2.bold())
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
        }
        .buttonStyle(.borderedProminent)
        .padding(.top, 4)
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.secondary)
    }
}

/// A selectable artwork thumbnail in the picture picker.
private struct ArtworkSwatch: View {
    let artwork: PuzzleArtwork
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 6) {
            RoundedRectangle(cornerRadius: 14)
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
                    RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(.tint, lineWidth: isSelected ? 3 : 0)
                )
            Text(artwork.name)
                .font(.caption2)
                .foregroundStyle(isSelected ? .primary : .secondary)
        }
    }
}
