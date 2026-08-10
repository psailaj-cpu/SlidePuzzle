import SwiftUI

/// A compact labeled stat used in the game HUD, home banner, and win overlay.
struct StatPill: View {
    let icon: String
    let label: String
    let value: String
    var highlighted: Bool = false

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundStyle(highlighted ? AnyShapeStyle(Theme.accent) : AnyShapeStyle(Theme.textSecondary))
            VStack(alignment: .leading, spacing: 1) {
                Text(label)
                    .font(Theme.rounded(11, .semibold))
                    .foregroundStyle(Theme.textSecondary)
                Text(value)
                    .font(Theme.rounded(17, .heavy))
                    .monospacedDigit()
                    .foregroundStyle(highlighted ? Theme.accent : Theme.textPrimary)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(RoundedRectangle(cornerRadius: Theme.pillRadius, style: .continuous).fill(Theme.surface))
        .overlay(RoundedRectangle(cornerRadius: Theme.pillRadius, style: .continuous).strokeBorder(Theme.hairline, lineWidth: 1))
    }
}
