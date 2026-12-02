# Release changes

## Dispatch edition | Changes from the Resonance ZIP

**Navigation and presentation.** The actual case flags now drive a compact task bar, people count, walkable chevrons, a destination diamond, map labels and new lead receipts. Paths target usable approach positions and re-evaluate on a room transition, gate change, solved lead or player detour. A stable-turn check fixes back-and-forth directions beside Reception’s counter. Searching the desk for both credentials on the first visit saves a later search. Guidance and difficulty can be changed independently.

**Scanner, atmosphere and story.** A matching channel can detect an unresolved lead before interaction distance. The HUD gives return strength and direction. Field pulses retain their ordinary noise and danger. Dried marks at four documented incident sites stay beneath the furniture. Room fixtures and heavy footsteps have stereo pan and distance gain. Safe reading and the musical reader have quieter mixes. The opening introduces the two kinds of navigation cue. The revelation explains the need to transmit before the purge and still escape.

**File ledger.** Paths and statuses below compare this release with the preceding Resonance ZIP. Every preceding file is included.

| File | Status | Purpose |
| --- | --- | --- |
| `src/dispatch_guidance.odin` | Added | Maps every case lead to its physical target, caches walkable approaches and issues one-time filed/checkpoint receipts. |
| `src/dispatch_display.odin` | Added | Task bar, progress, geometric markers, Assisted interaction labels and receipt rendering. |
| `src/field_atmosphere.odin` | Added | Carrier sensing and bearing, authored floor traces, room acoustics, stereo positioning and hearing alternative. |
| `src/case_leads.odin` | Updated | Picks up the brass-key lead in the first desk visit and searches through currently open door edges. |
| `src/game.odin` | Updated | Integrates the route/receiver updates, G controls and room-scoped audio resets with the existing game loop. |
| `src/field_desk.odin` | Updated | Gate-aware facility map and next exit, pause controls and guidance selection. |
| `src/ui.odin` | Updated | Draws the floor decals, target cues, status strip and minimap marker, reserves separate regions for E/Q and receipts, preserves the gold target. |
| `src/annex_art.odin` | Updated | Shows the independent guidance choice on the title screen. |
| `src/hints.odin` | Updated | Assisted timers, Immersive silence and removal of stale on-screen nudges when the lead changes. |
| `src/case_story.odin` | Updated | Brief onboarding and mirror/escape context in existing scenes. |
| `src/puzzles.odin` | Updated | Acknowledges an actual distant return, introduces receiver strength at the bench and signals a changed checkpoint. |
| `src/resources.odin` | Updated | Owns five new samples, isolates the spatial metal alias and controls quiet areas and reader audio. |
| `src/ai.odin` | Updated | Uses room-relative positioning for the existing Stalker footstep. Movement, detection and pathfinding rules are inherited. |
| `assets/field_drip.wav`, `assets/field_vent.wav`, `assets/field_contactor.wav` | Added | Three short original positional fixtures. |
| `assets/dispatch_filed.wav`, `assets/dispatch_checkpoint.wav` | Added | Distinguishable filing and recovery-point receipts. |
| `tools/make_dispatch_audio.py` | Added | Deterministically reproduces all five PCM assets with Python’s standard library. |
| `tests/playback.odin.in` | Updated | Full Night campaign, all indexed evidence, route-following keyboard operator, modal/mode/echo assertions, simulated time and screenshot captures. |
| `tools/merge_into.py`, `tools/merge_manifest.json` | Updated | Recognizes all three baseline editions, supports independent edits and verifies shipped content by hash. |
| `playable/linux-x86_64/Signal-Runner-Blackout`, `play-linux.sh`, `Play-on-Mac.command` | Added | Standalone Linux executable and launcher, plus a macOS source launcher for an installed Odin toolchain. |
| `tools/build_portable.py` | Added | Builds a compiler-free player handoff on the host Mac or Linux machine. Publishes a new ZIP with executable permissions, assets, data and opening instructions. |
| `DEVELOPER_COMPLETE_WALKTHROUGH.md`, `PRESENTATION_QUICK_REFERENCE.pdf` | Added | Full two-route developer guide and printable one-page presentation reference. |
| `DEMO_ASSESSMENT.md` | Added | Criterion-by-criterion scores, risks, room pacing, six profiles and release/future decisions. |
| `README.md`, `PROGRESSION_MAP.md` | Updated | Install, merge, mode controls, route and dependency documentation. |
| `GAME_DESIGN_DOCUMENT.md`, `NARRATIVE_DESIGN.md` | Updated | Design rationale, evidence relationships and environmental placement. |
| `PROFESSOR_DEMO_GUIDE.md`, `FULL_GAME_WALKTHROUGH.md` | Updated | Current presentation links and route references alongside the previous detailed guidance. |
| `QA_TEST_REPORT.md`, `CHANGELOG.md`, `ATTRIBUTION.md` | Updated | Current results with limitations, this file ledger and original audio/graphic attribution. |
| `docs/screenshots/dispatch-reception.jpg`, `dispatch-receiver.jpg`, `dispatch-bathroom.jpg`, `dispatch-facility-map.jpg`, `dispatch-pursuit.jpg`, `dispatch-reader.jpg`, `dispatch-surface.jpg` | Added | Seven full-resolution gameplay captures from the new build. All seven live in docs/screenshots. |

