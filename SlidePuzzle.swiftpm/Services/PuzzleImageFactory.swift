import UIKit

/// Renders puzzle artwork procedurally (a diagonal gradient with a large
/// translucent SF Symbol motif), so the app ships without binary image assets.
/// Swap this out for real photos later by loading a `UIImage(named:)`.
enum PuzzleImageFactory {
    static func image(for artwork: PuzzleArtwork, pixelSize: CGFloat = 900) -> UIImage {
        let side = pixelSize
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format)

        return renderer.image { context in
            let cg = context.cgContext

            // Diagonal gradient background.
            let colors = [UIColor(hex: artwork.startHex).cgColor,
                          UIColor(hex: artwork.endHex).cgColor] as CFArray
            let space = CGColorSpaceCreateDeviceRGB()
            if let gradient = CGGradient(colorsSpace: space, colors: colors, locations: [0, 1]) {
                cg.drawLinearGradient(
                    gradient,
                    start: .zero,
                    end: CGPoint(x: side, y: side),
                    options: []
                )
            }

            // Large translucent symbol motif, centered, to give the sliced
            // tiles distinctive features to reassemble.
            let config = UIImage.SymbolConfiguration(pointSize: side * 0.55, weight: .semibold)
            if let symbol = UIImage(systemName: artwork.symbolName, withConfiguration: config)?
                .withTintColor(.white, renderingMode: .alwaysOriginal) {
                let symbolSize = symbol.size
                let rect = CGRect(
                    x: (side - symbolSize.width) / 2,
                    y: (side - symbolSize.height) / 2,
                    width: symbolSize.width,
                    height: symbolSize.height
                )
                symbol.draw(in: rect, blendMode: .softLight, alpha: 0.9)
            }
        }
    }
}
