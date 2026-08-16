import SwiftUI

/// Navigation payload for a Crossword Jam level.
struct CJGameRoute: Hashable { let index: Int }

/// Crossword Jam level map: a grid of level nodes (completed / current / locked)
/// with a coins banner. Tapping an unlocked node starts that level.
struct CrosswordJamHomeView: View {
    @Environment(CJProgressStore.self) private var progress
    @Environment(\.dismiss) private var dismiss

    private let levelCount = 24
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 4)

    var body: some View {
        ZStack {
            AnimatedBackground()
            VStack(spacing: 0) {
                header
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(1...levelCount, id: \.self) { i in
                            node(i)
                        }
                    }
                    .padding(20)
                    .frame(maxWidth: 520)
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(for: CJGameRoute.self) { route in
            CrosswordJamGameView(index: route.index)
        }
    }

    private var header: some View {
        HStack(spacing: 14) {
            ArcadeBackButton { dismiss() }
            Text("Crossword Jam").font(Theme.display(19)).foregroundStyle(Theme.textPrimary)
            Spacer()
            StatPill(dot: Theme.gold, label: "Coins", value: "\(progress.coins)", compact: true)
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 6)
    }

    @ViewBuilder
    private func node(_ i: Int) -> some View {
        let completed = progress.isCompleted(i)
        let unlocked = progress.isUnlocked(i)
        if unlocked {
            NavigationLink(value: CJGameRoute(index: i)) {
                nodeFace(i, completed: completed, locked: false)
            }
            .buttonStyle(.plain)
        } else {
            nodeFace(i, completed: false, locked: true)
        }
    }

    private func nodeFace(_ i: Int, completed: Bool, locked: Bool) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(locked ? Theme.locked : (completed ? Theme.gold : Theme.raised))
                .aspectRatio(1, contentMode: .fit)
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Theme.outline, lineWidth: 2.5))
                .shadow(color: Theme.outline, radius: 0, x: 0, y: locked ? 0 : 3)

            if locked {
                Image(systemName: "lock.fill").font(.system(size: 16)).foregroundStyle(Theme.textTertiary)
            } else if completed {
                VStack(spacing: 1) {
                    Text("\(i)").font(Theme.display(20)).foregroundStyle(Theme.darkOnBright)
                    Image(systemName: "checkmark").font(.system(size: 10, weight: .black)).foregroundStyle(Theme.darkOnBright)
                }
            } else {
                Text("\(i)").font(Theme.display(22)).foregroundStyle(Theme.textPrimary)
            }
        }
    }
}
