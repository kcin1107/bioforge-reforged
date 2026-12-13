# High-Resolution Art pipeline

## High-resolution art

View > High-Resolution Art (Off by default, or 2x or 4x) draws the picture at 640x400 or 1280x800, still in the game's own 256
colours. It uses room art and textures the app builds on your Mac from your own game files. The art pack is never shipped or
committed.

### How the art is made

A program makes the art; nobody draws it by hand. An AI upscale serves only as a guide. Every new pixel takes a colour already
next to it in the original, and at least half of each pixel's new pixels (2 of 4 at 2x, 8 of 16 at 4x) keep the original's
colour. So the art stays pixel art in the game's palette.

The buttons, arrows, digits and gauges on menus and monitors don't come from the pack. Like the text, they are drawn with plain
pixel doubling (2x) or quadrupling (4x), since the upscale smeared their hard edges. The pictures behind them and the hand
pointer use the built art.

Outlines, where art meets what's behind it, are smoothed with Scale2x: once at 2x and twice at 4x. Edge pixels that become
solid take the nearest colour of the same piece.

### Building a pack

The first game you start offers to build a 2x or 4x pack once. Picking 2x or 4x the first time also offers to build that
pack.

While the pack builds, a progress sheet holds the game. Play Now closes the sheet, and the build carries on in the background
while you play. Rooms switch over as they finish: textures first, then the current level.

- View > High-Resolution Art > Show Build Progress brings the sheet back.
- Stop Building pauses the build. Picking the scale again resumes it.
- The session log notes when a build starts, stops, finishes or fails.

On an Apple M4 Pro:

- the 2x pack (7740 frames) takes about 11 minutes and 115 MB on disk;
- the 4x pack takes about 12 minutes and 300 MB;
- the first build adds about 2 minutes while macOS prepares the model for the Neural Engine (the sheet says so under its
  bar);
- the build stays under about 300 MB of memory.

Each call frees its memory at once. If BioForge still passes 3 GB of memory, the build stops with a message; picking the
scale again resumes it. Two early builds grew to 19 and 35 GB and froze the Mac.

Packs live in `~/Library/Application Support/BioForge/HD/2x` and `/4x`. `BIOFORGE_HD_PACK` points the app elsewhere. A pack
from before there were two scales is moved into `2x`.

A pack made by an older version (frames in the 'BFX2' format, without smoothed outlines) is rebuilt frame by frame, and the
app offers a finished one as "Update the 4x art?". Packs built before monitors were added offer Build again, which adds only
the monitor art.

A pack built with an older model (HDcube v1) is deleted by the next build and made again with the current one (`model` stamp file in the pack
folder; `PixelPackBuilder.version` 4), so the app offers it as "Update the art?" like any older pack.

### On Windows

The Windows app builds the same packs, on the graphics card instead of the Neural Engine. It runs HDcube, converted to ONNX by
`re/tools/convert_onnx.py`, with ONNX Runtime 1.24.4 and DirectML 1.15.4. That works on any DirectX 12 graphics card (NVIDIA,
AMD, Intel) on Windows 10 1903 or later.

- The zip carries `onnxruntime.dll`, `DirectML.dll`, `HDCube.onnx` and `HDcube-LICENSE.txt`, about 100 MB in all. The game
  loads the two DLLs by full path from its own folder: Windows' System32 has older copies of both.
- The first game offers the build once, as on the Mac. F1 > High-Resolution Art chooses Off, 2x or 4x and offers a missing
  pack. While it builds, the window title shows the percentage and F1's row says so; Return on the row stops it, and choosing
  the scale again carries on.
- Packs live in `%APPDATA%\BioForge\HD\2x` and `\4x`. Windows can't make a file named like a device (`CON`, `NUL` and so on),
  so room CTR8's `CON` entry is stored as `_CON.0.frm` there.
- On a GeForce GTX 1070 (2016) the 4x pack (6172 frames) took 44 minutes, and the 2x pack makes the same model calls. The
  build holds about 1.5 GB of memory, steady. Newer cards should be several times faster.
- The upscaler's arithmetic differs a little from the Neural Engine's, so a few pixels may differ from a Mac's pack. DirectML
  and ONNX Runtime's CPU path agree to within 0.0003 of 255.
