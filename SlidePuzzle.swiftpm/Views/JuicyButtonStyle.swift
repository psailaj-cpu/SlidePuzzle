import SwiftUI

/// A chunky arcade button: gradient fill, gloss, drop shadow, and a springy
/// press-squash. Pressing also fires a tap sound + light haptic (both gated by
/// the user's settings inside `AudioEngine`/`Haptics`).
struct JuicyButtonStyle: ButtonStyle {
    enum Kind { case primary, secondary }
    var kind: Kind = .primary

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        return configuration.label
            .font(Theme.rounded(20, .heavy))
            .foregroundStyle(Theme.textPrimary)
            .padding(.vertical, 15)
            .padding(.horizontal, 22)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(kind == .primary
                          ? AnyShapeStyle(Theme.primaryButton)
                          : AnyShapeStyle(Theme.secondaryButton))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Theme.gloss)
                    .blendMode(.softLight)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.25), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.35), radius: pressed ? 3 : 9, y: pressed ? 2 : 7)
            .scaleEffect(pressed ? 0.95 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: pressed)
            .onChange(of: pressed) { _, now in
                if now {
                    AudioEngine.shared.play(.tap)
                    Haptics.shared.tap()
                }
            }
    }
}
