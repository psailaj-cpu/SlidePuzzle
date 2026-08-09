# Slide Puzzle

A native **SwiftUI** sliding-puzzle game for **iPhone and iPad**, packaged as a
**Swift Playgrounds App Playground** so you can build and run it **directly on an
iPad — no Mac and no Xcode required**.

- **Two modes:** classic numbered 15-puzzle, and picture puzzles.
- **Three sizes:** 3×3 (Easy), 4×4 (Medium), 5×5 (Hard).
- Move counter, live timer, per-mode/-difficulty best scores, haptics, spring-animated slides, and a win celebration.
- **Solvable by construction** — every shuffle is reachable by legal moves, so no puzzle is ever impossible.
- **No binary assets** — puzzle artwork is generated procedurally at runtime, so the whole app is plain Swift source.

---

## Build & run on iPad (no Mac)

1. **Install** the free **Swift Playgrounds** app from the App Store on your iPad.
2. **Get the project onto the iPad.** Any of:
   - **Working Copy** (a Git client for iPad): clone this repository.
   - Or download the repo as a ZIP, unzip in the **Files** app / **iCloud Drive**.
3. **Open** the `SlidePuzzle.swiftpm` folder in **Swift Playgrounds**.
4. Tap **▶ Run**. It builds and launches on the iPad. Edit and re-run live.

Later, you can submit to the App Store straight from Swift Playgrounds (**Upload to App Store Connect**) — still no Mac needed (requires an Apple Developer Program membership).

## Testing on iPhone

Swift Playgrounds runs on iPad/Mac, not iPhone, so you can't build on the phone —
but the app is universal, so the iPhone layout is still easy to check:

- **Free & instant:** on the iPad, put the running app into **Split View / Slide
  Over** to force a compact (iPhone-like) width. This exercises the exact same
  adaptive layout the iPhone uses.
- **On a physical iPhone:** upload from Swift Playgrounds to **App Store Connect**,
  then install **TestFlight** on the iPhone and run the real build. Requires the
  **Apple Developer Program (~$99/yr)**. No Mac needed at any step.

---

## Verifying the logic on-device

Swift Playgrounds doesn't run XCTest, so the core rules are checked by
`SelfCheck`, which runs automatically at launch in DEBUG builds. Watch the
console for a line like:

```
[SelfCheck] ✅ all logic checks passed
```

It verifies move legality, win detection, and that 1,000 shuffles per size are
all valid permutations, never pre-solved, and **provably solvable** (via an
independent inversion-parity test).

---

## Project structure

```
SlidePuzzle.swiftpm/
├── Package.swift              # App Playground manifest (iOS 17, iPhone + iPad)
├── App/SlidePuzzleApp.swift   # @main entry; runs SelfCheck at launch
├── Models/                    # Pure logic — no UIKit
│   ├── Board.swift            #   tiles, blank, move legality, isSolved
│   ├── Difficulty.swift       #   3×3 / 4×4 / 5×5
│   ├── PuzzleMode.swift       #   .numbers / .image(artwork)
│   ├── PuzzleArtwork.swift    #   procedural artwork descriptions
│   ├── BestScore.swift        #   fewest moves + fastest time
│   └── GameConfig.swift       #   navigation payload
├── Engine/
│   ├── ShuffleGenerator.swift #   solvable shuffle via random legal moves
│   ├── GameViewModel.swift    #   @Observable: board + timer + win/persist
│   └── SelfCheck.swift        #   DEBUG on-device correctness checks
├── Services/
│   ├── ScoreStore.swift       #   best scores in UserDefaults
│   ├── ImageSlicer.swift      #   center-crop + slice a UIImage into tiles
│   └── PuzzleImageFactory.swift #  render gradient artwork procedurally
├── Support/                   # small extensions (hex colors, time formatting)
└── Views/                     # HomeView, GameView, BoardView, TileView, WinOverlay
```

The game logic in `Models/` and `Engine/ShuffleGenerator.swift` imports no UIKit,
so it stays independently testable.

## Using real photos later

Picture mode currently uses procedurally generated gradient artwork so the repo
stays asset-free. To use real images, add them to an asset catalog (or the photo
library) and hand a `UIImage` to `ImageSlicer.slice(_:into:)` — everything
downstream already works with any `UIImage`.
