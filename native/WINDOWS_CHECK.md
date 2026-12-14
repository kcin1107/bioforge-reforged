# Windows check for the SDL3 shell

This is a brief for a Claude Code session on a Windows PC. Its job is to show that `BioForgeCore`, `BioForgeHost` and the SDL3 shell (`BioForgeSDL`) build on Windows, that their tests pass with the game data, and that the shell plays. This is phase 3 of "Windows and Linux" in `ROADMAP.md`. Phase 1 (the engine) has been checked on Windows; the Host suite and the shell have not. Then it builds the Windows package players would get and checks it (phase 4: "Packaging" at the end). Everything in the hand checklists should work: the shell has the keyboard, the mouse, controllers, sound, AdLib music, General MIDI with a SoundFont (TinySoundFont, the C target `CTinySoundFont`, which must compile in the developer shell), and a settings screen (F1). Last, with the person's OK, it adds the zip to the public v0.1.0 release ("Release" at the end).

## Order of work

1. Setup (the person, about an hour, mostly downloads).
2. Build and tests, then the headless smoke run (the session).
3. Hand checks of the debug build (the person, about 30 minutes; a controller and a `.sf2` SoundFont if at hand).
4. Packaging and its smoke run in a bare folder (the session).
5. Hand checks of the unzipped package (the person).
6. Release: the zip on GitHub, then the docs (the session, after the person's OK).
7. Back on the Mac: the public repo sync and the website's Windows button (the Mac session, after the person's OK).

Stop at the first step that fails, fix or report it, and go on only when it passes. A failure in step 2 is worth a report even
when the rest can't run.

## House rules for the Windows session

The Mac session's memory doesn't reach this PC, so these are the rules it works by:

- Work in the clone's `main`. A fix goes on a branch, as a pull request to `kcin1107/Bioforge`; merge it yourself once `swift test`
  passes, then `git pull` on `main`.
