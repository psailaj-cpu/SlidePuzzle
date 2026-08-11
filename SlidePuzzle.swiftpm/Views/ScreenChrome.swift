import SwiftUI

/// A chunky back chevron used in custom (nav-bar-hidden) screen headers.
struct ArcadeBackButton: View {
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Image(systemName: "chevron.left")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
                .frame(width: 36, height: 36)
                .chunky(radius: 10, depth: 2, fill: Theme.raised, border: 2)
        }
        .buttonStyle(.plain)
    }
}
