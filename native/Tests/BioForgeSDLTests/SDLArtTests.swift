import BioForgeCore
import BioForgeHost
import CSDL3
import Foundation
import Testing
@testable import BioForgeSDLShell

/// The model's picture replaced by the source enlarged 4x: a build is quick and needs no model.
struct EnlargingUpscaler: Upscaler {
    func upscale(_ rgb: [UInt8], width w: Int, height h: Int) throws -> [Float] {
        var out = [Float](repeating: 0, count: 16 * w * h * 3)
        for y in 0..<(4 * h) { for x in 0..<(4 * w) { for c in 0..<3 { out[(y * 4 * w + x) * 3 + c] = Float(rgb[((y / 4) * w + x / 4) * 3 + c]) } } }
        return out
    }
}

/// High-Resolution Art in the shell, headless, with a stand-in upscaler (OnnxUpscalerTests has the real one).
@MainActor
@Suite(.enabled(if: dataFolder != nil, "BIOFORGE_DATA is not set; point it at the BioForge game folder"), .serialized)
struct SDLArtTests {
    private func shell(_ rig: Rig, upscaler: Bool = true) throws -> SDLShell {
        try #require(sdlReady, "SDL_Init failed: \(String(cString: SDL_GetError()))")
        rig.store.set(true, forKey: SDLShell.artOfferedKey)                   // no first-start offer: a message box would wait for a click
        let make: @Sendable () throws -> any Upscaler = { EnlargingUpscaler() }
        let s = SDLShell(paths: rig.paths, store: rig.store, environment: ["BIOFORGE_DATA": try #require(dataFolder)], log: SDLLog(), soundFonts: .none,
                         upscaler: upscaler ? make : nil)
        s.start()
        return s
    }

    /// Frames until the build has ended, at most `seconds`.
    private func waitForBuild(_ s: SDLShell, seconds: Double = 120) -> Bool {
        let end = Date().addingTimeInterval(seconds)
        while s.artBuild != nil && Date() < end { s.run(1); SDL_Delay(5) }
        return s.artBuild == nil
    }

    @Test func withoutAnUpscalerThereIsNoArtRow() throws {
        let rig = Rig(); defer { rig.clean() }
        let s = try shell(rig, upscaler: false); defer { s.shutdown() }
        #expect(!s.canBuildArt && SettingsAdapter(s).artScale == nil)
        #expect(!s.screen.mainRows.contains(.art))
    }

    @Test func aBuildRunsBesideTheGameAndCompletesThePack() throws {
        let rig = Rig(); defer { rig.clean() }
        let s = try shell(rig); defer { s.shutdown() }
        s.artBuildLimits = (rooms: ["CE11"], monitors: [], textures: 3)
        #expect(SettingsAdapter(s).artScale == 0 && s.screen.mainRows.contains(.art))
        let tick = try #require(s.session).vm.tick
        s.startArtBuild(scale: 2)
        #expect(s.artBuild != nil && SettingsAdapter(s).artBuilding)
        var titles = Set<String>()
        let end = Date().addingTimeInterval(120)
        while s.artBuild != nil && Date() < end {
            s.run(1); SDL_Delay(5)
            if let t = s.artTitle { titles.insert(t) }
        }
        #expect(s.artBuild == nil)
        #expect(PixelPackBuilder.isComplete(root: s.artRoot(2)))
        #expect(try #require(s.session).vm.tick > tick)                         // the game ran on while it built
        #expect(titles.contains { $0.hasPrefix("Building 2x Art") || $0 == "Preparing 2x Art" })
        #expect(s.playLog.lines.contains { $0.contains("art build 2x finished") })
    }

    @Test func stoppingLeavesThePackUnfinishedAndQuittingWaitsForTheThread() throws {
        let rig = Rig(); defer { rig.clean() }
        let s = try shell(rig)
        s.artBuildLimits = (rooms: ["CE11", "CE12", "CE13"], monitors: [], textures: 40)
        s.startArtBuild(scale: 4)
        SettingsAdapter(s).stopArtBuild()
        #expect(waitForBuild(s, seconds: 30))
        #expect(!PixelPackBuilder.isComplete(root: s.artRoot(4)))
        #expect(s.playLog.lines.contains { $0.contains("art build 4x stopped") })
        s.startArtBuild(scale: 4)                                               // again, and quit while it runs
        let build = try #require(s.artBuild)
        let started = Date()
        s.shutdown()
        #expect(Date().timeIntervalSince(started) < 11 && build.status.finished)
    }

    /// With art chosen the picture is the 2x or 4x one the window has room for (enlarged where no pack has art); F1's screen stays 320x200.
    @Test func theChosenScaleDrawsTheBiggerPictureThatFits() throws {
        let rig = Rig(); defer { rig.clean() }
        rig.store.set(4, forKey: SDLShell.artScaleKey)
        let s = try shell(rig); defer { s.shutdown() }
        try #require(s.leaveTitle(), "never left TITLE")
        s.redrawGame()
        #expect(s.layout.fittingArtScale(4) == 2)                               // 960x720 has room for 3 pixels per game pixel
        #expect(s.hiResRGBA.count == 640 * 400 * 4)
        s.store.set(0, forKey: SDLShell.artScaleKey)
        s.hiResRGBA = []
        s.redrawGame()
        #expect(s.hiResRGBA.isEmpty)
    }
}
