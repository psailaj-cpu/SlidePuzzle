import SwiftUI
import UIKit

/// A single puzzle tile: a bright hue-cycled chip with a thick black outline and
/// a hard offset shadow (or a slice of the picture in image mode). The number is
/// overlaid ON TOP of the shadowed shape so the digit never ghosts.
struct TileView: View {
    let home: Int          // 0-based home value
    let side: CGFloat
    let mode: PuzzleMode
    let pieces: [UIImage]  // image slices indexed by home value
    let gridSize: Int

    private var number: Int { home + 1 }
    private var radius: CGFloat { 0 }   // square (neubrutalist)

    var body: some View {
        switch mode {
        case .numbers: numberTile
        case .image: imageTile
        }
    }

    private var numberTile: some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(Theme.tileColor(for: number))
            .frame(width: side, height: side)
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(Theme.outline, lineWidth: 2.5)
            )
            .shadow(color: Theme.outline, radius: 0, x: 0, y: 3)
            .overlay(
                Text("\(number)")
                    .font(Theme.display(side * 0.42))
                    .foregroundStyle(Theme.tileTextColor(for: number))
                    .minimumScaleFactor(0.5)
            )
    }

    private var imageTile: some View {
        Group {
            if home < pieces.count {
                Image(uiImage: pieces[home])
                    .resizable()
                    .scaledToFill()
                    .frame(width: side, height: side)
                    .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            } else {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(Theme.tileColor(for: number))
                    .frame(width: side, height: side)
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .strokeBorder(Theme.outline, lineWidth: 2.5)
        )
        .shadow(color: Theme.outline, radius: 0, x: 0, y: 3)
    }
}
