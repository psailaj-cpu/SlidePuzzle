import AVFoundation

/// Owns the `AVAudioEngine` graph. Plays procedural chiptune SFX (polyphonic via
/// a small pool of player nodes) and background music — either a bundled real
/// track (`theme.<ext>`) if present, or a generated arpeggio loop otherwise.
/// SFX/music are gated by the user's settings.
final class AudioEngine {
    static let shared = AudioEngine()

    enum SoundEffect: Hashable { case slide, tap, illegal, win, unlock, correct, bonus }

    private let engine = AVAudioEngine()
    private let format = AVAudioFormat(commonFormat: .pcmFormatFloat32,
                                       sampleRate: 44_100,
                                       channels: 1,
                                       interleaved: false)!

    private var sfxPlayers: [AVAudioPlayerNode] = []
    private var sfxIndex = 0
    private var buffers: [SoundEffect: AVAudioPCMBuffer] = [:]
    private var starBuffers: [AVAudioPCMBuffer] = []

    private let musicPlayer = AVAudioPlayerNode()
    private var synthMusicBuffer: AVAudioPCMBuffer?
    private var musicPlaying = false
    private var musicVolumeScale: Float = 0.35

    private var started = false

    private init() {}

    // MARK: Lifecycle

    func start() {
        guard !started else { return }
        started = true
        configureSession()

        for _ in 0..<6 {
            let node = AVAudioPlayerNode()
            sfxPlayers.append(node)
            engine.attach(node)
            engine.connect(node, to: engine.mainMixerNode, format: format)
        }
        engine.attach(musicPlayer)
        buildBuffers()

        do {
            try engine.start()
            for node in sfxPlayers { node.play() }
        } catch {
            print("[Audio] engine failed to start: \(error)")
        }
        applyMusicSetting()
    }

    private func configureSession() {
        let session = AVAudioSession.sharedInstance()
        do {
            // .playback so game audio is heard even when the ring/silent switch is
            // on (standard for games); .mixWithOthers stays polite to other apps.
            try session.setCategory(.playback, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            print("[Audio] session error: \(error)")
        }
    }

    // MARK: SFX

    func play(_ effect: SoundEffect) {
        guard started, Settings.shared.sfxEnabled, let buffer = buffers[effect] else { return }
        triggerSFX(buffer)
    }

    func playStar(index: Int) {
        guard started, Settings.shared.sfxEnabled, index >= 1, index <= starBuffers.count else { return }
        triggerSFX(starBuffers[index - 1])
    }

    private func triggerSFX(_ buffer: AVAudioPCMBuffer) {
        guard !sfxPlayers.isEmpty else { return }
        let node = sfxPlayers[sfxIndex % sfxPlayers.count]
        sfxIndex += 1
        node.volume = Float(Settings.shared.volume)
        node.scheduleBuffer(buffer, at: nil, options: .interrupts, completionHandler: nil)
        if !node.isPlaying { node.play() }
    }

    // MARK: Music

    /// Starts or stops music to match the current setting. Call after the user
    /// toggles Music, and once at launch.
    func applyMusicSetting() {
        guard started else { return }
        Settings.shared.musicEnabled ? startMusic() : stopMusic()
    }

    func setVolume(_ volume: Double) {
        musicPlayer.volume = Float(volume) * musicVolumeScale
    }

    private func startMusic() {
        if musicPlaying { musicPlayer.play(); return }
        if let url = musicFileURL() {
            playMusicFile(url)
        } else {
            playSynthMusic()
        }
    }

    private func musicFileURL() -> URL? {
        for ext in ["m4a", "mp3", "wav", "caf"] {
            if let url = Bundle.main.url(forResource: "theme", withExtension: ext) { return url }
        }
        return nil
    }

    private func playMusicFile(_ url: URL) {
        do {
            let file = try AVAudioFile(forReading: url)
            let fmt = file.processingFormat
            let frames = AVAudioFrameCount(file.length)
            guard frames > 0, let buffer = AVAudioPCMBuffer(pcmFormat: fmt, frameCapacity: frames) else {
                playSynthMusic(); return
            }
            try file.read(into: buffer)
            engine.connect(musicPlayer, to: engine.mainMixerNode, format: fmt)
            musicVolumeScale = 0.6
            musicPlayer.volume = Float(Settings.shared.volume) * musicVolumeScale
            musicPlayer.scheduleBuffer(buffer, at: nil, options: .loops, completionHandler: nil)
            musicPlayer.play()
            musicPlaying = true
        } catch {
            print("[Audio] music file error: \(error)")
            playSynthMusic()
        }
    }

    private func playSynthMusic() {
        if synthMusicBuffer == nil {
            synthMusicBuffer = SoundSynth.renderMusicLoop(format: format)
        }
        guard let buffer = synthMusicBuffer else { return }
        engine.connect(musicPlayer, to: engine.mainMixerNode, format: format)
        musicVolumeScale = 0.35
        musicPlayer.volume = Float(Settings.shared.volume) * musicVolumeScale
        musicPlayer.scheduleBuffer(buffer, at: nil, options: .loops, completionHandler: nil)
        musicPlayer.play()
        musicPlaying = true
    }

    private func stopMusic() {
        guard musicPlaying else { return }
        musicPlayer.stop()
        musicPlaying = false
    }

    // MARK: Buffer construction

    private func buildBuffers() {
        typealias N = SoundSynth.Note
        buffers[.slide] = SoundSynth.render(format: format, notes: [N(freq: 440, dur: 0.05)], wave: .triangle, volume: 0.5)
        buffers[.tap] = SoundSynth.render(format: format, notes: [N(freq: 660, dur: 0.04)], wave: .square, volume: 0.4)
        buffers[.illegal] = SoundSynth.render(format: format, notes: [N(freq: 200, dur: 0.08), N(freq: 150, dur: 0.10)], wave: .square, volume: 0.4)
        buffers[.win] = SoundSynth.render(format: format, notes: [N(freq: 523, dur: 0.12), N(freq: 659, dur: 0.12), N(freq: 784, dur: 0.12), N(freq: 1047, dur: 0.20)], wave: .square, volume: 0.5)
        buffers[.unlock] = SoundSynth.render(format: format, notes: [N(freq: 392, dur: 0.10), N(freq: 523, dur: 0.10), N(freq: 659, dur: 0.14)], wave: .triangle, volume: 0.5)
        buffers[.correct] = SoundSynth.render(format: format, notes: [N(freq: 659, dur: 0.08), N(freq: 880, dur: 0.12)], wave: .triangle, volume: 0.5)
        buffers[.bonus] = SoundSynth.render(format: format, notes: [N(freq: 784, dur: 0.07), N(freq: 988, dur: 0.07), N(freq: 1319, dur: 0.14)], wave: .triangle, volume: 0.5)

        starBuffers = [660.0, 830.0, 990.0].compactMap { freq in
            SoundSynth.render(format: format, notes: [N(freq: freq, dur: 0.18)], wave: .triangle, volume: 0.55)
        }
    }
}
