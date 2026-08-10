import UIKit

/// Central haptics, gated by the user's Haptics setting so the toggle actually
/// silences them. Call from the main thread (all call sites are UI/VM actions).
final class Haptics {
    static let shared = Haptics()
    private init() {}

    private let light = UIImpactFeedbackGenerator(style: .light)
    private let medium = UIImpactFeedbackGenerator(style: .medium)
    private let notify = UINotificationFeedbackGenerator()

    private var enabled: Bool { Settings.shared.hapticsEnabled }

    func tap() { guard enabled else { return }; light.impactOccurred(intensity: 0.6) }
    func impact() { guard enabled else { return }; medium.impactOccurred(intensity: 0.75) }
    func success() { guard enabled else { return }; notify.notificationOccurred(.success) }
    func error() { guard enabled else { return }; notify.notificationOccurred(.error) }
    func star() { guard enabled else { return }; light.impactOccurred(intensity: 1.0) }
}
