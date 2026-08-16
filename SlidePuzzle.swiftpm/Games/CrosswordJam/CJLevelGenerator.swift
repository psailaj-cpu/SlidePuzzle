import Foundation

/// Generates a Crossword Jam level for a given index: pick a base word, find all
/// dictionary words formable from its letters, and lay a subset into an
/// interlocking crossword grid. Deterministic per index (seeded), so levels are
/// stable across launches. Leftover formable words become bonus words.
enum CJLevelGenerator {

    static func generate(index: Int) -> CJLevel {
        let baseLen = baseLength(for: index)
        var rng = SeededRNG(seed: UInt64(bitPattern: Int64(index)) &* 0x9E3779B97F4A7C15 &+ 1)
        var bases = CJWordList.sorted.filter { $0.count == baseLen }
        bases.shuffle(using: &rng)
        let (maxWords, maxDim) = caps(baseLen)

        for base in bases {
            let subs = subwords(of: base)
            guard subs.count >= 6 else { continue }
            let pool = subs.sorted { $0.count != $1.count ? $0.count > $1.count : $0 < $1 }
            let (grid, order, placed) = layout(targets: pool, maxWords: maxWords, maxDim: maxDim)
            if placed.count >= 4 {
                return buildLevel(index: index, base: base, grid: grid, order: order,
                                  placed: placed, subs: subs, rng: &rng)
            }
        }

        // Fallback (practically never reached): use the first base as-is.
        let base = bases.first ?? "stone"
        let subs = subwords(of: base)
        let pool = subs.sorted { $0.count != $1.count ? $0.count > $1.count : $0 < $1 }
        let (grid, order, placed) = layout(targets: pool, maxWords: maxWords, maxDim: maxDim)
        return buildLevel(index: index, base: base, grid: grid, order: order,
                          placed: placed, subs: subs, rng: &rng)
    }

    // MARK: - Difficulty schedule

    static func baseLength(for index: Int) -> Int {
        switch index {
        case ..<9: return 5
        case ..<19: return 6
        default: return 7
        }
    }

    /// Suggested starting seconds on the countdown, scaled by difficulty. Longer
    /// base words pack in more target words, so they get a bigger clock. Each
    /// correct word then adds `CrosswordJamViewModel.timeBonusPerWord` seconds.
    static func suggestedSeconds(baseLength: Int) -> Int {
        switch baseLength {
        case ...5: return 90
        case 6: return 110
        default: return 130
        }
    }

    private static func caps(_ baseLen: Int) -> (maxWords: Int, maxDim: Int) {
        switch baseLen {
        case 5: return (6, 7)
        case 6: return (7, 8)
        default: return (8, 9)
        }
    }

    // MARK: - Sub-words

    private static func counts(_ s: String) -> [Character: Int] {
        var c: [Character: Int] = [:]
        for ch in s { c[ch, default: 0] += 1 }
        return c
    }

    private static func canForm(_ word: String, _ avail: [Character: Int]) -> Bool {
        var need: [Character: Int] = [:]
        for ch in word {
            need[ch, default: 0] += 1
            if need[ch]! > (avail[ch] ?? 0) { return false }
        }
        return true
    }

    /// All dictionary words (length 3…base) formable from the base's letters.
    static func subwords(of base: String) -> [String] {
        let avail = counts(base)
        let maxLen = base.count
        return CJWordList.sorted.filter { w in
            w.count >= 3 && w.count <= maxLen && canForm(w, avail)
        }
    }

    // MARK: - Greedy interlocking layout

