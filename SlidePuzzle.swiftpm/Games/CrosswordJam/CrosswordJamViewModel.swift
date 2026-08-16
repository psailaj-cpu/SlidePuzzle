import SwiftUI
import Observation

/// Drives one Crossword Jam level: tracks the letter selection being dragged,
/// classifies completed words (target / bonus / invalid), fills the grid, and
/// awards coins + fires audio/haptics.
@Observable
final class CrosswordJamViewModel {
    enum Status: Equatable { case playing, won }
    enum Flash: Equatable { case target, bonus, duplicate, invalid }

    let level: CJLevel

    private(set) var wheel: [Character]
    private(set) var selection: [Int] = []      // indices into `wheel`
    private(set) var foundTargets: Set<String> = []
    private(set) var foundBonus: Set<String> = []
    private(set) var status: Status = .playing
    /// Last word outcome + text, for the banner/toast (bumped id to retrigger).
    private(set) var flash: (kind: Flash, text: String, id: Int)?

    @ObservationIgnored private var flashCounter = 0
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
            if foundTargets == targetWords { finish() }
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

    // MARK: Grid queries

    func isRevealed(row: Int, col: Int) -> Bool {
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
        status = .won
        progress.complete(level: level.index)
        audio.play(.win)
        haptics.success()
    }
}
