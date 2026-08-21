import SwiftUI

/// A compact labeled stat: a colored dot + uppercase label + display value, in a
/// dark inset chunky pill. Used in the HUD, home banner, and win overlay.
struct StatPill: View {
    let dot: Color
    let label: String
    let value: String
    var compact: Bool = false
    var stretch: Bool = false

    var body: some View {
        HStack(spacing: 8) {
            Circle().fill(dot).frame(width: 8, height: 8)
            VStack(alignment: .leading, spacing: 1) {
                Text(label.uppercased())
                    .font(Theme.label(compact ? 8.5 : 9, .heavy))
                    .foregroundStyle(Theme.textSecondary)
                Text(value)
                    .font(Theme.display(compact ? 13 : 15))
                    .foregroundStyle(Theme.textPrimary)
            }
            if stretch { Spacer(minLength: 0) }
        }
        .frame(maxWidth: stretch ? CGFloat.infinity : nil, alignment: .leading)
        .padding(.horizontal, compact ? 10 : 13)
        .padding(.vertical, 9)
        .chunky(radius: Theme.pillRadius, depth: 3, fill: Theme.card, border: 2.5)
    }
}
