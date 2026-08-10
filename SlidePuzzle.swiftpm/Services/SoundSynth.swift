import AVFoundation

/// Renders short chiptune sounds into in-memory PCM buffers — no audio files.
/// Buffers are mono Float32 at 44.1 kHz to match the audio engine's format.
enum SoundSynth {
    static let sampleRate: Double = 44_100

    enum Wave { case square, triangle, sine }

    struct Note { let freq: Double; let dur: Double }

    /// Renders a sequence of notes with the given waveform and peak volume.
    static func render(format: AVAudioFormat, notes: [Note], wave: Wave, volume: Float) -> AVAudioPCMBuffer? {
        let totalDur = notes.reduce(0.0) { $0 + $1.dur }
        let frameCount = AVAudioFrameCount(totalDur * sampleRate)
        guard frameCount > 0,
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount),
              let channel = buffer.floatChannelData?[0] else { return nil }
        buffer.frameLength = frameCount

        var frame = 0
        let cap = Int(frameCount)
        for note in notes {
            let n = Int(note.dur * sampleRate)
            let phaseInc = 2.0 * Double.pi * note.freq / sampleRate
            var phase = 0.0
            for i in 0..<n {
                guard frame < cap else { break }
                let env = envelope(i, n)
                channel[frame] = Float(sample(wave, phase)) * env * volume
                phase += phaseInc
                if phase > 2 * .pi { phase -= 2 * .pi }
                frame += 1
            }
        }
        // Zero any remaining frames (rounding slack).
        while frame < cap { channel[frame] = 0; frame += 1 }
        return buffer
    }

    /// A ~5-second looping chiptune arpeggio over I–vi–IV–V in C major.
    static func renderMusicLoop(format: AVAudioFormat) -> AVAudioPCMBuffer? {
        let cMajor = [261.63, 329.63, 392.00, 523.25]
        let aMinor = [220.00, 261.63, 329.63, 440.00]
        let fMajor = [174.61, 220.00, 261.63, 349.23]
        let gMajor = [196.00, 246.94, 293.66, 392.00]
        let step = 0.16
        var notes: [Note] = []
        for chord in [cMajor, aMinor, fMajor, gMajor] {
            for freq in chord { notes.append(Note(freq: freq, dur: step)) }
            for freq in chord.reversed() { notes.append(Note(freq: freq, dur: step)) }
        }
        return render(format: format, notes: notes, wave: .triangle, volume: 0.5)
    }

    private static func sample(_ wave: Wave, _ phase: Double) -> Double {
        switch wave {
        case .sine: return sin(phase)
        case .square: return sin(phase) >= 0 ? 1 : -1
        case .triangle: return (2.0 / Double.pi) * asin(sin(phase))
        }
    }

    /// Fast attack, flat sustain, short release — avoids clicks.
    private static func envelope(_ i: Int, _ n: Int) -> Float {
        let attack = min(max(n / 10, 1), 200)
        let release = min(max(n / 4, 1), 2_000)
        if i < attack { return Float(i) / Float(attack) }
        if i > n - release { return Float(n - i) / Float(release) }
        return 1.0
    }
}
