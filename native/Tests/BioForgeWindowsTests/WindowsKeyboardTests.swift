// Opt-in (BIOFORGE_WINDOWS_KEYS=1): keys sent through Windows itself (SendInput, as scan codes), so they arrive as a keyboard's do, with
// Windows' own handling of Alt, Alt+Enter and Alt+Tab on the way; the other suites push SDL events and skip all of that. It takes the
// keyboard focus and switches windows for a few seconds: don't type while it runs. A key is only sent while the game's window has the focus.
import BioForgeCore
import BioForgeHost
import CSDL3
import Foundation
import Testing
import WinSDK
@testable import BioForgeSDLShell

private let keysEnabled = ProcessInfo.processInfo.environment["BIOFORGE_WINDOWS_KEYS"] == "1"

/// Set-1 scan codes, as a PC keyboard sends them (the arrows are extended).
private enum Scan {
    static let alt: WORD = 0x38, enter: WORD = 0x1C, tab: WORD = 0x0F, f11: WORD = 0x57, right: WORD = 0x4D
}

/// HID usages, as the router keeps them.
private enum Usage {
    static let leftAlt: UInt16 = 0xE2, right: UInt16 = 0x4F
}

private func send(_ scan: WORD, extended: Bool = false, up: Bool) {
    var input = INPUT()
    input.type = DWORD(INPUT_KEYBOARD)
    input.ki.wScan = scan
    input.ki.dwFlags = DWORD(KEYEVENTF_SCANCODE) | (extended ? DWORD(KEYEVENTF_EXTENDEDKEY) : 0) | (up ? DWORD(KEYEVENTF_KEYUP) : 0)
    SendInput(1, &input, Int32(MemoryLayout<INPUT>.size))
}

@MainActor
@Suite(.enabled(if: dataFolder != nil, "BIOFORGE_DATA is not set; point it at the BioForge game folder"),
       .enabled(if: keysEnabled, "set BIOFORGE_WINDOWS_KEYS=1 to send keys through Windows (takes the keyboard focus)"), .serialized)
struct WindowsKeyboardTests {
    /// A started, muted game whose window has the keyboard focus.
    private func focused(_ rig: WindowsRig) throws -> SDLShell {
        rig.store.set(true, forKey: "Muted")
        let shell = try rig.shell()
        shell.start()
        try #require(shell.session != nil, "no game started")
        try takeFocus(shell)
        return shell
    }

    private func hasFocus(_ shell: SDLShell) -> Bool { shell.window != nil && SDL_GetKeyboardFocus() == shell.window }

    /// Raises the window until it has the keyboard focus (Windows lets a process take the foreground once it has sent input).
    private func takeFocus(_ shell: SDLShell) throws {
        for _ in 0..<5 where !hasFocus(shell) {
            send(0, up: true)                                    // a no-op input event lifts Windows' foreground lock for this process
            SDL_RaiseWindow(shell.window)
            shell.settle(0.4)
        }
        try #require(hasFocus(shell), "the window never got the keyboard focus, so no keys were sent")
    }

    /// Down or up, only while the game's window has the focus (so no key lands in another program), then Windows' messages.
    private func key(_ shell: SDLShell, _ scan: WORD, extended: Bool = false, up: Bool) throws {
        try #require(hasFocus(shell), "the window lost the keyboard focus")
        send(scan, extended: extended, up: up)
        shell.settle(0.15)
    }

    private func tap(_ shell: SDLShell, _ scan: WORD, extended: Bool = false) throws {
        try key(shell, scan, extended: extended, up: false)
        try key(shell, scan, extended: extended, up: true)
    }

    @Test func anArrowReachesTheGameAndLetsGo() throws {
        let rig = try WindowsRig(); defer { rig.clean() }
        let shell = try focused(rig); defer { shell.shutdown() }
        try key(shell, Scan.right, extended: true, up: false)
        #expect(shell.input.heldKeys.contains(Usage.right))
        try key(shell, Scan.right, extended: true, up: true)
        #expect(!shell.input.heldKeys.contains(Usage.right))
    }

