import Foundation

/// The pure game state of a sliding puzzle. Deliberately free of any UIKit /
/// SwiftUI dependency so it can be reasoned about and self-checked in isolation.
///
/// Layout: `tiles` is a flat, row-major array of length `size * size`. A real
/// tile stores its *home* value `0 ..< count - 1`; the single empty cell stores
/// `Board.blank`. The solved board therefore has `tiles[i] == i` for every
/// non-blank position, with the blank in the bottom-right corner.
struct Board: Equatable {
    /// Sentinel value marking the empty cell.
    static let blank = -1

    let size: Int
    private(set) var tiles: [Int]
    private(set) var blankIndex: Int

    /// Creates a *solved* board of the given size (`size × size`).
    init(size: Int) {
        precondition(size >= 2, "Board size must be at least 2")
        self.size = size
        let count = size * size
        var t = Array(0..<(count - 1))
        t.append(Board.blank)
        self.tiles = t
        self.blankIndex = count - 1
    }

    /// Total number of cells (tiles + the one blank).
    var count: Int { size * size }

    func row(of index: Int) -> Int { index / size }
    func col(of index: Int) -> Int { index % size }

    /// The tile's home value at a position, or `nil` if that position is blank.
    func home(at index: Int) -> Int? {
        let value = tiles[index]
        return value == Board.blank ? nil : value
    }

    /// Whether the tile at `index` is orthogonally adjacent to the blank.
    func canMove(at index: Int) -> Bool {
        guard index >= 0, index < count, index != blankIndex else { return false }
        let r1 = row(of: index), c1 = col(of: index)
        let r2 = row(of: blankIndex), c2 = col(of: blankIndex)
        return (r1 == r2 && abs(c1 - c2) == 1) || (c1 == c2 && abs(r1 - r2) == 1)
    }

    /// Slides the tile at `index` into the blank when legal.
    /// - Returns: `true` if a tile actually moved.
    @discardableResult
    mutating func move(at index: Int) -> Bool {
        guard canMove(at: index) else { return false }
        tiles.swapAt(index, blankIndex)
        blankIndex = index
        return true
    }

    /// The positions of every tile that can currently slide (between 2 and 4).
    var movableIndices: [Int] {
        let r = row(of: blankIndex), c = col(of: blankIndex)
        var result: [Int] = []
        if r > 0 { result.append(blankIndex - size) }
        if r < size - 1 { result.append(blankIndex + size) }
        if c > 0 { result.append(blankIndex - 1) }
        if c < size - 1 { result.append(blankIndex + 1) }
        return result
    }

    /// Whether every tile currently sits in its home position.
    var isSolved: Bool {
        for i in 0..<(count - 1) where tiles[i] != i { return false }
        return tiles[count - 1] == Board.blank
    }
}
