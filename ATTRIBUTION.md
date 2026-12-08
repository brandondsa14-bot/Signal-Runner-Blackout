# Signal Runner: Blackout — Attribution and AI Disclosure

**Developer:** Brandon D'sa  
**Course:** CSCI 4160U — Game Development, Ontario Tech University  
**Semester:** Fall 2026  
**Last reviewed:** December 7, 2026

## 1. Project overview and scope

*Signal Runner: Blackout* is a student-developed 2D investigative survival-horror game built in Odin and raylib. This document records the AI assistance, asset origins, third-party credits and outstanding permission checks associated with its development and final submission. AI was a substantial part of development, especially after Checkpoint 4; this document does not claim that all implementation, writing or art was produced unaided.

**Audit scope:** The media inventory was checked against `Current-Developer-Project.zip`, `Signal-Runner-Final-Update.zip` and the other available late-build archives. Their `assets/` inventories have identical SHA-256 hashes. All 69 files in the current asset directory match the entries and hashes in the existing asset inventory. This includes 12 PNG images, 55 WAV files, one TTF and one licence notice. The seven store media files (cover, five gameplay screenshots and trailer) are also addressed below. This review does not establish the contents of later unprovided local changes, Git history or published releases.

**Evidence:** Previous checkpoint attribution, the earlier root attribution, the per-file asset inventory, the source/resource loader, level JSON files, development conversations, the revised postmortem and store disclosure. Historical credits identify several generator scripts that are not included in the inspected late-build archives; their descriptions are preserved as recorded provenance, not represented as independently reproduced results.

### Contents

