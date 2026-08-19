import SwiftUI

@main
struct SlidePuzzleApp: App {
    init() {
        // Runs core-logic assertions once at launch in DEBUG builds. Watch the
        // console for the "[SelfCheck]" summary.
        SelfCheck.run()
        // Spin up the audio graph and start music (respecting the user's settings).
        AudioEngine.shared.start()
    }

    var body: some Scene {
        WindowGroup {
            AdventureHomeView()
                .environment(ScoreStore.shared)
                .environment(ProgressStore.shared)
                .environment(CJProgressStore.shared)
                .environment(AdventureStore.shared)
        }
    }
}
