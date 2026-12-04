# Five Hearts • release notes and regression report

This addendum supersedes the previous encounter counts and benchmarks in the archived Last Call reports. The baseline was Signal-Runner-Blackout 3.zip. The distribution contains all 250 project files plus three additions. Sixteen existing files changed. No existing project path was removed. Source control internals, Finder metadata and Python cache files are excluded. Your original repository stays separate.

## Play and merge

Extract into a fresh folder. Open the directory containing src, data and assets. Run **odin check src** then **odin run src**. For the first demonstration select Story + Guided. The included executable targets Linux x86-64. The Mac launcher uses your installed Odin. The existing portable builder can create a Mac handoff on your own computer.

From the extracted directory preview with the command below. Close the game before applying. If the preview lists no conflicts, run the second line. Your exact baseline should list 19 paths. The utility saves replaced files in a sibling backup, leaves unrelated files alone and excludes telemetry. If a conflict appears, compare that file before changing the checkout.

    python3 tools/merge_into.py "$HOME/Developer/Signal-Runner-Blackout"
    python3 tools/merge_into.py "$HOME/Developer/Signal-Runner-Blackout" --apply

## What changed

The five volleys progress from cluster to cross, sweep, pursuit and lockdown. The phase caps are 3, 4, 5, 6 and 8 simultaneous marks. The last two phases issue two independently warned volleys. The second locks onto the new position. The outer edge stays visible while an inner ring fills. Reduced effects omits the moving ring and keeps the timing bar. Solid cover blocks the discharge. A direct lane check allows 0.32 seconds for reaction and 10 world units beyond the hazard, trimming secondary marks when necessary. Original difficulty windows remain, with an 0.08 second reduction for the second volley.

Once the copy falls, walk close and press E. Wait for Your Turn. Echo 131, 2231, 31232, 123321 and 3132213 in that order. The fourth rises and reflects with a double high note. The fifth answers a high-low-high figure with a repeated middle note and low-high finish. R replays while listening or answering. Misses wake only the current plate. A clean run needs 14 contacts across all five plates. The renewable refill remains available. After the fifth answer, confirm, return to the mirror and press E to send. The 30-second escape begins after the existing reveal.

## File ledger

| Files | Purpose |
| --- | --- |
| src/mirror_waves.odin (new) | Build, validate, display and time the same danger geometry used for collision. |
| src/annex_traces.odin (new) | Draw static stains, handprints, drag marks, worn metal, scratches, damp patches and fading tracks. No entities, RNG, textures or collision data added. |
| FIVE_HEARTS.md (new) | Current changelog and verification record. |
| src/c17_link.odin | Five calls and hearts, stage names, second volley, phase transitions, hit checks and final release. |
| src/case_leads.odin, src/puzzles.odin, src/ui.odin, src/field_notes.odin | Gate progress and prompts on all five answers, draw room traces, correct notebook count. |
| tests/playback.odin.in, tools/validate_incidents.py | Five-phase automation, failure and victory conditions, timing, floor sweep and 12 distinct musical phrases. |
| tools/merge_into.py, tools/merge_manifest.json | Recognize the source edition, ignore generated telemetry and supply updated hashes and text ancestors. |
| playable/linux-x86_64/Signal-Runner-Blackout | Optimized Linux rebuild. |
| DEVELOPER_COMPLETE_WALKTHROUGH.md, FULL_GAME_WALKTHROUGH.md | Stage-by-stage danger descriptions, music and recovery. |
| PROFESSOR_DEMO_GUIDE.md, PRESENTATION_QUICK_REFERENCE.pdf, PROGRESSION_MAP.md, DEMO_ASSESSMENT.md | Correct the presentation, route and heart counts. |

## Tested results

Linux x86-64, Odin nightly 2026-11, raylib automation, software graphics and virtual audio. The operator knows solutions. Timings below are simulated seconds.

| Difficulty | Encounter | Escape | Campaign |
| --- | ---: | ---: | ---: |
| Story | 89.41 | 16.15 | 325.34 |
| Field | 61.78 | 14.51 | 261.09 |
| Night | 60.78 | 14.51 | 267.68 |

Story includes intentional failure, replay and withdrawal. Relative to the previous recorded runs the full routes took 28.41, 21.54 and 36.59 seconds longer respectively. These are whole-session differences including route variation. Budget about half a minute extra for practiced play. First-time completion time remains unmeasured.

- Odin checked native and Darwin ARM64 source. Optimized Linux compilation succeeded. Full automated runs reached the reunion, credits and epilogue. Field and Night completed 41 leads. Story reached all twelve exhibits.
- Reviewed rendered captures of each heart. Original calls untouched. Twelve distinct station and boss calls passed validation. Replay, intentional wrong reply on heart two, preserved heart, withdrawal, empty refill, cover, hits, down-state waiting, E, checkpoint recovery and fresh reset passed. Later failures use the same logic but were not separately injected on every heart.
- Separately ran the arena sweep on all three difficulties. 8,274 sampled warnings, 1,394 with secondary marks removed, zero empty attacks. Each passed the same reachable-lane predicate used by the game. This samples legal positions rather than proving every possible movement.
- Level checks covered 12 rooms, 24 arrivals, 102 interaction approaches and 44 guard markers. Guard movement passed 144 room crossings plus three Cell 04 routes. Both Reception states rendered. The 369-state rover proof, station puzzles, witness choices, ordinary capture, emergency timeout and capture retry, audio-state assertions and retained escape cue passed.
- Sample of 240 update/draw frames measured 6.64 ms median and 15.07 ms at the 95th percentile. The virtual environment emitted socket warnings but completed the checks.
- Compared project paths and file bytes against the uploaded archive. All prior assets, data and telemetry retained. Tested ZIP extraction, preview, application and repeat application against a disposable baseline with deliberately different telemetry in source and target. Local readings remained intact and the merged code passed Odin checking.

## Limits and recommendations

No native Mac run, speaker audition, independent human playtest or exhaustive all-input guarantee. The artwork is intentionally restrained. Entrance and Security carry exit prints, Reception and Detention fading steps, Records, Lab and Maintenance localized pools, Bathroom damp tile, Storage scratches, Processing corrosion, Containment drag streaks and the mirror room a single old print. Check their visibility on the projector before increasing contrast. If blind testers repeatedly mistake the second pulse for the opening, give that pulse a distinct existing scanner tone before changing damage or speed. Keep the early calls fixed and collect time-to-first-dodge and failure counts by heart before further tightening Night.
