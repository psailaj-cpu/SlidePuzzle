import SwiftUI

/// The home hub (design screen 01): logo, stars/score banner, and the two big
/// arcade buttons. Owns the app's NavigationStack and destinations.
struct RootHomeView: View {
    private enum Route: Hashable { case adventure, quickPlay }

    @Environment(ProgressStore.self) private var progress
    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            ZStack {
                AnimatedBackground()

                VStack(spacing: 0) {
                    HStack {
                        Spacer()
                        gearButton
                    }
                    Spacer()
                    logo
                    banner.padding(.top, 24)
                    Spacer()
                    buttons
                }
                .padding(.horizontal, 26)
                .padding(.top, 16)
                .padding(.bottom, 8)
                .frame(maxWidth: 460)
                .frame(maxWidth: .infinity)
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .adventure: LevelSelectView()
                case .quickPlay: QuickPlayView()
                }
            }
            .navigationDestination(for: GameConfig.self) { config in
                GameView(config: config)
            }
            .sheet(isPresented: $showSettings) { SettingsView() }
        }
        .preferredColorScheme(.dark)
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

    private var logo: some View {
        VStack(spacing: 22) {
            HStack(spacing: 4) {
                ForEach(0..<7, id: \.self) { i in
                    Circle()
                        .fill(Theme.hueColor(i))
                        .frame(width: 7, height: 7)
                        .shadow(color: Theme.hueColor(i), radius: 5)
                }
            }
            Grid(horizontalSpacing: 5, verticalSpacing: 5) {
                ForEach(0..<3, id: \.self) { row in
                    GridRow {
                        ForEach(0..<3, id: \.self) { col in
                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                .fill(Theme.hueColor(row * 3 + col))
                                .frame(width: 18, height: 18)
                                .overlay(RoundedRectangle(cornerRadius: 4, style: .continuous)
                                    .strokeBorder(Theme.outline, lineWidth: 2))
                        }
                    }
                }
            }
            VStack(spacing: 8) {
                Text("SLIDE")
                    .font(Theme.display(46))
                    .foregroundStyle(Theme.gold)
                    .tracking(2)
                    .hardTextShadow(3)
                Text("PUZZLE")
                    .font(Theme.display(18))
                    .foregroundStyle(Theme.textPrimary)
                    .tracking(9)
                    .hardTextShadow(2)
            }
        }
    }

    private var banner: some View {
        HStack(spacing: 12) {
            StatPill(dot: Theme.gold, label: "Stars",
                     value: "\(progress.totalStars)/\(LevelCatalog.maxStars)")
            StatPill(dot: Theme.red, label: "Score", value: progress.totalScore.formatted(.number))
        }
    }

    private var buttons: some View {
        VStack(spacing: 12) {
            NavigationLink(value: Route.adventure) {
                Label("Start Adventure", systemImage: "square.grid.2x2.fill")
            }
            .buttonStyle(ArcadeButtonStyle(kind: .gold))

            NavigationLink(value: Route.quickPlay) {
                Label("Quick Play", systemImage: "bolt.fill")
            }
            .buttonStyle(ArcadeButtonStyle(kind: .red))
        }
    }
}
