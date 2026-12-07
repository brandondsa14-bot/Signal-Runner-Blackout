# Signal Runner: Blackout • Release review

This is a source release based on Signal-Runner-Clean.zip. Extract it separately. From the folder containing README.md, run `odin check src` and `odin run src`. The Mac launcher package can be built on the target Mac with `python3 tools/build_portable.py`. Keep the original folder until you have tested this version.

## Final audit against Signal-Runner-Clean-Updated.zip

All 168 original entries are retained. The credited slide in store/Blackout-Reveal.png already contained “Built by Brandon D'sa” and “Four missing. One call. Who’s still on the line?” It remains byte-identical, as do all assets, maps, tuning files and store materials. No new audio or artwork was needed in this pass.

| Changed file in this pass | What changed and why |
|---|---|
| src/puzzles.odin | At the two narrow overlaps near the tank, the nearest node could already be linked. F now prioritizes unfinished nodes inside the original range. Completed nodes remain valid for repeat feedback when alone. The Detention bus explains missing prerequisites and acknowledges an existing unlock. |
| src/room_presentation.odin | The existing F marker uses the corrected target. R3 uses the red carrier colour. The bus shows Yellow when ready. The bridge shows Blue then Yellow after its clue and confirms extension. |
| src/ui.odin | The Detention prompt distinguishes a missing code, missing card, ready bus and finished bus. |
| src/c17_link.odin | A 0.1 millisecond tolerance prevents floating-point residue from extending the five-second countdown by a frame. |
| tests/playback.odin.in | Added both node overlap cases, five bus checks and timed recovery across four update rates. |
| docs/Release-review.md | Updated this guide and verification record. |

The first ZIP had the recovery mechanic, score, prompts and cover. The sections below describe the combined release. The last file table describes the earlier upgrade from the original clean ZIP.

## What to try

**Relay Service.** The screenshot showed Yellow selected at an exposed R3, with the lure printed over its status. At a sealed panel, press E and select the flathead screwdriver with the wheel or arrows. Confirm with E. Once exposed, select 1 Red and press F at the northeast panel. E checks the panel. L remains a separate distraction. Echo both calls and let the silent beat pass. The new red prompt, wrong-band message and offset lure label distinguish these actions.

**Containment.** The former E handler calibrated the currently selected object. The F handler skipped nodes altogether. The three number keys only changed the selected carrier. Neither a cooldown nor an A-first rule controlled calibration. At the south edge, E can select a door near B. A different object can also own E near the tank. The second screenshot shows the observation glass selected, so E there reads the clue.

F now selects the nearest unfinished active node, falling back to a linked node, within the existing 155-unit scanner reach, measured to its rectangle from the player centre. The in-world F label follows that same selection. E still uses the gold brackets and 118-unit reach. Q cycles E targets. A simultaneous F and E in Containment gives F priority. Use A west with 3 Yellow, B south with 2 Blue and C east with 1 Red in any order. Check the glass to unlock local colour hints, or use Assisted guidance. A wrong band or repeat retains progress. Look for LINKED, the counter and the archive release message. As before, a wrong frequency may attract pursuit.

**Other rooms.** In Reception use the fuse selector. Security and Archive readers identify the employee badge and brass key. At the router and bridge use E for the selected frequency. The Lab recording unlocks receiver hints. Use F for the Archive coating, Detention bus and final decryption. The notebook and existing item descriptions remain available. No changes to puzzle answers, room geometry, movement speed or difficulty profiles.

## Five hearts

The existing marks, movements and calls remain in place. Wave caps are maxima, not promises of how many marks will fit. The generator reserves an escape route.

| Plate | Pattern | Mark cap per pulse | Pulses | Hits | Reply length |
|---|---|---:|---:|---:|---:|
| 1 | Cluster | 8 | 1 | 2 | 3 |
| 2 | Cross | 11 | 2 | 3 | 4 |
| 3 | Sweep and discs | 14 | 2 | 3 | 5 |
| 4 | Pursuit | 17 | 3 | 3 | 6 |
| 5 | Lockdown | 20 | 4 | 3 | 7 |