## Resonance edition | Prior release

## Archive relay and facility art • December 2026

| Files | What changed and why |
| --- | --- |
| `data/levels/archive.json`, `data/levels/bathroom.json` | Split the Archive’s north wall at one doorway and added a return arrival. Authored the bathroom, mirror cabinet, stalls, sinks, optional porter note and safe floor space. Other existing level JSON files match the preceding demo. |
| `src/carrier_lock.odin` | Interactive M-04 reader, original three-stage call and response, two staves, three pitch shapes, keyboard isolation, repeat, current-round retry and permanent release for the case. |
| `src/items.odin`, `src/puzzles.odin`, `src/interaction_ui.odin` | Added the distinctive bathroom badge and return slip. Named the Reception drawer item more precisely. Selecting a credential drives the correct reader and the gold E prompt names the action. The Cell 04 effects still authorize the Detention staff entrance. |
| `src/case_leads.odin`, `src/field_desk.odin` | Two actionable new leads, a shared authorization check on both Maintenance approaches, an extra physical credential on the Detention side, room-aware routes, and a map node for the Bathroom. |
| `src/game.odin`, `src/states.odin`, `src/data.odin`, `src/balance.odin`, `src/ui.odin` | Added the twelfth room to loading, progression, HUD and telemetry. The modal freezes the world and resumes play after exit. A new case clears the record. Room-specific messages and pulse effects clear on crossing a door. |
| `src/room_presentation.odin`, `src/annex_art.odin`, `src/environment.odin`, `src/facility_art.odin` | Live status hardware, visible door reader and retracted hatch, bounded lighting, walk sprites and readable in-world keys, paper, tool and evidence bag. The activated bridge, scan clues, officer, civilians and Stalker remain interactive above the architectural layer. |
| `src/resources.odin`, `assets/annex_rooms.png`, `assets/officer_walk.png`, `assets/relay_operator.png` | Load the architectural sheet, four-direction officer and illustrated M-04 operator once. The two Reception paintings use the same footprint, so the powered transition leaves positions intact. |
| `tools/bake_annex_rooms.py`, `tools/art/fixture_masters.png` | Editable lighting and fixture placement baked against the JSON. The game uses the shipped atlas directly. |
| `tools/make_carrier_audio.py`, `assets/relay_note_{a,b,c}.wav`, `assets/relay_accept.wav`, `assets/relay_mismatch.wav` | Synthesized low, middle and high pitches, paired confirmation and refusal. The new pitches also sound with the existing field scanner pulse. |
| `tests/playback.odin.in`, `tools/validate_levels.py` | Two campaign orders, visible-light cue reading, error, replay, escape, progress retention, blocked alternate entrance, GUI focus, all 12 rooms and both Reception power states. |
| `tools/merge_into.py`, `tools/merge_manifest.json` | Support the preceding demo and originally uploaded project, including projects with independent text edits. Preflight checks finish before writing, and the utility backs up original bytes. |
| `README.md`, `PROGRESSION_MAP.md`, `FULL_GAME_WALKTHROUGH.md`, `PROFESSOR_DEMO_GUIDE.md` | Current install, controls, badge distinction, spoiler route and recording instructions. |
| `GAME_DESIGN_DOCUMENT.md`, `NARRATIVE_DESIGN.md`, `QA_TEST_REPORT.md`, `CHANGELOG.md`, `ATTRIBUTION.md`, `docs/screenshots/` | Design findings and evidence, scope of verification, asset credits and four captures from gameplay. |

## Prior release • The dispatch case


The 11-room Odin game now has a playable three-act investigation. Four physical encounters, a live door checklist, an optional layered guide and an emergency escape connect its existing systems. Both the source of each new asset and a reproducible input-playback suite ship with the game.

