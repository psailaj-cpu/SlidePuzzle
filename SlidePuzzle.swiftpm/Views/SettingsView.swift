import SwiftUI

/// Audio + haptics preferences (design screen 06), presented as a sheet. Toggles
/// bind to `@AppStorage`; the audio engine is nudged on change.
struct SettingsView: View {
    @AppStorage(SettingsKeys.music) private var music = true
    @AppStorage(SettingsKeys.sfx) private var sfx = true
    @AppStorage(SettingsKeys.haptics) private var haptics = true
    @AppStorage(SettingsKeys.volume) private var volume = 0.8

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            AnimatedBackground()
            VStack(spacing: 0) {
                header
                ScrollView {
                    VStack(spacing: 12) {
                        toggleRow("Music", $music)
                        toggleRow("Sound Effects", $sfx)
                        toggleRow("Haptics", $haptics)
                        volumeRow
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                    .padding(.bottom, 24)
                    .frame(maxWidth: 520)
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .preferredColorScheme(.dark)
        .onChange(of: music) { _, _ in AudioEngine.shared.applyMusicSetting() }
        .onChange(of: volume) { _, newValue in AudioEngine.shared.setVolume(newValue) }
        .onChange(of: sfx) { _, isOn in if isOn { AudioEngine.shared.play(.tap) } }
    }

    private var header: some View {
        HStack {
            Text("Settings").font(Theme.display(19)).foregroundStyle(Theme.textPrimary)
            Spacer()
            Button("Done") { dismiss() }
                .font(Theme.display(14))
                .foregroundStyle(Theme.gold)
                .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .padding(.top, 18)
        .padding(.bottom, 6)
    }

    private func toggleRow(_ label: String, _ binding: Binding<Bool>) -> some View {
        HStack {
            Text(label).font(Theme.display(15)).foregroundStyle(Theme.textPrimary)
            Spacer()
            ArcadeToggle(isOn: binding)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .chunky(radius: 14, depth: 3, fill: Theme.card, border: 2.5)
    }

    private var volumeRow: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Volume").font(Theme.display(15)).foregroundStyle(Theme.textPrimary)
            ArcadeSlider(value: $volume)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .chunky(radius: 14, depth: 3, fill: Theme.card, border: 2.5)
    }
}
