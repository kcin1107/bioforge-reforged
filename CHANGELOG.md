# Changelog

## 0.2.1 (preview, 2026-12-14)

- Windows: the program in the zip is now `BioForge.exe` (it was `BioForgeSDL.exe`), so it's easy to find among the DLLs. The readme and the player guide say that nothing is installed or downloaded, to extract the zip before starting, what SmartScreen asks, and what Smart App Control does.
- Windows: when the graphics card can't build High-Resolution Art (no DirectX 12), the message says so in plain words instead of showing the runtime's error.
- All downloads were rebuilt after the release with the GOG release's icon, the robotic hand. The game code is the same.

## 0.2.0 (preview, 2026-12-13)

- High-Resolution Art now uses Venomalia's HDcube v4Digital (model A) instead of v1, with the author's permission. It keeps fine dithering as grain and draws painted markings and edges more cleanly, but it repaints about a third of the pixels differently, so the art looks different. Art built by an earlier version is offered for building again, and only your art folder is touched.
- The app's own menus, settings, help and messages follow Game > Language: English, German or French, plus Spanish for the app's texts (the game then plays in English). On Windows and Linux the F1 screen and the message boxes too.
- Fixed: the letters on monitors, the PIMM and in the options and difficulty dialogs ran into each other. They now have the original's one pixel between them, with or without Readable Text.

## 0.1.0 (preview)

### The Windows zip (added to the release on 2026-11-22)

Built from a later commit with the same game code as the other downloads, plus:

- High-Resolution Art (2x or 4x), as on the Mac. The first game offers to build it, and F1 > High-Resolution Art chooses Off, 2x or 4x. It is built on the graphics card (DirectML, any DirectX 12 card) from your game files with Venomalia's HDcube model while you play: about 45 minutes on a GeForce GTX 1070. The zip carries ONNX Runtime, DirectML and the model, about 100 MB in all.
- Fixed: switching Aspect Ratio in F1 no longer makes the window smaller each time (also in the Linux code; the Linux AppImages get it when they are rebuilt, which CI now does).
- Paths in messages and logs use backslashes.

### Added

- A native macOS app that plays BioForge from your own copy of the game. It asks for your game folder, checks the files and remembers the folder. No game data is included. Signed and notarized, for Apple silicon and Intel Macs (macOS 14 or later).
- The whole game, from the intro to the ending, with the original's keys, sound effects, subtitles, and music (General MIDI or the original AdLib arrangement). The recorded full run replays in the app's code from start to ending; nobody has yet played it to the end by hand.
- Keys that work on a MacBook with no numpad, remappable in Settings > Controls. Game controllers.
- The PIMM screens (inventory, diagnostics, journal), monitors with live camera feeds, and the original options dialog with nine save slots.
- Autosaves on each level change (the newest five; File > Open Autosave…).
- Game > Language: English, German or French voices and text, from the translations in your game files.
- Readable Text and High-Resolution Art (2x or 4x), both optional and off by default. The art is built on your Mac from your game files, with Venomalia's HDcube model.
- Help > BioForge Help and Help > Report a Bug…, which writes a zip you attach yourself. Nothing is sent anywhere.
- [PLAYER_GUIDE.md](PLAYER_GUIDE.md) and [KNOWN_DIFFERENCES.md](KNOWN_DIFFERENCES.md).
- A preview for Windows, Linux and the Steam Deck: a smaller app on SDL3 with the same game, keys, controllers and saves, packaged as a Windows zip and a Linux AppImage. General MIDI there needs your own SoundFont (.sf2); without one it plays the AdLib music. See the player guide.

### Save compatibility

- Saves use the original's `GAMEn.IM1` format both ways. The app loads the DOS game's saves, and the DOS game loads the app's saves.
- A save made by the app also holds the app's running scripts. The DOS game does not resume those scripts; the app does.
- After a load, every animation starts again from its first frame, as in the DOS game. The game clock restarts, and random events can turn out differently.
- A save doesn't keep an open monitor.
- No promise is made yet that later versions will load saves from this one.

### Known issues

- Only Easy was played through. Medium and Hard have every difficulty effect of the original, but nobody has played them to the end, and they are not part of the beta.
- This is a preview: the scripted playthrough reaches the ending in every build, but nobody has played to the end by hand yet.
- Game controllers have not been tried with real hardware. The Linux AppImage has run only in containers, and the Steam Deck has not been tried. The Windows build passed its automated tests, its smoke runs and a High-Resolution Art build on a real PC (Windows 10, GeForce GTX 1070); the hand checks of the zip itself are still in progress.
- Some fights may feel a little harder than the original: Guard 1 starts more attacks in the port than in the original's samples.
- After a load, the music stays silent until the next music cue.
- Only the GOG release 2.1.0.14 (English) is recognised. Other files are reported as different, and the game still starts.
- The other differences are in [KNOWN_DIFFERENCES.md](KNOWN_DIFFERENCES.md).
