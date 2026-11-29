// The sound on Windows' own audio driver (WASAPI) and this PC's default output device, not SDL's disk or dummy driver: the three streams
// (effects, AdLib, General MIDI) are converted to the device's format and kept up in real time. Muted, so nothing is heard.
import BioForgeCore
import BioForgeHost
import CSDL3
import Foundation
import Testing
@testable import BioForgeSDLShell

/// A playback device to test with (a PC without one skips the suite).
private let hasPlaybackDevice: Bool = {
    guard windowsSDL else { return false }
    var count: Int32 = 0
    if let ids = SDL_GetAudioPlaybackDevices(&count) { SDL_free(ids) }
    return count > 0
}()

@MainActor
@Suite(.enabled(if: dataFolder != nil, "BIOFORGE_DATA is not set; point it at the BioForge game folder"),
       .enabled(if: hasPlaybackDevice, "no audio playback device"), .serialized)
struct WindowsAudioTests {
    /// A started, muted game: the device runs at full speed, its gain is 0.
    private func started(_ rig: WindowsRig) throws -> SDLShell {
        rig.store.set(true, forKey: "Muted")
        let shell = try rig.shell()
        shell.start()
        try #require(shell.audio.isOpen, "no audio device: \(sdlError())")
        return shell
    }

    /// Frames a stream rendered in `seconds`, against its rate: SDL asks for what the device plays, plus a little buffered ahead.
    private func expectRealTime(_ frames: Int, rate: Int, seconds: Double, _ name: String, sourceLocation: SourceLocation = #_sourceLocation) {
        let ratio = Double(frames) / (Double(rate) * seconds)
        print("\(name): \(frames) frames in \(String(format: "%.2f", seconds)) s, \(String(format: "%.3f", ratio)) of real time")
        #expect(ratio > 0.9 && ratio < 1.25, "\(name) at \(ratio) of real time", sourceLocation: sourceLocation)
    }

    @Test func effectsAndAdLibPlayInRealTimeOnWASAPI() throws {
        let rig = try WindowsRig(); defer { rig.clean() }
        let shell = try started(rig); defer { shell.shutdown() }
        #expect(String(cString: SDL_GetCurrentAudioDriver()) == "wasapi")
        #expect(shell.audio.muted)
        shell.realtime(seconds: 0.5)                              // the device has started
        let fx0 = shell.audio.effectFrames, music0 = shell.audio.musicFrames, t0 = Date()
        shell.realtime(seconds: 3)
        let seconds = Date().timeIntervalSince(t0)
        expectRealTime(shell.audio.effectFrames - fx0, rate: SoundMixer.rate, seconds: seconds, "effects (22050 Hz mono)")
        expectRealTime(shell.audio.musicFrames - music0, rate: OPL2.rate, seconds: seconds, "AdLib (49716 Hz mono)")
        #expect(shell.audio.musicPeak > 0)                        // the chip played the opening's music
    }

    @Test func generalMIDIPlaysInRealTimeOnWASAPI() throws {
        let rig = try WindowsRig(); defer { rig.clean() }
        try FileManager.default.createDirectory(at: rig.home, withIntermediateDirectories: true)
        let file = rig.home.appendingPathComponent("test.sf2")
        try sineSoundFont().write(to: file)
        rig.store.set(file.path, forKey: SoundFontSearch.settingKey)
        rig.store.set(MusicArrangement.generalMIDI.rawValue, forKey: "MusicDevice")
        let shell = try started(rig); defer { shell.shutdown() }          // the "SoundFont" setting names the file
        #expect(shell.audio.generalMIDIAvailable)
        shell.realtime(seconds: 0.5)
        let midi0 = shell.audio.midiFrames, t0 = Date()
        shell.realtime(seconds: 3)
        expectRealTime(shell.audio.midiFrames - midi0, rate: GMStream.rate, seconds: Date().timeIntervalSince(t0), "General MIDI (44100 Hz stereo)")
        #expect(shell.audio.midiPeak > 0 && shell.audio.musicPeak == 0)
    }

    @Test func pausingStopsTheDeviceAndResumingStartsIt() throws {
        let rig = try WindowsRig(); defer { rig.clean() }
        let shell = try started(rig); defer { shell.shutdown() }
        shell.realtime(seconds: 0.5)
        shell.audio.setPaused(true)
        SDL_Delay(200)
        let paused = shell.audio.effectFrames
        SDL_Delay(500)
        #expect(shell.audio.effectFrames == paused)
        shell.audio.setPaused(false)
        SDL_Delay(500)
        #expect(shell.audio.effectFrames > paused)
    }
}
