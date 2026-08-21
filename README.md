# Arcade (Slide Puzzle + Crossword Jam)

A native **SwiftUI** puzzle **arcade** for **iPhone and iPad** — a single
**Adventure** world where every stage is a *different* game, packaged as a **Swift
Playgrounds App Playground** so you can build and run it **directly on an iPad — no
Mac and no Xcode required**.

## Adventure — the world

The app opens on **Arcade Town**, a scene you rebuild piece by piece (Gardenscapes
style). Tap **Play** to take on the next **stage**; stages **alternate games** —
odd stages are Slide Puzzle, even stages are Crossword Jam. Clearing a stage earns
a **star**; back in town the next broken prop glows, and you **tap to spend** the
star and watch it get fixed (moon, arcade cabinets, a neon marquee, a street lamp,
a fountain, bunting…). The whole scene is drawn from SwiftUI shapes — no art files.
Prefer to just play one game? **Free Play** opens either game standalone.

## Games

- **Slide Puzzle** — numbered + picture sliding puzzles with an Adventure campaign
  and Quick Play.
- **Crossword Jam** — a word-connect game: swipe letters in a wheel to form words
  that fill an interlocking mini-crossword; bonus words earn coins. Beat the
  **countdown** — each correct word adds 30 seconds — or spend coins on a **Hint**
  to reveal a letter. Levels are **auto-generated** from an embedded word list, so
  there's a near-endless supply.
- **Crossword** — classic clued crossword: *coming soon*.

## Features

- **Adventure campaign** (Slide Puzzle) — 18 levels across 3 worlds, with **star
  ratings** (1–3 per solve), a **points score**, sequential unlocks, and
  **star-gated worlds**.
- **Quick Play** — free choice of mode, artwork, and grid size, with best scores.
- **Two puzzle types:** classic numbered 15-puzzle and picture puzzles.
- **Three sizes:** 3×3 (Easy), 4×4 (Medium), 5×5 (Hard).
- **Light neubrutalist look** — a design imported from Claude Design (`Arcade
  Puzzle Screens`): off-white "paper", near-black ink outlines, **square corners**,
  hard **downward** offset shadows, a heavy grotesque display face (Archivo,
  approximated with the system font — the app stays asset-free), red as the lead
  accent, hue-cycled tiles, springy slides, and a full-bleed red results screen.
- **Audio** — procedural chiptune sound effects and a background music loop, with
  a **Settings** screen (music / SFX / haptics toggles + volume). Drop in your own
  music track anytime (see below).
- **Solvable by construction** — every shuffle is reachable by legal moves, so no
  puzzle is ever impossible.
- **Asset-free** — all art and audio are generated in code, so the whole app is
  plain Swift source that runs instantly.

---

## Build & run on iPad (no Mac)

1. **Install** the free **Swift Playgrounds** app from the App Store on your iPad.
2. **Get the project onto the iPad** (either):
   - **Working Copy** (a Git client for iPad): clone this repository.
   - Or download the repo as a ZIP and unzip it in the **Files** app / **iCloud Drive**.
3. **Open** the `SlidePuzzle.swiftpm` folder in **Swift Playgrounds**.
4. Tap **▶ Run**. It builds and launches on the iPad. Edit and re-run live.

## Testing on iPhone

Swift Playgrounds runs on iPad/Mac, not iPhone, but the app is universal:
- **Free & instant:** on the iPad, put the running app into **Split View / Slide
  Over** to force a compact (iPhone-like) width — the same adaptive layout the
  iPhone uses.
- **On a physical iPhone:** upload from Swift Playgrounds to **App Store Connect**,
  then install **TestFlight** on the iPhone. Requires the **Apple Developer
  Program (~$99/yr)**. No Mac needed at any step.

---

## Adding your own music track (optional)

