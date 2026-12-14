# BioForge: Reforged for developers

## For developers

This repository ports the 1995 DOS game BioForge (Origin) by reverse-engineering the original executable and data. The port
reads your own copy of BioForge; the GOG release 2.1.0.14 is the known one. The repository includes and distributes no game
data.

Other documents:

- [PLAYER_GUIDE.md](../PLAYER_GUIDE.md): setup and controls.
- [STATUS.md](../STATUS.md): the current state and history, progress and next steps.
- [STRUCTURE.md](../STRUCTURE.md): the map of the repository and its dependencies.
- [ROADMAP.md](../ROADMAP.md): the milestones.
- [re/NOTES.md](../re/NOTES.md): format and engine findings.

### Repository layout

The repository has two parts:

- `re/`: a Python reference interpreter. It holds format decoders, the script VM, the engine binding, playthrough harnesses
  and tools that compare it with the original running in DOSBox-X.
- `native/`: a native Swift port that reads the same data.

The native port is split into these modules:

| Module | Contents |
| --- | --- |
| `BioForgeCore` | The engine. |
| `BioForgeHost` | Portable shell logic: input routing, the 30 Hz loop, audio scheduling, paths, settings, saves folders, autosave, bug reports. |
| `BioForgeApp` | The macOS app (AppKit and Metal). |
| `BioForgeSDL` | An SDL3 app for Windows and Linux, built from `BioForgeSDLShell` and `CSDL3`. |

The original game files under `game/` are read-only. They are not part of the port's distributable source.

### Project status

The Mac app plays the whole game from the intro to the ending. Medium and Hard are audited against the original, but nobody
has played them through.

On Windows and Linux the engine and host layer build, and the SDL3 app runs the game. Linux AppImages (x86_64, arm64) build
and pass headless smoke runs in containers. Nobody has run anything by hand on Windows or on a Steam Deck yet; see the
"Windows and Linux" section of `ROADMAP.md`.

Version 0.1.0 is out as a preview (2026-11-21): the notarized Mac app and the Linux AppImages, on the public repository's
Releases; the Windows zip joined it on 2026-11-22, after the run on a real PC. Version 0.2.0 followed on 2026-12-13 and 0.2.1 on 2026-12-14. The beta proper waits on a full playthrough by the author.

## Developer reference

- [reference-port.md](reference-port.md): the Python reference port, its live preview, engine behaviour and lighting.
- [testing.md](testing.md): the playthrough checks and the comparison with the original in DOSBox-X.
- [building.md](building.md): building the native Swift port, the Mac app, the Windows and Linux packages, and releases.
- [app-reference.md](app-reference.md): the Mac app in detail: controls, display, saves, bug reports, sound and Readable Text.
- [hd-art.md](hd-art.md): the High-Resolution Art pipeline, its model and benchmarks.
