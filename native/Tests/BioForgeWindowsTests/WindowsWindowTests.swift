// The window on Windows' own video driver and the renderer SDL picks there (Direct3D), not the offscreen one: the picture read back from the
// screen against the 320x200 one the shell uploaded. A window opens for a few seconds and goes full screen once.
import BioForgeCore
import BioForgeHost
import CSDL3
import Foundation
import Testing
@testable import BioForgeSDLShell

private let fullScreenFlag: SDL_WindowFlags = 0x1          // SDL_WINDOW_FULLSCREEN

/// The screen against the uploaded picture, through the shell's own layout.
private struct Comparison {
    var litBars = 0                 // pixels outside the picture that aren't black
    var checked = 0, exact = 0      // pixels a full output pixel away from every edge between two different game pixels, and how many show that game pixel's colour

    var sharpness: Double { checked == 0 ? 0 : Double(exact) / Double(checked) }

    @MainActor
    init(_ shot: Shot, _ shell: SDLShell) {
        let l = shell.layout, r = l.rect, s = l.scale, sy = l.scale * l.aspectY
        let source = shell.rgba
        func game(_ x: Int, _ y: Int) -> (r: Int, g: Int, b: Int) {
            let i = (y * Framebuffer.width + x) * 4
            return (Int(source[i]), Int(source[i + 1]), Int(source[i + 2]))
        }
        for oy in 0..<shot.height {
            for ox in 0..<shot.width {
                let cx = Double(ox) + 0.5, cy = Double(oy) + 0.5
                let p = shot.pixel(ox, oy)
                guard let g = l.gamePoint(x: cx, y: cy) else {
                    if p.r + p.g + p.b > 0 { litBars += 1 }
                    continue
                }
                // PIXELART blends only within about one output pixel of an edge between game pixels; further in, the colour is exact. A blurring
                // (linear) scale blends there too, wherever the neighbour differs, and that is what this counts.
                let fx = (cx - r.x) / s, fy = (cy - r.y) / sy
                let edgeX = min(fx - fx.rounded(.down), fx.rounded(.up) - fx) * s, edgeY = min(fy - fy.rounded(.down), fy.rounded(.up) - fy) * sy
                guard edgeX >= 1, edgeY >= 1 else { continue }
                let want = game(g.x, g.y)
                let neighbours = [(g.x - 1, g.y), (g.x + 1, g.y), (g.x, g.y - 1), (g.x, g.y + 1)]
                    .filter { $0.0 >= 0 && $0.0 < Framebuffer.width && $0.1 >= 0 && $0.1 < Framebuffer.height }
                guard neighbours.contains(where: { game($0.0, $0.1) != want }) else { continue }
                checked += 1
                if abs(p.r - want.r) <= 2 && abs(p.g - want.g) <= 2 && abs(p.b - want.b) <= 2 { exact += 1 }
            }
        }
    }
}

@MainActor
@Suite(.enabled(if: dataFolder != nil, "BIOFORGE_DATA is not set; point it at the BioForge game folder"), .serialized)
struct WindowsWindowTests {
    /// A started game at the opening's planet and ship (the smoke run's picture), after 900 frames.
    private func opening(_ rig: WindowsRig) throws -> SDLShell {
        let shell = try rig.shell()
        shell.start()
        try #require(shell.session != nil, "no game started")
        shell.step(900)
        return shell
    }

    private func outputSize(_ shell: SDLShell) -> (w: Int, h: Int) {
        var w: Int32 = 0, h: Int32 = 0
        SDL_GetCurrentRenderOutputSize(shell.renderer, &w, &h)
        return (Int(w), Int(h))
    }

    /// The picture is 4:3 and fills the output on one axis.
    private func expectFourByThree(_ shell: SDLShell, sourceLocation: SourceLocation = #_sourceLocation) {
        let l = shell.layout, r = l.rect
        #expect(abs(r.w / r.h - 4.0 / 3.0) < 0.01, "picture \(r.w)x\(r.h)", sourceLocation: sourceLocation)
        #expect(abs(r.w - l.width) < 1 || abs(r.h - l.height) < 1, "picture \(r.w)x\(r.h) in \(l.width)x\(l.height)", sourceLocation: sourceLocation)
    }

