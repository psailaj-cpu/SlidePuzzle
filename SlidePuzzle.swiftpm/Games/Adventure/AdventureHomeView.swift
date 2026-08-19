import SwiftUI

/// The app's root screen: the Arcade Town scene the player rebuilds. Owns the
/// single NavigationStack, the dark color scheme, and the Settings sheet. A big
/// Play button launches the next stage (alternating Slide Puzzle / Crossword Jam);
/// clearing a stage earns a star to spend on the town.
struct AdventureHomeView: View {
    @Environment(AdventureStore.self) private var adventure

    @State private var showSettings = false
    @State private var burstID: Int?

    var body: some View {
        NavigationStack {
            ZStack {
                AnimatedBackground()

                VStack(spacing: 14) {
                    topBar
                    hud
                    ArcadeTownView(completed: adventure.completedTasks,
                                   canFix: canFix,
                                   onFix: fixTapped)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    footer
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 14)
                .frame(maxWidth: 620)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                if let burstID {
                    ConfettiView().id(burstID).allowsHitTesting(false).ignoresSafeArea()
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: AdventureStageRoute.self) { AdventureStageView(stage: $0.stage) }
            .navigationDestination(for: FreePlayRoute.self) { _ in GameHubView() }
            .sheet(isPresented: $showSettings) { SettingsView() }
        }
        .preferredColorScheme(.dark)
    }

    private var canFix: Bool { adventure.stars > 0 && adventure.nextTaskIndex != nil }

    // MARK: Sections

    private var topBar: some View {
        ZStack {
            VStack(spacing: 2) {
                Text("ARCADE TOWN")
                    .font(Theme.display(24)).foregroundStyle(Theme.gold).tracking(2).hardTextShadow(2)
                Text(hintText)
                    .font(Theme.label(11, .heavy)).foregroundStyle(Theme.textSecondary).tracking(2)
            }
            HStack { Spacer(); gearButton }
        }
    }

    private var hud: some View {
        HStack(spacing: 10) {
            StatPill(dot: Theme.gold, label: "Stars", value: "\(adventure.stars)", compact: true)
            StatPill(dot: Theme.green, label: "Town",
                     value: "\(adventure.completedTasks)/\(ArcadeTown.taskCount)", compact: true)
        }
    }

    private var footer: some View {
        VStack(spacing: 12) {
            NavigationLink(value: AdventureStageRoute(stage: adventure.currentStage)) {
                Label("Play · Stage \(adventure.currentStage)",
                      systemImage: adventure.nextIsSlide ? "square.grid.3x3.fill" : "a.circle.fill")
            }
            .buttonStyle(ArcadeButtonStyle(kind: .gold, depth: 5, radius: 16, fontSize: 17))

            NavigationLink(value: FreePlayRoute()) {
                Label("Free Play", systemImage: "gamecontroller.fill")
            }
            .buttonStyle(ArcadeButtonStyle(kind: .dark, depth: 4, radius: 14, fontSize: 13))
        }
        .frame(maxWidth: 360)
    }

    private var gearButton: some View {
        Button { showSettings = true } label: {
            Image(systemName: "gearshape.fill")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Theme.textLight)
                .frame(width: 42, height: 42)
                .chunky(radius: 12, depth: 3, fill: Theme.raised, border: 2.5)
        }
        .buttonStyle(.plain)
    }

    private var hintText: String {
        if canFix { return "TAP THE GLOWING SPOT" }
        if adventure.townComplete { return "TOWN COMPLETE!" }
        return "PLAY A STAGE TO EARN A STAR"
    }

    // MARK: Actions

    private func fixTapped() {
        guard adventure.fixNextTask() else { return }
        AudioEngine.shared.play(.unlock)
        Haptics.shared.success()
        burstID = (burstID ?? 0) + 1
        let shown = burstID
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
            if burstID == shown { burstID = nil }
        }
    }
}
