// Shared by the Windows-only tests: SDL on the drivers a player gets (BioForgeSDLTests runs it headless), a rig in a throwaway %APPDATA%,
// and the picture read back from the screen.
import BioForgeCore
import BioForgeHost
import CSDL3
import Foundation
import Testing
@testable import BioForgeSDLShell

let dataFolder = ProcessInfo.processInfo.environment["BIOFORGE_DATA"].flatMap { $0.isEmpty ? nil : $0 }

/// SDL once per process, with no driver hints: the windows video driver, its default renderer and the default audio driver.
let windowsSDL: Bool = SDL_Init(BF_INIT_SHELL)

func sdlError() -> String { String(cString: SDL_GetError()) }

@MainActor
struct WindowsRig {
    let home: URL, paths: HostPaths
    let store = MemoryStore()

    init() throws {
        home = FileManager.default.temporaryDirectory.appendingPathComponent("BioForgeWindowsTests-\(UUID().uuidString)", isDirectory: true)
        paths = try #require(HostPaths.windows(env: ["APPDATA": home.displayPath]))
    }

    /// `soundFonts` is empty by default, so a SoundFont on this PC doesn't change what a test hears.
    func shell(soundFonts: SoundFontSearch = .none) throws -> SDLShell {
        try #require(windowsSDL, "SDL_Init failed: \(sdlError())")
        return SDLShell(paths: paths, store: store, environment: ["BIOFORGE_DATA": try #require(dataFolder)], log: SDLLog(), soundFonts: soundFonts)
    }

    func clean() { try? FileManager.default.removeItem(at: home) }
}

extension SDLShell {
    /// `n` frames of 1/30 s on a clock of their own (no waiting), Windows' messages handled before each.
    func step(_ n: Int) {
        for _ in 0..<n {
            pumpEvents()
            virtualNow = (virtualNow ?? 0) + 1 / 30.0
            frame(dt: 1 / 30.0 + 1e-9)
        }
    }

    /// Windows' messages for `seconds` of wall time, so a window change or a sent key has arrived.
    func settle(_ seconds: Double = 0.3) {
        let end = Date().addingTimeInterval(seconds)
        while Date() < end { pumpEvents(); SDL_Delay(10) }
    }

    /// The frame loop in real time, as run() does.
    func realtime(seconds: Double) {
        let end = Date().addingTimeInterval(seconds)
        var last = Date()
        while Date() < end {
            pumpEvents()
            SDL_Delay(10)
            let now = Date()
            frame(dt: now.timeIntervalSince(last))
            last = now
        }
    }

    /// The window's whole render target as the renderer drew it (saveShot's BMP, read back).
    func screenShot() throws -> Shot {
        let file = FileManager.default.temporaryDirectory.appendingPathComponent("BioForgeWindowsTests-\(UUID().uuidString).bmp")
        defer { try? FileManager.default.removeItem(at: file) }
        saveShot(to: file.path)
        let loaded = try #require(SDL_LoadBMP(file.path), "no shot: \(sdlError())")
        defer { SDL_DestroySurface(loaded) }
        let s = try #require(SDL_ConvertSurface(loaded, SDL_PIXELFORMAT_RGBA32))
        defer { SDL_DestroySurface(s) }
        let w = Int(s.pointee.w), h = Int(s.pointee.h), pitch = Int(s.pointee.pitch)
        let base = try #require(s.pointee.pixels).assumingMemoryBound(to: UInt8.self)
        var rgba = [UInt8](repeating: 0, count: w * h * 4)
        for y in 0..<h { for x in 0..<w * 4 { rgba[y * w * 4 + x] = base[y * pitch + x] } }
        return Shot(width: w, height: h, rgba: rgba)
    }
}

/// A picture in RGBA bytes.
struct Shot {
    let width: Int, height: Int, rgba: [UInt8]
    func pixel(_ x: Int, _ y: Int) -> (r: Int, g: Int, b: Int) {
        let i = (y * width + x) * 4
        return (Int(rgba[i]), Int(rgba[i + 1]), Int(rgba[i + 2]))
    }
}