| Files | Change and reason |
| --- | --- |
| src/case_story.odin | Dispatch, first contact, revelation, homecoming, credits and post-credits scenes. Defines four unique portraits/sites, voices, recoverable credentials and confirmed fates. |
| src/case_leads.odin | 38 state-derived leads, door requirements, prerequisites, named objects, clue tiers and routes. A Lab-first Detention refusal keeps the Archive lead in focus until the code is secured. |
| src/field_desk.odin | Pause, facility connections, inspected room notes, live lock readout, evidence pagination, interview panel and manual hint pages. |
| src/game.odin | Unified modal pause, preserved case state across checkpoint retries, keyboard routing, real escape transitions and safe scene entry. |
| src/puzzles.odin | Commissioning bench, physical interviews, state-derived doors, three original exhibits plus four mandatory character items at the mirror, deliberate surface completion and witnessed hiding. |
| src/items.odin and src/interaction_ui.odin | Four permanent rewards, item ownership checks, fitted icon grid and readable multi-line item descriptions. |
| src/hints.odin and src/ui.odin | Timed nudges and HUD share the active lead. Clear E/F prompts, new title flow, game-over retry, map and guide shortcuts. The original target brackets and Q cycling continue to work. |
| src/navigation.odin and src/ai.odin | Swept footprint clearance, cached walkability, grid search, correct corner arrival, safe spawn selection, audible movement, local search probes and delayed doorway pursuit. |
| src/data.odin and src/entities.odin | Added data-driven person sites and carrier training bench using the existing JSON parser and entity representation. |
| src/balance.odin | Story, Field and Night shift modify Stalker movement on top of the existing room and CP5 balance profiles. |
| src/facility_art.odin and src/annex_art.odin | Material pass per interior, readable solid furniture footprints, new equipment details, four encounter sprites, a guard-shaped Stalker with distinct animation speed/states, emergency route markings and locker presentation. |
| src/text_ui.odin and src/resources.odin | Shared readable body font, generated textures, channel tones, footsteps, door sound, coda and context-sensitive audio mix. Boot and shutdown own resource lifetime. |
| src/main.odin | Explicit Esc handling, frame-time clamp and sound mix update in the normal resizable-window entry point. |
| data/levels/reception.json and security.json | West carrier bench, clear entry marker, corrected open floor below the Security desk, solid central router and corrected patrol markers. |
| data/levels/archive.json, laboratory.json, detention.json and maintenance.json | Authored physical locations of Lena, Evan, Leah and Mateo. Corrected an Archive entry marker. |
| data/levels/processing.json | Repositioned a Stalker patrol marker outside a solid waste-processing machine. |
| assets/case_cast.png, case_reel.png, annex_fixtures.png and annex_materials.png | Animated cast atlas, ten cinematic plates, eleven equipment illustrations and room material atlas. |
| assets/DejaVuSans.ttf and assets/licenses/DejaVu-font.txt | Body text face for reading, with its accompanying license. |
| assets/annex_tone.wav, rain_line.wav, boot.wav, heavy_step.wav, locker_beat.wav, relay_door.wav, case_coda.wav, radio_tick.wav, evidence_click.wav and carrier_red/blue/yellow.wav | Original synthesized release sound. The two external commercial samples are absent from this package. |
| tools/make_release_art.py and tools/make_release_audio.py | Editable, repeatable asset generation. Generated assets ship ready to use. |
| tools/validate_levels.py, tools/run_qa.py and tests/playback.odin.in | Physical reachability and reciprocal doors; two keyboard-driven full campaigns; focused AI, checkpoint, input, timing and render checks. |
| tools/merge_into.py and tools/merge_manifest.json | Branch-independent preview, backup and update of an existing checkout, with three-way text merges where an uploaded baseline is available in Git. |
| Root README, game design, narrative design, progression map, walkthrough, professor guide, QA report and attribution | Installation, course history, gameplay route and test evidence for this release. |
| docs/history/ | Original README, original attribution and four earlier checkpoint map configurations. The single active src directory builds the game. |

Historical playtest observations and timing CSVs in the uploaded project have been preserved separately from the new release tests. The QA runner writes telemetry only in its temporary working directory.

---

# Changelog

## 2026-11-23 — UI Readability / HUD / Environmental Cohesion Pass

### Fixed

