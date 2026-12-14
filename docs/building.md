# Building, packaging and releasing

## The native Swift port

The native port needs Xcode 27. It reads your own game folder; no game data is bundled.

```bash
native/build-app.sh && open native/build/BioForge.app
cd native && swift build
BIOFORGE_DATA=/path/to/Bioforge swift run BioForgeApp
BIOFORGE_DATA=/path/to/Bioforge swift test
FULL_RUN_PERF=1 BIOFORGE_DATA=/path/to/Bioforge swift test -c release --filter frameTimes
MONKEY=1 BIOFORGE_DATA=/path/to/Bioforge swift test -c release --filter MonkeyTests
SAVE_FUZZ=2000 BIOFORGE_DATA=/path/to/Bioforge swift test --filter SaveFuzzTests
re/.venv/bin/python -I re/tools/native_fixtures.py
re/.venv/bin/python -I -W ignore re/tools/full_run_transcript.py
```

`native_fixtures.py` regenerates the oracle fixtures from the Python prototype. Among them it records every declared movie
frame's indexed-pixel and palette hashes for the Swift decoder tests.

### Test switches

| Switch | Effect |
| --- | --- |
| `FULL_RUN_PERF=1 ... --filter frameTimes` | Times every tick of the whole recorded game, with the frame the app draws, against the 33.3 ms of a 30 Hz tick. |
| `MONKEY=1 ... --filter MonkeyTests` | The soft-lock check, described below. |
| `MONKEY_TRIALS` | Trials per save point; default 40. |
| `MONKEY_LEG`, `MONKEY_TRIAL` | Pick one trial. |
| `MONKEY_LOG=1` | Prints that trial's keys. |
| `MONKEY_TRACE=a-b` | Prints the player every tick of that range. |
| `MONKEY_PROCS=1` | Prints the script processes in the outcome. |
| `SAVE_FUZZ=n ... --filter SaveFuzzTests` | Loads n corrupted copies of a save (flipped bytes, cut files) and checks that each fails with an error or loads and runs, and never crashes. A normal run uses 40 cases. |
| `REPLAY=<unzipped report folder>` with `--filter ReplayTests` | Replays a bug report's recording; see [Bug reports](app-reference.md#bug-reports-and-crash-reports). |

The monkey test runs at each of the full run's 30 save points. It mashes random keys and clicks (routed as the app routes
them), then checks that Lex can move again, and after a death that the reload dialog stays up until a load. It takes about
1.5 min in release and writes its results to `re/out/monkey/`.

## The Mac app: building and signing

### Building

`native/build-app.sh` builds `native/build/BioForge.app`, a double-clickable release build. It is ad-hoc signed, so on another
Mac it opens with right-click > Open. The script also keeps `native/build/BioForge.app.dSYM` for symbolicating crash reports.

The app icon is the GOG release's robotic hand. `native/Resources/gog_icon.py` makes it from `goggame-*.ico` in your game
folder when `build-app.sh` runs, so GOG's artwork stays out of the repository. Without that file the icon is
`native/Resources/AppIcon.png`, original artwork drawn by `make_icon.py`.

### Building a release: signing and notarizing

To make a build to hand out:

1. Store the notarytool credentials once with `xcrun notarytool store-credentials <profile>`.
2. Run `native/build-app.sh --sign "Developer ID Application: <name> (<team>)"`. It builds a universal app (Apple silicon and
   Intel, macOS 14 or later), signed with the hardened runtime and a secure timestamp. The app gets the original-artwork icon
   (never the GOG icon) and the art model, from `BIOFORGE_ML_PYTHON` or the converted copy in `native/build/cache`.
3. Run `native/notarize.sh` with `NOTARY_PROFILE=<profile>`. It notarizes the app, staples the ticket and writes
   `native/dist/BioForge-<version>-mac.zip`. The version comes from `native/VERSION`.

## Windows and Linux

`native/build-app.sh` packages the Mac app. The SDL3 app ships as a Linux AppImage from `native/package-linux.sh` and as a
Windows zip from `native/package-windows.ps1`.

The engine (`BioForgeCore`), the shared host layer the app runs on (`BioForgeHost`) and their tests also build on Linux and
Windows. That was phases 1 and 2 of "Windows and Linux" in `ROADMAP.md`.

### The SDL3 app

Phase 3 adds `BioForgeSDL`, an SDL3 app for Windows and Linux. It is checked on Linux, and on Windows by the automated tests
below; the hand checks on a Windows PC are still open. `PLAYER_GUIDE.md` has a section on it.

It opens a window, finds or asks for the game folder and runs the game with:

- the keyboard, with the player's bindings, and F11 or Alt+Enter for full screen;
- the mouse;
- a game controller (`SDL_Gamepad`: Xbox, PlayStation, Steam Deck), with the same buttons as on the Mac;
- sound effects and the AdLib music, through SDL's audio streams;
- General MIDI through TinySoundFont (MIT, vendored in `native/Sources/CTinySoundFont`) when the player has a SoundFont.