    /// An Alt tap (a punch with no direction) leaves no Alt held and the next arrow reaches the game. (Checked 2026-11-22 on Windows 10: this
    /// holds even with SDL_WINDOWS_ENABLE_MENU_MNEMONICS=1, so it guards the behaviour, not SDL's menu setting in particular.)
    @Test func anArrowAfterAnAltTapReachesTheGame() throws {
        let rig = try WindowsRig(); defer { rig.clean() }
        let shell = try focused(rig); defer { shell.shutdown() }
        try tap(shell, Scan.alt)
        #expect(!shell.input.heldKeys.contains(Usage.leftAlt))
        try key(shell, Scan.right, extended: true, up: false)
        #expect(shell.input.heldKeys.contains(Usage.right))
        try key(shell, Scan.right, extended: true, up: true)
        #expect(hasFocus(shell))
    }

    @Test func altWithAnArrowHoldsBothThroughTheTicks() throws {
        let rig = try WindowsRig(); defer { rig.clean() }
        let shell = try focused(rig); defer { shell.shutdown() }
        try key(shell, Scan.alt, up: false)
        try key(shell, Scan.right, extended: true, up: false)
        shell.step(3)                                            // the ticks check the modifiers against SDL's state (dropReleasedModifiers)
        #expect(shell.input.heldKeys.isSuperset(of: [Usage.leftAlt, Usage.right]))
        try key(shell, Scan.right, extended: true, up: true)
        try key(shell, Scan.alt, up: true)
        shell.step(1)
        #expect(shell.input.heldKeys.isDisjoint(with: [Usage.leftAlt, Usage.right]))
    }

    @Test func altEnterAndF11SwitchFullScreen() throws {
        let rig = try WindowsRig(); defer { rig.clean() }
        let shell = try focused(rig); defer { shell.shutdown() }
        func altEnter() throws {
            try key(shell, Scan.alt, up: false)
            try tap(shell, Scan.enter)
            try key(shell, Scan.alt, up: true)
            shell.settle(0.8)
        }
        try altEnter()
        #expect(shell.fullScreen)
        try altEnter()
        #expect(!shell.fullScreen)
        try tap(shell, Scan.f11); shell.settle(0.8)
        #expect(shell.fullScreen)
        try tap(shell, Scan.f11); shell.settle(0.8)
        #expect(!shell.fullScreen)
        #expect(hasFocus(shell))
    }

    @Test func altTabPausesTheGameAndItsSoundAndComingBackResumes() throws {
        let rig = try WindowsRig(); defer { rig.clean() }
        let shell = try focused(rig); defer { shell.shutdown() }
        try #require(shell.audio.isOpen, "no audio device")
        shell.realtime(seconds: 0.5)
        func altTab() {
            send(Scan.alt, up: false); send(Scan.tab, up: false); send(Scan.tab, up: true); send(Scan.alt, up: true)
            shell.settle(1)
        }
        try #require(hasFocus(shell))
        altTab()                                                  // to the window behind (the terminal that started the tests)
        #expect(!shell.focused && shell.suspended)
        let tick = shell.session?.vm.tick
        shell.realtime(seconds: 0.3)
        let frames = shell.audio.effectFrames
        shell.realtime(seconds: 0.5)
        #expect(shell.session?.vm.tick == tick)                   // no ticks in the background
        #expect(shell.audio.effectFrames == frames)               // and no sound
        altTab()                                                  // back: Alt+Tab goes to the window used last
        if !hasFocus(shell) { try takeFocus(shell) }
        #expect(shell.focused && !shell.suspended)
        shell.realtime(seconds: 0.5)
        #expect(shell.audio.effectFrames > frames)
        #expect(shell.session?.vm.tick != tick)
    }
}