Dodge the amber marks. When the mint ring appears, press Space to fire. The existing opening lasts 7 seconds on Story, 6 on Field and 5 on Night. Once the fall animation ends, a new five-second bar starts. Move within 92 units with a clear path and press E. The bar and shell turn amber with a bell during the last 1.5 seconds. Expiry plays a recovery cue and restarts pursuit with current hits cleared. Broken hearts stay broken. E starts the listening phase and ends the timer. R replays the call during the music puzzle.

## Music and presentation

After Hours is a new 48-second synthesized loop. A single stream runs across room changes. Its gain follows the music slider, drops for overlays, fades toward silence under special music, pause and listening, and rises more slowly when exploration resumes. Existing ambience, chase, music puzzle, boss and ending streams remain. The cover is a promotional montage, separate from the gameplay screenshots.

## Verification

Odin dev-2026-12 checked the source and compiled the optimized Linux x86-64 game and the regular playback test executable. The three validation scripts passed, including 12 rooms, 24 directed arrivals, 102 reachable interactions, 369 rover states and twelve distinct calls. All 55 WAV headers had nonempty frame counts.

The graphical test executable could not open an X display. For logic testing, a disposable copy supplied simulated key states, decoded textures on the CPU, used silent audio, read lamp state instead of screen pixels and skipped drawing and performance measurements. The distributed game and graphical tests do not include those substitutions.

Headless playback completed Story, Field and Night including five hearts and evacuation. Checks included inventory rejection and use, receiver replay, chase, hiding, retry, 144 ordered room crossings, 14,184 wave warnings, six node orders, repeated and wrong inputs, a pulse near the south door, recovery for all 15 plate/difficulty pairs at 30, 60, 120 and 144 Hz (60 cases), and exploration gain ducking and return. These are automated checks, not human playtest evidence.

Before presenting, check the prompts at projector size, listen through a full loop and a chase on speakers, test a late E and a missed knockdown, and run the full graphical suite with `python3 tools/run_qa.py` on a desktop with Odin installed. No Mac execution, subjective difficulty assessment, audible mix test or live rendering check was possible here. Record the pending gameplay trailer and verify existing asset rights before distribution.

The final audit reran the Linux source check, standard game build and all three validators. Full headless playback passed, including both overlapping scanner regions. A follow-up isolated run also passed the Detention prerequisites, wrong band, release and repeat tests alongside the node, recovery and score checks. The regular graphical runner compiled but stopped at its display check because X11 was unavailable. The automated results cannot establish how the mix sounds, how easily new players learn the controls or whether every human route through a wave is safe.

## Earlier upgrade files

| Path | Purpose |
|---|---|
| src/c17_link.odin | Recovery, HUD, fall pose, sound cues and onboarding |
| src/puzzles.odin | Node lookup, shared calibration and feedback |
| src/game.odin | Prevent double actions on simultaneous inputs |
| src/room_presentation.odin | Node, relay and receiver labels |
| src/field_atmosphere.odin | Move lure tags away from device labels |
| src/dispatch_display.odin | Guidance for R3 and the tank clue |
| src/field_notes.odin | Scanner and boss controls |
| src/ui.odin | Contextual prompts, item names and failure feedback |
| src/interaction_ui.odin | Item selector hints |
| src/resources.odin | Load and release the music stream |
| src/score.odin | Exploration fade and music settings |
| tests/playback.odin.in | Additional regression checks |
| README.md, docs/gdd.md, store/store.md | Controls and presentation information |
| ATTRIBUTION.md, docs/assets.csv | Music source and checksum |
| assets/after_hours.wav (new) | Exploration music |
| store/Blackout-Reveal.png (new) | 1920 × 1080 promotional slide |
| docs/Release-review.md (new) | This guide and test limitations |