- Added reusable width-aware text wrapping for long notes, drawer/search descriptions, inventory/item-use details, objectives, hints, and custom dialogue.
- Moved Current Objective / Next Step and Facility Map into a dedicated non-playfield top HUD band so they no longer hide room corners or the player.
- Adjusted mouse hit-testing for search/inventory/item-use menus after the gameplay viewport was shifted below the new HUD band.

### Improved

- Preserved the original 1100×640 world coordinate space rather than stretching/cropping levels.
- Added room-specific visual-only environmental storytelling to every major facility room while preserving movement lanes, puzzle targets, doors, and collisions.
- Security drawer text from the router instructions/handover card now wraps inside the right-side investigation panel.

### Added

- `src/text_ui.odin` shared UI text/viewport helper.
- `docs/UI_ENVIRONMENT_POLISH.md` implementation breakdown and room-by-room art rationale.
- Additional regression checks for wrapped text, HUD separation, mouse alignment, and corner visibility.

## 2026-11-20 — Investigation / Reliability Quality Pass

### Fixed

- Reworked E-interaction distance to use the nearest point on an object's bounds rather than requiring proximity to one entity coordinate.
- Added deterministic nearest-target selection and `Q` cycling for overlapping interactables.
- Prevented consumed one-time Reception fuse from reappearing after installation.
- Reworked player collision to a lower-body collider with wall sliding, diagonal normalization and small-overlap recovery.
- Walking animation now reflects actual displacement rather than requested input.
- Added lower-body Clay Stalker navigation collision, wall sliding and overlap recovery.

### Improved

- Security scanner procedure is discoverable inside the security desk; sequence clue remains a separate investigation discovery.
- Scanner input feedback and progressive hints now track the player's actual Security puzzle step.
- Clay Stalker gains explicit SUSPICIOUS and INVESTIGATE phases and fairer last-known-position / cross-room behaviour.
- Major rooms receive additional room-specific procedural pixel-art detail and meaningful inspectable props.
- Investigation Log gains structured evidence support and four missing-person case corroboration.

### Added

- Data-driven environmental inspectables throughout major rooms.
- Optional Hazardous Waste Processing chamber off Maintenance.
- BLUE → YELLOW scanner bridge puzzle over conductive runoff.
- Optional Relay 3 incident report confirming Mateo Ruiz's fate.
- `F8` collision/interaction diagnostics.
- New original synthesized `assets/plumbing.wav` and `assets/monitor_flicker.wav` effects.
- Quality-pass implementation and regression-test documentation.

### CP5 preservation

- BEFORE / AFTER / ACTIVE profiles retained.
- `monster_investigate_seconds` externalized with the same value in preserved BEFORE/AFTER profiles.
- Waste Processing uses the existing Rising Danger stage.
- Telemetry now includes Processing room time.

## 2026-11-23 — Architectural Layout & Responsive Window Pass

### UI / window
- Added a fixed virtual canvas rendered through a Raylib render texture.
- Physical window now sizes itself from the current monitor with conservative desktop margins.
- Enabled safe window resizing with aspect-ratio-preserving letterboxing.
- Added a dedicated bottom controls strip outside the gameplay viewport.
- Preserved the dedicated top objective/map HUD outside the gameplay viewport.
- Updated mouse-coordinate conversion so modal UI remains accurate after scaling/resizing.
- Kept the original 1100×640 gameplay coordinate system unchanged.

### Environment
- Re-zoned Reception into a west waiting bay, central processing counter and east records/emergency-services area.
- Reorganized Security into camera, operator, router and access zones; removed loose desk clutter from the hiding/access side.
- Moved Archive record boxes to perimeter storage positions and preserved the central reading/index lane.
- Rebalanced Laboratory support equipment around medical/research work zones.
- Consolidated Maintenance tools/spares into a dedicated work bay and kept the Relay 3 aisle open.
- Moved Storage personal-property dressing beside the property intake zone instead of the main shelving aisle.
- Reviewed Processing, Containment, Final Investigation and Entrance groupings; retained functional clustering where it supported room purpose.

### Preservation
- No level JSON, puzzle solution, objective condition, item progression, AI state, CP5 tuning value or collision rectangle was intentionally changed by this pass.

## Scanner HUD visibility fix
- Moved the surface RED signal toggle and underground RED/BLUE/YELLOW frequency selectors into the persistent top HUD center column.
- Added always-visible F pulse guidance and compact Security sequence / facility-link status beside the selectors.
- Removed dependency on the old gameplay-bottom scanner strip, preventing signal controls from disappearing below short desktop/window layouts.