Music is procedural by default. To use a real looping track instead, add an audio
file named **`theme`** (`.m4a`, `.mp3`, `.wav`, or `.caf`) to the app bundle —
in Swift Playgrounds, drag it into the project. `AudioEngine` prefers a bundled
`theme.*` file and loops it; if none is present it falls back to the generated
chiptune loop. Everything downstream (SFX, settings, volume) already works with
either source.

Audio uses the `.playback` session category, so it's audible even when the ring/
silent switch is on. Turn any of music / SFX / haptics off in **Settings**.

---

## Verifying the logic on-device

Swift Playgrounds doesn't run XCTest, so the core rules are checked by
`SelfCheck`, which runs automatically at launch in DEBUG builds. Watch the
console for:

```
[SelfCheck] ✅ all logic checks passed
```

It verifies move legality, win detection, that 1,000 shuffles per size are all
valid, unsolved, and **provably solvable** (independent inversion-parity test),
and the progression rules — star ratings are monotonic, the level catalog is
well-formed, and unlock/gating behaves.

---

## Project structure

```
SlidePuzzle.swiftpm/
├── Package.swift              # App Playground manifest (iOS 17, iPhone + iPad)
├── App/SlidePuzzleApp.swift   # @main; root AdventureHomeView; runs SelfCheck + starts audio
├── Games/Adventure/           # The world: alternating-game stages + Arcade Town
│   ├── AdventureModels.swift  #   stage→game mapping + town task catalog
│   ├── AdventureStore.swift   #   journey progress: cleared stages, stars, town
│   ├── ArcadeTownView.swift   #   the procedural rebuildable scene
│   ├── AdventureStageView.swift · AdventureHomeView.swift
├── Games/CrosswordJam/        # Word-connect game
│   ├── CJWordList.swift       #   embedded curated dictionary
│   ├── SeededRNG.swift · CJModels.swift
│   ├── CJLevelGenerator.swift #   seeded generator + interlocking layout
│   ├── CrosswordJamViewModel.swift · CJProgressStore.swift
│   └── CJGridView · CJLetterWheel · CrosswordJamGameView · CrosswordJamHomeView
├── Models/                    # Slide-puzzle pure logic — no UIKit
│   ├── Board.swift            #   tiles, blank, move legality, isSolved
│   ├── Difficulty.swift · PuzzleMode.swift · PuzzleArtwork.swift
│   ├── Level.swift · LevelCatalog.swift · StarRating.swift · LevelResult.swift
│   ├── BestScore.swift · GameConfig.swift
├── Engine/
│   ├── ShuffleGenerator.swift #   solvable shuffle via random legal moves
│   ├── GameViewModel.swift    #   @Observable: board, timer, audio/haptics, win
│   └── SelfCheck.swift        #   DEBUG on-device correctness checks
├── Services/
│   ├── ScoreStore.swift · ProgressStore.swift   # persistence (UserDefaults)
│   ├── ImageSlicer.swift · PuzzleImageFactory.swift
│   ├── AudioEngine.swift · SoundSynth.swift      # procedural audio
│   ├── Settings.swift · Haptics.swift
├── Support/                   # Theme tokens, hex colors, time formatting
└── Views/
    ├── GameHubView.swift · SlidePuzzleHomeView.swift · LevelSelectView.swift · LevelNodeView.swift
    ├── QuickPlayView.swift · GameView.swift · BoardView.swift · TileView.swift
    ├── WinOverlay.swift · SettingsView.swift
    └── AnimatedBackground.swift · ConfettiView.swift · StarRatingView.swift
        · ArcadeButtonStyle.swift · ArcadeControls.swift · ScreenChrome.swift
        · StatPill.swift
```

The look follows a design imported from Claude Design (the `Theme.swift` tokens +
the `.chunky()` modifier drive the whole chunky-arcade skin).

Game logic in `Models/` and `Engine/ShuffleGenerator.swift` imports no UIKit, so
it stays independently testable.

## Using real photos later

Picture mode uses procedurally generated artwork. To use real images, add them to
the bundle and hand a `UIImage` to `ImageSlicer.slice(_:into:)` — everything
downstream already works with any `UIImage`.
