import SwiftUI

/// Navigation payloads pushed onto the root stack from the Adventure home screen.
struct AdventureStageRoute: Hashable { let stage: Int }
struct FreePlayRoute: Hashable {}

/// Hosts the game for a single adventure stage and reports the win back to the
/// `AdventureStore`. Odd stages are Slide Puzzle, even stages are Crossword Jam.
/// The hosted games use `@Environment(\.dismiss)`, so their win overlay's
/// back/map button pops here → back to the town scene.
struct AdventureStageView: View {
    @Environment(AdventureStore.self) private var adventure
    let stage: Int

    var body: some View {
        if AdventureModels.stageIsSlide(stage) {
            GameView(config: AdventureModels.slideConfig(for: stage),
                     onWin: { adventure.clearStage(stage) })
        } else {
            CrosswordJamGameView(index: AdventureModels.crosswordIndex(for: stage),
                                 advanceInGame: false,
                                 onWin: { adventure.clearStage(stage) })
        }
    }
}
