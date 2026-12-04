# Last Call • change ledger

**Baseline** — Signal Runner: Blackout, Last Transmission. This release preserves all 200 baseline file paths and all previous asset and level-data bytes. It contains 229 files. Files added under docs/last-call are playback evidence. The existing Mac launcher, hardware-specific builder, level files and original puzzles remain in place. Source, assets and the merge utility travel together.

## What changes for a player

- **Critical** — Voss follows legal floor routes through narrow lanes. The earlier displaced Security wall was already fixed in the supplied baseline. Do not reapply the old coordinate patch.
- **Critical** — A stagger becomes a visible, safe opportunity to walk up and press E. Permanent progress requires an echo. A mismatch wakes the copy without restoring a broken heart.
- **Critical** — The case receipt and original guard reveal precede a 30-second pursuit. R or Enter restores the escape, without replaying the investigation.
- **High** — The caller's voice, case motives, portraits, three discovery shots and paired taps connect the four investigations. The player must still approach and file each finding.
- **High** — A score follows pursuit, the copy, the timed return and the ending. A visible L fixture offers a deliberate escape tactic after sight is broken. Full controls remain available from pause.
- **Medium** — The bottom message box now shifts away from the officer. Emergency guidance stays visible, and the equivalent of the two volume controls is accessible without editing a configuration file.

## File-by-file changes

