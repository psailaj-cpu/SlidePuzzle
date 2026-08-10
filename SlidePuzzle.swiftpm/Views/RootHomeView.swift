import SwiftUI

/// The home hub: Adventure and Quick Play entry points, a stars/score banner,
/// and a Settings sheet. Owns the app's `NavigationStack` and destinations.
struct RootHomeView: View {
    private enum Route: Hashable { case adventure, quickPlay }

    @Environment(ProgressStore.self) private var progress
    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            ZStack {
                AnimatedBackground()
                VStack(spacing: 22) {
                    header
                    banner
                    NavigationLink(value: Route.adventure) {
                        Label("Adventure", systemImage: "map.fill")
                    }
                    .buttonStyle(JuicyButtonStyle())

                    NavigationLink(value: Route.quickPlay) {
                        Label("Quick Play", systemImage: "bolt.fill")
                    }
                    .buttonStyle(JuicyButtonStyle(kind: .secondary))

                    Spacer()
                }
                .padding()
                .frame(maxWidth: 520)
                .frame(maxWidth: .infinity)
            }
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .adventure: LevelSelectView()
                case .quickPlay: QuickPlayView()
                }
            }
            .navigationDestination(for: GameConfig.self) { config in
                GameView(config: config)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showSettings = true } label: {
                        Image(systemName: "gearshape.fill")
                    }
                }
            }
            .sheet(isPresented: $showSettings) { SettingsView() }
        }
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        VStack(spacing: 10) {
            Image(systemName: "square.grid.3x3.fill")
                .font(.system(size: 60))
                .foregroundStyle(Theme.primaryButton)
                .shadow(color: Theme.blobB.opacity(0.6), radius: 16)
            Text("SLIDE PUZZLE")
                .font(Theme.title(38))
                .foregroundStyle(.white)
                .tracking(2)
        }
        .padding(.top, 12)
    }

    private var banner: some View {
        HStack(spacing: 14) {
            StatPill(icon: "star.fill", label: "Stars",
                     value: "\(progress.totalStars)/\(LevelCatalog.maxStars)", highlighted: true)
            StatPill(icon: "trophy.fill", label: "Score", value: "\(progress.totalScore)")
        }
        .padding(.bottom, 4)
    }
}