    private static func layout(targets: [String], maxWords: Int, maxDim: Int)
        -> (grid: [CJPoint: Character], order: [CJPoint], placed: [CJPlacedWord]) {

        var grid: [CJPoint: Character] = [:]
        var order: [CJPoint] = []                 // insertion order → deterministic iteration
        var orients: [CJPoint: Set<Bool>] = [:]   // true = horizontal occupant
        var placed: [CJPlacedWord] = []
        var minR = 0, maxR = 0, minC = 0, maxC = 0

        func cells(_ chars: [Character], _ r: Int, _ c: Int, _ horiz: Bool) -> [CJPoint] {
            (0..<chars.count).map { i in
                horiz ? CJPoint(row: r, col: c + i) : CJPoint(row: r + i, col: c)
            }
        }
        func fits(_ cs: [CJPoint]) -> Bool {
            var loR = minR, hiR = maxR, loC = minC, hiC = maxC
            for p in cs {
                loR = min(loR, p.row); hiR = max(hiR, p.row)
                loC = min(loC, p.col); hiC = max(hiC, p.col)
            }
            return (hiR - loR + 1) <= maxDim && (hiC - loC + 1) <= maxDim
        }
        func tryPlace(_ chars: [Character], _ r: Int, _ c: Int, _ horiz: Bool) -> [CJPoint]? {
            let cs = cells(chars, r, c, horiz)
            var cross = 0
            for (i, p) in cs.enumerated() {
                if let existing = grid[p] {
                    if existing != chars[i] { return nil }
                    if orients[p]?.contains(horiz) == true { return nil }  // must cross perpendicular
                    cross += 1
                } else if horiz {
                    if grid[CJPoint(row: p.row - 1, col: p.col)] != nil
                        || grid[CJPoint(row: p.row + 1, col: p.col)] != nil { return nil }
                } else {
                    if grid[CJPoint(row: p.row, col: p.col - 1)] != nil
                        || grid[CJPoint(row: p.row, col: p.col + 1)] != nil { return nil }
                }
            }
            // Word ends must not butt against another tile.
            if horiz {
                if grid[CJPoint(row: r, col: c - 1)] != nil
                    || grid[CJPoint(row: r, col: c + chars.count)] != nil { return nil }
            } else {
                if grid[CJPoint(row: r - 1, col: c)] != nil
                    || grid[CJPoint(row: r + chars.count, col: c)] != nil { return nil }
            }
            if cross == 0 && !grid.isEmpty { return nil }   // must connect
            if !fits(cs) { return nil }
            return cs
        }
        func commit(_ word: String, _ chars: [Character], _ r: Int, _ c: Int, _ horiz: Bool, _ cs: [CJPoint]) {
            for (i, p) in cs.enumerated() {
                if grid[p] == nil { order.append(p) }
                grid[p] = chars[i]
                orients[p, default: []].insert(horiz)
                minR = min(minR, p.row); maxR = max(maxR, p.row)
                minC = min(minC, p.col); maxC = max(maxC, p.col)
            }
            placed.append(CJPlacedWord(word: word, row: r, col: c, horizontal: horiz))
        }

        for word in targets {
            if placed.count >= maxWords { break }
            let chars = Array(word)
            if placed.isEmpty {
                commit(word, chars, 0, 0, true, cells(chars, 0, 0, true))
                continue
            }
            var done = false
            for p in order {
                guard let ch = grid[p] else { continue }
                for i in 0..<chars.count where chars[i] == ch {
                    for horiz in [true, false] {
                        if orients[p]?.contains(horiz) == true { continue }
                        let sr = horiz ? p.row : p.row - i
                        let sc = horiz ? p.col - i : p.col
                        if let cs = tryPlace(chars, sr, sc, horiz) {
                            commit(word, chars, sr, sc, horiz, cs)
                            done = true
                            break
                        }
                    }
                    if done { break }
                }
                if done { break }
            }
        }
        return (grid, order, placed)
    }

    private static func buildLevel(index: Int, base: String, grid: [CJPoint: Character],
                                   order: [CJPoint], placed: [CJPlacedWord],
                                   subs: [String], rng: inout SeededRNG) -> CJLevel {
        let minR = order.map(\.row).min() ?? 0
        let minC = order.map(\.col).min() ?? 0
        let rows = (order.map(\.row).max() ?? 0) - minR + 1
        let cols = (order.map(\.col).max() ?? 0) - minC + 1

        var solution = Array(repeating: Array<Character?>(repeating: nil, count: max(cols, 1)),
                             count: max(rows, 1))
        for p in order {
            solution[p.row - minR][p.col - minC] = grid[p]
        }
        let normPlaced = placed.map {
            CJPlacedWord(word: $0.word, row: $0.row - minR, col: $0.col - minC, horizontal: $0.horizontal)
        }
        let placedWords = Set(normPlaced.map(\.word))
        let bonus = Set(subs.filter { !placedWords.contains($0) })
        var wheel = Array(base)
        wheel.shuffle(using: &rng)

        return CJLevel(index: index, base: base, wheelLetters: wheel,
                       rows: max(rows, 1), cols: max(cols, 1),
                       placed: normPlaced, bonus: bonus, solution: solution)
    }
}
