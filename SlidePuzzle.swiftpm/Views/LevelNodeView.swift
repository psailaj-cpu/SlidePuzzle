import SwiftUI

/// A single level tile on the Adventure map: a hue-colored chunky square with a
/// number (or a lock), and an earned-stars row beneath.
struct LevelNodeView: View {
    let level: Level
    let stars: Int
    let locked: Bool

    var body: some View {
        VStack(spacing: 5) {
            ZStack {
                Rectangle()
                    .fill(locked ? Theme.locked : Theme.hueColor(level.indexInWorld - 1))
                    .aspectRatio(1, contentMode: .fit)
                    .overlay(
                        Rectangle()
                            .strokeBorder(locked ? Theme.textSecondary : Theme.outline, lineWidth: 2.5)
                    )
                    .shadow(color: Theme.outline, radius: 0, x: 0, y: locked ? 0 : 3)

                if locked {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Theme.textSecondary)
                } else {
                    Text("\(level.indexInWorld)")
                        .font(Theme.display(19))
                        .foregroundStyle(Theme.hueTextColor(level.indexInWorld - 1))
                }
            }

            HStack(spacing: 2) {
                ForEach(0..<3, id: \.self) { i in
                    Image(systemName: i < stars ? "star.fill" : "star")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(i < stars ? Theme.gold : Theme.outline.opacity(0.22))
                }
            }
            .opacity(locked ? 0.35 : 1)
        }
    }
}