    @Test func theWindowUsesWindowsVideoAndAHardwareRenderer() throws {
        let rig = try WindowsRig(); defer { rig.clean() }
        let shell = try rig.shell(); defer { shell.shutdown() }
        shell.start()
        #expect(String(cString: SDL_GetCurrentVideoDriver()) == "windows")
        let renderer = String(cString: SDL_GetRendererName(try #require(shell.renderer)))
        print("renderer: \(renderer)")
        #expect(renderer != "software")
        #expect(outputSize(shell) == (960, 720) || outputSize(shell).w > 960)          // 960x720, more pixels on a scaled display
    }

    @Test func theWindowShowsThePictureSharpAt4to3() throws {
        let rig = try WindowsRig(); defer { rig.clean() }
        let shell = try opening(rig); defer { shell.shutdown() }
        expectFourByThree(shell)
        let shot = try shell.screenShot()
        #expect(shot.width == Int(shell.layout.width) && shot.height == Int(shell.layout.height))
        let c = Comparison(shot, shell)
        print("window \(shot.width)x\(shot.height): \(c.exact) of \(c.checked) checked pixels exact")
        #expect(c.litBars == 0)
        #expect(c.checked > 1000 && c.sharpness > 0.98)
    }

    @Test func aResizeKeepsThePictureAt4to3() throws {
        let rig = try WindowsRig(); defer { rig.clean() }
        let shell = try opening(rig); defer { shell.shutdown() }
        let window = try #require(shell.window)
        SDL_SetWindowSize(window, 1280, 720)                      // 16:9: the window keeps 4:3 (SDL_SetWindowAspectRatio), or the picture gets bars
        SDL_SyncWindow(window)
        shell.settle()
        shell.step(1)                                             // the resize redraws
        expectFourByThree(shell)
        let shot = try shell.screenShot()
        let c = Comparison(shot, shell)
        print("asked for 1280x720, got \(shot.width)x\(shot.height): \(c.exact) of \(c.checked) checked pixels exact")
        #expect(c.litBars == 0)
        #expect(c.checked > 1000 && c.sharpness > 0.98)
        SDL_SetWindowSize(window, 320, 200)                       // below the minimum
        SDL_SyncWindow(window)
        shell.settle()
        var w: Int32 = 0, h: Int32 = 0
        SDL_GetWindowSize(window, &w, &h)
        #expect(w >= 640 && h >= 480, "window \(w)x\(h)")
    }

    /// Switching Aspect Ratio (F1) keeps the window's width and sets its height, as the Mac app does: switching back and forth leaves it as it was.
    @Test func switchingTheAspectRatioKeepsTheWindowsWidth() throws {
        let rig = try WindowsRig(); defer { rig.clean() }
        let shell = try rig.shell(); defer { shell.shutdown() }
        shell.start()
        let window = try #require(shell.window)
        func size() -> (w: Int32, h: Int32) {
            SDL_SyncWindow(window)
            shell.settle()
            var w: Int32 = 0, h: Int32 = 0
            SDL_GetWindowSize(window, &w, &h)
            return (w, h)
        }
        let start = size()
        let settings = SettingsAdapter(shell)
        for round in 1...3 {
            settings.correctAspect = false
            let square = size()
            #expect(square.w == start.w && abs(Double(square.h) - Double(start.w) / 1.6) <= 1, "round \(round): square pixels \(square)")
            settings.correctAspect = true
            let tall = size()
            #expect(tall == start, "round \(round): 4:3 \(tall), started at \(start)")
        }
    }

    @Test func fullScreenFillsTheDisplaySharpAndComesBack() throws {
        let rig = try WindowsRig(); defer { rig.clean() }
        let shell = try opening(rig); defer { shell.shutdown() }
        let window = try #require(shell.window)
        let windowed = outputSize(shell)
        shell.setFullScreen(true)
        SDL_SyncWindow(window)
        shell.settle(1)
        shell.step(1)
        #expect(SDL_GetWindowFlags(window) & fullScreenFlag != 0)
        let mode = try #require(SDL_GetCurrentDisplayMode(SDL_GetDisplayForWindow(window))).pointee
        let display = (w: Int((Float(mode.w) * mode.pixel_density).rounded()), h: Int((Float(mode.h) * mode.pixel_density).rounded()))
        #expect(outputSize(shell) == display, "output \(outputSize(shell)) on a \(display) display")
        expectFourByThree(shell)
        let shot = try shell.screenShot()
        let c = Comparison(shot, shell)
        print("full screen \(shot.width)x\(shot.height), \(shell.layout.scale)x: \(c.exact) of \(c.checked) checked pixels exact")
        #expect(c.litBars == 0)
        #expect(c.checked > 10_000 && c.sharpness > 0.98)
        shell.setFullScreen(false)
        SDL_SyncWindow(window)
        shell.settle(1)
        #expect(SDL_GetWindowFlags(window) & fullScreenFlag == 0)
        #expect(outputSize(shell) == windowed)
    }
}
