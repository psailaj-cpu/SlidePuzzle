import SwiftUI

/// The Adventure map: worlds of level nodes, each showing unlock state and
/// earned stars. Tapping an unlocked node starts that level.
struct LevelSelectView: View {
    @Environment(ProgressStore.self) private var progress

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 3)

    var body: some View {
        ZStack {
            AnimatedBackground()
            ScrollView {
                VStack(spacing: 24) {
                    ForEach(1...LevelCatalog.worlds, id: \.self) { world in
                        worldSection(world)
                    }
                }
                .padding()
                .frame(maxWidth: 620)
                .frame(maxWidth: .infinity)
            }
        }
        .navigationTitle("Adventure")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func worldSection(_ world: Int) -> some View {
        let levels = LevelCatalog.levels(inWorld: world)
        let gate = levels.first?.requiredStars ?? 0
        let locked = progress.totalStars < gate

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("World \(world)")
                    .font(Theme.rounded(22, .heavy))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                if gate > 0 && locked {
                    Label("\(progress.totalStars)/\(gate)", systemImage: "lock.fill")
                        .font(Theme.rounded(13, .bold))
                        .foregroundStyle(Theme.danger)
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
        .padding()
        .card()
    }
}
