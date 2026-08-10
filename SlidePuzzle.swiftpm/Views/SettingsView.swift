import SwiftUI

/// Audio + haptics preferences, presented as a sheet from the home hub. Toggles
/// bind directly to `@AppStorage`; the audio engine is nudged on change.
struct SettingsView: View {
    @AppStorage(SettingsKeys.music) private var music = true
    @AppStorage(SettingsKeys.sfx) private var sfx = true
    @AppStorage(SettingsKeys.haptics) private var haptics = true
    @AppStorage(SettingsKeys.volume) private var volume = 0.8

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                AnimatedBackground()
                ScrollView {
                    VStack(spacing: 16) {
                        toggleRow("Music", "music.note", isOn: $music)
                        toggleRow("Sound Effects", "speaker.wave.2.fill", isOn: $sfx)
                        toggleRow("Haptics", "hand.tap.fill", isOn: $haptics)
                        volumeRow
                    }
                    .padding()
                    .frame(maxWidth: 520)
                    .frame(maxWidth: .infinity)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .font(Theme.rounded(17, .bold))
                }
            }
            .onChange(of: music) { _, _ in AudioEngine.shared.applyMusicSetting() }
            .onChange(of: volume) { _, newValue in AudioEngine.shared.setVolume(newValue) }
            .onChange(of: sfx) { _, isOn in if isOn { AudioEngine.shared.play(.tap) } }
        }
    }

    private func toggleRow(_ title: String, _ icon: String, isOn: Binding<Bool>) -> some View {
        HStack {
            Label(title, systemImage: icon)
                .font(Theme.rounded(18, .bold))
                .foregroundStyle(Theme.textPrimary)
            Spacer()
            Toggle("", isOn: isOn)
                .labelsHidden()
                .tint(Theme.blobB)
        }
        .padding()
        .card()
    }

    private var volumeRow: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Volume", systemImage: "slider.horizontal.3")
                .font(Theme.rounded(18, .bold))
                .foregroundStyle(Theme.textPrimary)
            Slider(value: $volume, in: 0...1) {
                Text("Volume")
            }
            .tint(Theme.blobB)
        }
        .padding()
        .card()
    }
}
