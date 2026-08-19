import Foundation

/// Pure mapping between an adventure *stage* and the concrete game it launches,
/// plus the catalog of "Arcade Town" build tasks. Stages alternate games:
/// odd stages are Slide Puzzle, even stages are Crossword Jam.
enum AdventureModels {

    /// Odd stages (1, 3, 5, …) are slide puzzles; even stages are Crossword Jam.
    static func stageIsSlide(_ stage: Int) -> Bool { stage % 2 == 1 }

    /// A bespoke Quick-Play slide config for a slide stage. `level == nil`, so it
    /// bypasses `ProgressStore`'s star-gating/recording — the adventure tracks its
    /// own progress. Difficulty and mode ramp with the slide ordinal.
    static func slideConfig(for stage: Int) -> GameConfig {
        let ordinal = (stage + 1) / 2          // 1, 2, 3, … for stages 1, 3, 5, …
        let difficulty: Difficulty = ordinal <= 2 ? .easy : (ordinal <= 4 ? .medium : .hard)
        if ordinal % 2 == 1 {
            return GameConfig(mode: .numbers, difficulty: difficulty)
        } else {
            let art = PuzzleArtwork.all[(ordinal - 1) % PuzzleArtwork.all.count]
            return GameConfig(mode: .image(art), difficulty: difficulty)
        }
    }

    /// The Crossword Jam level index for an even stage (2 → 1, 4 → 2, …). Always ≥ 1.
    static func crosswordIndex(for stage: Int) -> Int { max(1, stage / 2) }
}

/// The "Arcade Town" scene: an ordered list of props the player rebuilds, one per
/// star spent. Purely descriptive — `ArcadeTownView` draws each prop.
enum ArcadeTown {
    struct TownTask: Hashable {
        let title: String
        let symbol: String   // SF Symbol for the HUD checklist
    }

    /// Build order matches how `ArcadeTownView` reveals the props.
    static let tasks: [TownTask] = [
        TownTask(title: "Light the moon",   symbol: "moon.stars.fill"),
        TownTask(title: "Arcade cabinet",   symbol: "gamecontroller.fill"),
        TownTask(title: "Neon marquee",     symbol: "sparkles"),
        TownTask(title: "Second cabinet",   symbol: "gamecontroller.fill"),
        TownTask(title: "Street lamp",      symbol: "lamp.floor.fill"),
        TownTask(title: "Town bench",       symbol: "chair.lounge.fill"),
        TownTask(title: "Fountain",         symbol: "drop.fill"),
        TownTask(title: "Party bunting",    symbol: "flag.2.crossed.fill")
    ]

    static var taskCount: Int { tasks.count }
}