- [AI usage and development assistance](#2-ai-usage-and-development-assistance)
- [Development checkpoints](#3-ai-contributions-across-development-checkpoints)
- [Visual assets and environments](#4-visual-assets-and-environments)
- [Sound effects and music](#5-sound-effects-and-music)
- [Fonts and typography](#6-fonts-and-typography)
- [Original, AI-generated and promotional materials](#7-original-ai-generated-and-promotional-materials)
- [External libraries and development tools](#8-external-libraries-and-development-tools)
- [Copyright and licensing](#9-copyright-and-licensing)
- [Outstanding verification](#10-outstanding-attribution-and-licence-verification)
- [Acknowledgements](#11-acknowledgements)

## 2. AI usage and development assistance

### Assistants used

| Assistant / provider | How I used it |
| --- | --- |
| [ChatGPT — OpenAI](https://chatgpt.com/) | Brainstorming, technical explanations, project planning, source review, Odin/raylib implementation and debugging, design feedback, narrative and dialogue, QA, documentation and submission preparation. |
| [OpenAI Codex](https://openai.com/codex/) | Substantial code generation, editing and integration; later development and repeated revisions to gameplay, environments, UI, enemy behaviour, puzzles and the boss. My development notes refer to Sol 6.1 High and GPT-6.2 Astra High configurations. These are the labels I recorded during development, not independently verified model identifiers or a complete per-session model log. |
| OpenAI image generation through ChatGPT | Project-specific visual concepts and artwork, officer and industrial fixture masters, illustration and promotional cover assistance. Some outputs were normalized, cropped or incorporated into sprite sheets through AI-assisted code. |

These are the assistants identifiable in my available development records. I do not credit an unrecorded assistant or claim that every generated line can be attributed to an exact model version.

### Specific contributions

| Development area | AI-generated / AI-assisted work | My involvement and decisions |
| --- | --- | --- |
| Core gameplay and architecture | Generated and revised Odin code for movement, collisions, state handling, room transitions, shared resources, inventory, object interaction and checkpoints. Helped organize update/render separation and data-driven design. | Set the investigation and scanner concept, specified behaviour, reviewed changes and ran the game on my Mac. |
| Scanner and puzzles | Assisted implementation of red/blue/yellow frequencies, barriers, hidden evidence, receiver calibration, access gates, rover controls and musical call-and-response sequences. | Moved away from repetitive scanner spamming after feedback. Chose to expand the mechanic into exploration, evidence and musical puzzles inspired by Ocarina of Time. |
| Enemy AI | Helped implement and refine the eight-state Stalker FSM, detection, noise response, waypoint steering, hiding, cross-room pursuit, distractions and capture/respawn behaviour. | Wanted a threatening enemy whose behaviour could be learned, with escape through breaking line of sight and using the environment rather than simply outrunning it. |
| Final boss and ending | Generated/revised boss combat, five-heart progression, danger-circle placement, shooting and reload feedback, vulnerability, timed recovery, musical replies and the evacuation sequence. | Specified the intended difficulty and pattern-learning experience, requested overlapping and varied attacks, clearer shooting instructions and a limited interaction window. |
| Player guidance and onboarding | Helped trace stale objectives and missing prerequisites; revised contextual hints, objectives, navigation aids, optional objective marker, notebook and interaction prompts. | Reported confusing progression during playtesting; requested clearer instructions while preserving investigative exploration. |
| Balancing and testing | Assisted external JSON tuning, difficulty profiles, telemetry, geometry and progression validators, automated playback and test scripts. | Used feedback from external playtesters to identify difficulty and repetition concerns; made requests for changes and tested gameplay. Automated checks are distinct from human playtests; a fully matched before/after human retest is not established. |
| Environmental design | AI-assisted programmer art, image-generation masters, atlas preparation, lighting, layout review, furniture, signage and visual layering. | Established distinct room identities, supplied screenshots and reference images, directed the late visual redesign and requested repeated refinements to match my intended style. |
| UI and player feedback | Generated and refined HUD layout, scanner controls, minimap, inventory, dialogue, objective panel, text wrapping, targeting brackets and visual feedback. | Reported overlapping text, excessive HUD space and confusing interactions. Reviewed visual results and requested corrections rather than accepting the first implementation. |
| Audio and horror effects | Assisted procedural audio synthesis, resource integration, ambience, pursuit and capture effects, music transitions and reduced-horror settings. | Directed the intended indie-horror atmosphere, especially the Stalker jumpscare and suspense for headphone users. |
| Narrative and presentation | Assisted writing dialogue, evidence descriptions, cinematic captions, story connections, documentation and presentation material. | Developed the missing-person premise and reimagined the game around a police investigation, selected inspirations and directed the final narrative experience. |
| Debugging and release | Reviewed source and screenshots, investigated invisible walls, inconsistent prompts, overlapping objects, compilation and Git workflow; helped produce patches, tests, release guidance and submission material. | Provided bug reports, screenshots, terminal output, feedback and revision requests; reviewed and ran downloaded builds. |
| Documentation and promotional media | Drafted/revised the GDD, README, technical walkthroughs, architecture diagram, playtest documentation, postmortem, attribution, store page, slide material and trailer editing. | Supplied my own reflections, presentation points, actual gameplay footage and screenshots, and reviewed the material. The postmortem was AI-assisted in organization and wording, not written unaided. |

Relevant implementation areas include `src/game.odin`, `src/puzzles.odin`, `src/ai.odin`, `src/states.odin`, `src/navigation.odin`, `src/carrier_lock.odin`, `src/c17_link.odin`, `src/mirror_waves.odin`, `src/case_leads.odin`, `src/dispatch_display.odin`, `src/dispatch_guidance.odin`, `src/hints.odin`, `src/facility_art.odin`, `src/annex_art.odin`, `src/room_presentation.odin`, `src/ui.odin`, `src/resources.odin`, `src/score.odin`, `src/balance.odin`, `src/telemetry.odin` and `data/levels/`.

My creative direction, constraints and evaluation were not the same as manually implementing every feature. AI produced substantial portions of the working code and media pipeline. I supplied requirements, checked the results, requested revisions and made design choices. I remain responsible for understanding and demonstrating the submitted work and for ensuring the assets can be used lawfully.

## 3. AI contributions across development checkpoints

| Stage | Recorded AI contributions and development decisions |
| --- | --- |
| CP1 — Concept and planning | GDD drafting and scope organization. I initially envisioned a Mission: Impossible-style 2D scanner maze, with missing people, lasers and hidden items. Early level design used LDtk. |
| CP2 — Core systems | Entity and state architecture, input, movement, interaction and update/render separation; implementation guidance and Odin troubleshooting. |
| CP3 — Data and resources | Shared resource loading and cleanup, external level/tuning data, item and gameplay integration, checkpoint documentation and debugging. |
| CP4 — Enemy behaviour and redesign | FSM design, steering and authored navigation markers, pursuit behaviour and movement justification; the investigation structure and survival systems expanded. I recognized that the initial scanner-heavy game lacked meaningful progression and story. |
| CP5 — Balance and visual iteration | AI-assisted tuning profiles and telemetry, playtest analysis, environment art and lighting, readability, inventory and progressive hints. I directed the shift toward more detailed room identities. |
| CP6 and final submission — Expanded investigation and polish | Heavy AI assistance with puzzle dependencies, musical sequences, rover, narrative, boss combat and recovery, objective tracking, UI and effects, collision fixes, validation, asset generation, documentation, promotional art and trailer. I repeatedly specified changes and tested the result against the experience I wanted. |

This timeline summarizes documented contributions; later features evolved across several iterations and are not assigned to exact checkpoint commits where the available history does not support that precision.

## 4. Visual assets and environments

### 4.1 How the environments were created

I used LDtk in early development to plan levels while focusing on game functionality. The final rooms are not identified in the project records as a downloaded commercial tileset. They combine AI-assisted project-specific artwork, generated pixel geometry and seeded material patterns, baked architectural backgrounds, raylib drawing primitives, and authored level data. The final environment redesign was heavily AI-assisted.

- `data/levels/` defines room geometry, doors, collisions, objects and navigation points.
- `src/facility_art.odin`, `src/annex_art.odin` and `src/room_presentation.odin` draw room-specific details, materials, architectural backgrounds and live lighting.
- `assets/annex_rooms.png` is the baked architecture atlas used for the twelve rooms, including the Cemetery and underground facility. The inventory records `bake_annex_rooms.py` as its generator.
- `assets/annex_materials.png` and `assets/annex_fixtures.png` supply material patterns and fixtures. The existing attribution also records OpenAI-generated industrial fixture masters; the exact mapping from master images to final atlas pixels is not fully documented.

The same art/code pipeline supports the Cemetery Visitor Gate, Underground Reception, Security Control, Records Archive, Staff Bathroom, Supply Storage, Medical Laboratory, Detention Block, Maintenance, Hazardous Waste Processing, Containment Wing and Final Investigation. No separately shipped LDtk tileset, commercial room background, weapon pack or downloaded icon pack was identified in the inspected assets. This is an inventory observation, not proof that every input used during development was original.

### 4.2 Shipped image inventory (12 PNGs)

**P** = project-specific origin recorded in development credits; not independently verified as exclusively original. No separate public asset licence is established. Confirm provenance and any applicable input rights before redistribution. **A** = OpenAI-generated or AI-modified project artwork, subject to the applicable [OpenAI terms](https://openai.com/policies/terms-of-use/) and third-party input rights; no independent copyright guarantee. These labels do not constitute a licence grant.

| Asset / pack | File location | Creator / provider | Original source / evidence | Licence / status | Modifications or usage |
| --- | --- | --- | --- | --- | --- |
| Officer sprite | `assets/player_police.png` | Project / OpenAI assistance | Historical checkpoint attribution | P / A | Early player sprite; retained as fallback; procedural walk motion in earlier build. |
| Officer portrait | `assets/player_portrait.png` | Project / OpenAI assistance | Historical checkpoint attribution | P / A | Officer dialogue portrait. |
| Clay Stalker close-up | `assets/monster_jumpscare.png` | Project / OpenAI assistance | Historical checkpoint attribution | P / A | Capture/jumpscare image; not the small roaming sprite. |
| Four-direction officer | `assets/officer_walk.png` | OpenAI image generation / project | Previous root attribution: officer sprite-sheet master | A | Normalized/cropped animation sheet used for movement. |
| Receiver illustration | `assets/relay_operator.png` | OpenAI image generation / project | Previous root attribution: officer at M-04 receiver | A | Illustration used in the musical-reader UI. |
| Cast / portraits | `assets/case_cast.png` | Project / AI-assisted generator | Historical `tools/make_release_art.py` | P | Character portrait sheet for investigation/dialogue. |
| Case reel | `assets/case_reel.png` | Project / AI-assisted generator | Historical `tools/make_release_art.py` | P | Cinematic illustration sheet. |
| Facility materials | `assets/annex_materials.png` | Project / AI-assisted generator | Historical `tools/make_release_art.py` | P | Seeded material textures and room surfaces. |
| Facility fixtures | `assets/annex_fixtures.png` | Project / AI-assisted generator; image-generation masters recorded separately | Historical `tools/make_release_art.py`; previous root credits | P / A (master mapping unverified) | Fixtures and industrial objects; final atlas composition needs confirmation. |
| Cemetery and facility architecture atlas | `assets/annex_rooms.png` | Project / AI-assisted artwork and rendering | Historical `tools/bake_annex_rooms.py` (asset inventory) | P / A (input mapping unverified) | Baked room backgrounds, including powered/unpowered variants; live objects and lighting drawn separately. |
| Final boss / guard shell | `assets/voss_carrier_shell.png` | Project / AI-assisted generator | Historical `tools/make_transmission_assets.py` | P | Animated shell for the final encounter. |
| Receiver plates | `assets/transmission_plates.png` | Project / AI-assisted generator | Historical `tools/make_transmission_assets.py` | P | Two receiver illustrations for puzzle presentation. |

### 4.3 Procedurally drawn visual elements (no separate asset file)

| Element | Implementation | Credit / usage |
| --- | --- | --- |
| Roaming Clay Stalker, hiding spots, interactive objects, weapons, barriers, graves, pipes, bloodstains and furniture | `src/facility_art.odin`, `src/environment.odin`, `src/annex_art.odin`, `src/room_presentation.odin`, `src/c17_link.odin` | Project-specific programmer art and drawing routines, with substantial AI implementation assistance; no separate third-party sprite or weapon pack identified. |
| HUD, scanner icons, map, objective marker, inventory, puzzle panels and targeting brackets | `src/ui.odin`, `src/interaction_ui.odin`, `src/items.odin`, `src/dispatch_display.odin`, `src/adaptive_marker.odin`, `src/carrier_lock.odin`, `src/station_display.odin` | Raylib drawing primitives and project assets listed above; not credited to an external icon pack. |
| Lighting and horror overlays | `src/room_presentation.odin`, `src/field_atmosphere.odin`, `src/facility_art.odin`, `src/game.odin` | AI-assisted custom rendering and visual effects, using the existing room art. |

## 5. Sound effects and music

### 5.1 Shipped WAV inventory (55 files)

The previous attribution and checkpoint notes describe these cues as project-specific synthesis produced during AI-assisted development. Later generators use mathematical tones, oscillators, noise and/or procedural PCM. I have not independently reproduced the historical generation scripts, and I do not infer a licence from a WAV filename or hash. **P** means project-specific origin is documented, no external asset licence is identified, and provenance/rights should be confirmed by the developer. For inherited audio, the original generator is not established where indicated.

| Asset / pack | File location | Creator / provider | Original source / evidence | Licence / status | Modifications or usage |
| --- | --- | --- | --- | --- | --- |
| Inherited scanner feedback | `assets/scanner_success.wav`<br>`assets/scanner_fail.wav` | Project / AI-assisted synthesis | Historical checkpoint attribution; generator not retained | P — confirm inherited audio | Correct and incorrect scanner actions. |
| Inherited horror / environment cues | `assets/monster_jumpscare.wav`<br>`assets/distant_metal.wav`<br>`assets/power_restore.wav`<br>`assets/plumbing.wav`<br>`assets/monitor_flicker.wav` | Project / AI-assisted synthesis | Historical checkpoint attribution; generator not retained | P — confirm inherited audio | Capture effect, metallic ambience, fuse/power activation, plumbing and monitor effects. |
| Exploration music | `assets/after_hours.wav` | Project / AI-assisted synthesis | Previous root attribution, After Hours section | P | 48-second synthesized exploration cue; described as oscillator/decay synthesis. |
| Facility ambience and weather | `assets/annex_tone.wav`<br>`assets/rain_line.wav` | Project / AI-assisted synthesis | Historical `tools/make_release_audio.py` | P | Underground ambience and rain loop. |
| Facility feedback and effects | `assets/boot.wav`<br>`assets/locker_beat.wav`<br>`assets/radio_tick.wav`<br>`assets/evidence_click.wav`<br>`assets/relay_door.wav`<br>`assets/heavy_step.wav`<br>`assets/case_coda.wav` | Project / AI-assisted synthesis | Historical `tools/make_release_audio.py` | P | Boot, interaction, pickup, door, movement and closing cues. |
| Tri-band scanner tones | `assets/carrier_red.wav`<br>`assets/carrier_blue.wav`<br>`assets/carrier_yellow.wav` | Project / AI-assisted synthesis | Historical `tools/make_release_audio.py` and `tools/make_carrier_audio.py` credits | P | Red/blue/yellow scanner tones; notes recorded as D3, A3 and E4. |
| Musical relay reader | `assets/relay_note_a.wav`<br>`assets/relay_note_b.wav`<br>`assets/relay_note_c.wav`<br>`assets/relay_accept.wav`<br>`assets/relay_mismatch.wav` | Project / AI-assisted synthesis | Historical `tools/make_carrier_audio.py` | P | Three note samples plus success/mismatch cues. |
| Dispatch and field audio | `assets/field_drip.wav`<br>`assets/field_vent.wav`<br>`assets/field_contactor.wav`<br>`assets/dispatch_filed.wav`<br>`assets/dispatch_checkpoint.wav` | Project / AI-assisted PCM synthesis | Historical `tools/make_dispatch_audio.py` | P | Room atmosphere, evidence filing and checkpoint notifications. |
| Counterphase cues | `assets/stalker_growl.wav`<br>`assets/emergency_locator.wav` | Project / AI-assisted synthesis | Historical `tools/make_incident_audio.py` | P | Stalker warning growl and emergency locator. |
| Transmission instrument samples | `assets/transmission_desk1.wav`<br>`assets/transmission_desk2.wav`<br>`assets/transmission_desk3.wav`<br>`assets/transmission_motor1.wav`<br>`assets/transmission_motor2.wav`<br>`assets/transmission_motor3.wav` | Project / AI-assisted synthesis | Historical `tools/make_transmission_assets.py` | P | Two three-note sets for musical interaction. |
| Transmission ambience and effects | `assets/transmission_undertone.wav`<br>`assets/transmission_report.wav`<br>`assets/transmission_twotaps.wav` | Project / AI-assisted synthesis | Historical `tools/make_transmission_assets.py` | P | 16-second undertone and one-shot report/tap effects. |
| Last Call music loops | `assets/lastcall_dispatch.wav`<br>`assets/lastcall_hunt.wav`<br>`assets/lastcall_mirror.wav`<br>`assets/lastcall_lift.wav`<br>`assets/lastcall_flight.wav`<br>`assets/lastcall_dawn.wav`<br>`assets/lastcall_credits.wav`<br>`assets/lastcall_residue.wav` | Project / AI-assisted procedural composition | Historical `tools/compose_last_call.py`; `src/score.odin` cue mapping | P | Dispatch, pursuit, final encounter, lift, escape, dawn, credits and residue themes. |
| Last Call one-shot effects | `assets/lastcall_impact.wav`<br>`assets/lastcall_shutter.wav`<br>`assets/lastcall_bell.wav`<br>`assets/lastcall_arc.wav`<br>`assets/lastcall_tick.wav`<br>`assets/lastcall_rupture.wav` | Project / AI-assisted procedural synthesis | Historical `tools/compose_last_call.py`; `src/score.odin` effect mapping | P | Impact, shutter, bell, electrical arc, tick and rupture effects. |

All of the above ship as rendered WAV files; the game does not generate the music at runtime. `src/resources.odin` loads them, and `src/score.odin` selects the Last Call music/effect cues. The historical credits describe reference games as inspiration rather than sampled audio for these later cues; this does not independently prove sample provenance.

### 5.2 Historical third-party audio — excluded from audited build

| Asset | Former file location | Creator / provider | Source / licence | Usage and disposition |
| --- | --- | --- | --- | --- |
| Danganronpa-derived ambience | `assets/ambience.mp3` | Danganronpa soundtrack; exact track, recording and rights holders not confirmed | [Official franchise soundtrack reference](https://www.spike-chunsoft.com/news/danganronpa-decadence-collectors-edition-remix-soundtrack-sampler-released/) (context only; not the verified source of the file). No verified reuse or redistribution permission. | Earlier temporary looping ambience, replaced by synthesized project audio; absent in audited asset sets and active resource references. |
| Puppet Combo pickup sound | `assets/pickup.mp3` | Attributed in the earlier records to Puppet Combo; exact original sound creator not established | [Matching-title YouTube upload](https://www.youtube.com/watch?v=VSahRoU0N7o) is a possible lead, not a verified original source or licence. No verified reuse or redistribution permission. | Earlier pickup feedback, replaced by `evidence_click.wav`; absent in audited asset sets and active resource references. |
| Earlier chase loop | `assets/monster_chase.wav` | Project / AI-assisted synthesis according to checkpoint attribution | Historical checkpoint attribution; source generator unavailable; confirm rights if reused. | Superseded by current score; not present in the audited asset sets. |

The commercial-game audio is **not cleared for redistribution** on the evidence available. The portable builder explicitly excludes the two MP3s. Their absence from the current ZIP does not remove them from earlier Git commits, tags, release ZIPs or historical recordings. Check those separately. Do not redistribute unlicensed samples or use earlier footage containing them in public promotional material without permission.

## 6. Fonts and typography

| Asset | File location | Creator / provider | Original source | Licence | Usage |
| --- | --- | --- | --- | --- | --- |
| DejaVu Sans 2.37 | `assets/DejaVuSans.ttf` | DejaVu fonts team; underlying Bitstream Vera by Bitstream, Inc.; Arev glyphs by Tavmjong Bah | [DejaVu project](https://dejavu-fonts.github.io/) / [downloads](https://dejavu-fonts.github.io/Download.html) | [DejaVu / Bitstream Vera and Arev notices](https://dejavu-fonts.github.io/License.html). DejaVu changes are public domain. | Unmodified according to prior credits; embedded font metadata confirms family/version and licence text. Used for readable body text, guidance and captions. |
| Bundled font notice | `assets/licenses/DejaVu-font.txt` | DejaVu / Debian packaging notice | [Upstream licence](https://dejavu-fonts.github.io/License.html) | Preserve the included notice. Add the complete upstream notice including Arev terms to the distributed notice because the current standalone text does not reproduce the Arev section, although it is embedded in the TTF. Debian packaging GPL terms do not replace the font licence. | Attribution and redistribution notice. |
| Raylib default font | Built into raylib; no standalone font file in `assets/` | Raylib project | [Raylib text module](https://github.com/raysan5/raylib/blob/master/src/rtext.c) | Covered by the applicable raylib distribution and any accompanying notices; see [raylib 6.0 licence](https://github.com/raysan5/raylib/blob/6.0/LICENSE). | Default/fallback text, pixel-style UI and headings through `DrawText` / `GetFontDefault`. |

Font verification: the supplied TTF identifies itself as DejaVu Sans version 2.37 and has the same SHA-256 as the locally available DejaVu Sans comparison font (`57f73e11f51999432bf7ab22ce55b6f945d5eca1bf824404cfa9ec2e3718c84e`). Retain applicable copyright and permission notices when redistributing the font. This review does not grant permission to distribute other fonts.

## 7. Original, AI-generated and promotional materials

### 7.1 Authorship categories

| Category | What the available evidence supports |
| --- | --- |
| My own design work | Initial premise, creative direction, early LDtk level planning, intended scanner and investigation loop, room identities, selection of inspirations, requirements, feedback, gameplay review and personal reflections. I also recorded gameplay footage and supplied screenshots. |
| AI-generated artwork | OpenAI-generated officer animation and receiver illustration masters, industrial fixture concepts, and AI-assisted cover artwork. Earlier officer/portrait/jumpscare assets are described as AI-assisted drafting; the precise manual/generated split is not documented. |
| AI-assisted project-created assets | Baked room atlas, material and fixture sheets, cast/cinematic sheets, boss shell, receiver plates, programmer art and the procedural WAV families. Originality is reported in the historical records; generator inputs and source masters require confirmation. |
| Existing project assets modified with AI assistance | Earlier officer sprite reused with procedural walking motion, then a later animation sheet; environment artwork, fixture masters and sprite sheets normalized/cropped/composited, with updated rendering and lighting. No separate third-party source licence is inferred from these changes. |
| Third-party assets used without modification | DejaVu Sans (recorded as unmodified) and the default font included with raylib. Earlier commercial audio is disclosed separately and not included in the audited build. |
| Third-party assets modified for the game | No verified currently shipped third-party art or audio modification was identified. The earlier Danganronpa-derived file may have been adapted, but its exact source and editing history are unknown. Any additional external input must be disclosed if discovered. |

No shipped standalone sprite or WAV is claimed to have been drawn or composed entirely by me without AI. I have not assigned a Creative Commons, MIT or other public licence to the project's media merely because it is project-specific or AI-assisted.

### 7.2 Repository and promotional media

| Asset / material | Location | Origin / use | Rights / status |
| --- | --- | --- | --- |
| Cover / promotional montage | `store/Blackout-Reveal.png` | Brandon D'sa / OpenAI image assistance; montage based on gameplay and visual direction. | AI-assisted promotional art, not an actual gameplay screenshot. Confirm input images and rights before public use. |
| Store screenshots | `store/screenshots/01_underground_exploration.png`, `store/screenshots/02_security_rover.png`, `store/screenshots/03_hiding_from_stalker.png`, `store/screenshots/04_stalker_pursuit.png`, `store/screenshots/05_boss_danger_zones.png` | Actual gameplay captures, resized for presentation according to store disclosure. | Depict project assets and their applicable rights; not AI-generated gameplay. |
| Gameplay trailer | `store/trailer.mp4` | My recorded gameplay, edited with ChatGPT assistance; captions, cuts, existing synthesized game audio and new synthesized horror effects, as recorded in `store/store.md`. | No external music licence independently established for the finished audio mix; verify the timeline and retained audio do not contain the historical commercial samples. Confirm any editor typefaces or added media. |
| Architecture diagram | `docs/architecture.svg` | AI-assisted technical documentation of the project. | Project-specific diagram; no externally sourced diagram identified. |
| Postmortem screenshots | `docs/postmortem-images/` in the separate postmortem update | Three early room screenshots, later Reception, relay puzzle, Stalker pursuit and boss encounter; gameplay captures from development. | Not present in the audited project ZIP but included in the supplied postmortem package; depict project assets and are subject to underlying rights. |

The revised postmortem and this attribution document were prepared with AI assistance from my development reflections and the available evidence. This is explicitly disclosed rather than presenting either document as unaided writing.

### Architecture documentation update (December 7, 2026)

ChatGPT assisted with the source-code review, technical explanations, diagram layout, SVG generator, Mermaid flowcharts and documentation integration in `docs/architecture.md`. The four supporting illustrations in `docs/architecture-diagrams/` are the supplied facility connection map and earlier AI-assisted presentation diagrams (Stalker FSM, data-driven design, and update/render flow). The facility map depicts project artwork and retains its underlying asset rights; the technical diagrams are project-specific explanatory material, not third-party game assets. No new runtime assets or gameplay code were introduced by this update. The original artwork provenance and licence verification requirements remain unchanged.

## 8. External libraries and development tools

| Tool / dependency | Creator / provider | Source and licence | Usage |
| --- | --- | --- | --- |
| Odin | Ginger Bill and contributors | [Odin](https://odin-lang.org/) / [licence at documented Linux build revision 9a69916](https://github.com/odin-lang/Odin/blob/9a69916/LICENSE) (zlib). | Game source, compiler, standard library and vendor bindings; compiler installed separately. Confirm the licence and dependency notices for the exact installed distribution used to build any release. |
| raylib / Odin vendor bindings | Ramon Santamaria and raylib contributors; Odin binding contributors | [raylib](https://www.raylib.com/) / [raylib 6.0 zlib licence](https://github.com/raysan5/raylib/blob/6.0/LICENSE); [Odin vendor dependency inventory](https://github.com/odin-lang/Odin/blob/master/vendor/README.md). | Graphics, input, window management, audio and drawing primitives. Include applicable notices for linked/bundled dependencies when distributing a binary. |
| LDtk | Sébastien Benard / Deepnight Games | [LDtk](https://ldtk.io/) / [MIT licence](https://github.com/deepnight/ldtk/blob/master/LICENSE). | Early level planning; the editor itself and a separately identifiable LDtk tileset are not shipped in the audited game. Editor licence does not cover imported art. |
| Python | Python Software Foundation and contributors | [Python licence](https://docs.python.org/3/license.html). | Optional development, validation, packaging and historical asset-generation scripts, not needed to play the compiled game. |
| Pillow | Pillow contributors; PIL by Secret Labs AB and Fredrik Lundh | [Pillow licence](https://github.com/python-pillow/Pillow/blob/main/LICENSE) (permissive PIL/Pillow terms). | Historical artwork-generation tooling. |
| NumPy | NumPy developers | [BSD 3-Clause licence](https://github.com/numpy/numpy/blob/main/LICENSE.txt). | Historical procedural audio synthesis. |
| Git / GitHub and Visual Studio Code | Respective projects and providers | [Git licence](https://git-scm.com/about/free-and-open-source), [GitHub](https://github.com/), [VS Code licence](https://code.visualstudio.com/license). | Version control, hosting and editing. These tools are not separately redistributed as game assets. |

### Design references (not asset licences)

Ao Oni influenced room-based pursuit and horror pacing; Pokémon X and Y influenced exploration and interaction readability; The Legend of Zelda: Ocarina of Time inspired the musical call-and-response mechanic. Mission: Impossible and Cuphead informed my earlier concept. Elden Ring and Dark Souls influenced my intention to make the final boss learnable through repeated attempts. Call of Duty, Minecraft and Spider-Man on PS3 informed my objective-display goals. Earlier checkpoint references also include INSIDE, Mark of the Ninja and Portal. The available development records describe these as design/visual references, not sources of shipped code, sprites, music or copied room layouts. Any externally sourced reference image retained in a public document must be reviewed separately.

## 9. Copyright and licensing

Third-party materials remain subject to their respective licences and rights holders. The DejaVu font is subject to its upstream notices. The Odin/raylib components and any dependencies incorporated into the executable retain their own terms. The available project archives do not establish a standalone public licence for all project code or media; publication to GitHub alone does not grant a general reuse licence.

For AI-generated material, the applicable [OpenAI Terms of Use](https://openai.com/policies/terms-of-use/) address output ownership between the user and OpenAI, subject to law. Those terms do not guarantee copyrightability, uniqueness or freedom from third-party rights. AI involvement is acknowledged, and existing input licences still apply. No claim of exclusive ownership or blanket redistribution permission is made for unresolved assets.

A course submission, a public repository and a downloadable release are different forms of distribution. Attribution by itself is not permission. Assets with uncertain rights must be verified, replaced with properly licensed alternatives, or withheld from public distribution until the issue is resolved.

## 10. Outstanding attribution and licence verification

### Current audit result

| Category | Files | Result |
| --- | ---: | --- |
| PNG visual assets | 12 | All named; project/AI provenance described in existing credits. Original masters and input permissions not independently established. |
| WAV audio assets | 55 | All named; recorded as project-specific synthesis. Generator sources and inherited audio provenance require confirmation. |
| DejaVu Sans TTF | 1 | Family/version, embedded licence information and upstream licence verified. |
| Font notice | 1 | Present; supplement with complete upstream Arev notice. |
| **Total in `assets/`** | **69** | **69/69 entries reconciled with existing SHA-256 inventory. Inventory completeness is not a rights clearance.** |

### Actions before public distribution

- Confirm that the historical generator scripts (`make_release_art.py`, `bake_annex_rooms.py`, `make_release_audio.py`, `make_carrier_audio.py`, `make_dispatch_audio.py`, `make_incident_audio.py`, `make_transmission_assets.py`, `compose_last_call.py`) and source masters were retained in the original working archive; record their locations and any external inputs. They were not found in the inspected late-build archives. If they cannot be recovered, obtain creator confirmation and replacement assets as necessary.
- Verify specifically whether any downloaded LDtk tileset, reference illustration, fixture image, sprite base or sound sample contributed to a final asset. Record its original author, URL and actual licence if so. Do not treat AI modification as removing those obligations.
- Confirm the provenance of the seven inherited WAVs and three early AI-assisted PNGs. The older credit text is evidence of the recorded origin, not independent proof of permission.
- Verify the exact Danganronpa track and Puppet Combo recording only if there is a reason to retain or distribute them. Otherwise keep them excluded; inspect Git history, tags, releases and old packages. If unlicensed content remains publicly accessible, resolve that with the rights holder and course staff; do not blindly rewrite semester commit history.
- Preserve the existing font notice and add the complete [DejaVu upstream notice](https://dejavu-fonts.github.io/License.html), including Arev terms; ensure all applicable Odin/raylib and binary dependency notices accompany releases.
- Review the exported trailer audio, promotional cover inputs and any historical screenshots or reference images for third-party material. Confirm the sources of any additional assets introduced after the audited archive.
- Reconcile the inventory with the exact final working tree and generated release; retain the per-file hash inventory if it is moved under `docs/history/`. Verify `tools/build_portable.py` points to its actual location. Do not treat the hash inventory as proof of authorship.
- Review the AI tool labels and contributions against my own saved session records and disclose any additional assistant or asset provider that was actually used. Update this document as further information becomes available.

## 11. Acknowledgements

Thank you to the people who playtested the game and provided feedback about its difficulty, repetitive mechanics, guidance and usability. I also acknowledge the developers and communities behind Odin, raylib, LDtk, Python and the open-source tools used during development, and the creators of the games that inspired my design direction.

I acknowledge the substantial assistance provided by ChatGPT, Codex and OpenAI image generation throughout the project. I take responsibility for the final creative decisions, review, understanding, testing, accurate disclosure and lawful distribution of the submitted game. This attribution is a record of the available evidence, with unresolved rights questions explicitly retained rather than filled in with guesses.
