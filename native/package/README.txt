BioForge (Windows and Linux)
============================

An unofficial port of Origin's 1995 game BioForge. It plays the original game from
your own copy of it: no game files are included. Only the GOG release 2.1.0.14
(English) is known to work.

First start
-----------
- Windows: nothing is installed and nothing is downloaded; everything is in this
  folder. Extract the whole zip first (right-click it, Extract All), then start
  BioForge.exe from the extracted folder. Started from inside the zip, it can't
  find its DLLs. The program is not signed yet, so Windows SmartScreen may say
  "Windows protected your PC": choose "More info", then "Run anyway". It asks
  only once. On some new Windows 11 PCs, Smart App Control blocks unsigned
  programs without that choice; then the program can't run on that PC yet.
- Linux and Steam Deck: make the .AppImage file executable (Properties >
  Permissions, or chmod +x) and start it. On a Steam Deck, do the first start in
  Desktop Mode, then add the AppImage to Steam with "Add a Non-Steam Game".

The first start asks for your BioForge folder: pick the folder with BIOFORGE.EXE
in it, or a folder above it, such as the top folder of a GOG installation. The
choice is remembered. If the folder dialog does not appear, start the game with
BIOFORGE_DATA set to that folder (on Steam: the launch option
BIOFORGE_DATA=/path/to/Bioforge %command%).

Playing
-------
F1 opens the settings: full screen, aspect ratio, music, language, readable text,
High-Resolution Art (Windows), and the keys and controller buttons. F11 or Alt+Enter switches full screen.
Controllers (Xbox, PlayStation, Steam Deck) work without setup. The player guide
(PLAYER_GUIDE.md in the source) lists the controls.

High-Resolution Art (Windows)
-----------------------------
The first game offers to repaint the rooms and characters at 2x or 4x from your own
game files; later, F1 > High-Resolution Art chooses Off, 2x or 4x. It is built once,
on your graphics card (any DirectX 12 card), while you play: the window title shows
how far it is. It uses Venomalia's HDcube model (HDCube.onnx, included with the
author's permission; HDcube-LICENSE.txt). The Linux and Steam Deck app has none.

General MIDI music
------------------
The original AdLib music needs nothing. General MIDI needs a SoundFont (.sf2), not
included: put one in %APPDATA%\BioForge (Windows) or ~/.local/share/BioForge
(Linux, Steam Deck), or next to the program, then choose Music: General MIDI in F1.
Without one, General MIDI plays as AdLib.

Your files
----------
- Windows: %APPDATA%\BioForge (saves, autosaves, logs, settings.json)
- Linux: saves and autosaves in ~/.local/share/BioForge, logs in
  ~/.local/state/BioForge, settings in ~/.config/BioForge/settings.json

Saves use the DOS game's own GAMEn.IM1 format and work in the Mac app too.

Legal
-----
BioForge is a trademark of Electronic Arts Inc. This is an unofficial fan port; it
is not affiliated with, endorsed or sponsored by Electronic Arts, Origin Systems
or GOG. The app icon is artwork from the GOG release and belongs to its owners.
See NOTICES.txt for the third-party software it includes.
