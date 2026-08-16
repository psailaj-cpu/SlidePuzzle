import Foundation

/// A tiny deterministic RNG (SplitMix64) so a given level index always generates
/// the same puzzle — stable progress and replays. Conforms to
/// `RandomNumberGenerator`, so `Array.shuffled(using:)` / `randomElement(using:)`
/// work with it.
struct SeededRNG: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) { state = seed &+ 0x9E3779B97F4A7C15 }

    mutating func next() -> UInt64 {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}