- Without the model or the DLLs next to the program, the art row isn't shown. Without a working DirectX 12 card, a build fails
  with a message and the game plays on.
- Development: `BIOFORGE_HD_MODEL` and `BIOFORGE_ORT_DIR` point the app at a model and the DLLs (`native/WINDOWS_CHECK.md`).

The Linux and Steam Deck app has no High-Resolution Art.

### What the pack covers

- Rooms without art yet are shown plain enlarged, with the 3D figures drawn at the full resolution.
- Monitors, the PIMM and the options dialog get their art from the pack too (`monitors/`).
- The dimmed scene behind the options dialog is the 2x/4x one.
- Text, captions and subtitles are drawn at the full resolution in the game's own fonts, each font pixel enlarged.
- Live camera feeds in monitors are enlarged, as the original shows them at low resolution.
- Movies are shown enlarged, with their subtitles at the full resolution.
- Fades, palette changes and screen shake work as in the original.
- A window with fewer than 4 screen pixels per original pixel shows the 2x art instead of the 4x.

### The model

The guide is the model [4xHDcubeDigital-A](https://github.com/Venomalia/HDcube/tree/main/v4Digital) (HDcube v4Digital, model A) by Venomalia,
pinned to commit 3c54c279 (SHA-256 f3a02798…). It replaced v1 (4x_HDCube_200k) on 2026-12-13, with the author's permission; the choice and the
comparison are in `re/NOTES.md` (HDcube versions compared). The app runs it with
Core ML on the Neural Engine, which leaves the CPU and GPU to the game.

The model is converted with 70 fixed input sizes, which is what lets it run there. Each crop is grown with real screen pixels,
or its edge repeated, to a multiple of 32, at most 320x200. A range-shaped model fell back to slower paths.

On a 555-frame sample the Neural Engine was 2.9x faster than the CPU. It changed 2.7% of palette indices against a CPU build,
as much as the GPU does (2.6%). The GPU starved the game and the window server; a build during play once made macOS restart
the GPU.

The model's licence (changed on 2026-10-19; it was CC0 before) allows redistributing the original file only, unmodified, and
claims nothing on the images it makes. **The author, Venomalia, gave permission on 2026-11-21 (v1) and 2026-12-13 (v4Digital A) to ship the converted model in
BioForge**, so signed builds include it, with its licence file.

`native/build-app.sh` downloads the model at a pinned commit and checks its SHA-256. It converts it with
`re/tools/convert_model.py` (cached in `native/build/cache/model4a`) and puts the converted model and the licence in the app.

This needs `BIOFORGE_ML_PYTHON`, a Python 3.12 with `torch`, `spandrel` and `coremltools`. Without it, the app is built
without the model and can't build art. `BIOFORGE_HD_MODEL=/path/HDCube.mlmodelc` gives `swift run` a model.

```bash
BIOFORGE_ML_PYTHON=<venv>/bin/python native/build-app.sh
<venv>/bin/python -I re/tools/pixel_pack.py --model 4xHDcubeDigital-A.pth --scale 4 --level CHAOS
```

### Reference implementation and hand fixes

`re/tools/pixel_pack.py` is the reference implementation (torch). The app's Swift port, `PixelPack.swift`, matches its filter
exactly. Its output differs in about 0.5% of pixels, because Core ML and torch round differently.

`pixel_pack.py` is also the route for hand fixes. `--export DIR` also writes each frame as an indexed PNG. Edit one and pass
its folder as `--overrides DIR` to replace that frame.

### Benchmarking

`PACK_BENCH=1 BIOFORGE_HD_MODEL=… BIOFORGE_DATA=… swift test -c release --filter PackBenchTests` builds a 555-frame sample per
variant. It writes time, memory, input sizes and palette-index changes against the CPU build to
`re/out/pack_bench/<scale>x/summary.md`, with side-by-side PNGs.

| Variable | Effect |
| --- | --- |
| `PACK_BENCH_VARIANTS` | Picks the variants, e.g. `cpu,gpu,ane,pad16`. |
| `PACK_BENCH_MODEL2` and `alt-…` | For a second model. |
| `PACK_BENCH_CLEAN=1` | Starts over. |