- No AI attribution in commits or pull requests (`CLAUDE.md`, "Commit Hygiene").
- Never commit game files, `native\ThirdParty\` or anything from `native\dist\`.
- Game logic is changed in the Python reference (`re/interp`) and the Swift port together, and checked with the playthrough gates on
  the Mac. A difference in the simulation is reported, not fixed here.
- Platform fixes (paths, files, DLLs, the build) are fine here, as long as macOS behaves exactly as before.
- Publishing (the release upload, editing the release notes) needs the person's yes in chat right before it.

## Setup (done by the person at the PC)

1. Install Swift 6.4 or later from swift.org, following its Windows guide, which also installs the Visual Studio Build Tools it needs. `winget install Swift.Toolchain` installs Swift only; then add the Build Tools from an administrator PowerShell:
   `winget install --id Microsoft.VisualStudio.2022.BuildTools -e --override "--passive --wait --add Microsoft.VisualStudio.Component.VC.Tools.x86.x64 --add Microsoft.VisualStudio.Component.Windows11SDK.22621 --add Microsoft.VisualStudio.Component.VC.Redist.14.Latest"` (the last component is for the packaging step: the Visual C++ runtime DLLs the zip carries)
   Restart the terminal (or the Claude app) afterwards, so `SDKROOT` and the new `Path` are seen.
2. Download SDL3: the latest 3.4 release's `SDL3-devel-3.4.x-VC.zip` from github.com/libsdl-org/SDL/releases. Unpack it so that `native\ThirdParty\SDL3\include\SDL3\SDL.h` and `native\ThirdParty\SDL3\lib\x64\SDL3.lib` exist (the zip has a versioned top folder: strip it). Or unpack it anywhere and set `SDL3_DIR` to that folder. `native\ThirdParty\` is ignored by git.
3. Install BioForge from your own GOG account. Note the folder that contains `BIOFORGE.EXE`, and check that `GAMEDAT` is next to it, as in the GOG layout.
4. Install Git and the GitHub CLI (`winget install Git.Git GitHub.cli`), sign in with `gh auth login`, then clone the private
   repository and stay on `main`: `gh repo clone kcin1107/Bioforge`. Open a Claude Code session in the clone and tell it:
   "Read `native/WINDOWS_CHECK.md` and do the session's part, starting at 'What the session does'."

## What the session does

Read `CLAUDE.md`, `README.md`, `STRUCTURE.md` and `docs/building.md` first. Then run these in PowerShell. `swift build` needs the Visual Studio developer environment (otherwise: "could not find CLI tool `link`") and `SDKROOT` (otherwise: "unable to load standard library"):

```powershell
& "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\Common7\Tools\Launch-VsDevShell.ps1" -Arch amd64 -HostArch amd64 -SkipAutomaticLocation
cd native
swift build
$env:BIOFORGE_DATA = "C:\path\to\Bioforge"   # the folder with BIOFORGE.EXE
swift test
```

`swift test` runs the Core, Host, SDL and Windows suites. The macOS and Linux results to compare against are in `STATUS.md` (look for "Portable engine"). Expected:
- Everything passes. Only the Apple-only suites are compiled out (Core ML, the memory guard, `PackBenchTests`). The art-pack codec runs here too (miniz).
- `FullRunTests` (new game to the end) and the fixture parity suites must pass unchanged. The fixtures come from the Mac.
- The Host suite needs the `settings.json` writes (`.atomic`), the temp folder and `%APPDATA%` paths to behave.
- The SDL suite runs the shell headless (SDL's own offscreen driver) and needs `SDL3.dll` to be found: put `native\ThirdParty\SDL3\lib\x64` on `PATH` for the run (`$env:Path = "$PWD\ThirdParty\SDL3\lib\x64;$env:Path"`).
- `BioForgeWindowsTests` (Windows only) uses Windows' own drivers: a window opens for about a minute (once full screen) and the default sound device plays muted. It checks the picture on the Direct3D renderer against the uploaded one, 4:3 in the window, after a resize and in full screen, and the three audio streams in real time on WASAPI.
- Then, with nobody typing for about 15 seconds: `$env:BIOFORGE_WINDOWS_KEYS = "1"; swift test --filter WindowsKeyboardTests`. It sends keys through Windows (`SendInput`): arrows, Alt with an arrow, Alt+Enter and F11, Alt+Tab pausing the game and its sound. It sends a key only while the game's window has the focus.

High-Resolution Art (Windows builds it with ONNX Runtime and DirectML). Set it up once; everything goes into ignored folders:

```powershell
py -3.10 -m venv ..\re\.venv
..\re\.venv\Scripts\python.exe -m pip install torch --index-url https://download.pytorch.org/whl/cpu
..\re\.venv\Scripts\python.exe -m pip install spandrel onnx onnxruntime-directml numpy pillow
.\package-windows.ps1 -HdPython ..\re\.venv\Scripts\python.exe -NoSmoke      # downloads and checks the model and the runtime, converts the model
New-Item -ItemType Directory -Force ThirdParty\onnxruntime | Out-Null
Copy-Item dist\cache\microsoft.ml.onnxruntime.directml.1.24.4\runtimes\win-x64\native\onnxruntime.dll, dist\cache\microsoft.ai.directml.1.15.4\bin\x64-win\DirectML.dll, dist\cache\onnx4a\HDCube.onnx ThirdParty\onnxruntime
$env:BIOFORGE_HD_MODEL = "$PWD\ThirdParty\onnxruntime\HDCube.onnx"; $env:BIOFORGE_ORT_DIR = "$PWD\ThirdParty\onnxruntime"
swift test --filter "OnnxUpscalerTests|SDLArtTests|PixelPack"
```

`OnnxUpscalerTests` checks that the DLLs come from that folder (System32 has older copies of both), the 4x pictures, and DirectML against the CPU. `$env:BIOFORGE_HD_BUILD = "4"` with `--scratch-path .build\opt -Xswiftc -O --filter aWholePackOnDirectML` builds a whole 4x pack and prints the minutes (STATUS.md has the GTX 1070's).

`swift test -c release` builds but finds no tests on Windows (Swift 6.4.2, checked 2026-11-22). For an optimized run, as the zip is built, use `swift test --scratch-path .build\opt -Xswiftc -O`; the same flags with `MONKEY=1 --filter MonkeyTests`, `SAVE_FUZZ=2000 --filter SaveFuzzTests` and `FULL_RUN_PERF=1 --filter frameTimes` run the longer checks.

Then run the shell headless, as a smoke test. It copies the DLL next to the program and steps 900 ticks of the new game with no waiting. The debug build is where `swift build --show-bin-path` says (`.build\out\Products\Debug-windows-x86_64` with Swift 6.4.2; `.build\debug` is a link Windows may not let SwiftPM create):

```powershell
$bin = (swift build --show-bin-path).Trim()
Copy-Item ThirdParty\SDL3\lib\x64\SDL3.dll $bin
$env:SDL_VIDEO_DRIVER = "offscreen"; $env:SDL_AUDIO_DRIVER = "dummy"
$env:BIOFORGE_SDL_SMOKE = "900"; $env:BIOFORGE_SDL_SHOT = "$PWD\shot.bmp"
& "$bin\BioForgeSDL.exe"
```

It must print one line, `smoke: level TITLE tick 900 camera NONE frame 50e055142d28b295`, and exit with code 0 (`$LASTEXITCODE`). The `frame` digest is the same on the Mac and on Linux; if it differs on Windows, report it. `shot.bmp` is the last picture: the opening's planet and spaceship. If the offscreen driver cannot start on Windows, say what SDL reports and try without `SDL_VIDEO_DRIVER` (a window opens briefly).

If something fails:
- **Foundation differences on Windows** (paths such as `URL.path` returning `/C:/...`, `.atomic` writes, the temp folder, case of file names): fix them in the engine or the host with the smallest change. macOS behaviour must stay identical.
- **A different simulation result** (a fixture, a digest or `FullRunTests` differs): don't patch around it. Find the first tick that differs with `FULL_RUN_TRACE`, name the maths call involved (`atan2`, `sin`, `cos`, `hypot` and others), and report back. The fix is decided on the Mac, because it affects the Python port and the Mac results too.
- **SDL does not build or link** (`SDL3/SDL.h` not found, `SDL3.lib` not found, unresolved `SDL_` symbols): check the two paths from Setup step 2 and `SDL3_DIR`; report the exact message. `Package.swift` adds `-I` and `-L` for them on Windows.

Commit fixes to the same branch, without AI attribution. Report the `swift build` result, the `swift test` totals, the smoke line and every change made.

## Then, for the person at the PC

Run `BioForgeSDL.exe` from the folder `swift build --show-bin-path` names, in `native` (with `SDL3.dll` beside it; no `BIOFORGE_DATA`, so it asks for the folder as a player's copy would) and check by hand. Note anything that fails or looks wrong. `BioForgeWindowsTests` already covers the picture's sharpness and shape, full screen, the sound device running, and the keys above; the eyes and ears are still needed for the dialogs, a real controller, how it all looks and sounds, and the files.

- The first start asks for the game folder (a message box, then the folder dialog); a wrong folder says so and asks again; after a restart it does not ask.
- The picture is sharp (no blur between the big pixels) and 4:3; the window keeps that shape when resized, and the picture fills it. F11 (or Alt+Enter) goes full screen and back.
- New game: Escape skips the intro; the mouse picks a difficulty in the dialog. Then play with the default keys (arrows walk, Shift runs, C combat, A with an arrow kicks, Alt with an arrow punches, Space uses; `PLAYER_GUIDE.md` has the table).
- An Xbox-style controller, plugged in while the game runs: the left stick and D-pad walk, A uses, Start opens the options dialog, where the stick moves the pointer and A clicks.
- Sound effects and AdLib music, from the intro on. Alt+Tab away: the game and its sound pause; back: they resume.
- General MIDI: with no `.sf2` anywhere, F1 > Music > General MIDI shows "No SoundFont (.sf2) found" and AdLib keeps playing. Put any General MIDI `.sf2` in `%APPDATA%\BioForge`, restart, choose General MIDI: the music plays through it, in time, and `Logs\BioForge.log` names the file. Switching back to AdLib and again to General MIDI works without a restart.
- Save in the options dialog (S), quit, start again, load (L): Lex is where he was saved.
- F1 opens the settings screen (also the controller's View button in the options dialog): change Readable Text and Aspect Ratio and rebind a key; quit and start again: all three are kept.
- Files appear under `%APPDATA%\BioForge`: `settings.json`, `Logs\BioForge.log`, `Saves\GAME1.IM1` after a save, `Autosaves` after a level change.
- High-Resolution Art (with `BIOFORGE_HD_MODEL` and `BIOFORGE_ORT_DIR` set as above, or in the unzipped package): the first game offers "Build 2x / Build 4x / Not Now" once. Building, the window title shows the percentage and the game stays smooth; F1 > High-Resolution Art says "4x, building", and Return there stops it. Rooms switch to the new art as they're ready (textures first, then the current level). Quit mid-build and start again: choosing the scale carries on. A finished pack sits in `%APPDATA%\BioForge\HD\4x` with a `complete` file; rooms, monitors and Lex look like the Mac's 4x art.

## Packaging (phase 4), after the checks above pass

The same session then builds the Windows zip players would get, and checks it. In the same developer PowerShell, from the repository root:

```powershell
native\package-windows.ps1 -Data "C:\path\to\Bioforge"   # the folder with BIOFORGE.EXE
```

It builds a release `BioForgeSDL.exe` (copied into the zip as `BioForge.exe`) for the Windows subsystem (no console window) with the icon and version resource (`native\package\windows\BioForge.rc`, compiled with `rc.exe`), finds every DLL it needs by walking `dumpbin /dependents` (`SDL3.dll`, the Swift runtime and Foundation DLLs from the Swift install, the Visual C++ runtime from the Build Tools' redist folder; Windows' own DLLs are left out), checks the staged folder (the Windows GUI subsystem, the version information against `native\VERSION`, the icon, `README.txt`, `NOTICES.txt`, `VERSION` and `licenses\`), and writes `native\dist\BioForge-<commit>-windows-x64.zip`: one folder with those files, `README.txt`, `NOTICES.txt` and `licenses\`. It then unzips it into a fresh temp folder and runs the smoke test there with `PATH` cut down to Windows' own folders and a throwaway `%APPDATA%`, so a DLL missing from the zip fails here. It must print `smoke: level TITLE tick 900 camera NONE frame 50e055142d28b295` with exit code 0.

If something fails:
- **rc.exe or dumpbin not found**: the shell is not the developer PowerShell (step above), or the Windows SDK component is missing from the Build Tools.
- **No Visual C++ redist folder**: the Build Tools lack `Microsoft.VisualStudio.Component.VC.Redist.14.Latest`; add it with the Visual Studio Installer (Modify) or the `winget` line from Setup step 1, restart the shell, run again.
- **`-Xlinker` flags rejected** (`/SUBSYSTEM:WINDOWS`, `/ENTRY:mainCRTStartup`, the `.res` file): report the exact message; the fallback is a console build without the three flags, noted in the report.
- **A DLL not found, or the smoke run fails with exit code `-1073741515` (0xC0000135, a DLL missing)**: report the DLL list the script printed; `dumpbin /dependents` on the unzipped files shows which one.

With High-Resolution Art (the default; `-NoArt` leaves it out) the zip also holds `onnxruntime.dll`, `DirectML.dll`, `HDCube.onnx`, `HDcube-LICENSE.txt` and their licences, about 100 MB more, and the smoke run in the bare folder then also prints `hd smoke: provider DirectML frames 8`: the packaged runtime built eight textures on the graphics card. The first package needs `-HdPython` once (above) to convert the model; later runs reuse `dist\cache\onnx4a\HDCube.onnx`.

Report the DLL list, the zip's size, the smoke lines and every change made. Don't upload the zip anywhere.

### Then, for the person at the PC

Copy the zip to a folder that has never had BioForge in it (or another PC without Swift or Visual Studio), unzip it and start `BioForge.exe` (the zip's name for the `BioForgeSDL` product) by double-click.

- No console window opens; Explorer and the taskbar show the BioForge icon; Properties > Details shows the description and version 0.1.
- The program is not signed, so SmartScreen may say "Windows protected your PC": "More info", then "Run anyway". Note whether it appears. (Signing is optional and not done; it would need a code-signing certificate.)
- The first start asks for the game folder, then plays as in the checklist above: sound, the music, a controller, F1, a save and a load.
- `README.txt`, `NOTICES.txt` and `licenses\` are in the folder.

## Release: adding the zip to v0.1.0

Only after the hand checks of the unzipped package pass, and only after the person says yes in chat: this publishes the zip.

The release lives on the public repository `kcin1107/bioforge-reforged` (tag `v0.1.0`). Its assets have fixed names, which the
website links to: the zip goes up as `BioForge-windows-x64.zip`, and `SHA256SUMS.txt` gets its line (LF line endings, two spaces,
as `shasum` writes it). From the repository root:

```powershell
$zip = Get-ChildItem native\dist\BioForge-*-windows-x64.zip | Sort-Object LastWriteTime | Select-Object -Last 1
$out = New-Item -ItemType Directory -Force native\dist\release
Copy-Item $zip.FullName "$out\BioForge-windows-x64.zip"
cd $out
gh release download v0.1.0 -R kcin1107/bioforge-reforged -p SHA256SUMS.txt --clobber
$h = (Get-FileHash BioForge-windows-x64.zip -Algorithm SHA256).Hash.ToLower()
$lines = @(Get-Content SHA256SUMS.txt | Where-Object { $_ -and $_ -notmatch 'windows-x64' }) + "$h  BioForge-windows-x64.zip"
[IO.File]::WriteAllText("$PWD\SHA256SUMS.txt", ($lines -join "`n") + "`n")
gh release upload v0.1.0 BioForge-windows-x64.zip SHA256SUMS.txt -R kcin1107/bioforge-reforged --clobber
```

Then the release notes (`gh release view v0.1.0 -R kcin1107/bioforge-reforged --json body -q .body > notes.md`, edit,
`gh release edit v0.1.0 -R kcin1107/bioforge-reforged --notes-file notes.md`):

- Replace the line "Windows: the zip follows once it has been tested on a real PC." with
  "`BioForge-windows-x64.zip`: Windows 10 and 11, 64-bit. A preview: extract it anywhere (Extract All) and start `BioForge.exe`. Nothing is installed. It is not
  signed, so SmartScreen asks once (More info, then Run anyway)."
- In "Known issues", say what the hand checks found instead of "the Windows zip ... have not been tried by hand". Keep the rest.
- Add one line saying the Windows zip was built later from commit `<the commit in the zip's VERSION file>`, with the same game code
  as the other downloads.

