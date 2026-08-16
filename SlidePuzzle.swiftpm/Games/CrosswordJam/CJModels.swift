import Foundation

/// A target word placed in the crossword grid.
struct CJPlacedWord: Equatable, Hashable {
    let word: String
    let row: Int          // starting cell
    let col: Int
    let horizontal: Bool

    /// The grid cells this word occupies, in order.
    var cells: [CJPoint] {
        (0..<word.count).map { i in
            horizontal ? CJPoint(row: row, col: col + i) : CJPoint(row: row + i, col: col)
        }
    }
}

struct CJPoint: Equatable, Hashable {
    let row: Int
    let col: Int
}

/// A fully-generated Crossword Jam level.
struct CJLevel {
    let index: Int
    let base: String              // longest word (its letters make the wheel)
    let wheelLetters: [Character] // shuffled letters shown in the wheel
    let rows: Int
    let cols: Int
    let placed: [CJPlacedWord]    // target words to fill the grid
    let bonus: Set<String>        // valid words formable but not in the grid

    /// Solution letter at each cell, or `nil` where there is no tile.
    let solution: [[Character?]]

    /// The set of target words (what must be found to complete the level).
    var targetWords: Set<String> { Set(placed.map(\.word)) }

    /// True if `point` holds a tile.
    func hasTile(_ p: CJPoint) -> Bool {
        p.row >= 0 && p.row < rows && p.col >= 0 && p.col < cols && solution[p.row][p.col] != nil
    }
}
