// The texts the shell shows about the game folder and failed saves, so every host says the same thing. (message, info) pairs are an
// alert's bold line and its detail; the `problem` strings fill the empty window. In the interface language (UIText).
import Foundation

public enum HostText {
    /// "a, b, c, d, e and 2 more": the first five names of a long list.
    public static func missingList(_ names: [String]) -> String {
        names.prefix(5).joined(separator: ", ") + (names.count > 5 ? L(" and {0} more", names.count - 5) : "")
    }

    public static func incompleteEmptyState(folder: String, missing: [String]) -> String {
        missing.count == 1 ? L("The game data in “{0}” is incomplete: {1} is missing. Choose another folder.", folder, missingList(missing))
            : L("The game data in “{0}” is incomplete: {1} are missing. Choose another folder.", folder, missingList(missing))
    }

    public static func incompleteAlert(folder: String, missing: [String]) -> (message: String, info: String) {
        (L("The game data is incomplete."), L("Missing from “{0}”: {1}.", folder, missingList(missing)) + "\n\n" + L("Reinstall the game or choose another folder."))
    }

    public static func unknownDataNotice(unknown: [String]) -> (message: String, info: String) {
        (L("The game files differ from the tested release."),
         L("These files aren’t the ones in the GOG release 2.1.0.14 BioForge was tested with: {0}. The game may still work. Help > Report a Bug lists them.", missingList(unknown)))
    }

    /// What the player was last told about: the folder and the unknown files, so the notice comes once per folder and file list.
    public static func unknownDataFingerprint(folderPath: String, unknown: [String]) -> String { ([folderPath] + unknown).joined(separator: "\n") }

    public static func folderGone(path: String) -> String { L("The game folder used last time can’t be found: {0}. If you moved it, choose it again.", path) }

    public static func notAGameFolder(name: String) -> (message: String, info: String) {
        (L("“{0}” isn’t a BioForge game folder.", name),
         L("Choose the folder that contains BIOFORGE.EXE and a ROOMS folder. In a GOG installation it’s the Bioforge folder inside the app folder."))
    }

    public static func unreadableData(folder: String) -> String {
        L("The game data in “{0}” couldn’t be read. Make sure the installation is complete, or choose another folder.", folder)
    }

    public static func unreadableAlert(error: String, folderPath: String) -> (message: String, info: String) {
        (L("BioForge couldn’t read the game data."), "\(error)\n\n" + L("Folder: {0}", folderPath))
    }

    public static func fileError(load: Bool, slot: Int, reason: String) -> (message: String, info: String) {
        load ? (L("The saved game couldn’t be loaded."), L("Slot {0}: {1}", slot, reason))
             : (L("The game couldn’t be saved."), L("Slot {0}: {1}", slot, reason) + "\n\n" + L("Any earlier save in that slot is unchanged."))
    }
}
