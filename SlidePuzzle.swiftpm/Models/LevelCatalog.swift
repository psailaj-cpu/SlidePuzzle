import Foundation

/// The curated Adventure campaign: 3 worlds of 6 levels, ramping difficulty by
/// world and alternating numbered / picture puzzles. Worlds are gated by a
/// cumulative-star requirement.
enum LevelCatalog {
    static let worlds = 3
    static let levelsPerWorld = 6

    static let all: [Level] = build()

    static func level(id: Int) -> Level? { all.first { $0.id == id } }
    static func levels(inWorld world: Int) -> [Level] { all.filter { $0.world == world } }
    static func next(after level: Level) -> Level? { all.first { $0.id == level.id + 1 } }

    /// Max stars a player could ever earn (used for banners/tests).
    static var maxStars: Int { all.count * 3 }

    private static func build() -> [Level] {
        let difficultyByWorld: [Difficulty] = [.easy, .medium, .hard]
        let starGateByWorld = [0, 8, 18]   // cumulative stars to unlock each world
        let arts = PuzzleArtwork.all

        var levels: [Level] = []
        var id = 1
        for world in 1...worlds {
            let difficulty = difficultyByWorld[world - 1]
            for indexInWorld in 1...levelsPerWorld {
                let isNumbers = (indexInWorld % 2 == 1)
                let mode: PuzzleMode = isNumbers
                    ? .numbers
                    : .image(arts[id % arts.count])
                levels.append(
                    Level(
                        id: id,
                        world: world,
                        indexInWorld: indexInWorld,
                        mode: mode,
                        difficulty: difficulty,
                        parMoves: Par.moves(for: difficulty),
                        parSeconds: Par.seconds(for: difficulty),
                        requiredStars: starGateByWorld[world - 1]
                    )
                )
                id += 1
            }
        }
        return levels
    }
}
