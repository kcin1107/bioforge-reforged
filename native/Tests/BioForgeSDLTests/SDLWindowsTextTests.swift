#if os(Windows)
import BioForgeCore
import BioForgeHost
import CSDL3
import Foundation
import Testing
@testable import BioForgeSDLShell

/// The shell's own lines about files, with the %APPDATA% folders a Windows player has: Explorer's backslashes, not Foundation's '/'.
@MainActor
@Suite(.enabled(if: dataFolder != nil, "BIOFORGE_DATA is not set; point it at the BioForge game folder"), .serialized)
struct SDLWindowsTextTests {
    @Test func theNoSoundFontLineShowsWindowsPaths() throws {
        try #require(sdlReady, "SDL_Init failed: \(String(cString: SDL_GetError()))")
        let rig = Rig(); defer { rig.clean() }
        let paths = try #require(HostPaths.windows(env: ["APPDATA": rig.home.displayPath]))
        rig.store.set(MusicArrangement.generalMIDI.rawValue, forKey: "MusicDevice")
        let shell = SDLShell(paths: paths, store: rig.store, environment: ["BIOFORGE_DATA": try #require(dataFolder)], log: SDLLog(), soundFonts: .none)
        defer { shell.shutdown() }
        shell.start()
        _ = shell.audio.generalMIDIAvailable                  // the search's outcome is logged the first time General MIDI is asked for
        let line = try #require(shell.playLog.lines.first { $0.contains("General MIDI: no SoundFont") })
        #expect(line.contains("put one in \(rig.home.displayPath)\\BioForge or set \"SoundFont\" in \(rig.home.displayPath)\\BioForge\\settings.json"))
        #expect(!line.contains("/"))
    }
}
#endif
