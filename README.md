# Signal Runner: Blackout
## Final assessment • Storm
[Start with the requirement checklist](FINAL.md) · [Game design](docs/gdd.md) · [Architecture and defense](docs/defense.md) · [Balance](docs/playtest.md) · [QA](docs/qa-final.md) · [Store](store/store.md) · [Postmortem draft](docs/postmortem.md) · [Credits](ATTRIBUTION.md)

From a clean checkout, install the full [Odin toolchain](https://odin-lang.org/) including vendor:raylib and a native linker. On macOS use Xcode Command Line Tools. On Linux use a graphical desktop, OpenGL, X11 development libraries and audio support. Linux x86-64 was exercised with Odin nightly 2026-11-03. Apple Silicon was type-checked only. Windows is unverified. No asset generation is needed.

```sh
git clone https://github.com/brandondsa14-bot/Signal-Runner-Blackout.git
cd Signal-Runner-Blackout
odin version
odin check src
odin build src -out:SignalRunner
./SignalRunner
```

From an extracted ZIP skip the clone and open the folder containing src. Use a writable directory. Checkpoints last one session. The five stages now allow 8/11/14/17/20 marks per pulse. Use the current walkthrough and FINAL.md ahead of legacy reports. **Use the assessment patch instructions in FINAL.md for this edition.** The older merge script and its manifest only describe the earlier game release. The uploaded src.bin is a local build, avoid running or staging it.

src holds the game, assets the audiovisual resources, data the JSON, tests and tools the playback and build pipeline, telemetry the snapshots, docs the coursework and store the listing. Older patch folders are historical.


A keyboard-driven, top-down horror investigation in Marshall, Nebraska. At 2:14 a.m. an unidentified caller leads a police officer to the four people who vanished near St. Mercy Cemetery. A three-band police receiver, a case log and what the missing people left behind are your tools. Play from the beginning for the story. The walkthrough contains the solutions.

## Last Call edition

**Quick start** · Extract the whole folder. Open the folder containing src, assets and data in VS Code. Run `odin check src` and `odin run src` there. Choose Story and Guided for a first play. A prebuilt Linux x86-64 executable and an Apple Silicon source launch are included.

The update keeps the original game files, gold E targeting, rover, clues and room graph. It adds close-up discoveries, dual portraits, revised pursuit, eight original music cues and a timed final return. The ordinary case checkpoints last until you quit. For a clean presentation archive, use the native handoff builder below. It leaves the solution guides and source out of the player copy.

Investigate a call from the St. Mercy cemetery. The scanner’s three bands can guide a rover through security lasers, recover a wrist recording and echo a damaged service line. Reception, Records and Maintenance each have a different musical exchange. At the evidence mirror you will need to use what Leah tells you about the guard.

For a first play, choose **Story** and **Guided**, then press **Enter**. The opening introduces the case and the gold interaction brackets. Blue chevrons indicate a walkable direction. Press **N** to recall a discovered scanner clue, **B** to ask for a seven-second bearing, or **J** to switch the objective marker between Always on, Adaptive and Off. These settings are independent of pursuit difficulty. Checkpoints last for the current session.

[Developer walkthrough with solutions](DEVELOPER_COMPLETE_WALKTHROUGH.md) · [Printable presentation card](PRESENTATION_QUICK_REFERENCE.pdf) · [Measured QA results](QA_TEST_REPORT.md) · [Design, timing and estimated grade](DEMO_ASSESSMENT.md) · [Complete file ledger](CHANGELOG.md)

[Current presentation](docs/last-call/evacuation.png) · [Interview](docs/last-call/witness.png) · [Downed shell](docs/last-call/fallen.png)

Earlier footage · [Settings](docs/screenshots/transmission-settings.png) · [Field controls](docs/screenshots/transmission-controls.png) · [Security rover](docs/screenshots/transmission-cargo.png) · [Maintenance](docs/screenshots/transmission-motor.png) · [Rescue](docs/screenshots/transmission-lift.png) · [Mirror](docs/screenshots/transmission-attack2.png)

## Dispatch foundations

For a first demonstration, choose **Story** with the title arrows, leave **Guided** selected and press **Enter**. Gold brackets identify exactly what E will do. Blue chevrons give the next walkable turn. A hollow diamond marks the relevant object or the next usable door. G cycles **Guided**, **Assisted** and **Immersive** independently of difficulty. The top strip shows the case task, its destination, filed steps and how many of the four people have been accounted for. H reveals increasingly specific help on request. In a chase, break sight around a solid and use the minimap to keep your bearings.

These captures document the earlier Dispatch release. [Reception route](docs/screenshots/dispatch-reception.jpg) · [Blue receiver return](docs/screenshots/dispatch-receiver.jpg) · [Facility map](docs/screenshots/dispatch-facility-map.jpg) · [Musical reader](docs/screenshots/dispatch-reader.jpg)

## The Archive service hatch

An operator at the old annex had to prove they could hear the line before the Maintenance bolts would release. Records has the reader. The Staff Bathroom has the operator’s missing badge. At the reader, the terminal plays first and the officer answers on the Pulse Scanner. Three short calls bring the circuit online.

The release includes 12 playable rooms. Each has a textured architectural background following its actual floor plan. The existing gold **E** target, HUD, minimap and case clues remain the way to play. These earlier captures document the Resonance build. [Reception](docs/screenshots/reception-arrival.jpg) · [Staff Bathroom](docs/screenshots/bathroom-arrival.jpg) · [Terminal playing](docs/screenshots/musical-listen.jpg) · [Officer answering](docs/screenshots/musical-echo.jpg)

## Run on Brandon's Mac

1. Double-click the downloaded ZIP in Finder. Open the extracted **Signal-Runner-Blackout** folder in VS Code using **File → Open Folder**. Choose the folder that directly contains `src`, `data` and `assets`.
2. Open **Terminal → New Terminal** in that window. If your existing Odin setup runs the course project, use it. An Odin syntax extension or Odin Language Server is optional for editing.
3. Run the commands below in that terminal. The game looks up resources relative to the current directory.

```sh
odin version
odin check src
odin run src
```

The included **Play-on-Mac.command** runs the same source launch when Odin is on PATH. For a fresh Apple Silicon setup, install Apple's command-line tools with `xcode-select --install`, then download the macOS ARM64 Odin distribution. Extract it with its `core`, `base` and `vendor` directories together. Add the extracted directory containing the executable to your shell PATH and reopen the terminal. The game imports raylib from Odin's vendor package. All art and sound are already generated. [Odin installation](https://odin-lang.org/docs/install/)

Use a desktop with a graphics display. The logical picture is 1100 × 656 and the resizable window preserves its aspect ratio. The verified Linux compiler version and test environment are recorded in QA_TEST_REPORT.md. On macOS, closing the game window quits the session. A checkpoint lasts for the current run.

### Make a Mac copy to give the professor

On your M4, open the project folder in the terminal where Odin works and run:

```sh
python3 tools/build_portable.py "$HOME/Downloads/Signal-Runner-Mac.zip"
```

Send that ZIP to a compatible Mac. The recipient extracts the entire folder and double-clicks **Play.command**. The handoff contains the native game, its data and assets. The recipient can play without installing Odin or Python. The builder compiles for the machine running it and asks for a fresh filename if that output already exists. This local handoff has no Developer ID distribution signing or notarization. If Finder asks about opening the launcher, the ordinary source launch above also remains available on the development Mac.

## Run the packaged Linux build

On a Linux x86-64 desktop with X11/XWayland and working OpenGL drivers, run `./play-linux.sh` from the extracted game folder. It launches the supplied executable and resolves its assets relative to the project root. Normal system X11 and C runtime libraries are required. On another architecture use the source launch above with a supported Odin toolchain.

## First play

Press **Enter** on the title screen. Left/Right selects **Field**, **Story** or **Night shift**. Story slows the Stalker while retaining the entire investigation. Enter advances each cinematic caption at your reading speed. Esc skips the current scene. During play Esc pauses.

| Control | Action |
| --- | --- |
| Arrows or WASD | Walk. The officer slides along solid furniture. |
| E | Interact with the object in gold brackets. In a locker, E always leaves. |
| Q | Cycle nearby E targets while standing still. |
| 1 / 2 / 3 | Select red power, blue evidence or yellow access. At the cemetery, 1 toggles the surface barrier. |
| 1 / 2 / 3 during calls | Play red low, blue middle or yellow high when the screen says YOUR TURN. R replays the current call. Esc leaves. Accepted calls stay filed for this case. |
| F | Send a carrier pulse. The Security router, Lab receivers and Containment nodes use E to submit the selected channel. |
| G | Guided (default), Assisted, Immersive. The pause screen also shows the selected mode. |
| N / I then N | Open the scanner notebook. Left/Right browses sources, I returns to the log. |
| J / B | Change the objective marker between Always on, Adaptive and Off / briefly show a direction. J works on the title and pause screens as well. |
| Esc, then Tab | Switch between Settings and Field controls. In Settings use Up / Down then Space or press the highlighted shortcut. Enter or Esc resumes. |
| Rover | Arrows drive, 1/2/3 tune on rings, E picks up or docks. B gives a tip. R restarts this leg and Esc leaves with progress. |
| Mirror | Space aims at Voss and fires, click aims manually, R replenishes rounds. Esc then X withdraws. During a call R replays. Approach the fallen copy and press E. Echo the numbers in order. A wrong note wakes it and preserves broken hearts. |
| L | Break sight, then ring a marked fixture to misdirect a nearby patrol. |
| Esc settings | Left / Right adjusts music. A / D adjusts effects. V reduces motion. |
| Final escape | Follow blue arrows and use E at doors and the surface call box. R or Enter retries the escape after failure. |
| H | Open the current lead. Enter reveals destination, object, then procedure. Left steps back. |
| M | Facility connections. Left/Right inspects a visited room's filed point of interest. |
| I | Investigation log. Left/Right switches between lead and evidence. Up/Down pages the evidence index. |
| Tab | Inventory. Arrows/W/S or wheel selects. E or Enter equips. |
| Arrows/W/S or wheel, E or Enter, I or Esc | Select, confirm and leave a drawer or item-use menu. Mouse selection also works. |
| Esc / V / K | Pause or resume / reduce horror effects / toggle timed nudges. Manual H stays available. |
| F5 / F6 / F8 / F9 | Reload the active CP5 profile / show balance diagnostics / show collision geometry / export telemetry. |

Search, inventory, item selection, the log, map, interviews, access readouts, field guide and pause menu freeze the simulation. A short pickup or scanner notification appears during play. Ordinary capture costs one life. The timed return has its own retry. R at Game Over retries the checkpoint with the case intact. Enter at Game Over returns to the title for a fresh investigation.

## Historical merge instructions • earlier releases only

Playing the extracted folder works independently of your checkout. The merge utility recognizes the original November checkout, the professor-demo, Resonance, Dispatch, Counterphase and Last Transmission ZIPs. Extract this update beside your local project, for example in Downloads. Open that extracted folder in VS Code to run the preview. It previews each change and puts originals of replaced files in a sibling backup folder. If a local text edit and the update touch different lines, Git can combine them using the included common version. If edits overlap, it lists the files and stops before writing. Files outside the update stay in your checkout. Leave old patch directories and older personal assets in your own checkout if you need them for course history.

From the terminal in the **extracted** game folder:

```sh
python3 tools/merge_into.py "$HOME/Developer/Signal-Runner-Blackout"
python3 tools/merge_into.py "$HOME/Developer/Signal-Runner-Blackout" --apply
cd "$HOME/Developer/Signal-Runner-Blackout"
git status --short --branch
odin check src
odin run src
```

The first command previews. The second writes the listed changes. To keep the release on a separate branch, run `git switch -c professor-demo` in your existing checkout first. The utility leaves commits and pushes to you. If it reports an overlapping edit, open the named local and extracted files with **Select for Compare → Compare with Selected** in VS Code. You can still record the extracted copy while reconciling edits.

## Project guide

- [Printable developer reference](PRESENTATION_QUICK_REFERENCE.pdf) is one US Letter page with the exact room order and every required input.
- [Complete developer walkthrough](DEVELOPER_COMPLETE_WALKTHROUGH.md) contains the presentation and all-evidence routes. Both include spoilers.
- [Release assessment](DEMO_ASSESSMENT.md) includes the rubric, room-level time estimates, decision points and future improvements.
- **PROFESSOR_DEMO_GUIDE.md** gives a recording route and a short set of checks for the presentation Mac.
- **FULL_GAME_WALKTHROUGH.md** contains the complete route, interview rewards, optional rooms and emergency return.
- **PROGRESSION_MAP.md** contains the room graph, entry requirements, interactables and checkpoints.
- **GAME_DESIGN_DOCUMENT.md** explains the mechanics and priority-ranked review. **NARRATIVE_DESIGN.md** contains the full story.
- **QA_TEST_REPORT.md**, **CHANGELOG.md** and **ATTRIBUTION.md** describe verification, file changes and asset sources.
- **docs/** and **telemetry/** retain course checkpoint documentation and sample observations. Earlier documents describe earlier builds. Current player instructions are the root documents.

The release is maintained in the top-level `src`. The QA harness runs in a temporary checkout and leaves normal play and existing telemetry alone. Optional verification and merge tools use Python 3. To rebake the room atlas from its editable fixture master and level JSON, install Pillow and NumPy, then run `python3 tools/bake_annex_rooms.py`. The three notes and both responses can be regenerated with `python3 tools/make_carrier_audio.py`. Playing from source uses Odin and its bundled raylib. The packaged Linux build can run without a compiler. The five new audio cues can be reproduced with `python3 tools/make_dispatch_audio.py`. To repeat the map checks run `python3 tools/validate_levels.py`. With a working graphical desktop and the Odin compiler on PATH, run `python3 tools/run_qa.py` for gameplay playback.

Run `python3 tools/validate_incidents.py` for the independent rover, pitch, melody and arena checks. The new shell, receiver plates and score can be rebuilt with Python and Pillow using `python3 tools/make_transmission_assets.py`. The two new mono effects can be regenerated with `python3 tools/make_incident_audio.py`.
