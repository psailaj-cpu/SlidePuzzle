import SwiftUI

/// A single level tile on the Adventure map: number + mode icon + earned stars,
/// or a lock when not yet available.
struct LevelNodeView: View {
    let level: Level
    let stars: Int
    let locked: Bool

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(locked ? AnyShapeStyle(Theme.surfaceStrong) : AnyShapeStyle(Theme.primaryButton))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Theme.gloss).blendMode(.softLight)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.2), lineWidth: 1)
                    )

                if locked {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 26))
                        .foregroundStyle(Theme.textSecondary)
                } else {
                    VStack(spacing: 2) {
                        Text("\(level.indexInWorld)")
                            .font(Theme.rounded(30, .heavy))
                            .foregroundStyle(.white)
                        Image(systemName: level.mode.iconName)
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(.white.opacity(0.85))
                    }
                }
            }
            .aspectRatio(1, contentMode: .fit)
            .shadow(color: .black.opacity(locked ? 0 : 0.3), radius: 6, y: 4)

            StarRatingView(earned: stars, size: 11, spacing: 3)
                .opacity(locked ? 0.25 : 1)
        }
    }
}