The app looks for a SoundFont in these places. None is bundled.

- the first `.sf2` in the data folder (`~/.local/share/BioForge`, `%APPDATA%\BioForge`);
- a `"SoundFont"` path in the settings file;
- one next to the program or the AppImage;
- on Linux, a system one such as `/usr/share/sounds/sf2/FluidR3_GM.sf2`.

Without a SoundFont, a General MIDI setting plays as AdLib, and the log and the settings screen say so.

F1, or a controller's Back / View button in the game's options dialog, opens the app's settings screen. It covers full
screen, aspect ratio, music (General MIDI, AdLib or off), mute, language, Readable Text, and the keyboard and controller
bindings, all kept in the settings file.

The SDL shell keeps its files in the XDG folders (`~/.local/share/BioForge`, `~/.local/state/BioForge`,
`~/.config/BioForge/settings.json`), and on Windows in `%APPDATA%\BioForge`.

The app needs SDL 3.4 or later (`libsdl3-dev` on Debian and Ubuntu; on Windows see `native/WINDOWS_CHECK.md`). On the Mac it
is built only with `BIOFORGE_SDL=1` (Homebrew `sdl3`), for development.

### Linux in a container on the Mac

On a Mac, Linux runs in Apple's `container` tool (`brew install container`, then `container system start`):

```bash
container run --rm --cpus 10 --memory 16g -v "$PWD/native:/src:ro" -v /path/to/install:/app:ro -w /src docker.io/library/swift:6.4 \
  bash -c 'apt-get update -qq && apt-get install -y -qq libsdl3-dev && BIOFORGE_DATA=/app/Bioforge swift test --scratch-path /build'
```

