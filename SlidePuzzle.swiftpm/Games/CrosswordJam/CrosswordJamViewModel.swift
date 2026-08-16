import SwiftUI
import Observation

/// Drives one Crossword Jam level: tracks the letter selection being dragged,
/// classifies completed words (target / bonus / invalid), fills the grid, and
/// awards coins + fires audio/haptics.
@Observable
final class CrosswordJamViewModel {
    enum Status: Equatable { case playing, won, lost }
    enum Flash: Equatable { case target, bonus, duplicate, invalid, noCoins }

    /// Coins a single hint costs, and seconds added per correct target word.
    static let hintCost = 20
    static let timeBonusPerWord = 30

    let level: CJLevel

    private(set) var wheel: [Character]
    private(set) var selection: [Int] = []      // indices into `wheel`
    private(set) var foundTargets: Set<String> = []
    private(set) var foundBonus: Set<String> = []
    private(set) var hintedCells: Set<CJPoint> = []
    private(set) var status: Status = .playing
    private(set) var timeRemaining: Int
    /// Last word outcome + text, for the banner/toast (bumped id to retrigger).
    private(set) var flash: (kind: Flash, text: String, id: Int)?

    @ObservationIgnored private var flashCounter = 0
    @ObservationIgnored private var timer: Timer?
    @ObservationIgnored private let progress: CJProgressStore
    @ObservationIgnored private let audio: AudioEngine
    @ObservationIgnored private let haptics: Haptics

    init(level: CJLevel,
         progress: CJProgressStore = .shared,
         audio: AudioEngine = .shared,
         haptics: Haptics = .shared) {
        self.level = level
        self.wheel = level.wheelLetters
        self.progress = progress
        self.audio = audio
        self.haptics = haptics
        self.foundBonus = progress.foundBonus(level.index)
        self.timeRemaining = CJLevelGenerator.suggestedSeconds(baseLength: level.base.count)
    }

    var currentWord: String { String(selection.map { wheel[$0] }) }
    var targetWords: Set<String> { level.targetWords }
    var foundTargetCount: Int { foundTargets.count }
    var totalTargetCount: Int { level.placed.count }

    // MARK: Selection (driven by the wheel drag)

    func beginSelection(at index: Int) {
        selection = [index]
        haptics.tap()
    }

    func extendSelection(to index: Int) {
        // Drag back over the previous letter to deselect the last.
        if selection.count >= 2, selection[selection.count - 2] == index {
            selection.removeLast()
            haptics.tap()
            return
        }
        guard !selection.contains(index) else { return }
        selection.append(index)
        haptics.tap()
    }

    func endSelection() {
        let word = currentWord.lowercased()
        selection = []
        guard word.count >= 3 else { setFlash(.invalid, ""); return }

        if targetWords.contains(word) {
            guard !foundTargets.contains(word) else { setFlash(.duplicate, word); return }
            foundTargets.insert(word)
            setFlash(.target, word)
            audio.play(.correct)
            haptics.success()
            if foundTargets == targetWords {
                finish()
            } else {
                // Reward: each new target word extends the clock.
                timeRemaining += Self.timeBonusPerWord
            }
        } else if level.bonus.contains(word) {
            guard !foundBonus.contains(word) else { setFlash(.duplicate, word); audio.play(.illegal); return }
            foundBonus.insert(word)
            progress.recordBonus(level: level.index, word: word)
            setFlash(.bonus, word)
            audio.play(.bonus)
            haptics.impact()
        } else {
            setFlash(.invalid, word)
            audio.play(.illegal)
            haptics.error()
        }
    }

    func shuffleWheel() {
        wheel.shuffle()
        selection = []
        haptics.tap()
        audio.play(.tap)
    }

    /// Spend coins to reveal one letter of the first unfound target word.
    func hint() {
        guard status == .playing else { return }
        guard let cell = nextHintCell() else { return }
        guard progress.spendCoins(Self.hintCost) else {
            setFlash(.noCoins, "")
            audio.play(.illegal)
            return
        }
        hintedCells.insert(cell)
        audio.play(.unlock)
        haptics.impact()
    }

    /// First still-hidden cell of the first not-yet-completed target word.
    private func nextHintCell() -> CJPoint? {
        for placed in level.placed where !foundTargets.contains(placed.word) {
            if let cell = placed.cells.first(where: { !isRevealed(row: $0.row, col: $0.col) }) {
                return cell
            }
        }
        return nil
    }

    // MARK: Timer

    func start() {
        guard status == .playing, timer == nil else { return }
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self else { return }
            guard self.status == .playing else { self.stop(); return }
            if self.timeRemaining > 0 {
                self.timeRemaining -= 1
            }
            if self.timeRemaining <= 0 {
                self.timeRemaining = 0
                self.timeUp()
            }
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    private func timeUp() {
        stop()
        status = .lost
        audio.play(.illegal)
        haptics.error()
    }

    // MARK: Grid queries

    func isRevealed(row: Int, col: Int) -> Bool {
        if hintedCells.contains(CJPoint(row: row, col: col)) { return true }
        for placed in level.placed where foundTargets.contains(placed.word) {
            if placed.cells.contains(where: { $0.row == row && $0.col == col }) { return true }
        }
        return false
    }

    func letter(row: Int, col: Int) -> Character? { level.solution[row][col] }

    // MARK: Private

    private func setFlash(_ kind: Flash, _ text: String) {
        flashCounter += 1
        flash = (kind, text.uppercased(), flashCounter)
    }

    private func finish() {
        stop()
        status = .won
        progress.complete(level: level.index)
        audio.play(.win)
        haptics.success()
    }

    deinit { timer?.invalidate() }
}
