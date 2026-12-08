# Signal Runner: Blackout

At 2:14 a.m. a call draws a Marshall police officer to St. Mercy Cemetery. Follow the trail of four missing people through twelve rooms. Tune a three-band scanner, answer musical calls, recover evidence and get back to the surface.

## Build and run

Install the full [Odin distribution](https://odin-lang.org/) with vendor:raylib and a native linker. On macOS install Xcode Command Line Tools. On Linux use an X11 desktop, OpenGL, audio support and development libraries for linking. Linux x86-64 checks used Odin dev-2026-11-nightly 9a69916. The author also launched the game from source on Apple Silicon. Windows and Intel Mac builds are unverified.

```sh
git clone https://github.com/brandondsa14-bot/Signal-Runner-Blackout.git
cd Signal-Runner-Blackout
odin version
odin check src
odin build src -o:speed -out:SignalRunner
./SignalRunner
```

For a downloaded archive, extract it and open the directory containing src, assets and data. Skip cloning. Run from this writable directory so all relative paths resolve. For quick iteration use `odin run src`. The game needs no Python or asset generation.

## Playable package

On the intended Mac or Linux computer run `python3 tools/build_portable.py` from the project root. This makes a native ZIP named for the OS and processor. Use a fresh output name if the file already exists. Extract the entire package. On Mac open Play.command and on Linux run `sh play.sh`. These launchers use the bundled executable. Keep the system graphics and audio libraries available.

## First case

Choose Story and Guided for a first run. Enter starts the case. Gold brackets identify the current action, blue marks guide the route. A locked door can give a clue. Checkpoints last only for the current session. Progress is lost on quitting. Avoid quitting mid-case.

## Controls

Press **Enter** on the title screen. Left/Right selects **Field**, **Story** or **Night shift**. Story slows the Stalker while retaining the entire investigation. Enter advances each cinematic caption at your reading speed. Esc skips the current scene. During play Esc pauses.

| Control | Action |
| --- | --- |
| Arrows or WASD | Walk. The officer slides along solid furniture. |
| E | Interact with the object in gold brackets. In a locker, E always leaves. |
| Q | Cycle nearby E targets while standing still. |
| 1 / 2 / 3 | Select red power, blue evidence or yellow access. At the cemetery, 1 toggles the surface barrier. |
| 1 / 2 / 3 during calls | Play red low, blue middle or yellow high when the screen says YOUR TURN. R replays the current call. Esc leaves. Accepted calls stay filed for this case. |
| F | Send a carrier pulse. Use E on the Security router, Lab receivers and bridge. In Containment, use F near a node or E on its gold brackets, in any order. |
| G | Guided (default), Assisted (extra target detail), Immersive (goals and essential controls). Independent of J and K. |
| N / I then N | Open Notes. Up/Down switches lead, scanner notes and evidence; Enter/Right reveals a lead detail; Left steps back or browses pages. I returns to the log. |
| J / B | Change the objective marker between Always on, Adaptive and Off / briefly show a direction. J works on the title and pause screens as well. |
| Esc, then Tab | Switch between Settings and Field controls. In Settings use Up / Down then Space or press the highlighted shortcut. Enter or Esc resumes. |
| Rover | Arrows drive, 1/2/3 tune on rings, E picks up or docks. B gives a tip. R restarts this leg and Esc leaves with progress. |
| Mirror | Space aims at Voss and fires, click aims manually, R replenishes rounds. Esc then X withdraws. During a call R replays. Fire during the mint ring. Approach the fallen copy and press E within five seconds or repeat the current plate. Echo the numbers in order. A wrong note wakes it and preserves broken hearts. |
| L | Break sight, then ring a marked fixture to misdirect a nearby patrol. |
| Esc settings | Left / Right adjusts music. A / D adjusts effects. V reduces flashes, shake and nonessential horror audio. |
| Final escape | Follow blue arrows and use E at doors and the surface call box. R or Enter retries the escape after failure. |
| M | Facility connections. Left/Right inspects a visited room's filed point of interest. |
| I | Investigation log. Left/Right switches between lead and evidence. Up/Down pages the evidence index. |
| Tab | Inventory. Arrows/W/S or wheel selects. E or Enter equips. |
| Arrows/W/S or wheel, E or Enter, I or Esc | Select, confirm and leave a drawer or item-use menu. Mouse selection also works. |
| Esc / V / K | Pause or resume / reduce horror effects / toggle timed nudges. Manual clues stay available in N Notes. |
| F5 / F6 / F8 / F9 | Reload the active CP5 profile / show balance diagnostics / show collision geometry / export telemetry. |

Search, inventory, item selection, the log, map, interviews, access readouts, Notes and pause menu freeze the simulation. A short pickup or scanner notification appears during play. Ordinary capture costs one life. The timed return has its own retry. R at Game Over retries the checkpoint with the case intact. Enter at Game Over returns to the title for a fresh investigation.

## Project guide

- [Game Design Document](docs/gdd.md) · [Architecture documentation](docs/architecture.md) · [System diagram](docs/architecture.svg)
- [Playtest notes (before/after values)](docs/playtest.md) · [Postmortem](docs/postmortem.md)
- [CP5 comparison](docs/history/CP5_BALANCING_REPORT.md) · [QA and limitations](docs/history/qa-final.md)
- [Store and screenshots](store/store.md) · [Credits and AI disclosure](ATTRIBUTION.md)

The game code is in src, shipped media in assets and room definitions in data/levels. The game reads data/tuning_active.json. The other profiles preserve balance evidence. Historical checkpoint notes describe prior versions. F9 writes under telemetry and can overwrite earlier snapshots. A preserved baseline snapshot is in [docs](docs/history/CP5-after.csv).
