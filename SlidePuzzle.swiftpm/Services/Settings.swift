import Foundation

/// UserDefaults keys shared between the `SettingsView` (which binds them via
/// `@AppStorage`) and the audio/haptics services (which read them live).
enum SettingsKeys {
    static let music = "settings.music"
    static let sfx = "settings.sfx"
    static let haptics = "settings.haptics"
    static let volume = "settings.volume"
}

/// A tiny live reader for the audio/haptics services. It intentionally reads
/// `UserDefaults` on each access (no caching, no observation) so it always sees
/// the latest value written by the settings toggles. Everything defaults to on.
struct Settings {
    static let shared = Settings()
    private var defaults: UserDefaults { .standard }

    var musicEnabled: Bool { defaults.object(forKey: SettingsKeys.music) as? Bool ?? true }
    var sfxEnabled: Bool { defaults.object(forKey: SettingsKeys.sfx) as? Bool ?? true }
    var hapticsEnabled: Bool { defaults.object(forKey: SettingsKeys.haptics) as? Bool ?? true }
    var volume: Double { defaults.object(forKey: SettingsKeys.volume) as? Double ?? 0.8 }
}
