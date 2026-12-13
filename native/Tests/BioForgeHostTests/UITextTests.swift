import BioForgeCore
import Foundation
import Testing
@testable import BioForgeHost

/// The port's own texts in German, French and Spanish (UIText, UITextTable). Each test passes the language itself, so none changes
/// UIText.language under the other tests.
@MainActor
struct UITextTests {
    private static let others = ["G", "F", "S"]

    @Test func englishIsTheKeyAndArgumentsAreFilledIn() {
        #expect(UIText.text("Keypad {0}", language: "E", ["8"]) == "Keypad 8")
        #expect(UIText.text("Keypad {0}", language: "G", ["8"]) == "Ziffernblock 8")
        #expect(UIText.text("Slot {0}: {1}", language: "F", ["3", "disk full"]) == "Emplacement 3 : disk full")
        #expect(UIText.text("Not in the table", language: "G") == "Not in the table")
        #expect(UIText.text("Settings…", language: "X") == "Settings…")
    }

    /// Every translation keeps the English text's placeholders, and none is empty.
    @Test func everyTranslationKeepsItsPlaceholders() throws {
        let placeholder = try Regex(#"\{\d\}"#)
        for (english, translations) in UITextTable.entries {
            #expect(translations.count == 3, "\(english)")
            let wanted = english.matches(of: placeholder).map { String(english[$0.range]) }.sorted()
            for t in translations {
                #expect(!t.isEmpty && t.matches(of: placeholder).map { String(t[$0.range]) }.sorted() == wanted, "\(english) -> \(t)")
            }
        }
    }

    /// The controls, the controller buttons and the settings screen's rows all have translations: no English left on those screens.
    @Test func theSettingsScreensAreTranslated() {
        let titles = KeyBindings.controls.flatMap { [$0.title, $0.group] } + PadButton.allCases.map(\.englishTitle).filter { $0.count > 1 }
            + SettingsScreen.MainRow.allCases.map(\.rawValue)
        for t in titles { #expect(UITextTable.entries[t] != nil, "\(t)") }
    }

    @Test func spanishIsTheInterfaceOnlyAndRemembered() {
        let store = MemoryStore()
        #expect(UIText.current(game: "G", store: store, preferred: ["de-DE"]) == "G")
        #expect(UIText.current(game: "E", store: store, preferred: ["es-ES"]) == "S")      // until the player chooses, a Spanish system
        let chosen = UIText.choose("S", store: store)
        #expect(chosen.game == "E" && chosen.interface == "S")
        #expect(UIText.current(game: "E", store: store, preferred: ["en"]) == "S")
        let french = UIText.choose("F", store: store)
        #expect(french.game == "F" && french.interface == "F")
        #expect(UIText.current(game: "F", store: store, preferred: ["es-ES"]) == "F")
    }

    @Test func theGameLanguageBeforeAFolderIsOpen() {
        let store = MemoryStore()
        #expect(UIText.gameLanguage(store: store, preferred: ["fr-CA", "en"]) == "F")
        #expect(UIText.gameLanguage(store: store, preferred: ["es"]) == "E")
        store.set("G", forKey: "Language")
        #expect(UIText.gameLanguage(store: store, preferred: ["fr"]) == "G")
    }

    // MARK: the settings screen's font

    private var font: CaptionFont? {
        guard let game = hostGame else { return nil }
        return try? CaptionFont(game.read(SettingsScreen.fontFile))
    }

    /// The texts SMALL.FNT draws: the screen's own, the controls and the key and button names.
    private static var screenTexts: [String] {
        let screen = ["That key can’t be used.", "Square Pixels", ", building", "Reset to Defaults", "Back", "Press a key for {0} - Escape cancels",
                      "Press a button for {0} - D-pad cancels", "D-pad: choose   A: select   B: back", "Arrows: choose and change   Enter: select   Esc: back",
                      "Settings", "Keyboard Controls", "Controller", "On", "Off", "No SoundFont (.sf2) found: AdLib plays. See the log.",
                      "Preparing {0}x art. Return stops.", "Building {0}x art: {1}%. Return stops.", "Cross", "Circle", "Square", "Triangle",
                      "Keypad {0}", "Keypad Enter", "Space", "Return", "Tab", "Forward Delete", "Left Shift", "Right Shift", "Left Ctrl", "Right Ctrl",
                      "Left Alt", "Right Alt", "Home", "End", "PageUp", "PageDown", "Up", "Down", "Left", "Right", "Backspace", "Insert", "Escape"]
        return screen + KeyBindings.controls.map(\.title) + PadButton.allCases.map(\.englishTitle) + SettingsScreen.MainRow.allCases.map(\.rawValue)
    }

    @Test(.enabled(if: hostGame != nil, "BIOFORGE_DATA is not set; point it at the BioForge game folder"))
    func everyLetterOnTheSettingsScreenHasAGlyph() throws {
        let font = try #require(font)
        for english in Self.screenTexts {
            for language in Self.others {
                let t = UIText.text(english, language: language)
                for g in SettingsScreen.fontGlyphs(t, font) where g.scalar != " " { #expect(font.glyph(g.scalar) != nil, "\(t): \(g.scalar)") }
            }
        }
        #expect(SettingsScreen.fontScalars("Straße", font).map { Character($0) } == Array("Strasse"))
        #expect(SettingsScreen.fontGlyphs("Ñ", font).first?.mark != nil && SettingsScreen.fontGlyphs("¿", font).first?.mark?.flip == true)
    }

    /// The controls' names fit their column (160 px on the keys page) unless the English one doesn't either; the screen's lines fit the screen.
    @Test(.enabled(if: hostGame != nil, "BIOFORGE_DATA is not set; point it at the BioForge game folder"))
    func translationsFitTheSettingsScreen() throws {
        let font = try #require(font)
        for c in KeyBindings.controls {
            for language in Self.others {
                let t = UIText.text(c.title, language: language)
                #expect(SettingsScreen.width(t, font) <= max(160, SettingsScreen.width(c.title, font)), "\(t)")
            }
        }
        for english in Self.screenTexts {
            for language in Self.others {
                let t = UIText.text(english, language: language)
                #expect(SettingsScreen.width(t, font) <= 296, "\(t)")
            }
        }
    }

    /// An accented letter is the plain one with pixels over it: Ä draws more than A, at the same width.
    @Test(.enabled(if: hostGame != nil, "BIOFORGE_DATA is not set; point it at the BioForge game folder"))
    func accentsAreDrawnOverThePlainLetter() throws {
        let font = try #require(font)
        #expect(SettingsScreen.width("Ä", font) == SettingsScreen.width("A", font))
        func lit(_ keyName: String) -> Int {                  // the keys page, every key named `keyName`
            let screen = SettingsScreen(host: NamingHost(keyName))
            screen.open()
            for _ in 0..<(screen.mainRows.firstIndex(of: .keyboard) ?? 0) { screen.handle(.down) }
            screen.handle(.activate)
            var rgba = (0..<320 * 200).flatMap { _ in [0, 0, 0, 255] as [UInt8] }
            screen.render(into: &rgba, font: font)
            return stride(from: 0, to: rgba.count, by: 4).filter { rgba[$0] > 100 }.count
        }
        #expect(lit("ÄÖÜ") > lit("AOU"))
    }
}

/// A settings host whose every key has the same name.
@MainActor
private final class NamingHost: SettingsScreenHost {
    var fullScreen = false, correctAspect = true, muted = false, readableText = false, language = "E"
    var music: MusicArrangement?
    var musicNote: String?
    var keyBindings = KeyBindings(), padBindings = PadBindings()
    let name: String
    init(_ name: String) { self.name = name }
    func keyName(_ usage: UInt16) -> String { name }
    func padLabel(_ b: PadButton) -> String { name }
}
