import SwiftUI

/// The arcade hub — the app's root. Owns the single NavigationStack, the dark
/// color scheme, and the Settings sheet. Lists the games; each tile pushes that
/// game's own home screen.
struct GameHubView: View {
    private enum Game: Hashable { case slidePuzzle, crosswordJam }

    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            ZStack {
                AnimatedBackground()
                VStack(spacing: 0) {
                    HStack { Spacer(); gearButton }
                    Spacer()
                    title
                    Spacer(minLength: 28)
                    tiles
                    Spacer()
                }
                .padding(.horizontal, 26)
                .padding(.top, 16)
                .padding(.bottom, 12)
                .frame(maxWidth: 520)
                .frame(maxWidth: .infinity)
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Game.self) { game in
                switch game {
                case .slidePuzzle: SlidePuzzleHomeView()
                case .crosswordJam: CrosswordJamHomeView()
                }
            }
            .sheet(isPresented: $showSettings) { SettingsView() }
        }
        .preferredColorScheme(.dark)
    }

    private var gearButton: some View {
        Button { showSettings = true } label: {
            Image(systemName: "gearshape.fill")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Theme.textLight)
                .frame(width: 42, height: 42)
                .chunky(radius: 12, depth: 3, fill: Theme.raised, border: 2.5)
        }
        .buttonStyle(.plain)
    }

    private var title: some View {
        VStack(spacing: 10) {
            HStack(spacing: 5) {
                ForEach(0..<7, id: \.self) { i in
                    Circle().fill(Theme.hueColor(i)).frame(width: 8, height: 8)
                        .shadow(color: Theme.hueColor(i), radius: 5)
                }
            }
            Text("ARCADE")
                .font(Theme.display(44)).foregroundStyle(Theme.gold).tracking(4).hardTextShadow(3)
            Text("PICK A GAME")
                .font(Theme.label(13, .heavy)).foregroundStyle(Theme.textSecondary).tracking(4)
        }
    }

    private var tiles: some View {
        VStack(spacing: 14) {
            NavigationLink(value: Game.slidePuzzle) {
                GameTile(title: "Slide Puzzle", subtitle: "Slide tiles into order",
                         icon: "square.grid.3x3.fill", tint: Theme.gold, locked: false)
            }
            .buttonStyle(.plain)

            NavigationLink(value: Game.crosswordJam) {
                GameTile(title: "Crossword Jam", subtitle: "Swipe letters to make words",
                         icon: "a.circle.fill", tint: Theme.red, locked: false)
            }
            .buttonStyle(.plain)

            GameTile(title: "Crossword", subtitle: "Coming soon",
                     icon: "tablecells.fill", tint: Theme.blue, locked: true)
        }
    }
}

private struct GameTile: View {
    let title: String
    let subtitle: String
    let icon: String
    let tint: Color
    let locked: Bool

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(locked ? Theme.locked : tint)
                    .frame(width: 56, height: 56)
                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Theme.outline, lineWidth: 2.5))
                Image(systemName: locked ? "lock.fill" : icon)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(locked ? Theme.textTertiary : Theme.darkOnBright)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(Theme.display(19)).foregroundStyle(Theme.textPrimary)
                Text(subtitle).font(Theme.label(12, .semibold)).foregroundStyle(Theme.textSecondary)
            }
            Spacer()
            if !locked {
                Image(systemName: "chevron.right").font(.system(size: 16, weight: .bold)).foregroundStyle(Theme.textSecondary)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .chunky(radius: Theme.cardRadius, depth: locked ? 2 : 4, fill: Theme.card, border: 2.5)
        .opacity(locked ? 0.7 : 1)
    }
}
