import Foundation

/// The player's best result for a given mode + difficulty: fewest moves and
/// fastest time are tracked independently, so improving either sets a record.
struct BestScore: Codable, Equatable {
    var fewestMoves: Int
    var fastestSeconds: Int

    /// Returns an updated best after finishing a game, plus flags indicating
    /// which records (if any) were beaten.
    func merging(moves: Int, seconds: Int) -> (score: BestScore, brokeMoves: Bool, brokeTime: Bool) {
        let brokeMoves = moves < fewestMoves
        let brokeTime = seconds < fastestSeconds
        return (
            BestScore(fewestMoves: min(fewestMoves, moves),
                      fastestSeconds: min(fastestSeconds, seconds)),
            brokeMoves,
            brokeTime
        )
    }
}
