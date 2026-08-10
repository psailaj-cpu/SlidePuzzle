import SwiftUI
import Observation

/// The observable game engine driving a single play session: it owns the board,
/// the move counter, the timer, win detection, audio/haptic feedback, and score
/// persistence (Adventure levels → `ProgressStore`; Quick Play → `ScoreStore`).
@Observable
final class GameViewModel {
    enum Status: Equatable {
        case idle      // shuffled, waiting for the first move
        case playing   // clock running
        case won
    }

    let mode: PuzzleMode
    let difficulty: Difficulty
    let level: Level?

    private(set) var board: Board
    private(set) var moveCount = 0
    private(set) var elapsedSeconds = 0
    private(set) var status: Status = .idle

    /// Quick Play only: which best-score records the game beat.
    private(set) var recordsBroken: (moves: Bool, time: Bool) = (false, false)
    /// Adventure only: stars/score/unlock outcome (set once `.won`).
    private(set) var result: LevelResult?

    @ObservationIgnored private var timer: Timer?
    @ObservationIgnored private let scoreStore: ScoreStore
    @ObservationIgnored private let progressStore: ProgressStore
    @ObservationIgnored private let audio: AudioEngine
    @ObservationIgnored private let haptics: Haptics

    init(config: GameConfig,
         scoreStore: ScoreStore = .shared,
         progressStore: ProgressStore = .shared,
         audio: AudioEngine = .shared,
         haptics: Haptics = .shared) {
        self.mode = config.mode
        self.difficulty = config.difficulty
        self.level = config.level
        self.scoreStore = scoreStore
        self.progressStore = progressStore
        self.audio = audio
        self.haptics = haptics
        self.board = ShuffleGenerator.makeShuffledBoard(size: config.difficulty.size)
    }

    var bestScore: BestScore? { scoreStore.bestScore(mode: mode, difficulty: difficulty) }
    var formattedElapsed: String { elapsedSeconds.asClock }
    var isAdventure: Bool { level != nil }
    var parMoves: Int? { level?.parMoves }

    /// Attempts to slide the tile at `index`.
    /// - Returns: `true` only when a tile actually moved.
    @discardableResult
    func tapTile(at index: Int) -> Bool {
        guard status != .won else { return false }
        guard board.move(at: index) else {
            if status == .playing { audio.play(.illegal) }
            return false
        }
        if status == .idle {
            status = .playing
            startTimer()
        }
        moveCount += 1
        audio.play(.slide)
        haptics.impact()
        if board.isSolved { finish() }
        return true
    }

    /// Re-shuffles into a fresh game at the same mode/difficulty/level.
    func restart() {
        stopTimer()
        board = ShuffleGenerator.makeShuffledBoard(size: difficulty.size)
        moveCount = 0
        elapsedSeconds = 0
        recordsBroken = (false, false)
        result = nil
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
        if let level {
            result = progressStore.record(level: level, moves: moveCount, seconds: elapsedSeconds)
        } else {
            recordsBroken = scoreStore.record(
                mode: mode, difficulty: difficulty,
                moves: moveCount, seconds: elapsedSeconds
            )
        }
        audio.play(.win)
        haptics.success()
    }

    deinit { timer?.invalidate() }
}
