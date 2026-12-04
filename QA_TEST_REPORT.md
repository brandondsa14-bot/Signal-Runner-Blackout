# Last Call • QA and release notes

**Result.** Automated keyboard playback completed the investigation, mirror encounter, timed return and epilogue on all three difficulty settings. The latest suite finished its independent navigation and feedback checks. The release still needs a human first-play session and a Mac sound and display check.

## What ran

The Linux x86-64 environment used Odin dev-2026-11-nightly, revision 9a69916, the bundled raylib, Xvfb, software graphics and an ALSA null device. Odin checked the source for native Linux and darwin_arm64. A Linux optimized binary was compiled and its extracted launcher was allowed to run for four seconds before intentional timeout. Two socket warnings appeared during the virtual display setup. The display and playback initialized successfully.

The test runner copies the shipping source, renames the normal main procedure and adds the playback harness in a temporary directory. Keyboard events drive the normal update procedures. The route operator knows the solutions. It can inspect state and calculate precise movement. Some independent tests set up specific states, including imminent timeout, a capture, audio selection and open-room geometry. These are separate from a blind playtest. The included docs/last-call/playback.log retains the actual output. Older release names in its assertion groups identify inherited regression tests.

| Route | Simulated session | Active escape | Time remaining | Evidence |
| --- | ---: | ---: | ---: | --- |
| Story | 296.93 s | 16.08 s | 13.92 s | All twelve rooms and exhibits, 28 transitions, two ordinary captures and five delayed arrivals. Includes recovery exercises. |
| Field | 239.55 s | 14.63 s | 15.37 s | 41 leads, 58 approach arrivals and 6,085 arrow-following movement steps. |
| Night | 231.09 s | 14.85 s | 15.15 s | 41 leads, 58 approach arrivals and 5,619 arrow-following movement steps. |

The escape clock counts active simulation time after the reveal. Story includes a deliberate short delay and a direction reversal on its successful run. The figures demonstrate achievable routes with time to spare for a scripted operator. Human reaction time, mistakes, unfamiliarity and actual hardware remain unmeasured.

## Test matrix

| Check | Result and scope |
| --- | --- |
| Initialization and reset | New case, difficulty and guidance selection, skipped and advanced panels, pause, modal isolation, notebook, map, case reset, interview flags and emergency reset passed. |
| Physical reachability | All 12 level files, 24 directed arrivals, 102 interaction approaches and 44 clear guard markers checked by the level validator. Each room and both Reception lighting states rendered. |
| Guard movement | 144 ordered corner-to-corner routes with gates open, plus three dedicated paths from the Cell 04 area, passed with collision assertions during movement. The first run found a stall just short of a shelf corner in Records. Tightening waypoint arrival tolerance resolved it. Static tests complement normal play through closed and unlocked states. |
| Security and survival | Historical wall location and real router blockage exercised. All eight regular enemy states observed. Witnessed and concealed hiding, line of sight, door delays, ordinary capture, checkpoint retry and fixture cooldown exercised. Fairness remains a human judgement. |
| Rover and scanner | The solver explored 369 reachable rover states. All can extract and all three bands are necessary. Playback checked a live beam, retuning limits, leaving/resuming, card checkpoint and extraction. Wrong or already-filed traces stayed silent. |
| Calls and station flow | Ten distinct phrases verified. The three station note sets measured approximately 147, 220 and 330 Hz. Light-only Archive replies, replay, failure, exit/resume and both Maintenance paths exercised. |
| People and evidence | All four rewards and all 12 exhibits collected on Story. First-discovery flags for all three deceased people set. Witness topics exercised. Filing, wrist reconstruction, optional routes, required evidence and transmission completed. |
| Mirror | Covered and missed attempts, contact state, empty recovery, stagger, waiting without automatic listening, intentional E, replay, incorrect answer on heart two, retained first heart, withdrawal, capture and three final replies passed. Rendered danger, fallen and dialogue frames inspected. |
| Evacuation | Receipt followed by original guard, 30-second start, pause freeze, forced timeout and forced capture, R and Enter retries, broken hearts retained. Checked pursuit pending at escape doors and continued flight music. No forced teleport to the exit. |
| Audio | All eight new streams and six new sound handles valid. Verified cue selection, cross-room carry, search attenuation state, fade to quiet, note mute, slider changes and ending transitions. Checked unchanged foreground start count across the Story return. Virtual audio verifies program state only. Seam perception, spoken presentation balance and laptop speaker quality remain unverified. |
| Performance | A 240-frame update/draw sample measured 5.02 ms median and 10.55 ms at the 95th percentile. This software-rendered sample is specific to the harness. It excludes a full hardware and input-latency benchmark. |
| Packaging | ZIP CRC and extraction checked. All 200 baseline file paths retained. Existing asset and data bytes preserved. Preview tested against six prior editions. Applied to a disposable Last Transmission checkout and compared against release bytes. Verified backup copies, repeat application, unrelated edits, and conflict refusal with an unchanged destination. |

## Reproduce from the game folder

With Python 3, Odin, graphics and audio available, use the following commands. The optional report and preparation tools are separate from game startup.

```sh
odin check src
python3 tools/validate_levels.py
python3 tools/validate_incidents.py
python3 tools/validate_transmission.py
python3 tools/run_qa.py --frames ../last-call-frames
odin run src
```

## Remaining release checks

1. On the actual Apple Silicon machine, run from the extracted folder. Verify a fresh case, sound through the presentation speakers, repeated notes, resize, text at projector distance and controller-free keyboard input. Darwin ARM64 type checking does not perform native linking or launch the Mac build.
2. Give an unfamiliar player Story + Guided without the walkthrough. Time the session and record every explanation you had to supply. Pay attention to F versus E, the rover return, M-04, the down prompt and the final lower gap.
3. Rehearse once with reduced effects and once with audio muted. Confirm that the visual lamps convey repeated digits and the emergency rim is comfortable.
4. The included Linux executable is platform-specific. The Mac builder makes an unsigned local handoff on a Mac. Check the actual handoff on the recipient's machine. No user checkout, Git branch or remote was changed during these checks.
