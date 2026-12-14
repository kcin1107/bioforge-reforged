// High-Resolution Art in the SDL shell, as the Mac app's View > High-Resolution Art: the picture at 2x or 4x from an art pack the shell
// builds itself (PixelPackBuilder) with the shell's upscaler (OnnxUpscaler on Windows; a shell without one, as on Linux, has no art). The
// first start offers the build once; F1's High-Resolution Art row chooses Off, 2x or 4x and asks before building a missing pack. The build
// runs on its own thread while the game plays; the main loop polls it every frame (DispatchQueue.main never runs in the SDL loop), shows its
// progress in the window title and F1, and rooms switch to the new art as they're ready.
import BioForgeCore
import BioForgeHost
import CSDL3
import Foundation

/// A running build, shared between its thread and the main loop.
final class ArtBuild: @unchecked Sendable {
    let scale: Int
    private let lock = NSLock()
    private let done = DispatchSemaphore(value: 0)
    private var stop = false, preparing = true, percent = 0, finished = false, failure: String?

    init(scale: Int) { self.scale = scale }

    var cancelled: Bool { lock.lock(); defer { lock.unlock() }; return stop }
    var status: (preparing: Bool, percent: Int, finished: Bool, failure: String?) {
        lock.lock(); defer { lock.unlock() }
        return (preparing, percent, finished, failure)
    }

    func cancel() { lock.lock(); stop = true; lock.unlock() }
    func ready() { lock.lock(); preparing = false; lock.unlock() }
    func progress(_ p: Double) { lock.lock(); percent = min(100, Int(p * 100)); lock.unlock() }
    func fail(_ error: Error) { lock.lock(); failure = "\(error)"; lock.unlock() }
    func finish() { lock.lock(); finished = true; lock.unlock(); done.signal() }
    /// Whether the thread ended within `seconds`.
    func wait(seconds: Double) -> Bool { done.wait(timeout: .now() + seconds) == .success }
}

extension SDLShell {
    static let artScaleKey = "ArtScale", artOfferedKey = "ArtOffered"

    var canBuildArt: Bool { makeUpscaler != nil }

    /// The chosen scale: 0 (off), 2 or 4.
    var artScale: Int { canBuildArt && [2, 4].contains(store.integer(forKey: Self.artScaleKey)) ? store.integer(forKey: Self.artScaleKey) : 0 }

    func artRoot(_ scale: Int) -> URL { paths.hiRes.appendingPathComponent("\(scale)x", isDirectory: true) }

    func artPack(_ scale: Int) -> HiResPack {
        if let p = artPacks[scale] { return p }
        let p = HiResPack(root: artRoot(scale), scale: scale)
        artPacks[scale] = p
        return p
    }

    /// A streaming texture for the 640x400 or 1280x800 picture, sharp at any size as the 320x200 one.
    func hiResTexture(_ scale: Int) -> UnsafeMutablePointer<SDL_Texture>? {
        if let t = hiResTextures[scale] { return t }
        guard let renderer, let t = SDL_CreateTexture(renderer, SDL_PIXELFORMAT_RGBA32, SDL_TEXTUREACCESS_STREAMING, Int32(Framebuffer.width * scale), Int32(Framebuffer.height * scale)) else { return nil }
        SDL_SetTextureScaleMode(t, SDL_SCALEMODE_PIXELART)
        hiResTextures[scale] = t
        return t
    }

    /// The window title's addition while art is built.
    var artTitle: String? {
        guard let b = artBuild else { return nil }
        let s = b.status
        return s.preparing ? L("Preparing {0}x Art", b.scale) : L("Building {0}x Art {1}%", b.scale, s.percent)
    }

    /// F1's row: the scale is used at once (rooms without art are enlarged); a missing pack is offered.
    func chooseArtScale(_ scale: Int) {
        store.set(scale, forKey: Self.artScaleKey)
        playLog.note("art scale \(scale)")
        redrawGame()
        if scale != 0 { offerArtBuild(scale: scale) }
    }

    /// Once per PC, after a game has started: the art is the biggest thing the shell can do, so say so (as the Mac app).
    func offerFirstArtBuild() {
        guard canBuildArt, store.object(forKey: Self.artOfferedKey) == nil, artBuild == nil, game != nil, !playLog.previousEndedUnexpectedly,
              environment["BIOFORGE_NO_ART_OFFER"] == nil, environment["BIOFORGE_SDL_SMOKE"] == nil,
              ![2, 4].contains(where: { PixelPackBuilder.isComplete(root: artRoot($0)) }) else { return }
        store.set(true, forKey: Self.artOfferedKey)
        let pressed = Dialogs.box(L("Build high-resolution art?"),
                                  L("BioForge can repaint the rooms and characters at 2x or 4x on this PC from your game files, keeping the original pixel-art look. It runs on the graphics card and takes about {0} minutes on a GeForce GTX 1070 from 2016 (newer cards are faster), and about 115 MB (2x) or 300 MB (4x). You can play while it builds; rooms switch to the new art as they’re ready. You can also do this later: F1, High-Resolution Art.", Self.buildMinutes),
                                  buttons: [L("Build 2x"), L("Build 4x"), L("Not Now")], window: window, warning: false)
        guard pressed == 0 || pressed == 1 else { return }
        let scale = pressed == 0 ? 2 : 4
        store.set(scale, forKey: Self.artScaleKey)
        startArtBuild(scale: scale)
    }

