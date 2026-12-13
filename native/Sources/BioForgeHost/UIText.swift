// The port's own texts (menus, settings, dialogs, help) in the game's language: English, German or French, as Game > Language
// (Settings.language) sets it, and Spanish, which the original doesn't have: choosing Español plays the game in English with the port's
// texts in Spanish. Every text is looked up by its English wording in UITextTable; a text with no entry stays English.
// `{0}`, `{1}`… in a text are its arguments, in the order given.
import BioForgeCore
import Foundation

public enum UIText {
    /// "E", "G", "F" or "S": the texts the shells show now. Set by the shell at launch and on every language change.
    nonisolated(unsafe) public static var language = "E"

    /// The choices of Game > Language and the settings screen's Language row, each in its own language.
    public static let choices: [(code: String, name: String)] = [("E", "English"), ("G", "Deutsch"), ("F", "Français"), ("S", "Español")]

    /// The settings key that says the port's texts are Spanish (the game itself then runs in English).
    public static let spanishKey = "SpanishInterface"

    /// The interface language for the game's language: Spanish when the player chose it, or, until they choose, when the system's first
    /// language is Spanish.
    public static func current(game: String, store: SettingsStore, preferred: [String] = Locale.preferredLanguages) -> String {
        if store.object(forKey: spanishKey) != nil ? store.bool(forKey: spanishKey) : preferred.first?.hasPrefix("es") == true { return "S" }
        return Settings.languages.contains(game) ? game : "E"
    }

    /// The game's language before a game folder is open: the one chosen earlier, else the system's (German or French), else English.
    public static func gameLanguage(store: SettingsStore, preferred: [String] = Locale.preferredLanguages) -> String {
        if let l = store.string(forKey: "Language"), Settings.languages.contains(l) { return l }
        let first = preferred.first ?? ""
        return first.hasPrefix("de") ? "G" : first.hasPrefix("fr") ? "F" : "E"
    }

    /// A choice from Game > Language: the game's language and the Spanish flag. Spanish plays the game in English.
    public static func choose(_ code: String, store: SettingsStore) -> (game: String, interface: String) {
        store.set(code == "S", forKey: spanishKey)
        return (code == "S" ? "E" : code, code)
    }

    /// `english` in `language`, with `{n}` replaced by `args[n]`.
    public static func text(_ english: String, language: String, _ args: [String] = []) -> String {
        let index = ["G": 0, "F": 1, "S": 2][language]
        var s = index.flatMap { UITextTable.entries[english]?[$0] } ?? english
        for (i, a) in args.enumerated() { s = s.replacingOccurrences(of: "{\(i)}", with: a) }
        return s
    }
}

/// `english` in the current interface language (UIText.language), with `{0}`, `{1}`… replaced by `args`.
public func L(_ english: String, _ args: any CustomStringConvertible...) -> String {
    UIText.text(english, language: UIText.language, args.map(\.description))
}
