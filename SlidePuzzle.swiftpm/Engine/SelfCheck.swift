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

        checkProgression { condition, message in expect(condition, message) }

        if failures.isEmpty {
            print("[SelfCheck] ✅ all logic checks passed")
        } else {
            // Report loudly to the console but never crash the app on launch.
            print("[SelfCheck] ❌ \(failures.count) failure(s):")
            for message in failures { print("  • \(message)") }
        }
        #endif
    }

    #if DEBUG
    /// Progression logic: star monotonicity, catalog integrity, and unlock gating.
    private static func checkProgression(_ expect: (Bool, String) -> Void) {
        let all = LevelCatalog.all
        expect(all.count == LevelCatalog.worlds * LevelCatalog.levelsPerWorld,
               "catalog: unexpected level count \(all.count)")
        expect(all.map(\.id) == Array(1...max(all.count, 1)),
               "catalog: level ids must be contiguous 1...N")
        expect(all.allSatisfy { $0.parMoves > 0 && $0.parSeconds > 0 },
               "catalog: every level needs positive par")

        // Star rating is monotonic in moves (fewer moves never lowers stars).
        let par = 80, parSec = 100
        var previous = 4
        for moves in stride(from: 1, through: 400, by: 3) {
            let s = StarRating.stars(moves: moves, seconds: 10, parMoves: par, parSeconds: parSec)
            expect(s >= 1 && s <= 3, "stars: out of range (\(s)) at moves \(moves)")
            expect(s <= previous, "stars: not monotonic at moves \(moves)")
            previous = s
        }
        expect(StarRating.stars(moves: par, seconds: 5, parMoves: par, parSeconds: parSec) == 3,
               "stars: solving at par should be 3 stars")

        // Unlock gating on an isolated defaults suite (never touches real progress).
        let suite = "com.slidepuzzle.selfcheck"
        let defaults = UserDefaults(suiteName: suite) ?? .standard
        defaults.removePersistentDomain(forName: suite)
        let store = ProgressStore(defaults: defaults)

        guard let l1 = LevelCatalog.level(id: 1), let l2 = LevelCatalog.level(id: 2) else {
            expect(false, "catalog: missing levels 1/2"); return
        }
        expect(store.isUnlocked(l1), "unlock: level 1 should start unlocked")
        expect(!store.isUnlocked(l2), "unlock: level 2 should start locked")

        _ = store.record(level: l1, moves: l1.parMoves, seconds: 5)
        expect(store.isUnlocked(l2), "unlock: level 2 should unlock after L1 completion")

        if let gated = LevelCatalog.all.first(where: { $0.requiredStars > store.totalStars }) {
            expect(!store.isUnlocked(gated), "unlock: star-gated world should stay locked")
        }

        defaults.removePersistentDomain(forName: suite)
    }
    #endif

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