    /// How long a build took on the GTX 1070 the Windows build was tested with (44 minutes for 4x, 2026-11-22; 2x makes the same model
    /// calls), for the offers.
    static let buildMinutes = 45

    /// Asks before building a missing pack (HIG: say what will happen and let the player decide).
    func offerArtBuild(scale: Int) {
        guard canBuildArt, game != nil, artBuild?.scale != scale, !PixelPackBuilder.isComplete(root: artRoot(scale)) else { return }
        let older = FileManager.default.fileExists(atPath: artRoot(scale).appendingPathComponent("complete").path)
        let pressed = older
            ? Dialogs.box(L("Update the {0}x art?", scale), L("This version of BioForge makes smoother edges and adds monitor art. It rebuilds the {0}x art on this PC; you can keep playing while it builds.", scale),
                          buttons: [L("Build"), L("Not Now")], window: window, warning: false)
            : Dialogs.box(L("Build {0}x art?", scale), L("The art is made on this PC’s graphics card from your game files. You can keep playing while it builds, and rooms switch to the new art as they’re ready. It takes about {0} minutes on a GeForce GTX 1070 from 2016 (newer cards are faster), and about {1} MB of disk space.", Self.buildMinutes, scale == 2 ? 115 : 300),
                          buttons: [L("Build"), L("Not Now")], window: window, warning: false)
        if pressed == 0 { startArtBuild(scale: scale) }
    }

    /// Builds on a thread of its own at low priority; a build of the other scale is stopped first.
    func startArtBuild(scale: Int) {
        guard let make = makeUpscaler, let game, artBuild?.scale != scale else { return }
        if artBuild != nil { stopArtBuild() }
        let build = ArtBuild(scale: scale), pack = artPack(scale), root = artRoot(scale), first = session?.world.level, limits = artBuildLimits
        artBuild = build
        playLog.note("art build \(scale)x started")
        let thread = Thread {
            defer { build.finish() }
            do {
                let upscaler = try make()
                build.ready()
                try PixelPackBuilder(game: game, root: root, factor: scale, upscaler: upscaler, firstLevel: first,
                                     rooms: limits.rooms, monitors: limits.monitors, textureLimit: limits.textures)
                    .run(isCancelled: { build.cancelled }, progress: { build.progress($0) },
                         roomDone: { pack.forget(room: $0) }, monitorDone: { pack.forget(monitor: $0) })
            } catch { build.fail(error) }
        }
        thread.qualityOfService = .utility          // the game's frames come first
        thread.stackSize = 8 << 20
        thread.start()
        updateTitleNow()
    }

    /// Stop Building: the thread ends after its current frame; what is built stays and the next build carries on from there.
    func stopArtBuild() {
        guard let b = artBuild else { return }
        b.cancel()
        playLog.note("art build \(b.scale)x stopped")
    }

    /// Every frame: the progress into the title; a finished build is cleared, a failed one said.
    func pollArtBuild() {
        guard let b = artBuild else { return }
        let s = b.status
        guard s.finished else { updateTitleNow(); return }
        artBuild = nil
        artPacks[b.scale] = nil                     // read again: every new frame shows
        if let failure = s.failure {
            log.error("art", "\(b.scale)x build: \(failure)")
            playLog.note("art build \(b.scale)x failed: \(failure)")
            // Failing before the first picture is the graphics card or its driver (no DirectX 12): say that, not the runtime's message.
            let text = s.preparing ? L("This PC’s graphics card can’t build it: it needs a DirectX 12 graphics card with current drivers. The game plays on with the original art.") : failure
            Dialogs.box(L("The {0}x art couldn’t be built.", b.scale), text, window: window)
        } else if !b.cancelled {
            playLog.note("art build \(b.scale)x finished")
        }
        updateTitleNow()
        needsRedrawArt()
    }

    /// Quitting: stop the build and give it a moment to finish its frame (frames are written whole, so a later start carries on).
    func endArtBuild() {
        guard let b = artBuild else { return }
        b.cancel()
        _ = b.wait(seconds: 10)
        artBuild = nil
    }
}
