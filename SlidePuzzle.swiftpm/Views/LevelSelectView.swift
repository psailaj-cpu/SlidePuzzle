import SwiftUI

/// The Adventure map (design screen 02): chunky world cards, each a 3-col grid of
/// level nodes with unlock/star state and a red star-gate label when locked.
struct LevelSelectView: View {
    @Environment(ProgressStore.self) private var progress
    @Environment(\.dismiss) private var dismiss

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 3)

    var body: some View {
        ZStack {
            AnimatedBackground()
            VStack(spacing: 0) {
                header
                ScrollView {
                    VStack(spacing: 20) {
                        ForEach(1...LevelCatalog.worlds, id: \.self) { world in
                            worldCard(world)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                    .padding(.bottom, 24)
                    .frame(maxWidth: 560)
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var header: some View {
        HStack(spacing: 14) {
            ArcadeBackButton { dismiss() }
            Text("ADVENTURE")
                .font(Theme.display(22))
                .foregroundStyle(Theme.textPrimary)
            Spacer()
            HStack(spacing: 6) {
                Image(systemName: "star.fill").font(.system(size: 14, weight: .bold)).foregroundStyle(Theme.gold)
                Text("\(progress.totalStars)").font(Theme.display(15)).foregroundStyle(Theme.textPrimary)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 6)
    }

    private func worldCard(_ world: Int) -> some View {
        let levels = LevelCatalog.levels(inWorld: world)
        let gate = levels.first?.requiredStars ?? 0
        let locked = progress.totalStars < gate

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("WORLD \(world)")
                    .font(Theme.display(15))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                if gate > 0 && locked {
                    Text("\(progress.totalStars)/\(gate) to unlock")
                        .font(Theme.label(10, .heavy))
                        .foregroundStyle(Theme.red)
                }
            }

            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(levels) { level in
                    if progress.isUnlocked(level) {
                        NavigationLink(value: GameConfig(level: level)) {
                            LevelNodeView(level: level, stars: progress.stars(for: level.id), locked: false)
                        }
                        .buttonStyle(.plain)
                    } else {
                        LevelNodeView(level: level, stars: 0, locked: true)
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .chunky(radius: 0, depth: 4, fill: Theme.card, border: 2.5)
    }
}
