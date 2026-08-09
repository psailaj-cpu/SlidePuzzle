import SwiftUI
import Observation

/// The observable game engine driving a single play session: it owns the
/// board, the move counter, the elapsed-time clock, and win detection, and
/// persists best scores when a game is solved.
@Observable
final class GameViewModel {
    enum Status: Equatable {
        case idle      // shuffled, waiting for the first move
        case playing   // clock running
        case won
    }

    let mode: PuzzleMode
    let difficulty: Difficulty

    private(set) var board: Board
    private(set) var moveCount = 0
    private(set) var elapsedSeconds = 0
    private(set) var status: Status = .idle
    /// Which records the just-finished game beat (only meaningful once `.won`).
    private(set) var recordsBroken: (moves: Bool, time: Bool) = (false, false)

    @ObservationIgnored private var timer: Timer?
    @ObservationIgnored private let scoreStore: ScoreStore

    init(mode: PuzzleMode, difficulty: Difficulty, scoreStore: ScoreStore = .shared) {
        self.mode = mode
        self.difficulty = difficulty
        self.scoreStore = scoreStore
        self.board = ShuffleGenerator.makeShuffledBoard(size: difficulty.size)
    }

    /// The stored best score for this mode + difficulty, if any.
    var bestScore: BestScore? {
        scoreStore.bestScore(mode: mode, difficulty: difficulty)
    }

    var formattedElapsed: String { elapsedSeconds.asClock }

    /// Attempts to slide the tile at `index`.
    /// - Returns: `true` only when a tile actually moved, so the view can fire
    ///   haptics and animate exclusively on real moves.
    @discardableResult
    func tapTile(at index: Int) -> Bool {
        guard status != .won, board.move(at: index) else { return false }
        if status == .idle {
            status = .playing
            startTimer()
        }
        moveCount += 1
        if board.isSolved { finish() }
        return true
    }

    /// Re-shuffles into a brand new game at the same mode + difficulty.
    func restart() {
        stopTimer()
        board = ShuffleGenerator.makeShuffledBoard(size: difficulty.size)
        moveCount = 0
        elapsedSeconds = 0
        recordsBroken = (false, false)
        status = .idle
    }

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self, self.status == .playing else { return }
            self.elapsedSeconds += 1
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func finish() {
        stopTimer()
        status = .won
        recordsBroken = scoreStore.record(
            mode: mode,
            difficulty: difficulty,
            moves: moveCount,
            seconds: elapsedSeconds
        )
    }

    deinit { timer?.invalidate() }
}
