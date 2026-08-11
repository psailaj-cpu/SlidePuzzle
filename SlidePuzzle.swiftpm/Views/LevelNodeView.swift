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
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(locked ? Theme.locked : Theme.hueColor(level.indexInWorld - 1))
                    .aspectRatio(1, contentMode: .fit)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .strokeBorder(Theme.outline, lineWidth: 2.5)
                    )
                    .shadow(color: Theme.outline, radius: 0, x: 0, y: locked ? 0 : 3)

                if locked {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 15))
                        .foregroundStyle(Theme.textTertiary)
                } else {
                    Text("\(level.indexInWorld)")
                        .font(Theme.display(19))
                        .foregroundStyle(Theme.darkOnBright)
                }
            }

            HStack(spacing: 2) {
                ForEach(0..<3, id: \.self) { i in
                    Image(systemName: i < stars ? "star.fill" : "star")
                        .font(.system(size: 9))
                        .foregroundStyle(i < stars ? Theme.gold : Color.white.opacity(0.15))
                }
            }
            .opacity(locked ? 0.25 : 1)
        }
    }
}
