import Foundation

/// Produces a well-scrambled but **always solvable** board.
///
/// Randomly permuting tiles is unsafe: about half of all permutations of a
/// sliding puzzle are unsolvable. Instead we start from the solved board and
/// apply a large number of random *legal* slides. Any position reachable by
/// legal moves is solvable by definition, so no parity math is ever required
/// at runtime. (`SelfCheck` independently confirms solvability via inversion
/// parity as a guard against regressions.)
enum ShuffleGenerator {
    /// Scrambles a fresh board of `size`, drawing randomness from `generator`
    /// (injectable so tests can be deterministic).
    static func makeShuffledBoard(
        size: Int,
        using generator: inout some RandomNumberGenerator
    ) -> Board {
        var board = Board(size: size)
        let targetMoves = 200 * size
        // The position the blank just vacated; forbidding it as the next choice
        // prevents immediately undoing the previous slide (which would waste
        // moves and leave the board lightly scrambled).
        var forbidden = -1

        for _ in 0..<targetMoves {
            let options = board.movableIndices.filter { $0 != forbidden }
            guard let choice = options.randomElement(using: &generator) else { continue }
            forbidden = board.blankIndex
            board.move(at: choice)
        }

        // Vanishingly unlikely, but never hand back an already-solved puzzle.
        if board.isSolved, let choice = board.movableIndices.randomElement(using: &generator) {
            board.move(at: choice)
        }
        return board
    }

    /// Convenience overload using the system RNG.
    static func makeShuffledBoard(size: Int) -> Board {
        var rng = SystemRandomNumberGenerator()
        return makeShuffledBoard(size: size, using: &rng)
    }
}
