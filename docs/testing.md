# Playthrough checks and DOSBox-X comparison

## Playthrough checks

### Scenarios

The scenario command (`scenarios.py`) replays these scenes in the Python prototype:

- the opening escape and nurse revival;
- the LANDPAD airlock;
- the nurse's front/rear punches, scripted defeat and corridor escape;
- Lex's key-driven fights with Caynan (after the nurse, through the flickering cell-1 bars) and Guard 1 (staged return from
  the tanks);
- a BEACH ↔ TUNROOM round trip.

The Swift port mirrors the engine pieces these scenarios need; the scenarios themselves exist only in Python.

The nurse test uses logged pose/contact fixtures and normal combat input. It covers bouncy wall rebound and figure retirement.
Persistent velocity, the generic 3D rebound, SETVELOCITY and LEAP are in the Python prototype and the Swift port; explosion
debris remains unimplemented.

A post-wound route now uses movement keys to reach the live bars and then the corridor at full health in both Python and
Swift. Only the front/rear attack poses are staged. Exact free-running trajectory parity with the original remains open.

The scenario run writes JSON checkpoints and selected PNG frames. The test suite also checks that all 10 level datasets load
and render. These checks cover representative paths; they do not cover every gameplay action.

### Prison

The prison playthrough harness drives a new game through CHAOS with real keys and monitor clicks:

1. the fork;
2. the circuit board;
3. the cell-block door;
4. Dane's code;
5. Caynan's arm;
6. driving the USE_BOT robot from its monitor to hold the arm at the reader;
7. the security terminal;
8. the guard-room door;
9. the cryo iris;
10. the ladder down into TANKS;
11. the catwalk and the mantle up to cell 2.

Where the ports cannot play a step yet, it takes a logged staged shortcut. Its report lists each segment, the problems found
and the shortcuts. [re/playthrough/prison.md](../re/playthrough/prison.md) has the path, blockers and shortcuts.

### Surface

`playthrough_surface.py` drives the surface levels, from LANDPAD's elevator arrival to the exit toward PLATFORM, with the
shipped scripts and real keys. It records each staged shortcut and problem and writes `report.json`. The route, how far it
gets and the remaining blockers are in `re/playthrough/surface.md`.

### Base and ending

The base and ending playthrough harness (`playthrough_base.py`, notes in `re/playthrough/base.md`) drives CONTROL, TOWER,
PLATFORM and the ending through the real scripts, from elevator arrivals to ENDGAME's `EXIT`. Its JSON report lists its staged
shortcuts and the problems found.

### Full game

`playthrough_full.py` plays the whole game in one run (about 2 minutes): a new game, CHAOS and TANKS, the tower, CONTROL with
the reactor shutdown, LANDPAD, BEACH, DIGSITE, TUNROOM, the alien city, the gravity ring and back to CONTROL's bike and the
ending. It runs in a single World / VM, so inventory, globals, HP and level state carry from level to level.

Script processes linked to cameras (`LINKMETOCAMERAS`) pause and resume on camera switches in both ports, as the original
does.

The run reaches `EXIT`. [re/playthrough/full.md](../re/playthrough/full.md) lists the shortcuts it still takes (fights its
one-key punch loop does not win, a few walks and engine gaps) and the blockers, ranked.

`--difficulty medium` or `hard` plays the route at that level after the prison. Medium finishes on 1 of 27 RANDOM streams,
Hard on none. `run_seeds.py` takes the same flag.

## Comparing with the original in DOSBox-X

### Parity runs

The parity command (`re/tools/parity.py`) boots the original in a DOSBox-X scratch copy and runs the same clock-scheduled
scenario in the Python prototype. It requires Homebrew `dosbox-x` and the original `game/app/` data.

It writes `original.jsonl`, `port.jsonl`, `report.md`, `report.json` and `positions.png` under
`re/out/parity/<scenario>/`. It exits nonzero when a sampled field exceeds its tolerance.

- `report <scenario>` rebuilds a report from existing traces without launching DOSBox-X.
- `port <scenario>` reruns only the Python side.
- The available scenarios are `opening_wake`, `nurse_activation`, `closed_door_walk` and `open_door_zap`.

