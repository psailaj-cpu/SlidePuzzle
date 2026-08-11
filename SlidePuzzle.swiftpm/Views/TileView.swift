import SwiftUI
import UIKit

/// A single puzzle tile: a bright hue-cycled chip with a thick black outline and
/// a hard offset shadow (or a slice of the picture in image mode).
struct TileView: View {
    let home: Int          // 0-based home value
    let side: CGFloat
    let mode: PuzzleMode
    let pieces: [UIImage]  // image slices indexed by home value
    let gridSize: Int

    private var number: Int { home + 1 }
    private var radius: CGFloat { max(6, side * 0.13) }

    var body: some View {
        content
            .frame(width: side, height: side)
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(Theme.outline, lineWidth: 2.5)
            )
            .shadow(color: Theme.outline, radius: 0, x: 0, y: 3)
    }

    @ViewBuilder private var content: some View {
        switch mode {
        case .numbers:
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(Theme.tileColor(for: number))
                .overlay(
                    Text("\(number)")
                        .font(Theme.display(side * 0.42))
                        .foregroundStyle(Theme.darkOnBright)
                        .minimumScaleFactor(0.5)
                )
        case .image:
            if home < pieces.count {
                Image(uiImage: pieces[home])
                    .resizable()
                    .scaledToFill()
                    .frame(width: side, height: side)
                    .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            } else {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(Theme.tileColor(for: number))
            }
        }
    }
}