| Path | Status | Purpose |
| --- | --- | --- |
| `ATTRIBUTION.md` | Revised | Original music provenance and asset rebuild instructions. |
| `CHANGELOG.md` | Revised | Current change rationale and complete path ledger. |
| `DEMO_ASSESSMENT.md` | Revised | Blind-play risks, all 12 rooms, grading estimate and rehearsal budget. |
| `DEVELOPER_COMPLETE_WALKTHROUGH.md` | Revised | Spoiler route, exact inputs, collectible and recovery procedures. |
| `FULL_GAME_WALKTHROUGH.md` | Revised | Updated fast and optional routes with the new mirror and return. |
| `GAME_DESIGN_DOCUMENT.md` | Revised | Revised encounter and act structure. |
| `NARRATIVE_DESIGN.md` | Revised | Reconcile the copy, guard, paired handset and final recording. |
| `PRESENTATION_QUICK_REFERENCE.pdf` | Revised | Single-page presenter card including both rover legs and every required echo. |
| `PROFESSOR_DEMO_GUIDE.md` | Revised | Rehearsal flow and controls for the encounter and timed escape. |
| `PROGRESSION_MAP.md` | Revised | Updated prerequisites and failure recovery table. |
| `QA_TEST_REPORT.md` | Revised | Current checks, measurements, scope and reproduction instructions. |
| `README.md` | Revised | Launch, settings, release preview and safe installation. |
| `assets/lastcall_arc.wav` | Added | Original synthesized audio for Mateo discovery. |
| `assets/lastcall_bell.wav` | Added | Original synthesized audio for Evan discovery. |
| `assets/lastcall_credits.wav` | Added | Original synthesized audio for credits melody. |
| `assets/lastcall_dawn.wav` | Added | Original synthesized audio for reunion. |
| `assets/lastcall_dispatch.wav` | Added | Original synthesized audio for opening motif. |
| `assets/lastcall_flight.wav` | Added | Original synthesized audio for 160 BPM escape loop. |
| `assets/lastcall_hunt.wav` | Added | Original synthesized audio for guard chase. |
| `assets/lastcall_impact.wav` | Added | Original synthesized audio for confirmed contact. |
| `assets/lastcall_lift.wav` | Added | Original synthesized audio for Leah and transmission. |
| `assets/lastcall_mirror.wav` | Added | Original synthesized audio for boss loop. |
| `assets/lastcall_residue.wav` | Added | Original synthesized audio for unsettled scenes and epilogue. |
| `assets/lastcall_rupture.wav` | Added | Original synthesized audio for transformation and failure. |
| `assets/lastcall_shutter.wav` | Added | Original synthesized audio for Lena discovery. |
| `assets/lastcall_tick.wav` | Added | Original synthesized audio for countdown pulse. |
| `docs/last-call/evacuation.png` | Added | In-game capture from automated playback. |
| `docs/last-call/fallen.png` | Added | In-game capture from automated playback. |
| `docs/last-call/playback.log` | Added | Final playback output. |
| `docs/last-call/scene-1-0.png` | Added | In-game capture from automated playback. |
| `docs/last-call/scene-2-1.png` | Added | In-game capture from automated playback. |
| `docs/last-call/scene-3-1.png` | Added | In-game capture from automated playback. |
| `docs/last-call/surface.png` | Added | In-game capture from automated playback. |
| `docs/last-call/timeout.png` | Added | In-game capture from automated playback. |
| `docs/last-call/transmission-attack2.png` | Added | In-game capture from automated playback. |
| `docs/last-call/transmission-settings.png` | Added | In-game capture from automated playback. |
| `docs/last-call/witness.png` | Added | In-game capture from automated playback. |
| `playable/linux-x86_64/Signal-Runner-Blackout` | Revised | Rebuilt optimized Linux x86-64 executable from shipping source. |
| `src/ai.odin` | Revised | Shared 24 × 30 guard collision, movement sweep, door delays, handset pursuit and fair spawn separation. |
| `src/annex_art.odin` | Revised | Render the shell pose and anchor the roaming sprite closer to its collision footprint. |
| `src/balance.odin` | Revised | Difficulty-specific detection and reaction. Existing external tuning still supplies the base values. |
| `src/c17_link.odin` | Revised | Separate temporary hit progress from earned hearts, impact feedback, stagger, stable down phase, E range and sight checks, wrong-note recovery and encounter HUD. |
| `src/case_leads.odin` | Revised | Tell the player how to approach and activate the downed copy. |
| `src/case_story.odin` | Revised | Connect the doubled voice, Voss, personal evidence, rescue and epilogue. Use the shared caption renderer. |
| `src/dispatch_display.odin` | Revised | Explain the purpose of each lead. Retain emergency guidance under threat. |
| `src/dispatch_guidance.odin` | Revised | Six act labels and escape route override independent of ordinary marker preference. |
| `src/field_atmosphere.odin` | Revised | Scale positional sounds, extend blue trace, draw directional dots and simulate fixture lure range and nine-second recharge. |
| `src/field_desk.odin` | Revised | Integrate paused discoveries and music/effect adjustment into existing modal controls. |
| `src/field_notes.odin` | Revised | Correct the mirror reminder to include the close E step. |
| `src/field_radio.odin` | Revised | Display sound settings, L shortcut and scale paired taps with effects volume. |
| `src/game.odin` | Revised | Coordinate scenes, input, interaction priority, room transitions, retry, chase and camera rendering. |
| `src/incident_field.odin` | Revised | Leah answers, dialogue handoff and connected emergency pursuit. |
| `src/interviews.odin` | Added | Two portraits, selected speaker, larger caption layout, highlighted evidence terms and live choices. |
| `src/last_call.odin` | Added | First safe discoveries, investigation receipt, guard reveal, active countdown, warning phases and independent retry. |
| `src/main.odin` | Revised | Remove duplicate per-frame stream updates. The mixer has sole foreground ownership. |
| `src/navigation.odin` | Revised | Expanded obstacle corners, shortest visible routes and stricter arrival tolerance for tight turns. |
| `src/puzzles.odin` | Revised | Start the receipt at transmission. Limit escape targets to passage and terminal actions. Finish the run at the call box. |
| `src/resources.odin` | Revised | Load and unload all new streams and effects once. Retire previous chase stream ownership. |
| `src/room_presentation.odin` | Revised | Amber to red fixture transition and intensified last-ten-second warning. |
| `src/score.odin` | Added | Foreground state selection, musical puzzle ducking, chase continuity, search fade, pause and mixer controls. |
| `src/ui.odin` | Revised | Use task-specific headers and footers. Move message cards above the officer when near the bottom. Keep the north door clear. |
| `tests/playback.odin.in` | Revised | Exercise the new gestures, wrong-note recovery, site shots, countdown retries, music states, room paths and audio controls. |
| `tools/compose_last_call.py` | Added | Reproducible synthesis for eight cues and six effects. NumPy is optional for asset authors. |
| `tools/merge_into.py` | Revised | Recognize Last Transmission as a three-way merge ancestor. Preserve preview, backup and conflict handling. |
| `tools/merge_manifest.json` | Revised | Regenerated per-file hashes and compressed text ancestry for six editions. |
| `tools/validate_levels.py` | Revised | Match the revised actor clearance in offline checks. |
