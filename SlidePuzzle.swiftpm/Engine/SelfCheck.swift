import Foundation

/// Dependency-free correctness checks that run once at launch in DEBUG builds.
/// Swift Playgrounds doesn't run XCTest, so this is how the core logic is
/// verified directly on-device — watch the console for the `[SelfCheck]`
/// summary line after pressing Run.
enum SelfCheck {
    static func run() {
        #if DEBUG
        var failures: [String] = []
        func expect(_ condition: Bool, _ message: @autoclosure () -> String) {
            if !condition { failures.append(message()) }
        }

        for size in [3, 4, 5] {
            // A fresh board is solved.
            var board = Board(size: size)
            expect(board.isSolved, "size \(size): fresh board should be solved")

            // A non-adjacent tile cannot move; an adjacent one can.
            expect(!board.canMove(at: 0), "size \(size): corner far from blank should not move")
            let firstBlank = board.blankIndex
            let mv = board.movableIndices.first!
            expect(board.move(at: mv), "size \(size): adjacent tile should slide")
            expect(!board.isSolved, "size \(size): board should be unsolved after one move")

            // Undoing the slide restores the solved state.
            expect(board.move(at: firstBlank), "size \(size): undo slide should be legal")
            expect(board.isSolved, "size \(size): undo should restore solved state")

            // Every shuffle is a valid permutation, unsolved, and provably
            // solvable (checked independently via inversion parity).
            var rng = SystemRandomNumberGenerator()
            for _ in 0..<1_000 {
                let shuffled = ShuffleGenerator.makeShuffledBoard(size: size, using: &rng)
                expect(isValidPermutation(shuffled), "size \(size): shuffle produced an invalid permutation")
                expect(!shuffled.isSolved, "size \(size): shuffle should not be pre-solved")
                expect(isSolvable(shuffled), "size \(size): shuffle produced an UNSOLVABLE board")
            }
        }

        if failures.isEmpty {
            print("[SelfCheck] ✅ all logic checks passed")
        } else {
            // Report loudly to the console but never crash the app on launch.
            print("[SelfCheck] ❌ \(failures.count) failure(s):")
            for message in failures { print("  • \(message)") }
        }
        #endif
    }

    // MARK: - Independent verifiers (used only by the self-check)

    /// True if the board's tiles are exactly one blank plus the home values
    /// `0 ..< count-1`, each appearing once, with `blankIndex` consistent.
    private static func isValidPermutation(_ board: Board) -> Bool {
        guard board.tiles[board.blankIndex] == Board.blank else { return false }
        let nonBlank = board.tiles.filter { $0 != Board.blank }.sorted()
        return nonBlank == Array(0..<(board.count - 1))
    }

    /// Classic inversion-parity solvability test for the goal "ascending, blank
    /// bottom-right". Independent of how the shuffle was produced, so it catches
    /// any regression that would yield an unsolvable board.
    private static func isSolvable(_ board: Board) -> Bool {
        let sequence = board.tiles.filter { $0 != Board.blank }
        var inversions = 0
        for i in 0..<sequence.count {
            for j in (i + 1)..<sequence.count where sequence[i] > sequence[j] {
                inversions += 1
            }
        }
        if board.size % 2 == 1 {
            return inversions % 2 == 0
        } else {
            let blankRowFromBottom = board.size - (board.blankIndex / board.size)
            return (inversions + blankRowFromBottom) % 2 == 1
        }
    }
}
