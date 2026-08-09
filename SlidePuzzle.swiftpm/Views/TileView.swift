import SwiftUI
import UIKit

/// A single puzzle tile — either a numbered chip or a slice of the picture.
struct TileView: View {
    let home: Int          // the tile's home value (0-based)
    let side: CGFloat
    let mode: PuzzleMode
    let pieces: [UIImage]  // image slices indexed by home value (picture mode)
    let gridSize: Int

    var body: some View {
        switch mode {
        case .numbers:
            RoundedRectangle(cornerRadius: side * 0.14)
                .fill(numberGradient)
                .overlay(
                    Text("\(home + 1)")
                        .font(.system(size: side * 0.38, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .minimumScaleFactor(0.5)
                )
                .shadow(color: .black.opacity(0.18), radius: 2, x: 0, y: 1)
        case .image:
            imageTile
        }
    }

    @ViewBuilder
    private var imageTile: some View {
        if home < pieces.count {
            Image(uiImage: pieces[home])
                .resizable()
                .scaledToFill()
                .frame(width: side, height: side)
                .clipShape(RoundedRectangle(cornerRadius: side * 0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: side * 0.1)
                        .strokeBorder(.white.opacity(0.25), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.18), radius: 2, x: 0, y: 1)
        } else {
            RoundedRectangle(cornerRadius: side * 0.1).fill(.gray)
        }
    }

    /// A per-tile hue keeps numbered tiles lively and easier to track while sliding.
    private var numberGradient: LinearGradient {
        let hue = Double(home) / Double(max(1, gridSize * gridSize))
        return LinearGradient(
            colors: [
                Color(hue: hue, saturation: 0.62, brightness: 0.92),
                Color(hue: hue, saturation: 0.80, brightness: 0.68)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}
