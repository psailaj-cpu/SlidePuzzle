# Arcade — Game Ideas & Roadmap

Candidate games to add to the hub, chosen to fit this project's constraints:

- **Asset-free & generatable** — content is embedded/generated in code (like the
  slide shuffle and the Crossword Jam word list), no bundled art/audio.
- **Grid / tile / word based** — reuses `Theme` (chunky tiles, gold/navy palette,
  hard shadows), `AnimatedBackground`, `ConfettiView`, `AudioEngine`, `Haptics`,
  `StatPill`, `ArcadeButtonStyle`, and the hub navigation.
- **Short sessions**, one-hand phone play, adaptive to iPad.

Effort key: **S** ≈ a day, **M** ≈ a few days, **L** ≈ a week+.
Each game slots into `Games/<Name>/` with its own `@Observable` view-model +
`ProgressStore`, mirroring `Games/CrosswordJam/`.

---

## Tier 1 — best fits, build next

### 2048  · **S** · number-merge
Slide tiles; equal numbers merge, a new tile spawns each move; reach 2048.
- **Fit:** perfect — it's literally a tile-slide game, so it reuses `BoardView`/
  `TileView` styling and the slide animation almost directly. Self-generating
  (random spawns), trivial rules, endless.
- **Content:** none — pure logic. Best-score persistence.

### Word Search  · **S** · word
Find themed words hidden in a letter grid (any direction); drag to select.
- **Fit:** reuses the Crossword Jam word list + the wheel's drag-to-select idea on
  a grid. Generator places words in a grid and fills the rest randomly.
- **Content:** embedded word list (already have it), optional theme groups.

### Guess the Word (Wordle-style)  · **S–M** · word
Guess a hidden 5-letter word in 6 tries; per-letter color feedback.
- **Fit:** hugely popular, generatable from the word list; introduces a reusable
  on-screen **keyboard** component (also needed for the future classic crossword).
- **Content:** the embedded word list (answers = common 5-letter words).

### Memory Match  · **S** · matching
Flip chunky tiles to find matching pairs; fewest moves / fastest time.
- **Fit:** trivial, reuses the hue palette + tiles + flip animation + audio.
- **Content:** none — pairs of colors/SF-Symbols from `Theme.tileHues`.

### Sudoku  · **M** · logic
Fill a 9×9 grid so each row/col/box has 1–9.
- **Fit:** classic, grid-based, reuses the keyboard/number-pad + chunky cells.
- **Content:** a generator that digs holes from a solved board while keeping a
  **unique solution** (backtracking solver) — well-trodden algorithm, seedable.

---

## Tier 2 — great, more effort

### Nonograms / Picross  · **M–L** · logic
Reveal a hidden pixel picture from row/column number clues.
- **Fit:** very satisfying; generate clues from a small embedded pixel-art bitmap
  (or a procedurally drawn shape). Chunky filled/blocked cells.
- **Content:** tiny embedded bitmaps or generated shapes.

### Blockudoku  · **M** · placement
Drag block shapes onto a 9×9 grid; clear full rows/cols/boxes; play until stuck.
- **Fit:** self-generating (random block bag), endless, addictive; reuses tiles.
- **Content:** none.

### Flow / Connect  · **M–L** · pathfinding
Connect matching colored dots with pipes that fill the whole grid.
- **Fit:** colorful, grid-based. The **generation** (puzzles with a unique full
  cover) is the hard part — needs a solver-backed generator.

### Match-3 (Bejeweled-style)  · **L** · matching
Swap adjacent gems to line up 3+, cascade, score against a move/time limit.
- **Fit:** arcade staple; reuses tiles/haptics. Cascades + match detection add
  complexity, but content is fully generated.

---

## Quick wins — tiny, high polish-per-effort

- **Lights Out** · **S** — toggle a cell (and neighbors) to turn the whole grid
  off; generate by random toggles (always solvable), like the slide shuffle trick.
- **Simon** · **S** — repeat a growing color+sound sequence; showcases the audio
  engine; endless.
- **Anagram / Word Scramble** · **S** — unscramble letters into a word; straight
  from the word list.
- **Hangman** · **S** — guess letters before the figure completes; word list +
  the shared keyboard.
- **Word Ladder** · **S–M** — change one letter at a time to reach a target word;
  validate each step against the dictionary; generate solvable pairs via BFS.

---

## Suggested next build order

1. **2048** — fastest win, reuses the most existing slide code.
2. **Word Search** — reuses the word list + drag-select; easy content.
3. **Guess the Word** — builds the shared **keyboard** we'll reuse for Sudoku and
   the classic crossword.
4. **Sudoku** — flagship logic game once the keyboard exists.
5. Then pick from Tier 2 / quick wins by appetite.

Also still on the backlog (from earlier): the **classic clued crossword** (authored
grids + clues) and a cross-game **adventure/world map** tying games together.
