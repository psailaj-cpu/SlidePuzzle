import SwiftUI

@main
struct SlidePuzzleApp: App {
    init() {
        // Runs core-logic assertions once at launch in DEBUG builds. Watch the
        // console for the "[SelfCheck]" summary — this is how correctness is
        // verified on iPad, where XCTest is unavailable.
        SelfCheck.run()
    }

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environment(ScoreStore.shared)
        }
    }
}
