import Foundation

/// Turns a finished game into a 0–3 star rating and a point score. Star count is
/// monotonic in moves (fewer moves never lowers the rating), which `SelfCheck`
/// asserts.
enum StarRating {
    /// - Returns: 1–3 stars (a solved level always earns at least 1).
    static func stars(moves: Int, seconds: Int, parMoves: Int, parSeconds: Int) -> Int {
        let base: Int
        if moves <= parMoves {
            base = 3
        } else if moves <= Int(Double(parMoves) * 1.4) {
            base = 2
        } else {
            base = 1
        }
        // A very slow solve caps a 3-star at 2 stars.
        if base == 3 && seconds > Int(Double(parSeconds) * 1.5) {
            return 2
        }
        return base
    }

    static func score(moves: Int, seconds: Int, parMoves: Int, parSeconds: Int, stars: Int) -> Int {
        let base = stars * 1_000
        let moveBonus = max(0, parMoves - moves) * 10
        let timeBonus = max(0, parSeconds - seconds) * 5
        return base + moveBonus + timeBonus
    }
}