- Mount the folder that holds `Bioforge`, one level up from `Bioforge` itself. The GOG install keeps `GAMEDAT` (the save
  tests' starting state) next to it.
- Add `--arch amd64 --rosetta` for x86_64 (the Steam Deck's).
- For Windows, see `native/WINDOWS_CHECK.md`.

`BIOFORGE_SDL_SMOKE=900 /build/debug/BioForgeSDL` (with `SDL_VIDEO_DRIVER=offscreen SDL_AUDIO_DRIVER=dummy` and
`BIOFORGE_DATA`) runs 900 ticks headless and prints where the game is. `BIOFORGE_SDL_SHOT=file.bmp` also saves the picture.

### Tests on Windows

On Windows, `swift test` (with `BIOFORGE_DATA`, in the Visual Studio developer PowerShell) also runs `BioForgeWindowsTests`,
which uses Windows' own drivers instead of SDL's headless ones:

- a real window on the Direct3D renderer: the picture read back from the screen is pixel-exact away from the edges between
  game pixels (no blur), 4:3 in the window, after a resize and in full screen, with black bars;
- the default sound device on WASAPI, muted: effects, AdLib and General MIDI render in real time, and pausing stops them;
- with `BIOFORGE_WINDOWS_KEYS=1`, keys sent through Windows (`SendInput`): arrows, Alt with an arrow, Alt+Enter and F11 for
  full screen, and Alt+Tab pausing the game and its sound. It takes the keyboard focus for about 15 seconds, so it is opt-in.

A window opens for about a minute while they run. Paths in messages and logs show backslashes on Windows (`URL.displayPath`).
`swift test -c release` finds no tests on Windows (Swift 6.4.2); build the tests optimized with
`swift test --scratch-path .build\opt -Xswiftc -O` instead.

### Linux package (AppImage)

Phase 4 is the Linux package. `native/package-linux.sh` builds `native/dist/BioForge-<commit>-x86_64.AppImage` (the Steam
Deck's) and `-aarch64.AppImage` in `container`. It then starts each in a clean container (Arch Linux, Debian) for the smoke
run above, which must print the same line.

```bash
native/package-linux.sh                       # both architectures, smoke run with game/app
native/package-linux.sh --arch amd64 --data /path/to/install
```

The build runs `native/package/linux/build.sh` in `swift:6.4-jammy` (glibc 2.35, so the AppImage runs on systems older than
the build host, SteamOS included). It uses:

- SDL 3.4 from its release tarball, with X11, Wayland, PipeWire, PulseAudio and ALSA loaded at run time;
- the Swift runtime, linked in statically;
- the pinned AppImage type2 runtime.

The build checks the SDL and runtime downloads against SHA-256 and keeps them in `native/dist/cache`.

The result needs glibc 2.35 and a libstdc++ from GCC 12 or later (Ubuntu 22.04, Debian 12, current SteamOS). The build fails
if the program or SDL links any library other than those and the bundled `libSDL3.so.0`. Each AppImage is about 23 MB.

The container has no FUSE, so the smoke run uses `APPIMAGE_EXTRACT_AND_RUN=1`. For x86_64 it runs a copy with the AppImage's
`AI\2` mark in the ELF header cleared, because Rosetta refuses to run it otherwise; real x86_64 machines ignore the mark. The
normal FUSE start is checked on a real Linux system.

The package holds:

- the program and `libSDL3.so.0`;
- the desktop file and the original-artwork icon;
- `native/package/README.txt`, `NOTICES.txt` and `licenses/` (SDL's zlib, HIDAPI and yuv2rgb notices, Swift's Apache 2.0 with
  the runtime exception, ICU's Unicode licence).

It holds no game data and no art model. `native/dist` is ignored by git.

#### In CI (GitHub Actions)

`.github/workflows/linux-appimage.yml` builds both AppImages on native Linux runners (`ubuntu-24.04` for x86_64,
`ubuntu-24.04-arm` for aarch64), so no Mac is needed. It runs on pull requests and pushes to `main` that touch `native/`, on
`v*` tags and by hand. `native/package/linux/ci.sh` does the host side of `package-linux.sh` (the same pinned downloads and
`package/linux/build.sh`, in `swift:6.4-jammy` through docker). There is no game data in CI, so there is no smoke run: the build's
library check runs, and the script fails if the AppImage holds any game file or a missing library. Each job uploads
`BioForge-x86_64.AppImage` or `BioForge-aarch64.AppImage` as an artifact. On a `v*` tag they are also added to that tag's release
under those names (the release is created as a draft if it does not exist). `SHA256SUMS.txt` is not touched: it also lists the Mac
and Windows downloads. The SDL and runtime pins are in both `package-linux.sh` and `ci.sh`: change them together.

### Windows in CI

`.github/workflows/windows.yml` runs on a `windows-2022` runner for pushes to `main` and pull requests that touch `native/`. It sets up
Swift, the Visual Studio environment and the pinned SDL3 (`SDL_VERSION` and `SDL_SHA256` in the workflow: change them with the
other pins), runs `native/package-windows.ps1 -NoSmoke` (the art model is converted with a CPU PyTorch; `native/dist/cache` is cached),
runs the smoke run of the unzipped `BioForge.exe` with a bare `PATH` (the same frame digest as the Mac and Linux), and runs
`swift test` and the ONNX Runtime art tests. The game data is a private copy: `game/app`'s `Bioforge` and `GAMEDAT` zipped, encrypted
with `openssl enc -aes-256-cbc -pbkdf2 -iter 200000`, and attached as `bioforge-data.zip.enc` to this private repository's `ci-data`
release (pinned by `DATA_SHA256` in the workflow); the passphrase is the repository secret `BIOFORGE_DATA_PASSPHRASE`. Never copy that
release to the public repository. Without the secret (a fork's pull request) the data steps are skipped. The runner has no DirectX 12
graphics card, so the DirectML tests are skipped there and `aFourTimesPictureOnTheCPU` covers the ONNX Runtime CPU path. The zip is uploaded as the workflow artifact `BioForge-windows-x64`; nothing is released.

### Windows package

`native/package-windows.ps1` first ran on a Windows PC on 2026-11-22; its zip is `BioForge-windows-x64.zip` on the v0.1.0 release (the hand checks of it are still in progress). Run it in the
Visual Studio developer PowerShell (`native/WINDOWS_CHECK.md`, "Packaging"). The script:

1. builds a release `BioForgeSDL.exe` (named `BioForge.exe` in the zip) for the Windows subsystem (no console window), with an icon and version resource
   (`native/package/windows/BioForge.rc`, and `AppIcon.ico` made from `AppIcon.png`);
2. collects the DLLs it needs by walking `dumpbin /dependents`: `SDL3.dll`, the Swift runtime and Foundation DLLs, and the
   Visual C++ runtime, app-local from the Build Tools' redist folder (Windows' own DLLs stay out);
3. adds the same `README.txt`, `NOTICES.txt` and `licenses/`, and (unless `-NoArt`) High-Resolution Art: ONNX Runtime and
   DirectML from NuGet and the HDcube model converted to ONNX, all pinned by SHA-256 in `native\dist\cache` (the first run
   needs `-HdPython`, a Python with torch, spandrel, onnx and onnxruntime, to convert the model), with their licences from
   `native/package/windows/licenses`. It then checks the folder: the Windows GUI subsystem, the version information against
   `native/VERSION`, the icon and those files;
4. writes `native\dist\BioForge-<commit>-windows-x64.zip`;
5. unzips it into a fresh folder and runs the smoke test there, with `PATH` cut down to Windows' own folders and a throwaway
   `%APPDATA%`; with the art, `BIOFORGE_HD_SMOKE=8` then builds eight textures on the graphics card from that folder and must
   print `hd smoke: provider DirectML frames 8`.

The exe is not signed, so SmartScreen warns on first start ("More info", "Run anyway"). Unblocking the zip before unzipping it (Properties > Unblock) avoids that: the unzipped files then carry no download mark. Signing needs a code-signing
certificate and is not done.

## Public repository export

The public source repository is a filtered export of the private working repository, one commit per sync, made by
`tools/publish_public.sh`. `STRUCTURE.md` lists what it leaves out and checks. The docs still mention paths it leaves out,
such as `re/decomp`.
