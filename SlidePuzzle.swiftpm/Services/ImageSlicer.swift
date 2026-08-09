import UIKit

/// Slices a picture into puzzle tiles.
enum ImageSlicer {
    /// Center-crops `image` to a square (aspect-fill) and slices it into
    /// `size × size` pieces, returned **row-major**: the piece for a tile whose
    /// home value is `h` sits at index `h`. The piece under the blank is simply
    /// never displayed by the board.
    static func slice(_ image: UIImage, into size: Int, pixelSize: CGFloat = 900) -> [UIImage] {
        // Normalize to a square, orientation-corrected bitmap at a known size.
        let side = pixelSize
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format)
        let square = renderer.image { _ in
            let source = image.size
            guard source.width > 0, source.height > 0 else { return }
            let scale = max(side / source.width, side / source.height)  // aspect-fill
            let drawSize = CGSize(width: source.width * scale, height: source.height * scale)
            let origin = CGPoint(x: (side - drawSize.width) / 2, y: (side - drawSize.height) / 2)
            image.draw(in: CGRect(origin: origin, size: drawSize))
        }

        guard let cg = square.cgImage else { return [] }
        let tileSide = Int(side) / size

        var pieces: [UIImage] = []
        pieces.reserveCapacity(size * size)
        for row in 0..<size {
            for col in 0..<size {
                let rect = CGRect(x: col * tileSide, y: row * tileSide, width: tileSide, height: tileSide)
                if let cropped = cg.cropping(to: rect) {
                    pieces.append(UIImage(cgImage: cropped))
                } else {
                    pieces.append(square)  // defensive fallback; shouldn't occur
                }
            }
        }
        return pieces
    }
}
