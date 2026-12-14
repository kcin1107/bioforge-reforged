# BioForge: Reforged

[![Latest release](https://img.shields.io/github/v/release/kcin1107/bioforge-reforged?include_prereleases&label=release)](../../releases/latest)
[![MIT licence](https://img.shields.io/badge/licence-MIT-blue)](LICENSE)

A native port of BioForge, Origin Systems' 1995 action adventure, for macOS, with previews for Windows, Linux and the Steam
Deck. It plays the whole game, from the intro to the ending, from your own copy and by the original's rules.

<img src="docs/images/fight-4x-readable.png" width="100%"
  alt="Screenshot of Lex, a grey cyborg, standing in a green prison cell next to the nurse robot, with the subtitle 'NURSEBOT: Violence is counter-productive.' in bright letters on a dark box">

<sub>The first cell, with 4x High-Resolution Art and Readable Text switched on. Both are off by default.</sub>

## What you need

You need your own copy of BioForge. The [GOG release](https://www.gog.com/en/game/bioforge) is the one the port is tested
against, and version 2.1.0.14 (English) is the only build it recognises by its files. A copy whose files differ still starts,
and the app says so once; a copy with files missing does not, and the app names them. This repository and its downloads contain no game data.

On the first start the app asks for the game folder. Pick the folder with `BIOFORGE.EXE` in it, or the top folder of the GOG
installation, and the app remembers it.

## Download

Everything is on the [latest release](../../releases/latest) page.

| Platform | File | Size | State |
| --- | --- | --- | --- |
| macOS 14 or later, Apple silicon and Intel | `BioForge-mac.zip` | 34 MB | Signed and notarized. Unzip, move to Applications, open. |
| Windows 10 and 11, 64-bit | `BioForge-windows-x64.zip` | 105 MB | Preview. Extract All, start `BioForge.exe`. Nothing to install. Not signed, so SmartScreen asks once: More info, then Run anyway. |
| Linux x86_64 and Steam Deck | `BioForge-x86_64.AppImage` | 24 MB | Preview. So far run only in containers. |
| Linux ARM64 | `BioForge-aarch64.AppImage` | 23 MB | Preview. So far run only in containers. |

The Windows zip is larger because it carries the art model. [PLAYER_GUIDE.md](PLAYER_GUIDE.md) covers installing on each
platform, the Steam Deck setup and the default keys.

## What stays the same

The port runs the game's own scripts and data files, so rooms, fights, puzzles and dialogue follow the 1995 rules. Saves stay
DOS saves: copy `GAME1.IM1` (or any slot up to `GAME9.IM1`) between the port and the DOS game and it loads on both sides. The
voices and text come in English, German and French, as the GOG copy already holds all three, and the port's own menus and
settings follow that choice (or Spanish). Music plays as General MIDI or as the AdLib arrangement the game shipped with.

On top of that the port adds:

- keys that work on a laptop without a numpad, all of them remappable, with a second key for each action;
- game controllers, the Steam Deck's included;
- autosaves on each level change, keeping the newest five;
- Help > Report a Bug… on the Mac (more on that below).

## High-Resolution Art and Readable Text

The game starts in its original 320×200 picture. Two options in the View menu (F1 on Windows and Linux) change that, and
either one can be switched off again at any time.

High-Resolution Art redraws the rooms, figures and monitor pictures at 2x or 4x. The app builds this art itself from your own
game files with [HDcube](https://github.com/Venomalia/HDcube), an upscaling model by Venomalia.
Nothing is uploaded and no art is shipped. The model only serves as a guide: every new pixel takes a colour that already sat
next to it in the original, so the result stays pixel art in the game's 256 colours. On an M4 Pro Mac the 4x pack takes
about 12 minutes to build. On Windows it runs on the graphics card (DirectX 12) and took 44 minutes on a GeForce GTX 1070. The
Linux app has no High-Resolution Art yet. [docs/hd-art.md](docs/hd-art.md) explains the method and its limits.

Readable Text is for the small monitor fonts. It adds a dark shadow and a brighter colour from the
game's own palette. Subtitles get a darker box.

| Original 320×200 | 4x art with Readable Text |
| --- | --- |
| <img src="docs/images/canyon-original.png" width="400" alt="Screenshot of the landing pad canyon in the original picture: blocky orange rock walls around a striped ring tunnel, a lift platform and a green pool"> | <img src="docs/images/canyon-4x.png" width="400" alt="Screenshot of the same canyon at 4x: the rock walls show fine ridges and cracks, and the ring tunnel and lift have clean edges"> |
| <img src="docs/images/fight-original.png" width="400" alt="Screenshot of Lex's cell in the original picture: Lex faces the nurse robot above a subtitle in small grey-blue letters"> | <img src="docs/images/fight-4x-readable.png" width="400" alt="Screenshot of the same moment at 4x: smoother shading on Lex and the nurse robot, and the subtitle in brighter letters on a darker box"> |
| <img src="docs/images/journal-original.png" width="400" alt="Screenshot of the journal on Lex's personal monitor in the original: thin grey-blue text that blends into the brick-patterned background"> | <img src="docs/images/journal-4x-readable.png" width="400" alt="Screenshot of the same journal page at 4x with Readable Text: white letters with a dark shadow"> |

<details>
<summary>Three more comparisons: the alien platform hall, Caynan and the options dialog</summary>

| Original 320×200 | 4x art with Readable Text |
| --- | --- |
| <img src="docs/images/platform-original.png" width="400" alt="Screenshot of the alien platform hall in the original: a blue chamber with a pale sphere overhead, a glowing orb and a glass floor"> | <img src="docs/images/platform-4x.png" width="400" alt="Screenshot of the same hall at 4x: the carved walls, the sphere and the glass floor's frame are sharp"> |
| <img src="docs/images/caynan-original.png" width="400" alt="Screenshot of the original picture: Lex fights Caynan, blue-skinned with metal legs, in a green corridor outside cell 01"> | <img src="docs/images/caynan-4x-readable.png" width="400" alt="Screenshot of the same fight at 4x: the corridor's panels, the blood on the walls and both figures are sharp and detailed"> |
| <img src="docs/images/options-original.png" width="400" alt="Screenshot of the options dialog in the original: grey-blue Gamma and Credits labels in small, blocky letters"> | <img src="docs/images/options-4x-readable.png" width="400" alt="Screenshot of the same options dialog at 4x with Readable Text: smoother art, and the labels in bright white with a dark shadow"> |

</details>

## Status

Version 0.2.1 came out on 14 December 2026 as a preview (the first, 0.1.0, on 21 November). A scripted run plays the whole game to the ending on every build, but
nobody has finished it by hand yet. Medium and Hard carry every difficulty effect of the original, though only Easy has been
played through. Game controllers have not been tried on real hardware, and the Windows and Linux builds are younger than the
Mac app.

[KNOWN_DIFFERENCES.md](KNOWN_DIFFERENCES.md) lists every known way the port still plays or looks different from the DOS game,
and how each one was established. [CHANGELOG.md](CHANGELOG.md) has the known issues and save compatibility per build.

## Reporting bugs

On the Mac, Help > Report a Bug… writes a zip with a save and a recording of the last minutes, which replays the problem
exactly. The app sends nothing by itself: open an [issue](../../issues) and attach the zip. The Windows and Linux app has no
Report a Bug yet, so describe what happened and attach a save if you can. Questions and ideas go to
[Discussions](../../discussions), and [CONTRIBUTING.md](CONTRIBUTING.md) explains how pull requests get in.

## How the port was made

The work started with the original `BIOFORGE.EXE`, read in Ghidra. A Python reference interpreter in `re/` decodes the file
formats and runs the game's scripts. It was checked against the DOS game running in DOSBox-X: both play the same timed
scenario and the sampled positions and game state must agree within set tolerances, and the fights against the nurse robot
were recorded hit by hit in the live DOS game. The Swift engine in `native/` then reads the same data and is held to the same checks, and every
build plays the whole game through a script to catch regressions. Some findings are kept on purpose: the original loads a
distance-haze table and never uses it, so the port has no haze either.

## For developers

- [docs/README.md](docs/README.md): the repository layout, the modules and where the project stands
- [docs/building.md](docs/building.md): building the Mac app, the SDL3 app for Windows and Linux, packaging and releases
- [docs/testing.md](docs/testing.md): the playthrough checks and the comparison with DOSBox-X
- [docs/reference-port.md](docs/reference-port.md): the Python reference port and its live preview
- [docs/app-reference.md](docs/app-reference.md): the Mac app in detail, sound and music, Readable Text
- [docs/hd-art.md](docs/hd-art.md): how the High-Resolution Art is built
- [STRUCTURE.md](STRUCTURE.md), [ROADMAP.md](ROADMAP.md), [STATUS.md](STATUS.md) and [re/NOTES.md](re/NOTES.md) (formats
  and engine findings)

## Credits

BioForge was made by Origin Systems and published by Electronic Arts in 1995. [HDcube](https://github.com/Venomalia/HDcube) (v4Digital, model A), the model
behind the High-Resolution Art, is by Venomalia. The Windows and Linux app runs on [SDL3](https://www.libsdl.org/) and plays General MIDI through
[TinySoundFont](https://github.com/schellingb/TinySoundFont). The full list of third-party software and licences ships with
each download in `NOTICES.txt` ([native/package/NOTICES.txt](native/package/NOTICES.txt)).

## Licence and legal

The port's code is under the MIT licence ([LICENSE](LICENSE)). The licence does not cover the game, its data or the BioForge
name.

BioForge is a trademark of Electronic Arts Inc. This is an unofficial fan port; it is not affiliated with, endorsed or
sponsored by Electronic Arts, Origin Systems or GOG. It includes no game data: you need your own copy of BioForge. Game art
in the screenshots is © Origin Systems / Electronic Arts. The app icon is artwork from the GOG release; it belongs to its
owners and is not under the MIT licence.
