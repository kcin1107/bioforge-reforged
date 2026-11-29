# Reference port: the Python prototype

## The Python reference port

Run the existing prototype from the repository root with its Python environment:

```bash
re/.venv/bin/python -I -W ignore -m unittest discover -s re/interp -p 'test_*.py'
re/.venv/bin/python -I re/tools/run_tests.py     # re/interp, re/formats and re/tools tests in parallel: about 3 min instead of 16
re/.venv/bin/python -I -W ignore re/interp/scenarios.py --out re/out/scenarios
re/.venv/bin/python -I -W ignore re/interp/playthrough_base.py
re/.venv/bin/python -I -W ignore re/interp/playthrough_prison.py --out re/out/playthrough_prison
re/.venv/bin/python -I -W ignore re/interp/playthrough_surface.py --out re/out/playthrough_surface
re/.venv/bin/python -I -W ignore re/interp/playthrough_full.py
re/.venv/bin/python -I re/interp/movie.py --boot re/out/newgame.gif --ticks 1100 --audio re/out/newgame.wav
re/.venv/bin/python -I re/formats/music.py game/app/Bioforge/MUSIC/MUSIC.FLX re/out/music
re/.venv/bin/python -I re/formats/music.py --play 10 --seconds 60 re/out/music/chaos_60s.wav
re/.venv/bin/python -I re/formats/music.py --adlib --play 10 --seconds 60 re/out/music/chaos_adlib.wav
re/.venv/bin/python -I re/interp/play.py
re/.venv/bin/python -I -W ignore re/interp/monitor.py --pimm INVENTORY --out re/out/monitor_pimm_inventory.png
re/.venv/bin/python -I re/tools/parity.py run closed_door_walk
```

Notes on some of these tools:

- `movie.py --audio` renders the music device from `INSTALL.OPT` too; `--music-device adlib|gm` overrides it.
- `re/formats/flc.py` decodes all six SHOW files, including DEMO1, which has no recovered script trigger.
- `play.py` is the live preview, described below.
- `parity.py` compares the prototype with the original; see
  [Comparing with the original in DOSBox-X](testing.md#comparing-with-the-original-in-dosbox-x).
- The playthrough scripts are described under [Playthrough checks](testing.md#playthrough-checks).

### The live preview

The live preview (`play.py`) requires Homebrew `sdl2`. By default it skips the opening sequence, selects Medium difficulty
and chooses a camera facing Lex.

- `play.py --skip 0` shows the opening difficulty dialog. Choose a difficulty to let the startup script continue.
- `play.py --editor-cursor` also draws the `MOUSE.SHP` arrow at the mouse, as `BIOFORGE.EXE -e` does.

| Key | Action |
| --- | --- |
| Up, Home, Page Up | Walk (Shift to run). |
| Left, right | Turn. The turning motions rotate Lex as in the original; while walking or running they steer him. |
| Down | Backstep. |
| End, Page Down | Sidestep. |
| Space | Use a nearby object. |
| C | Toggle combat. |
| Keypad 5 | Shoot. With the CHAOS blaster in the right hand it fires laser bolts that fly, hit and explode by script, as in the original. |
| Keypad directions | Move in combat. Alt/Option adds hand attacks, Ctrl adds foot attacks. |
| I, P, D, J | Open the PIMM inventory, main, diagnostics and journal screens. I and P first stow a left-hand item. |
| Escape | Close options or a monitor, or quit the preview. |

In the zero-g room, keypad 5 fires a right-hand gun, whose recoil moves Lex, and keypad 4/6 turn him.

To use a monitor button, move the mouse over it and left-click. The hand pointer follows the mouse and plays the original's
press animation: the button acts when the hand reaches its last frame, and the release follows when the mouse is up. As in
the original, the hand stays put while the button is held, and on the release the mouse moves back onto the hand.

Tab, the arrow keys and L glide the hand to a button, and Return or Space press it. Right-click acts as Escape, as in the
original. Letters press nothing, because the game gives no button a shortcut letter. Monitor text can show live script
variables.

Journal entries appear when scripts award them, with their award time shown as `day-HHMM`. Monitor camera windows stretch the
full camera image into the authored viewport and use the monitor's grey ramp, which matches a native screenshot closely.
Nobody has recovered the original's exact sampling and colour formula from the executable yet.

The original options artwork appears for script options calls, including the opening difficulty choice; the opening script
waits for the dialog through `ISMONITORRUNNING`. Audio, credits and nine-slot save/load selector screens are available. The
audio and gamma panels and the gamma keys work as in the original, reading `INSTALL.OPT`.

The preview can load native saves and write archives the DOS game accepts. Its own saves also write its running scripts, in
a form only the port resumes.

Lex starts with a battery in inventory but no weapon in hand. Walk through the open cell door to evade the nurse. If it
catches Lex twice, the script plays the knockout and revival.

This is a research preview: input timing remains approximate.

### Engine behaviour

Melee hits follow the original. The engine tests the striking limb against the target's `BODY/*.COL` cubes on frames 4 to
n−5, with hit zones, blocking from the frame guard bytes, armour, difficulty and the scripts' hit labels. The `DAMAGE`
statement, energy damage, hit and block sounds, `_WOUNDS`/`_DEATH` blocks and the player's combat auto-turn follow the
original too.

Manual, scripted `GO` and AI root movement test each figure's recovered hull against `PHYS` boxes in its current area when its
collision flag is on. They use the original's fixed-point signed overlap score: closed or neutral doorways block, open ones
pass. A blocked figure slides along the wall or stays put, as in the original.

Living figures push each other apart (each keeps its `PERSONAL_RADIUS`); the nurse's push nudges Lex toward the cell door.
Scripted avoidance points (`ADDAVOIDANCEPOINT`) keep a living figure out of a circle around a waypoint, even with its
collision flag off.

IMAG trigger volumes fire as in the original. Their scripts run when a figure enters them, camera triggers switch the view,
and the cell's live bars shock Lex if he walks out of the cell.

Motions play at the original's per-figure speed: `MY_SPEED` times each motion's frame time. Figures other than Lex animate
faster on harder difficulty levels, and Lex's repeated attacks slow down. So the opening runs on the original's timeline, and
turning motions such as the nurse's ATK_M7 rotate the figure as they loop. Rendered poses interpolate between interior motion
frames; a loop's final frame holds until the next cycle starts.

Figures with gravity stand on the floor under the original's hull (Lex at exactly the original's height). They fall off
ledges at the original's rate, select the original's soft landing on normal floor contact, and teeter (the whoah motions) at
drops. Level figures keep the gravity setting saved in the level data.

### Lighting

Untextured (flat and Gouraud) faces now follow the original lighting. The game's single light has zero strength and zero
ambient, so each such face takes the darkest colour of its palette ramp; the original's own framebuffer confirms this.

Textured faces use their source palette indices directly, as the original rasterizer does; each room's palette supplies their
colors. Textured index 255 is transparent. The original applies no depth haze (`PALFADE.IFF` is loaded but unused), so
neither does the port.