Check it as a player would: download `BioForge-windows-x64.zip` from the release page in a browser (so Windows marks it as from
the internet), check its hash against `SHA256SUMS.txt`, unzip and double-click. Note whether SmartScreen appears and what it says.

### Docs, as one pull request to `kcin1107/Bioforge`

- `STATUS.md`: a dated entry with the `swift build` and `swift test` results, the smoke lines, the DLL list, the zip's size, the
  hand checks and every change made. Update the "Windows and Linux" lines at the top.
- `ROADMAP.md`: tick phase 3 with a dated line; update phase 4's "Still open".
- `CHANGELOG.md` 0.1.0, "Known issues": the Windows line, as in the release notes.
- `PLAYER_GUIDE.md` "Windows, Linux and Steam Deck": Windows has been tried (say how far), the file is `BioForge-windows-x64.zip`.
- `README.md`: the download line near the top and the release status under it.
- `docs/building.md`: the "Windows and Linux" and "Windows package" sections, which still say the PC run hasn't happened.
- This file: keep it, as the way to redo the check for a later version.

### Then, back on the Mac (the Mac session)

- Sync the public repository: `tools/publish_public.sh <public clone> --push`, after the person's OK.
- Website (`~/Projects/Website`): set `bioforgeWindowsReady = true` in `src/data/app-releases.ts`, build, check the page, then
  push after the person's OK (the push deploys).
