# The Mac app in detail

## The Mac app

The Mac app has:

- the original's keys (remappable) and game controller support;
- sound effects, and General MIDI or the original AdLib music;
- subtitles, the PIMM screens and monitors;
- the original options dialog with nine save slots in the DOS game's own `GAMEn.IM1` format, plus per-level autosaves;
- Game > Language (English, German, French), which also sets the language of the app's own menus and windows (plus Spanish for those);
- optional Readable Text, and High-Resolution Art at 2x or 4x (built on the Mac, or on a Windows PC's graphics card, from your own game files);
- Help > Report a Bug.

### Game folder

On first launch the app asks for your BioForge folder and remembers it. If you choose a folder above it, such as a GOG
installation's top folder, the app finds the game folder inside. If the folder later goes missing, or its data can't be read,
the window says so and offers the folder picker again. File > Open Game Folder… (⌘O) changes the folder.

Each time a folder opens, the app checks the size and MD5 of the first 5000 bytes of every game file it needs (BIOFORGE.EXE
and the data folders). The table is `KnownData.swift`, made from the GOG release 2.1.0.14, English, the only release known.

- If files are missing, the game won't start, and the app names them.
- If files differ, the game starts anyway, and the app says so once, naming the first few.
- The log and Report a Bug list them.

The game pauses while the app is in the background or minimized.

### Controls

BioForge > Settings… (⌘,) remaps the controls; the game pauses while it is open. Each control has a key and an alternate,
saved by the app. Bindings are stored as USB HID key usages (what SDL uses). The app converts bindings that earlier builds
saved as Mac key codes, once.

Help > BioForge Help (⌘?) explains setup, saving and the controls with your current keys. Help > Keyboard Controls… opens the
key settings.

Controls follow the original's keys. The defaults need no numpad:

| Key | Action |
| --- | --- |
| Arrows | Walk and turn (Fn+arrows = Home/End/PgUp/PgDn). |
| Shift | Run. |
| C | Toggle combat. |
| Space | Use. Space uses a held item, including scripted combinations with nearby objects, such as using the fork on the cell panel. |
| Enter | Pick up the item in front of Lex or put down what he holds, as in the original. |
| The eight direction keys, in combat | Attack. |
| Holding A, in combat | Kicks. A stands in for the original's Ctrl, since Control+arrows are Mission Control shortcuts. |
| Holding Option (Alt), in combat | Punches. |
| `/` (keypad 5) | Shoot. |
| P | Open the personal monitor, after Lex wakes. |
| I, D, J | Open the monitor's inventory, diagnostics and journal pages. |
| O, S, L, R | The original's option keys: options, save, load, the credits. |
| Option+X | Ask to exit. |
| Escape | Open the options dialog (a port addition, see below). |
| Option+V | Show the game's build caption, as in the original, once the one currently showing ends. |
| Shift or Option with `,`/`.` (or keypad −/+) | Step gamma. |

The numpad and Control keys stay bound as alternates. Items on the floor and in Lex's hands are drawn.

### Display

The picture fills the window at any size, keeping its shape, with crisp pixel edges.

- View > Correct Aspect Ratio toggles 4:3.
- View > High-Resolution Art: see [High-resolution art](hd-art.md#high-resolution-art).
- View > Readable Text: see [Readable Text](#readable-text).

### Language

Game > Language switches speech and text between English, Deutsch and Français, as the original's installer did with
`language=` in `INSTALL.OPT`. That setting picks the first choice; GOG's is English.

The voices (`SOUND/<E|G|F>SAMPLES.FLX`), subtitles and captions, monitors and the options dialog change at once. An open
options dialog changes on its next opening, and the intro movie on the next new game.

The port's own texts follow the same choice: the menus, Settings > Controls, Help, alerts and sheets on the Mac, and the F1
screen, message boxes and art offers on Windows and Linux, with key and button names as each language calls them
("Ziffernblock 8", "Pavé num. 8"). The menu has a fourth entry, Español: the port's texts in Spanish with the game in English,
since the original has no Spanish. Until the player picks a language, a Mac or PC whose first language is Spanish shows Spanish,
and before a game folder is open a German or French system shows German or French. The texts are looked up by their English
wording in `BioForgeHost/UITextTable.swift` (`UIText`, `L(...)`); a text missing there stays English. The F1 screen's font
(SMALL.FNT) has capitals only and no accents: accents are drawn as pixels over the plain letter, ß as SS.

### Intro, movies and the ending

New Game plays the original INTRO show (INTROF/INTROG for the corresponding language), with its script-timed effects and
music, before the difficulty dialog. Escape skips the show.

Script fades, palette flashes (`CHANGEPALETTE`), the opening quake's screen shake (`RUMBLE`) and captions follow the original's
timing. Escape also skips the opening quake, as in the original.

The ENDGAME and PLT0 shows play when their game scripts reach them. Escape skips PLT0. At the end the credits roll over the
end movie's last picture, as in the original, and the game quits five seconds after they stop. Escape or Alt+X ends it
sooner.

### The PIMM and monitors

After Lex wakes, P opens the personal monitor, and I, D and J open its inventory, diagnostics and journal pages. Move the
pointer with the mouse or trackpad. Click Exit or press Escape to leave the page.

In Inventory, use the up/down buttons to select an item, then click READY (or the item artwork) to put it in its declared free
hand and close the page. If the hand is occupied, the item stays in inventory. I or P first stows an item in Lex's left hand;
press again to open the page.

Enter puts down a held item. The original inventory screen has no separate Use, Combine or Drop button.

Diagnostics shows the script's health, energy and PFD controls. Journal entries appear as the game awards them, with their
recorded times. In-world monitor camera windows show the selected room view, including feeds from another level.

### The options dialog

A new game starts with the original difficulty dialog. Click Easy, Medium or Hard; as in all the dialog's screens, the bar
under the pointer lights up. The dialog sits on the greyed title picture, and after the choice that picture stays up for two
seconds while the first level loads.

During play, Escape opens the options dialog over the dimmed scene, which pauses the game. The original does nothing with
Escape there; the port adds it. O works as in the original. Like O, Escape does nothing while a script has Lex's AI off, such
as the wake-up.

In the options dialog, Escape cancels or returns. Cancel on the load or save slots goes back to the main panel. The credits
(R, or Credits in the dialog) scroll by themselves over the running game, as in the original, which does not pause for them.
Exit, then Yes, quits the app.

When Lex dies, the options dialog opens over the greyed title picture with see-through buttons, as in the original, and asks
you to load a game. Return is disabled there. Until a game is loaded, every other way out of its screens leads back to the
exit prompt or the main panel, as in the original (Load, then New, then Yes starts a new game).

A load that fails brings the dialog back. A save or load that fails shows an alert with the reason.

### Saves and autosaves

Saves go to `~/Library/Application Support/BioForge/Saves/GAME1.IM1`…`GAME9.IM1`, the original file names, so you can copy
saves between the DOS game and the app. Saves use the original's format both ways: the port loads the original's `GAMEn.IM1`
saves, and the original loads the port's.

- Loading a DOS save resumes its figures, carried items and running scripts.
- Saves written by the app keep level, camera, variables, journal logs, figures, items and the app's running scripts, so a
  game saved in the app goes on where it was. The DOS game would not resume those scripts.
- As in the DOS game, a load starts every running animation again from its first frame, and the inventory keeps its order.
- Each level keeps the items left there when Lex leaves it, as in the DOS game, and saves write them into that level's file.
- An open monitor is not kept.

While saving is unsafe, S shows "PIMM: Save temporarily disabled" instead, and the options screen greys out Save. Saving is
unsafe while a script holds the keyboard, as in the opening, or while an invulnerable figure or a grenade is around.

The app also autosaves whenever the level changes and saving would be allowed, retrying later in the level if not. Autosaves
go into `~/Library/Application Support/BioForge/Autosaves` as `<date time> <LEVEL>.IM1`, and the app keeps the newest five.
File > Open Autosave… continues from one.

### Bug reports and crash reports

Help > Report a Bug… pauses the game, writes a zip to `~/Library/Logs/BioForge/Reports` and shows it in the Finder. Nothing is
sent anywhere. The zip holds:

- where you are;
- the log;
- a save of that moment;
- a recording of your inputs for this game and the one before it (`Session` and `Session.previous`, kept in
  `~/Library/Logs/BioForge`);
- the newest BioForge crash report of the last week, from `~/Library/Logs/DiagnosticReports`.

The report and About name the build: version, build number and git commit, with `-dirty` when built from uncommitted changes.

If the log of the last session lacks its final "quit" line, the next launch offers to make a report, and keeps the crashed
game as `Session.crashed`. To try it, `BIOFORGE_CRASH_AFTER=<seconds>` crashes the app that long into a game.

The recording replays the minutes before the report exactly, headless. `REPLAY=<unzipped report folder> swift test --filter
ReplayTests` (with `BIOFORGE_DATA` set) replays it and checks the state recorded at report time.

### Debug menu

- Debug > Camera Viewer browses room cameras.
- Debug > Show Editor Mouse Cursor draws the game's own arrow (`MOUSE.SHP`) at the pointer. The original shows it only when
  started as `BIOFORGE.EXE -e`; normal play never draws it.
- Debug > Save Frame as PNG… saves the picture as shown (art scale and aspect, no window) at 1280 pixels wide.
- Debug > God Mode (Lex takes no damage), Refill Health and Open Save File… are tester aids for getting past a blocker. Open
  Save File… takes any `.IM1`, such as the ones `re/tools/save_resume_check.py --export DIR` writes.

Each use of a tester aid is logged in the play log and recorded in the session recording (`World.setGodMode`,
`refillHealth`), so a replay does the same. God Mode is also shown in report.txt. God Mode is off in every new game or load.

### Environment variables

| Variable | Effect |
| --- | --- |
| `BIOFORGE_DATA` | Overrides the remembered game folder (development and tests). |
| `BIOFORGE_LOAD=/path/to/GAMEn.IM1` | Boots a save directly. Also takes a GAMEDAT folder. |
| `BIOFORGE_CAMERA=CE33` | Opens Debug > Camera Viewer directly. |
| `BIOFORGE_TICK_TITLE=1` | Shows the tick in the title. |
| `BIOFORGE_CRASH_AFTER=<seconds>` | Crashes the app that long into a game. |
| `BIOFORGE_SHOT=<file.png>` | With `BIOFORGE_LOAD=<save>` (and `BIOFORGE_SHOT_AFTER`, `BIOFORGE_SHOT_KEYS`), saves a frame as Debug > Save Frame as PNG… does, unattended. The screenshots for the website are made this way. |
| `BIOFORGE_HD_PACK` | Points the app at another art pack folder. |
| `BIOFORGE_HD_MODEL=/path/HDCube.mlmodelc` | Gives `swift run` an art model. |

## Sound and music

On the Mac, Game > Music Device switches between General MIDI (Apple's synth) and AdLib. AdLib is the game's own AdLib
arrangement, played through a port of its AdLib driver and an OPL2 FM model. Game > Mute (⌥⌘M) silences effects and music.

The first choice follows `MusicCardId` in `INSTALL.OPT`: 1 to 3 = AdLib/Sound Blaster, GOG's 7 = General MIDI. `MUSIC=OFF`
there means no music.

Sound, music, gamma and subtitle settings start from your game folder's `INSTALL.OPT`. GOG ships Gamma=50, which brightens
every colour slightly. The app keeps your changes and never writes them to the game folder.

The SDL3 app's music, SoundFonts included, is covered under [The SDL3 app](building.md#the-sdl3-app).

## Readable Text

View > Readable Text (off by default) makes the game's text easier to read.

- On monitors, the PIMM and the options dialog it adds a dark drop shadow and a brighter colour from
  the game's own palette, in the same hue.
- Letter spacing and line breaks stay the original's.
- Subtitles and captions already have a shadow. They get a darker box and the same brighter colour, except colours
  already at full brightness, so speakers stay apart.

The original's text is equally small. Readable Text is an addition to the original.
