import SwiftUI
import UIKit

/// Renders the square board and animates tile slides. Each tile is keyed by its
/// stable home value and positioned by its *current* board index, so when the
/// board mutates a tile's target position changes and SwiftUI springs it there.
struct BoardView: View {
    let board: Board
    let mode: PuzzleMode
    let pieces: [UIImage]
    /// Called with the tapped tile's current board index.
    let onTap: (Int) -> Void

    private let spacing: CGFloat = 6

    /// `positionOfHome[h]` is the current board index of the tile whose home is `h`.
    private var positionOfHome: [Int] {
        var map = Array(repeating: 0, count: board.count)
        for (index, value) in board.tiles.enumerated() where value != Board.blank {
            map[value] = index
        }
        return map
    }

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let n = board.size
            let tile = (side - spacing * CGFloat(n + 1)) / CGFloat(n)

            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: Theme.boardRadius, style: .continuous)
                    .fill(Theme.boardFrame)
                    .overlay(
                        RoundedRectangle(cornerRadius: Theme.boardRadius, style: .continuous)
                            .strokeBorder(Theme.outline, lineWidth: 3)
                    )
                    .shadow(color: Theme.outline, radius: 0, x: 0, y: 5)
                    .frame(width: side, height: side)

                ForEach(0..<(n * n - 1), id: \.self) { home in
                    let pos = positionOfHome[home]
                    let row = pos / n
                    let col = pos % n
                    let x = spacing + CGFloat(col) * (tile + spacing) + tile / 2
                    let y = spacing + CGFloat(row) * (tile + spacing) + tile / 2

                    TileView(home: home, side: tile, mode: mode, pieces: pieces, gridSize: n)
                        .frame(width: tile, height: tile)
                        .position(x: x, y: y)
                        .onTapGesture { onTap(pos) }
                }
            }
            .frame(width: side, height: side)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            .scaleEffect(board.isSolved ? 1.02 : 1)
            .animation(.spring(response: 0.32, dampingFraction: 0.68), value: board.tiles)
            .animation(.spring(response: 0.4, dampingFraction: 0.6), value: board.isSolved)
        }
        .aspectRatio(1, contentMode: .fit)
    }
}
