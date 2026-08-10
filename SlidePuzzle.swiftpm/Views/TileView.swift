import SwiftUI
import UIKit

/// A single puzzle tile — a chunky, glossy numbered chip or a slice of the
/// picture. Styling (gloss, border, shadow) is shared across both modes.
struct TileView: View {
    let home: Int          // the tile's home value (0-based)
    let side: CGFloat
    let mode: PuzzleMode
    let pieces: [UIImage]  // image slices indexed by home value (picture mode)
    let gridSize: Int

    private var radius: CGFloat { side * 0.16 }

    var body: some View {
        content
            .frame(width: side, height: side)
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(Theme.gloss)
                    .blendMode(.softLight)
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.30), lineWidth: max(1, side * 0.02))
            )
            .shadow(color: .black.opacity(0.32), radius: side * 0.05, x: 0, y: side * 0.03)
    }

    @ViewBuilder private var content: some View {
        switch mode {
        case .numbers:
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(Theme.tileGradient(hue: hue))
                .overlay(
                    Text("\(home + 1)")
                        .font(Theme.rounded(side * 0.40, .heavy))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.25), radius: 1, y: 1)
                        .minimumScaleFactor(0.5)
                )
        case .image:
            imageContent
        }
    }

    @ViewBuilder private var imageContent: some View {
        if home < pieces.count {
            Image(uiImage: pieces[home])
                .resizable()
                .scaledToFill()
                .frame(width: side, height: side)
                .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
        } else {
            RoundedRectangle(cornerRadius: radius, style: .continuous).fill(Color.gray)
        }
    }

    /// A per-tile hue keeps numbered tiles lively and easier to track while sliding.
    private var hue: Double { Double(home) / Double(max(1, gridSize * gridSize)) }
}
