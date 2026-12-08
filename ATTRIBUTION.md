# Signal Runner: Blackout
## Asset Attribution, Licensing and AI Acknowledgements

**Developer:** Brandon D'sa  
**Course:** CSCI 4160U — Game Development  
**Institution:** Ontario Tech University  
**Semester:** Fall 2026  
**Last reviewed:** December 7, 2026  

---

## Table of Contents

1. [Project Overview](#1-project-overview)
2. [Asset Attribution Summary](#2-asset-attribution-summary)
3. [Environmental Artwork and Tilesets](#3-environmental-artwork-and-tilesets)
4. [Character, Enemy and Cinematic Artwork](#4-character-enemy-and-cinematic-artwork)
5. [Music and Ambient Audio](#5-music-and-ambient-audio)
6. [Sound Effects and Musical Samples](#6-sound-effects-and-musical-samples)
7. [Fonts and User Interface](#7-fonts-and-user-interface)
8. [Original and AI-Assisted Assets](#8-original-and-ai-assisted-assets)
9. [Third-Party Libraries and Development Tools](#9-third-party-libraries-and-development-tools)
10. [AI Assistance Disclosure](#10-ai-assistance-disclosure)
11. [Historical Third-Party Assets](#11-historical-third-party-assets)
12. [Potential Licensed Replacement Assets](#12-potential-licensed-replacement-assets)
13. [Copyright and Distribution](#13-copyright-and-distribution)
14. [Outstanding Verification](#14-outstanding-verification)
15. [References and Acknowledgements](#15-references-and-acknowledgements)

---

## 1. Project Overview

Signal Runner: Blackout is a single-player, top-down investigative
survival-horror game developed using Odin and raylib.

The player assumes the role of a police officer investigating four
missing individuals in Marshall, Nebraska. The investigation leads
from St. Mercy Cemetery into an underground research facility,
where exploration, environmental interactions, scanner-based puzzles,
enemy encounters and evidence collection contribute to the progression
of the story.

The project was developed throughout the Fall 2026 semester as part
of CSCI 4160U.

This document acknowledges external technologies, creative influences,
third-party materials, project-specific assets and AI assistance used
throughout development.

Its purpose is to distinguish the project's creative direction and
development contributions from externally sourced or AI-assisted work
and to document the applicable usage and redistribution conditions.

---

## 2. Asset Attribution Summary

### 2.1 Audit Scope

The asset inventory was reviewed against the final project archive,
`Signal-Runner-Blackout-main (1).zip`, including:

- `assets/`
- `data/`
- `src/`
- `store/`
- `docs/`
- Historical checkpoint attribution records
- Resource-loading and rendering procedures
- Audio playback and score-management systems
- Previous development conversations
- Existing asset inventory and SHA-256 hashes

The project contains the following files within its asset directory:

| Asset Category | Quantity |
| --- | ---: |
| Environmental, character and cinematic PNG artwork | 12 |
| WAV music and sound effects | 55 |
| TrueType font | 1 |
| Font licence documentation | 1 |
| **Total** | **69** |

All 69 files were reconciled against the SHA-256 values recorded in
[the asset inventory](docs/history/assets.csv).

All 12 PNGs and 55 WAVs have resource-loading references within the
game's source code, including dynamically constructed filenames for
the musical transmission samples.

A resource-loading reference establishes that a file forms part of
the game's resource pipeline. It does not establish that every
resource is displayed or played during every playthrough.

### 2.2 Attribution Classifications

The following classifications are used throughout this document.

| Classification | Meaning |
| --- | --- |
| AI-generated | Artwork or other material recorded as generated using an AI tool specifically for the project. |
| AI-assisted | Material developed, generated, modified or integrated with substantial AI assistance. |
| Project-specific procedural | Material recorded as produced using custom drawing or synthesis procedures created for the project, including AI-assisted generation scripts. |
| Verified third-party | An identifiable external asset with an established upstream source and licence. |
| Historical third-party | External material used during earlier development but absent from the audited final asset directory. |
| Verification required | The available evidence does not establish the original source, complete input provenance or redistribution permissions. |

For project-specific AI-generated and AI-assisted material, the
applicable OpenAI terms are available at:

[OpenAI Terms of Use](https://openai.com/policies/terms-of-use/)

These terms address ownership of generated output between the user
and OpenAI, subject to applicable law. They do not establish a
blanket copyright guarantee or override the rights associated with
third-party inputs.

No asset is attributed to an external creator solely because it
resembles that creator's work.

---

## 3. Environmental Artwork and Tilesets

### 3.1 Environmental Development

During the earlier checkpoints, I used LDtk to assist with level
planning and focused primarily on implementing the game's mechanics
rather than its final graphical appearance.

After Checkpoint 4, the game underwent a substantial visual and
conceptual redesign. I wanted the environments to feel like
purposeful locations within an underground research facility rather
than generic puzzle rooms.

The final environmental artwork was developed through a combination
of:

- AI-assisted pixel artwork and visual design.
- AI-generated visual masters and industrial fixture concepts.
- Project-specific procedural textures and drawing routines.
- Baked architectural room backgrounds.
- Custom Odin and raylib rendering procedures.
- JSON-based room layouts and interaction definitions.
- Dynamic lighting and environmental effects.

I established the desired visual direction, supplied references and
gameplay screenshots, reviewed the generated results and requested
revisions throughout development.

The implementation and production of the later environmental assets
received substantial assistance from OpenAI ChatGPT and Codex.

No separately identifiable commercial environmental tileset or
downloaded LDtk tileset is present in the audited final asset directory.
This does not establish that every historical reference or input
image was independently created.

### 3.2 Environmental Asset Inventory

| Asset | File Location | Creator / Generation Method | Source Evidence | Licence / Status | Usage |
| --- | --- | --- | --- | --- | --- |
| Architectural room atlas | `assets/annex_rooms.png` | Project-specific artwork with AI assistance | Historical `bake_annex_rooms.py` generator and asset inventory | Project-specific; AI terms apply where generated; input provenance requires confirmation | Baked backgrounds for the cemetery and underground facility |
| Environmental material atlas | `assets/annex_materials.png` | Procedural generation with AI-assisted implementation | Historical `make_release_art.py` generator | Project-specific; generator inputs require confirmation | Floor patterns, walls, wood, concrete and industrial surfaces |
| Industrial fixture atlas | `assets/annex_fixtures.png` | Project-specific generation with recorded AI-assisted artwork | Historical `make_release_art.py` generator and development records | AI-assisted; original master-image mapping requires confirmation | Electrical equipment, machinery and environmental fixtures |

The historical generation scripts are referenced in the project's
attribution records. They are not present in the audited final
archive, so their generation processes have not been independently
reproduced during this review.

### 3.3 Environment Coverage

The architectural atlas and custom rendering systems support all
twelve environments in the game.

| Environment | Visual Components |
| --- | --- |
| Cemetery Visitor Gate | Outdoor terrain, grass, graves, visitor building, pathway and gate |
| Underground Reception | Reception desk, chairs, cabinets, electrical panel and industrial furnishings |
| Security Control | Monitoring stations, computer terminals, security equipment and access systems |
| Records Archive | Wooden flooring, bookshelves, intake records, cabinets and documents |
| Staff Bathroom | Washroom fixtures, partitions, lockers and environmental clues |
| Medical Laboratory | Clinical flooring, calibration devices, medical equipment and workstations |
| Detention Block D | Cells, observation equipment, furniture and personal belongings |
| Maintenance | Industrial pipes, pumps, service relays, tool storage and machinery |
| Hazardous Waste Processing | Processing equipment, service bridge and industrial surroundings |
| Containment Wing C | Experimental equipment, containment machinery and warning systems |
| Final Investigation | Recording equipment, evidence mirror, combat environment and final encounter |
| Supply Storage | Shelving, containers, personal belongings and storage equipment |

![Facility connection map](docs/architecture-diagrams/facility-map.png)

*The facility map demonstrates the twelve environments and their
connections. It depicts project-specific game artwork and is not
a separately downloaded environment pack.*

### 3.4 Environmental Rendering Implementation

| Source File | Responsibility |
| --- | --- |
| `src/facility_art.odin` | Custom room artwork, furniture, environmental objects and bloodstains |
| `src/annex_art.odin` | Material textures, character rendering and environmental fixtures |
| `src/room_presentation.odin` | Architectural atlas rendering and active room lighting |
| `src/environment.odin` | World presentation and environmental entity rendering |
| `src/field_atmosphere.odin` | Atmospheric effects and environmental feedback |
| `data/levels/` | Room layouts, collision geometry, entrances, exits and interactive objects |

Environmental artwork is combined with live rendering and level data.
The visual backgrounds alone do not define the collision boundaries
or interactive behaviour of the rooms.

### 3.5 Objects, Props and Visual Effects

The following elements are incorporated into the architectural
artwork, fixture atlas or project-specific rendering procedures.

| Element | Origin / Implementation |
| --- | --- |
| Walls, flooring and architectural structures | Project-specific room and material atlases |
| Doors, desks, shelves and cabinets | Architectural artwork and custom raylib rendering |
| Industrial equipment | Fixture atlas and environmental rendering |
| Keys, badges, tools and evidence | Project-specific item and interface artwork |
| Weapons and combat indicators | Custom gameplay rendering and combat presentation |
| Bloodstains and blood decals | Project-specific rendering, including `draw_blood_stain` in `facility_art.odin` |
| Handprint and horror details | Incorporated environmental artwork; no separate handprint asset identified |
| Lighting and shadows | Custom rendering and room-presentation procedures |
| Scanner effects and security barriers | Custom gameplay rendering |
| Interaction brackets and route indicators | Project-specific UI drawing procedures |

No separate third-party weapon, blood-decal, handprint, furniture
or environmental-prop pack was identified in the final asset directory.

The precise provenance of artwork incorporated into a flattened
room atlas cannot be established from the final PNG alone.

---

## 4. Character, Enemy and Cinematic Artwork

### 4.1 Character and Enemy Assets

| Asset | File Location | Dimensions | Creator / Source | Licence / Status | Usage |
| --- | --- | --- | --- | --- | --- |
| Original police officer sprite | `assets/player_police.png` | 32 x 40 | Project-specific AI-assisted pixel artwork; historical checkpoint attribution | AI-assisted; no separate external licence identified | Earlier player appearance and fallback rendering |
| Police officer portrait | `assets/player_portrait.png` | 96 x 96 | Project-specific AI-assisted artwork | AI-assisted; historical source records | Officer portrait and dialogue presentation |
| Directional officer sprite sheet | `assets/officer_walk.png` | 128 x 184 | OpenAI image-generation master, processed for the game | AI-generated; applicable OpenAI terms and input rights | Directional player movement and walking animation |
| Character sprite atlas | `assets/case_cast.png` | 128 x 264 | Historical `make_release_art.py` generator with AI assistance | Project-specific; generator inputs require confirmation | Missing civilians, character appearances and Stalker-related rendering |
| Stalker jumpscare artwork | `assets/monster_jumpscare.png` | 640 x 640 | Project-specific AI-assisted creature artwork | AI-assisted; historical checkpoint records | Capture and jumpscare sequence |
| Final boss sprite sheet | `assets/voss_carrier_shell.png` | 256 x 288 | Historical `make_transmission_assets.py` generator | Project-specific AI-assisted artwork; inputs require confirmation | Final boss animation and encounter presentation |

### 4.2 The Clay Stalker

The Clay Stalker was developed as a project-specific enemy for
Signal Runner: Blackout.

Its design was influenced by room-based horror games, particularly
Ao Oni, and by the idea of a creature that appears to actively
investigate and pursue the player.

The gameplay enemy uses the project's character-art pipeline and
custom rendering, including `draw_stalker_sprite` in
`src/annex_art.odin`.

The dedicated jumpscare image is a separate asset used during
player capture.

Earlier checkpoint records state that no Ao Oni sprite sheet,
enemy artwork or source code was directly copied into the project.
Ao Oni screenshots were used as visual and design references.

### 4.3 Cinematic and Puzzle Artwork

| Asset | File Location | Dimensions | Creator / Source | Licence / Status | Usage |
| --- | --- | --- | --- | --- | --- |
| Investigation cinematic reel | `assets/case_reel.png` | 275 x 1000 | Historical `make_release_art.py` generator | Project-specific AI-assisted artwork; source inputs require confirmation | Cinematic illustrations and investigation sequences |
| Receiver operator illustration | `assets/relay_operator.png` | 236 x 288 | OpenAI image generation, prepared for the musical interface | AI-generated; applicable OpenAI terms and input rights | Musical receiver and authentication interface |
| Transmission equipment illustrations | `assets/transmission_plates.png` | 100 x 220 | Historical `make_transmission_assets.py` generator | Project-specific AI-assisted artwork; inputs require confirmation | Induction and relay puzzle interfaces |

Together with the three environmental atlas files, these entries
account for all twelve PNG assets in the final `assets/` directory.

No exact external sprite-pack match was established through the
available development records or online filename searches.

---

## 5. Music and Ambient Audio

### 5.1 Audio Production Approach

The final soundtrack and sound-effect collection are documented
as project-specific audio developed through procedural synthesis
and AI-assisted production.

Rather than relying on existing commercial-game soundtracks,
later revisions introduced generated tones, ambient loops,
electronic signals, noise-based effects and project-specific
musical compositions.

Historical development records identify the following audio
generation scripts:

| Historical Generator | Recorded Responsibility |
| --- | --- |
| `make_release_audio.py` | Environmental ambience and gameplay feedback |
| `make_carrier_audio.py` | Scanner frequencies and musical notes |
| `make_dispatch_audio.py` | Environmental and objective feedback |
| `make_incident_audio.py` | Stalker and emergency-related effects |
| `make_transmission_assets.py` | Musical instrument samples and transmission audio |
| `compose_last_call.py` | Final soundtrack and cinematic sound effects |

These scripts are identified by earlier attribution records and
are not included in the audited final project archive.

Their original source inputs and the absence of third-party
samples have not been independently verified by reproducing
the generation process.

### 5.2 Audio Format Verification

The final project contains 55 WAV files.

Inspection established that:

- All 55 files contain 16-bit mono PCM audio.
- 50 files use a sample rate of 22,050 Hz.
- Five files use a sample rate of 44,100 Hz.
- The WAV containers contain format and audio-data chunks.
- No embedded creator or licence metadata was identified.

These technical characteristics are consistent with the documented
project-specific synthesis workflow, but they do not independently
prove originality or copyright ownership.

### 5.3 Background Music and Ambient Loops

The following tracks are recorded as project-specific synthesized
audio developed with AI assistance.

Their applicable status is project-generated audio, subject to
confirmation of the original generation inputs and any third-party
samples. No external music-library licence has been established
for these files.

| Asset | File Location | Duration | Source Evidence | Usage |
| --- | --- | ---: | --- | --- |
| After Hours | `assets/after_hours.wav` | 48.00 s | Historical release review and attribution | Primary exploration soundtrack |
| Annex Tone | `assets/annex_tone.wav` | 8.00 s | `make_release_audio.py` | Underground facility ambience |
| Rain Line | `assets/rain_line.wav` | 8.00 s | `make_release_audio.py` | Outdoor and cemetery atmosphere |
| Transmission Undertone | `assets/transmission_undertone.wav` | 16.00 s | `make_transmission_assets.py` | Transmission and electronic atmosphere |
| Last Call — Dispatch | `assets/lastcall_dispatch.wav` | 14.55 s | `compose_last_call.py` | Opening and dispatch sequences |
| Last Call — Hunt | `assets/lastcall_hunt.wav` | 6.67 s | `compose_last_call.py` | Stalker alert and pursuit music |
| Last Call — Mirror | `assets/lastcall_mirror.wav` | 15.24 s | `compose_last_call.py` | Final boss encounter |
| Last Call — Lift | `assets/lastcall_lift.wav` | 12.00 s | `compose_last_call.py` | Narrative and transition sequence |
| Last Call — Flight | `assets/lastcall_flight.wav` | 12.00 s | `compose_last_call.py` | Final evacuation |
| Last Call — Dawn | `assets/lastcall_dawn.wav` | 15.00 s | `compose_last_call.py` | Resolution and return to the surface |
| Last Call — Credits | `assets/lastcall_credits.wav` | 11.03 s | `compose_last_call.py` | Closing credits |
| Last Call — Residue | `assets/lastcall_residue.wav` | 17.14 s | `compose_last_call.py` | Post-credits atmosphere |

### 5.4 Audio Integration

| Source File | Responsibility |
| --- | --- |
| `src/resources.odin` | Loads music streams and sound resources |
| `src/score.odin` | Selects soundtrack cues, manages music transitions and adjusts audio mixing |
| `src/ai.odin` | Plays positional Stalker growls and footsteps |
| `src/carrier_lock.odin` | Plays musical puzzle samples and confirmation cues |
| `src/c17_link.odin` | Integrates final encounter audio and combat feedback |
| `src/last_call.odin` | Integrates evacuation and concluding audio |
| `src/game.odin` | Handles gameplay-related audio feedback and player actions |

The soundtrack is shipped as rendered WAV files rather than
being composed dynamically during gameplay.

The source code determines when the tracks play and adjusts
their volume according to gameplay conditions, selected settings,
pursuit, cinematic sequences and active interfaces.

---

## 6. Sound Effects and Musical Samples

### 6.1 Inherited Scanner and Horror Effects

The following seven WAV files are identified in earlier checkpoint
records as project-specific synthesized audio.

The original generation scripts for these inherited effects are
not present in the final archive. Their exact generation inputs
therefore require confirmation.

| Asset | File Location | Duration | Usage |
| --- | --- | ---: | --- |
| Scanner success | `assets/scanner_success.wav` | 0.55 s | Successful scanner action |
| Scanner failure | `assets/scanner_fail.wav` | 0.50 s | Incorrect scanner action |
| Monster jumpscare | `assets/monster_jumpscare.wav` | 1.25 s | Player capture and horror impact |
| Distant metal | `assets/distant_metal.wav` | 1.80 s | Metallic environmental ambience |
| Power restoration | `assets/power_restore.wav` | 1.35 s | Electrical system activation |
| Plumbing | `assets/plumbing.wav` | 0.75 s | Plumbing and environmental interaction |
| Monitor flicker | `assets/monitor_flicker.wav` | 0.22 s | Electronic equipment atmosphere |

**Recorded creator:** Project-specific audio developed with
AI assistance.

**Licence status:** Original generation history is documented,
but independent confirmation of the inherited audio inputs remains
outstanding. No external sound-library licence is assigned.

### 6.2 Gameplay and Interaction Feedback

| Asset | File Location | Duration | Usage |
| --- | --- | ---: | --- |
| Officer boot | `assets/boot.wav` | 0.18 s | Movement and footstep feedback |
| Locker beat | `assets/locker_beat.wav` | 0.65 s | Hiding and nearby-threat tension |
| Radio tick | `assets/radio_tick.wav` | 0.38 s | Interface, narrative and interaction confirmation |
| Evidence click | `assets/evidence_click.wav` | 0.38 s | Evidence collection and item pickup |
| Relay door | `assets/relay_door.wav` | 0.42 s | Door, access and relay completion feedback |
| Heavy step | `assets/heavy_step.wav` | 0.33 s | Stalker footsteps and positional audio |
| Case coda | `assets/case_coda.wav` | 6.00 s | Retained concluding audio cue |

**Recorded source:** Historical `make_release_audio.py` generator.

**Licence status:** Project-specific AI-assisted synthesis;
original generation inputs require confirmation.

### 6.3 Scanner Frequency Audio

| Asset | File Location | Duration | Usage |
| --- | --- | ---: | --- |
| Red carrier | `assets/carrier_red.wav` | 0.38 s | Red power-frequency feedback |
| Blue carrier | `assets/carrier_blue.wav` | 0.38 s | Blue evidence-frequency feedback |
| Yellow carrier | `assets/carrier_yellow.wav` | 0.38 s | Yellow access-frequency feedback |

The three-frequency scanner uses audio as well as visual feedback
to distinguish its available modes.

**Recorded source:** Project-specific synthesis documented under
the release and carrier audio generators.

**Licence status:** AI-assisted procedural audio; no independently
identified external sample source.

### 6.4 Musical Authentication Puzzle Audio

The musical puzzle system was inspired by the listening and
call-and-response mechanics of The Legend of Zelda: Ocarina of Time.

The inspiration concerns the interaction mechanic. The shipped
musical notes are documented as project-specific synthesized
samples rather than extracted Nintendo audio.

| Asset | File Location | Duration | Usage |
| --- | --- | ---: | --- |
| Relay note A | `assets/relay_note_a.wav` | 0.48 s | Low musical note |
| Relay note B | `assets/relay_note_b.wav` | 0.48 s | Middle musical note |
| Relay note C | `assets/relay_note_c.wav` | 0.48 s | High musical note |
| Relay accept | `assets/relay_accept.wav` | 0.54 s | Correct musical response |
| Relay mismatch | `assets/relay_mismatch.wav` | 0.31 s | Incorrect musical response |

The game's validation tools include pitch checks for the musical
samples against target frequencies of approximately:

| Note | Frequency |
| --- | ---: |
| D3 | 146.83 Hz |
| A3 | 220.00 Hz |
| E4 | 329.63 Hz |

The source code and pitch-validation procedure are available in:

- `src/carrier_lock.odin`
- `src/resources.odin`
- `tools/validate_incidents.py`

**Recorded source:** Historical `make_carrier_audio.py` generator.

**Licence status:** Project-specific AI-assisted synthesis;
generator provenance remains subject to confirmation.

### 6.5 Environmental and Dispatch Audio

| Asset | File Location | Duration | Usage |
| --- | --- | ---: | --- |
| Field drip | `assets/field_drip.wav` | 0.84 s | Underground environmental atmosphere |
| Field vent | `assets/field_vent.wav` | 1.65 s | Ventilation ambience |
| Field contactor | `assets/field_contactor.wav` | 0.62 s | Electrical machinery feedback |
| Dispatch filed | `assets/dispatch_filed.wav` | 0.42 s | Evidence and investigation progress notification |
| Dispatch checkpoint | `assets/dispatch_checkpoint.wav` | 0.63 s | Checkpoint notification |

**Recorded source:** Historical `make_dispatch_audio.py` generator.

**Licence status:** Project-specific procedural PCM audio developed
with AI assistance.

### 6.6 Stalker and Emergency Audio

| Asset | File Location | Duration | Usage |
| --- | --- | ---: | --- |
| Stalker growl | `assets/stalker_growl.wav` | 0.78 s | Positional enemy detection and pursuit feedback |
| Emergency locator | `assets/emergency_locator.wav` | 0.14 s | Emergency locator signal |

**Recorded source:** Historical `make_incident_audio.py` generator.

**Licence status:** Project-specific AI-assisted synthesis;
original input provenance requires confirmation.

### 6.7 Transmission Instrument Samples

| Asset | File Location | Duration | Usage |
| --- | --- | ---: | --- |
| Desk instrument 1 | `assets/transmission_desk1.wav` | 0.48 s | Induction puzzle note |
| Desk instrument 2 | `assets/transmission_desk2.wav` | 0.48 s | Induction puzzle note |
| Desk instrument 3 | `assets/transmission_desk3.wav` | 0.48 s | Induction puzzle note |
| Motor instrument 1 | `assets/transmission_motor1.wav` | 0.48 s | Relay puzzle note |
| Motor instrument 2 | `assets/transmission_motor2.wav` | 0.48 s | Relay puzzle note |
| Motor instrument 3 | `assets/transmission_motor3.wav` | 0.48 s | Relay puzzle note |
| Transmission report | `assets/transmission_report.wav` | 0.17 s | Transmission-related feedback |
| Transmission two taps | `assets/transmission_twotaps.wav` | 0.65 s | Recurring narrative and signal motif |

The six instrument samples are loaded through dynamically
constructed filenames in `src/resources.odin`.

The selected instrument set is played through the musical
authentication system in `src/carrier_lock.odin`.

**Recorded source:** Historical `make_transmission_assets.py`
generator.

**Licence status:** Project-specific AI-assisted synthesis.

### 6.8 Final Encounter and Cinematic Effects

| Asset | File Location | Duration | Usage |
| --- | --- | ---: | --- |
| Last Call impact | `assets/lastcall_impact.wav` | 0.34 s | Impact and encounter feedback |
| Last Call shutter | `assets/lastcall_shutter.wav` | 0.87 s | Mechanical and cinematic effects |
| Last Call bell | `assets/lastcall_bell.wav` | 2.30 s | Warning and narrative cue |
| Last Call arc | `assets/lastcall_arc.wav` | 1.32 s | Electrical discharge |
| Last Call tick | `assets/lastcall_tick.wav` | 0.13 s | Timing and tension feedback |
| Last Call rupture | `assets/lastcall_rupture.wav` | 1.80 s | Dramatic encounter and rupture effect |

**Recorded source:** Historical `compose_last_call.py` generator
and the cue mappings in `src/score.odin`.

**Licence status:** Project-specific AI-assisted procedural synthesis.

### 6.9 Complete Audio Inventory

| Audio Category | Files |
| --- | ---: |
| Background music and ambience | 12 |
| Inherited scanner and horror effects | 7 |
| Gameplay and interaction feedback | 7 |
| Scanner frequency audio | 3 |
| Musical authentication audio | 5 |
| Environmental and dispatch audio | 5 |
| Stalker and emergency audio | 2 |
| Transmission instrument samples and effects | 8 |
| Final encounter and cinematic effects | 6 |
| **Total** | **55** |

No exact external recording match was established for these
55 files during the available metadata, source-code and online
filename investigation.

This is not an exhaustive audio-fingerprint comparison and does
not constitute independent confirmation that no external sample
was incorporated.

---

## 7. Fonts and User Interface

### 7.1 DejaVu Sans

| Field | Information |
| --- | --- |
| Asset | DejaVu Sans |
| File | `assets/DejaVuSans.ttf` |
| Version | 2.37 |
| Creator | DejaVu Fonts contributors |
| Underlying typeface | Bitstream Vera |
| Additional glyph contributions | Tavmjong Bah / Arev |
| Source | [DejaVu Fonts](https://dejavu-fonts.github.io/) |
| Official download | [DejaVu Downloads](https://dejavu-fonts.github.io/Download.html) |
| Licence | [DejaVu Font Licence](https://dejavu-fonts.github.io/License.html) |
| Included notice | `assets/licenses/DejaVu-font.txt` |
| Usage | Captions, guidance, readable body text and interface presentation |
| Modification | No project-specific font modification documented |
| Verification | Font family, version and embedded licence metadata inspected |

The DejaVu licence permits use, copying and redistribution
subject to its applicable conditions.

The relevant copyright and permission notices must be retained.
Modified versions are subject to the upstream naming conditions,
and the fonts cannot be sold individually under the applicable
licence terms.

The current standalone licence notice includes the Bitstream
Vera terms. The font also contains embedded licence information
covering Arev contributions.

The complete upstream notice, including the Arev section, should
be retained alongside the font when distributing the game.

Official complete licence:

https://github.com/dejavu-fonts/dejavu-fonts/blob/master/LICENSE

### 7.2 Raylib Default Font

| Field | Information |
| --- | --- |
| Asset | Raylib built-in default font |
| Provider | Ramon Santamaria and raylib contributors |
| Source | [Raylib text implementation](https://github.com/raysan5/raylib/blob/6.0/src/rtext.c) |
| Licence reference | [Raylib 6.0 licence](https://github.com/raysan5/raylib/blob/6.0/LICENSE) |
| Usage | Default text rendering, fallback typography and interface headings |
| Distribution | Included through the raylib implementation rather than a separate font file |

Applicable raylib and bundled dependency notices should accompany
the distributed executable.

### 7.3 Interface Elements and Icons

The game's HUD, objective tracker, inventory, minimap, frequency
indicators, interaction brackets, health displays, puzzle
interfaces and combat indicators are implemented through custom
rendering procedures and the project-specific artwork described
in this document.

Relevant implementation files include:

| Source File | Responsibility |
| --- | --- |
| `src/ui.odin` | General HUD and interface rendering |
| `src/interaction_ui.odin` | Interaction prompts and selection feedback |
| `src/items.odin` | Inventory items and item-related presentation |
| `src/dispatch_display.odin` | Objectives and dispatch notifications |
| `src/adaptive_marker.odin` | Objective marker feedback |
| `src/carrier_lock.odin` | Musical puzzle interface |
| `src/station_display.odin` | Interactive station presentation |
| `src/text_ui.odin` | Text presentation and formatting |

No standalone external interface-icon pack was identified
in the final asset directory.

---

## 8. Original and AI-Assisted Assets

### 8.1 Developer Contributions

My contributions included the game's creative direction,
requirements, narrative concept, mechanical design, visual
preferences, development decisions, testing and iterative feedback.

I established the intended relationship between the player,
scanner, environment and enemy.

I also determined how the game's rooms should differ, how the
investigation should progress and how the final encounter should
combine previously introduced mechanics.

These contributions are distinct from manually drawing every
asset, composing every sound or independently writing every
implementation.

### 8.2 AI-Generated and AI-Assisted Artwork

After Checkpoint 4, AI assistance became particularly significant
in achieving the game's intended graphical presentation.

This included:

- Cemetery and underground facility artwork.
- Room-specific environments and material textures.
- Industrial furniture and equipment.
- Character and enemy artwork.
- The directional officer sprite sheet.
- Cinematic illustrations.
- Puzzle artwork and receiver illustrations.
- Lighting, atmospheric effects and environmental details.
- Promotional artwork and technical diagrams.

The development process involved AI-generated visual outputs
as well as AI-generated code that produced or assembled assets.

Where an AI-generated master was cropped, resized, normalized
or incorporated into a sprite atlas, the resulting asset is
identified as AI-assisted or AI-modified artwork.

The final artwork is not represented as entirely handcrafted.

**AI provider:** OpenAI

**Tools:** ChatGPT, Codex and image-generation features.

**Applicable terms:**

https://openai.com/policies/terms-of-use/

AI-assisted modification does not remove any licence requirements
associated with pre-existing third-party inputs.

### 8.3 Procedurally Generated Artwork and Audio

Several game assets are documented as produced through custom
generation scripts, including material textures, room artwork,
musical samples and synthesized sound effects.

The distinction between AI-generated media and procedural media
is important:

- AI-generated media refers to direct output from an image or
  other generative system.
- Procedural media refers to artwork or audio produced using
  programmed drawing, mathematical synthesis or generation rules.
- AI-assisted procedural media refers to procedural generation
  implemented or refined using AI-generated code.

The project contains examples of these different approaches.

The availability of a generated PNG or WAV does not establish
which approach produced every individual element within it.
Historical credits and original generation records are therefore
used where available.

### 8.4 Promotional and Documentation Assets

| Asset | File Location | Origin |
| --- | --- | --- |
| Promotional cover | `store/Blackout-Reveal.png` | AI-assisted promotional artwork based on the game |
| Underground exploration | `store/screenshots/01_underground_exploration.png` | Actual gameplay screenshot |
| Security rover | `store/screenshots/02_security_rover.png` | Actual gameplay screenshot |
| Hiding from Stalker | `store/screenshots/03_hiding_from_stalker.png` | Actual gameplay screenshot |
| Stalker pursuit | `store/screenshots/04_stalker_pursuit.png` | Actual gameplay screenshot |
| Boss danger zones | `store/screenshots/05_boss_danger_zones.png` | Actual gameplay screenshot |
| Gameplay trailer | `store/trailer.mp4` | Recorded gameplay edited with ChatGPT assistance |
| Architecture overview | `docs/architecture.svg` | AI-assisted technical diagram |
| Facility map | `docs/architecture-diagrams/facility-map.png` | Project artwork and room-connection visualization |
| Enemy state diagram | `docs/architecture-diagrams/stalker-fsm.png` | AI-assisted explanatory diagram |
| Data-driven design diagram | `docs/architecture-diagrams/data-driven-design.png` | AI-assisted explanatory diagram |
| Update/render diagram | `docs/architecture-diagrams/update-render-loop.png` | AI-assisted explanatory diagram |

The postmortem also contains the following gameplay captures:

| File | Description |
| --- | --- |
| `docs/postmortem-images/early-supply-storage.png` | Earlier environment design |
| `docs/postmortem-images/early-medical-laboratory.png` | Earlier laboratory presentation |
| `docs/postmortem-images/early-records-archive.png` | Earlier Archive presentation |
| `docs/postmortem-images/later-underground-reception.png` | Later visual direction |
| `docs/postmortem-images/musical-relay-puzzle.png` | Musical puzzle implementation |
| `docs/postmortem-images/stalker-pursuit.png` | Enemy pursuit |
| `docs/postmortem-images/final-boss-encounter.png` | Final encounter |

Gameplay screenshots depict the project's actual runtime artwork
and retain any applicable rights associated with the assets
visible in them.

The promotional cover is not represented as an unmodified
gameplay screenshot.

The trailer was assembled using recorded gameplay footage,
editing, captions, existing game audio and additional synthesized
horror effects with AI assistance.

The original trailer audio mix has not been independently
fingerprinted against external recordings. Any historical
commercial audio retained in the footage would require a
separate permissions review.

---

## 9. Third-Party Libraries and Development Tools

| Technology | Creator / Provider | Licence / Terms | Purpose |
| --- | --- | --- | --- |
| Odin | Ginger Bill and contributors | [zlib licence](https://github.com/odin-lang/Odin/blob/master/LICENSE) | Primary programming language and compiler |
| Raylib | Ramon Santamaria and contributors | [zlib licence](https://github.com/raysan5/raylib/blob/6.0/LICENSE) | Graphics, input, rendering and audio |
| LDtk | Sebastien Benard / Deepnight Games | [MIT licence](https://github.com/deepnight/ldtk/blob/master/LICENSE) | Early level-design workflow |
| Python | Python Software Foundation | [Python licence](https://docs.python.org/3/license.html) | Validation, packaging and development tools |
| Pillow | Pillow and PIL contributors | [Pillow licence](https://github.com/python-pillow/Pillow/blob/main/LICENSE) | Historical asset-generation and image-processing workflow |
| NumPy | NumPy developers | [BSD 3-Clause licence](https://github.com/numpy/numpy/blob/main/LICENSE.txt) | Historical mathematical and audio-generation workflow |
| Git | Git contributors | [Git licensing](https://git-scm.com/about/free-and-open-source) | Version control |
| GitHub | GitHub | [Terms of Service](https://docs.github.com/en/site-policy/github-terms/github-terms-of-service) | Repository hosting and development history |
| Visual Studio Code | Microsoft | [VS Code licence](https://code.visualstudio.com/license) | Source-code editing |
| ChatGPT | OpenAI | [OpenAI Terms of Use](https://openai.com/policies/terms-of-use/) | Development, design and documentation assistance |
| Codex | OpenAI | [Codex](https://openai.com/codex/) | Code generation, implementation and refinement |

The licences of development tools do not automatically apply
to artwork imported into those tools.

For example, LDtk's MIT licence does not establish permission
to redistribute an unrelated tileset used inside the editor.

When distributing a compiled executable, applicable Odin,
raylib and incorporated dependency notices should be preserved
for the actual versions used to build the release.

---

## 10. AI Assistance Disclosure

### 10.1 Assistants Used

| Assistant | Provider | Development Usage |
| --- | --- | --- |
| ChatGPT | OpenAI | Brainstorming, code generation, explanations, debugging, design review, testing assistance and documentation |
| Codex | OpenAI | Code implementation, modification, integration, system refinement and technical investigation |
| Image generation through ChatGPT | OpenAI | Project-specific artwork, visual concepts, asset preparation and promotional materials |

My development notes refer to High-reasoning configurations
and labels including GPT-6.2 Astra High and Sol 6.1 High.

These are the configurations recorded during development,
rather than independently verified identifiers for every
individual AI session.

Earlier planning notes also mention intended Claude-assisted
visual refinement. Those notes establish a plan, not confirmation
that Claude actually generated or modified the submitted files.
Any actual Claude assistance must also be disclosed if used.

### 10.2 AI Contributions Across Development Checkpoints

| Development Stage | AI Assistance |
| --- | --- |
| Checkpoint 1 | Game concept organization, GDD development, planning and mechanical exploration |
| Checkpoint 2 | Odin/raylib implementation assistance, entity management, movement and update/render organization |
| Checkpoint 3 | External data, resource loading, interaction systems and technical troubleshooting |
| Checkpoint 4 | Enemy behaviour, finite state machines, pursuit, navigation and mechanical refinement |
| Checkpoint 5 | Difficulty tuning, telemetry, playtest analysis, environmental improvements and interface redesign |
| Checkpoint 6 and final submission | Substantial assistance with gameplay implementation, artwork, puzzles, boss mechanics, guidance, narrative, audio, debugging and documentation |

The extent of AI assistance increased significantly after
Checkpoint 4, when I began reworking the game into a more
complete investigative survival-horror experience.

### 10.3 Gameplay Programming and Technical Implementation

AI assistance included generating, modifying and debugging
substantial portions of the game's implementation.

The following systems received development assistance:

| System | AI Contribution |
| --- | --- |
| Player movement | Movement implementation, collision behaviour and interaction refinement |
| Scanner | Three-frequency implementation, environmental activation and puzzle feedback |
| Puzzle systems | Calibration, musical authentication, security rover and progression requirements |
| Enemy AI | Finite state machine, awareness, pursuit, navigation, hiding and capture behaviour |
| Final boss | Combat implementation, danger-wave patterns, vulnerability, musical responses and recovery |
| Inventory | Item selection, contextual item use and progression dependencies |
| Checkpoints | Recovery logic, player lives, retry behaviour and persistent session progression |
| Player guidance | Contextual objectives, navigation markers, timed hints and onboarding |
| Balancing | External tuning configurations, difficulty multipliers and telemetry |
| Audio | Procedural synthesis assistance, resource integration, music mixing and horror feedback |
| Environment rendering | Room artwork, lighting, furniture, graphical layering and environmental presentation |
| User interface | HUD organization, text readability, interaction feedback and puzzle presentation |

My involvement included establishing the requirements,
determining the desired gameplay experience, evaluating
implementations, reporting issues, testing changes and
requesting revisions.

AI was used for implementation and asset production, not
solely as a reference for general programming explanations.

### 10.4 Environmental and Visual Design Assistance

One of my main goals during the later checkpoints was to
give every room a distinct visual and investigative identity.

I used AI extensively to help develop artwork, improve
environmental composition and implement rendering systems
that reflected the visual direction I wanted.

This included repeated refinement of lighting, furniture,
flooring, room-specific equipment, interface hierarchy and
enemy appearance.

Several iterations were necessary because the initial
implementations did not always match my intended visual
or gameplay requirements.

### 10.5 Testing and Debugging Assistance

AI helped investigate and address issues including:

- Invisible collision boundaries.
- Overlapping environmental objects.
- Ambiguous interaction targets.
- Incorrect or outdated objectives.
- Difficulty and pursuit balancing.
- Boss attack placement and recovery behaviour.
- Interface text overlap.
- Asset loading and resource management.
- Odin compilation issues.
- Automated validation and regression checks.

External human playtesting and developer testing were
separate activities from AI-assisted source-code review
and automated validation.

The available playtesting records are documented in:

[Playtest Notes](docs/playtest.md)

### 10.6 Documentation and Submission Assistance

AI assistance was also used in preparing and refining:

- The Game Design Document.
- README and installation instructions.
- Architecture documentation and diagrams.
- Playtesting documentation.
- Development walkthroughs.
- Source-code comments.
- The written postmortem.
- The store page and promotional artwork.
- Gameplay trailer editing.
- This attribution and licensing document.

The postmortem incorporates my own development experiences,
creative decisions and reflections, with AI assistance in
organization, wording and presentation.

It is not represented as having been written entirely
without assistance.

I remain responsible for reviewing the submitted work,
understanding its implementation and explaining the
technical decisions made throughout development.

---

## 11. Historical Third-Party Assets

The following externally sourced audio was identified in earlier
checkpoint attribution records.

These assets are not present in the audited final `assets/`
directory and are not referenced by the final runtime loaders.

### 11.1 Danganronpa Ambience

| Field | Information |
| --- | --- |
| Former file | `assets/ambience.mp3` |
| Recorded origin | Danganronpa soundtrack |
| Usage | Temporary background ambience during earlier development |
| Exact track | Not established |
| Original recording source | Not verified |
| Licence | No redistribution permission established |
| Final status | Removed from the audited final build |
| Replacement | Project-specific exploration music and ambience |

Official franchise reference:

[Spike Chunsoft — Danganronpa soundtrack information](https://www.spike-chunsoft.com/news/danganronpa-decadence-collectors-edition-remix-soundtrack-sampler-released/)

This reference identifies the commercial soundtrack franchise.
It does not establish the specific recording used or provide
a licence to redistribute the former project file.

### 11.2 Puppet Combo Pickup Sound

| Field | Information |
| --- | --- |
| Former file | `assets/pickup.mp3` |
| Recorded origin | Puppet Combo item pickup sound |
| Usage | Earlier item-collection feedback |
| Original creator | Exact recording creator not established |
| Licence | No redistribution permission established |
| Final status | Removed from the audited final build |
| Replacement | `assets/evidence_click.wav` |

A potentially relevant online upload was identified:

[Puppet Combo item pickup sound effect (HQ)](https://www.youtube.com/watch?v=VSahRoU0N7o)

The matching title makes this a possible source lead, not a
verified original source.

The upload's presence on YouTube does not establish that its
uploader owns the underlying sound or has authority to license it.

YouTube's standard licence does not provide a general permission
to extract and redistribute third-party game audio.

See:

[YouTube Licence Types](https://support.google.com/youtube/answer/2797468)

### 11.3 Earlier Chase Music

| Field | Information |
| --- | --- |
| Former file | `assets/monster_chase.wav` |
| Recorded origin | Project-specific synthesized chase loop |
| Source | Earlier checkpoint attribution |
| Final status | Superseded and absent from the audited final build |
| Replacement | `assets/lastcall_hunt.wav` |

The previous generator and its inputs are not available for
independent verification.

### 11.4 Historical Distribution

The absence of these files from the current asset directory
does not establish their absence from:

- Earlier Git commits.
- Repository tags.
- Historical GitHub releases.
- Previously distributed ZIP archives.
- Earlier gameplay recordings.

The current portable build script excludes `ambience.mp3`
and `pickup.mp3`.

Historical commercial-game audio must not be publicly
redistributed without appropriate permission.

---

## 12. Potential Licensed Replacement Assets

The following resources were researched as potential replacements
for assets whose provenance cannot be established.

**None of the following is claimed as an original source of the
current Signal Runner: Blackout assets.**

These resources are not credited as shipped assets because no
replacement has been made during this audit.

### 12.1 Environmental Replacement Options

| Asset Pack | Creator | Source | Published Licence | Potential Application |
| --- | --- | --- | --- | --- |
| 16x16 Pixel Art Graveyard Tileset | angrysnail | [itch.io asset page](https://angrysnail.itch.io/pixel-art-graveyard-tileset) | CC0 | Cemetery, graves and outdoor environmental details |
| Tiny Dungeon | Kenney | [Official asset page](https://kenney.nl/assets/tiny-dungeon) | CC0 | Top-down dungeon architecture, walls and environmental objects |
| Sci-Fi Facility Asset Pack | OpenGameArt contributor; confirm creator before adoption | [OpenGameArt asset page](https://opengameart.org/content/sci-fi-facility-asset-pack) | Listed as CC0 | Laboratory and facility environment replacement |
| Lab Decors Tileset | OpenGameArt contributor; confirm creator before adoption | [OpenGameArt asset page](https://opengameart.org/content/lab-decors-tileset) | Listed as CC0 | Laboratory equipment and decorative objects |

The OpenGameArt facility and laboratory listings were identified
as candidates through indexed asset pages. Their complete author
and download records should be checked before adoption.

The existing project-specific room atlases should not be
attributed to these packs without evidence establishing a match.

### 12.2 Audio Replacement Options

| Asset | Creator | Source | Published Licence | Potential Application |
| --- | --- | --- | --- | --- |
| Ambient Horror Track 01 | Cleyton Kauffman | [OpenGameArt asset page](https://opengameart.org/content/ambient-horror-track-01) | CC0 | Exploration or title-screen atmosphere |
| Interface Sounds | Kenney | [Official asset page](https://kenney.nl/assets/interface-sounds) | CC0 | Scanner, inventory and objective feedback |
| Impact Sounds | Kenney | [Official asset page](https://kenney.nl/assets/impact-sounds) | CC0 | Metallic impacts, machinery and environmental effects |
| Growl | VisualPony | [Freesound recording](https://freesound.org/people/VisualPony/sounds/269116/) | CC0 | Stalker growl or enemy feedback |
| A Lurking Evil | OpenGameArt contributor; confirm creator before adoption | [OpenGameArt asset page](https://opengameart.org/content/a-lurking-evil-horror-ambience) | Listed as CC0 | Horror ambience or tension |

The Cleyton Kauffman asset page supplies the following
credit information:

Music by Cleyton Kauffman  
https://soundcloud.com/cleytonkauffman

The assets listed as CC0 can generally be used, modified and
redistributed without mandatory attribution, subject to the
scope of the dedication and any separate third-party rights.

For academic transparency, the original author and asset
page should still be recorded if any such asset is adopted.

Official CC0 terms:

https://creativecommons.org/publicdomain/zero/1.0/

### 12.3 Other Asset Libraries and Licence Restrictions

| Platform | Licence Considerations |
| --- | --- |
| Freesound | Check each individual recording. CC0, CC BY and other licences may impose different conditions. |
| Pixabay | Its content licence restricts standalone redistribution. Including an unchanged downloadable asset in a public source repository may create a licensing concern. |
| OpenGameArt | Different assets may use CC0, CC BY, CC BY-SA, GPL or other licences. Check the specific asset. |
| itch.io | Each creator establishes the usage conditions of their asset pack. Purchasing a pack does not necessarily permit redistribution of its source files. |
| Kenney | The replacement packs identified above are published under CC0. |
| YouTube | Public availability does not imply reuse permission. Verify the recording's rights holder and actual licence. |
| GitHub | A public repository does not automatically grant permission to reuse its contents. Check the applicable licence file. |

Relevant licensing information:

- [Pixabay Content Licence](https://pixabay.com/service/license-summary/)
- [Creative Commons Attribution 4.0](https://creativecommons.org/licenses/by/4.0/)
- [Creative Commons CC0](https://creativecommons.org/publicdomain/zero/1.0/)
- [YouTube Licence Types](https://support.google.com/youtube/answer/2797468)

For example, the Horror Laboratory Tileset published by
Manic Pixel Dream Girl permits use and modification in games
but prohibits redistribution of the asset pack, including
modified versions.

[Horror Laboratory Tileset](https://manicpixeldreamgirl.itch.io/horror-laboratory)

It is therefore a visual reference or possible licensed
game-production resource, not an automatically suitable
replacement for raw assets in a public GitHub repository.

When selecting replacement assets for an academic repository,
CC0 or another licence that expressly permits the required
redistribution is preferable.

---

## 13. Copyright and Distribution

### 13.1 Project Materials

The game's creative direction, project-specific implementation,
narrative, documentation and artwork were developed for
Signal Runner: Blackout, including the disclosed AI contributions.

No claim is made that every individual component was produced
without external assistance.

Third-party materials retain their respective rights and
licensing conditions.

### 13.2 AI Output

Under the applicable OpenAI Terms of Use, ownership of
generated output is assigned to the user as between the user
and OpenAI, to the extent permitted by applicable law.

This provides the relevant contractual basis for the use
of confirmed OpenAI-generated project artwork.

It does not independently establish:

- Copyright protection for every AI-generated asset.
- Exclusive ownership of generated content.
- Permission to reuse copyrighted third-party inputs.
- That every generated output is unique.
- That an unidentified external asset can be redistributed.

### 13.3 Public Repository and Playable Release

Public distribution of a source repository and a playable
release may involve different licensing obligations.

For example, an asset licence may allow incorporation
into a finished game but prohibit redistribution of the
standalone editable artwork or audio file.

The public source repository must therefore be reviewed
against the permissions applicable to the raw files it
contains, not only the compiled game.

### 13.4 Project Licence

This attribution document records the available licensing
information for the game's components.

It does not independently grant a general open-source
licence covering the entire project.

No blanket MIT, GPL, Creative Commons or public-domain
licence is asserted for assets whose ownership or
redistribution conditions have not been established.

---

## 14. Outstanding Verification

### 14.1 Audit Results

| Category | Inventory Status | Licence / Provenance Status |
| --- | --- | --- |
| Environmental artwork | Accounted for | AI-assisted and procedural provenance documented; original inputs require confirmation |
| Character and enemy sprites | Accounted for | Project-specific creation recorded; original masters require confirmation |
| Sound effects | Accounted for | Project-specific synthesis recorded; historical generation inputs require confirmation |
| Background and encounter music | Accounted for | Project-specific composition recorded; external sample provenance requires confirmation |
| DejaVu Sans | Verified | Upstream licence identified; complete notices should be retained |
| Historical commercial audio | Absent from audited final build | Redistribution permission not established |
| Development libraries | Identified | Applicable version and dependency notices must accompany releases |
| Promotional material | Accounted for | Underlying asset rights and trailer audio should be reviewed |

All 69 asset-directory files have been identified and
reconciled with the recorded inventory.

Inventory completeness is not equivalent to complete
licensing clearance.

### 14.2 Remaining Verification Tasks

- [ ] Confirm whether any downloaded artwork or sprite sheet
  contributed to the final environmental or character atlases.

- [ ] Recover the historical generation scripts or original
  working records where available.

- [ ] Confirm the generation inputs of inherited sound effects
  and synthesized music.

- [ ] Verify the original masters used for the officer,
  Stalker, industrial fixtures and cinematic artwork.

- [ ] Preserve the complete upstream DejaVu licence,
  including applicable Arev notices.

- [ ] Check earlier Git commits, tags and releases for
  `ambience.mp3` and `pickup.mp3`.

- [ ] Review the final gameplay trailer for any retained
  historical commercial-game audio.

- [ ] Confirm whether Claude or another AI assistant was
  actually used beyond the documented OpenAI tools.

- [ ] Verify applicable notices for the exact Odin and
  raylib distribution used in the playable release.

- [ ] Update this attribution if additional assets are
  introduced or existing assets are replaced.

Where the required redistribution permission cannot be
established, the relevant material should be replaced with
properly licensed content or withheld from public distribution.

No source code or assets were changed as part of this
attribution review.

---

## 15. References and Acknowledgements

### 15.1 Creative Influences

The following games and media influenced the game's
creative direction and mechanical design.

| Inspiration | Design Influence |
| --- | --- |
| Ao Oni | Interconnected-room horror, enemy pursuit, hiding and unsettling encounters |
| Pokemon X and Y | RPG exploration, environmental interaction and readable player actions |
| The Legend of Zelda: Ocarina of Time | Musical interaction, pattern recognition and puzzle progression |
| Elden Ring | Learnable enemy patterns and rewarding repeated attempts |
| Dark Souls | Boss encounter structure, timing and mechanical mastery |
| Mission: Impossible | Earlier laser-navigation and infiltration concept |
| Cuphead | Earlier ideas involving projectile avoidance and boss counterattacks |
| INSIDE | Environmental storytelling and atmosphere |
| Mark of the Ninja | Enemy awareness and readable stealth behaviour |
| Portal | Introducing, varying and combining gameplay rules |
| Call of Duty | Objective visibility and navigation feedback |
| Minecraft | Player-facing clarity and recognizable interaction systems |
| Spider-Man (PS3) | Objective presentation and player direction |

These references acknowledge creative and mechanical inspiration.

They are not presented as sources of licensed character sprites,
music, game maps or source code for the final implementation.

Historical exceptions concerning commercial-game audio are
disclosed separately in Section 11.

### 15.2 Official Licence References

| Resource | Reference |
| --- | --- |
| OpenAI Terms of Use | https://openai.com/policies/terms-of-use/ |
| DejaVu Fonts | https://dejavu-fonts.github.io/License.html |
| Odin Licence | https://github.com/odin-lang/Odin/blob/master/LICENSE |
| Raylib Licence | https://github.com/raysan5/raylib/blob/6.0/LICENSE |
| LDtk Licence | https://github.com/deepnight/ldtk/blob/master/LICENSE |
| Pillow Licence | https://github.com/python-pillow/Pillow/blob/main/LICENSE |
| NumPy Licence | https://github.com/numpy/numpy/blob/main/LICENSE.txt |
| Python Licence | https://docs.python.org/3/license.html |
| Creative Commons CC0 | https://creativecommons.org/publicdomain/zero/1.0/ |
| YouTube Licensing | https://support.google.com/youtube/answer/2797468 |
| Pixabay Licensing | https://pixabay.com/service/license-summary/ |

### 15.3 Supporting Project Documentation

- [README](README.md)
- [Game Design Document](docs/gdd.md)
- [Technical Architecture](docs/architecture.md)
- [Architecture Diagram](docs/architecture.svg)
- [Playtest Notes](docs/playtest.md)
- [Development Postmortem](docs/postmortem.md)
- [Historical Attribution](docs/history/ATTRIBUTION-checkpoints.md)
- [Asset Inventory and SHA-256 Hashes](docs/history/assets.csv)
- [Release Review](docs/history/Release-review.md)
- [Store Page](store/store.md)

### 15.4 Final Acknowledgements

I would like to acknowledge the developers and contributors
behind Odin, raylib, LDtk and the open-source development
tools used throughout this project.

I also thank Daniel Gregic, Binyam Yohannes and the other
individuals who participated in playtesting and provided
feedback regarding the game's mechanics, difficulty,
environmental interactions and player guidance.

Their feedback helped shape the transition from the
earlier scanner-based prototype into a more complete
investigative survival-horror experience.

OpenAI ChatGPT, Codex and image-generation tools provided
substantial assistance throughout development, particularly
during the later checkpoints.

Their contributions to implementation, artwork, debugging,
audio production, testing and documentation are acknowledged
throughout this document.

---

**Signal Runner: Blackout**  
Developed by Brandon D'sa  
Ontario Tech University — Fall 2026