DOSBox-X runs without effects sound. Set `BIOFORGE_DOSBOX_MUTE=1` to silence its music as well.

The scenario JSON files are in `re/tools/parity_scenarios/`. They use `boot: "new_game"`. To start from a native DOS save
instead, use `boot: {"save": "/path/to/GAME1.IM1", "slot": 1, "keys": "..."}`. The `keys` sequence must navigate the
original's load dialog and choose that slot.

### The live controller

For repeated original-game checks, `dosbox_live.py WORKDIR --control DIR --app-bundle` keeps one DOSBox-X session open and
pauses it at `--start`. An agent can then inspect figures, hold keys, advance short intervals and capture controlled falls
through JSON requests, without asking a person to drive Lex.

- `--background` detaches the controller from its launching terminal. Its PID and log path go into
  `WORKDIR/controller.json`. Wait for the paused-ready message in `controller.log` before sending commands.
- `--attach --control DIR` reconnects a replacement controller to a running DOSBox-X without booting it.
- `--load-save GAME1.IM1` copies a native save to the scratch game directory for explicit load-dialog experiments.

Probe the existing control session before launching another process. Reuse its paused state between trials; emulator restore
and repeated native reloads proved unreliable on this setup. See the persistent testing workflow in
[re/NOTES.md](../re/NOTES.md).

Clients write requests atomically as `DIR/in/NAME.json`; replies appear at `DIR/out/NAME.json`. The commands are `sample`,
`frames`, `key`, `set_z`, `set_xy`, `set_heading`, `phys_top`, `variables`, `processes`, `force_camera`, `set_variable`,
`mouse`, `run_for`, `pause`, `run` and `quit`.

| Command | Notes |
| --- | --- |
| `frames` | Stops at the requested figure's update entry, so samples follow completed updates. |
| `key` | Accepts modifier scan codes for punches and kicks. |
| `variables` | Reads named script globals for checks such as the live bars' off window. |
| `processes` | Lists the script processes with their paused flag and camera links. |
| `force_camera` | Stages a camera switch. |
| `set_variable`, `mouse` | For staging: they write a script global and the pointer state. `fight_sample.py` uses them to run one fight in the original and in the port with the same keys. |
| `quit` | For a controller that launched its emulator, requires `"stop_emulator": true`. An attach controller's `quit` disconnects and leaves the game paused. |

Position and clearance changes are explicit test setup. The client sends commands and runs a fall check that writes a trace
and a pass/fail report; it never restarts the game.

The controller claims a request before executing it. A client timeout cancels a queued request; an already running request
can finish and leave its reply for inspection. Timeouts allow for the requested run duration and sampling overhead.

Limits:

- Individual key holds and timed runs: at most 120 seconds.
- Frame batches: at most 100 updates.
- Timed sampling intervals: at least 0.01 seconds.

### Combat and nurse checks

`dosbox_control.py` runs these checks against the live controller:

- `dosbox_control.py combat DIR --target FIRSTBOT --out OUT` enters combat and attacks the nurse, recording motions, new hit
  reactions and health changes. An attack animation alone does not pass the test.
- `dosbox_control.py nurse DIR --out OUT` stages front and rear attack positions and records the nurse's scripted
  wound/bounce response using real combat keys. Running `nurse` again on a wounded nurse stages direct bar contact instead,
  as a separate fixture.
- `dosbox_control.py push DIR --out OUT`, on a wounded nurse, steers toward the bars using keys and state feedback, then
  observes defeat. It makes no pose edits and needs an existing wounded encounter.
- `dosbox_control.py escape DIR --out OUT` uses key input and live bar-state feedback to attempt the corridor crossing after
  nurse removal. It stops on the first health loss and records a failure; it never retries a lethal route.

A recorded input run from staged starting positions reached the original zap and defeat at full Lex health. The packaged push
CLI has protocol tests, but nobody has rerun that wrapper on a fresh nurse. The original crossing passed at full health in
`re/out/nurse_validation/corridor/`.

The client logs each setup change, preserves the one-way encounter and never reboots it.
