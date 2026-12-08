# Signal Runner: Blackout — Technical Architecture

**Developer:** Brandon D'sa · **Course:** CSCI 4160U — Game Development · **Stack:** Odin, raylib, JSON

This guide explains how the twelve-room investigative horror game is implemented, how its systems share state, and why its major programming techniques are useful. The diagrams are subsystem and gameplay views, not exhaustive call graphs.

> **Source scope:** checked against the supplied `Signal-Runner-Final-Update.zip` (41 Odin source files), and compared with `Current-Developer-Project.zip`. The later archive includes the revised Notes, guidance and boss feedback systems. The developer's local repository may contain subsequent comments or edits. The file links below target the repository layout rather than unstable line numbers.

## Contents

- [System overview](#1-system-overview)
- [World layout and progression](#2-world-layout-and-progression)
- [Three presentation techniques](#3-three-presentation-techniques)
- [Core gameplay systems](#4-core-gameplay-systems)
- [Additional programming techniques](#5-additional-programming-techniques)
- [Complete source module index](#6-complete-source-module-index)
- [Architectural decisions and trade-offs](#7-architectural-decisions-and-trade-offs)
- [Development evolution](#8-development-evolution)
- [Testing, limitations and maintenance](#9-testing-limitations-and-maintenance)

## 1. System overview

[![High-level software architecture](architecture.svg)](architecture.svg)

*Figure 1. The application initializes resources and configuration, updates shared game state, mixes sound and renders a frame. The lower modules summarize the subsystems that operate on that state. Offline tools support development rather than running in the game loop.*

The game is a procedural, state-based application written in Odin. All gameplay source files use `package main`. The files divide responsibilities without introducing a separate engine, service layer or component framework. raylib supplies the window, graphics, keyboard and mouse input, collision helpers, timing and audio APIs.

The central `Game` struct in [`game.odin`](../src/game.odin) holds the current room and application state, a fixed entity array, the player index, progression and inventory information, enemy state, boss state, guidance state, tuning and a pointer to shared resources. Procedures receive `^Game` when they need to read or mutate this state. The player-facing output comes from rendering and audio procedures that inspect the resulting state.

### Repository organization

| Path | Responsibility |
| --- | --- |
| [`src/`](../src/) | Odin gameplay, rendering, input, audio and state management. |
| [`assets/`](../assets/) | Textures, sprites, sounds, music and font resources loaded by the game. |
| [`data/levels/`](../data/levels/) | Twelve room definitions: objects, positions, bounds and exit destinations. |
| [`data/`](../data/) | Active tuning profile and preserved before/after configurations. |
| [`docs/`](.) | Design, architecture, playtest and postmortem documentation. |
| [`telemetry/`](../telemetry/) | CSV snapshots and playtesting records. |
| [`tools/`](../tools/) and [`tests/`](../tests/) | Offline validation, playback tests and portable build support. |
| [`store/`](../store/) | Promotional material and real gameplay captures, not runtime resources. |
| [`ATTRIBUTION.md`](../ATTRIBUTION.md) | AI usage, asset provenance and licensing. |

## 2. World layout and progression

[![Facility connection map showing all twelve rooms](architecture-diagrams/facility-map.png)](architecture-diagrams/facility-map.png)

*Figure 2. Supplied facility map using room artwork. Lines represent room adjacency, not a continuous floor plan or an unrestricted route. Doors can require items or completed puzzles.*

The topology matches `PASSAGES` in [`case_leads.odin`](../src/case_leads.odin): the cemetery connects to Reception; Reception branches to Security, Storage and Archive; Security connects to Laboratory; Laboratory connects to Detention; Archive connects to Bathroom and Maintenance; Detention also connects to Maintenance; Maintenance branches to Processing and Containment; Containment connects to Final Investigation. There are twelve undirected links (24 directions). The map is numbered by room identity rather than the order in which every room must be visited.

| Stage | Gameplay purpose |
| --- | --- |
| Cemetery and Reception | Establish investigation, teach interaction, restore power and commission scanner. |
| Security, Archive, Laboratory, Bathroom, Storage | Gain access, locate records, calibrate receivers and explore evidence. Bathroom and Storage provide additional exploration. |
| Detention, Maintenance, Processing | Resolve dependencies, investigate people, operate relay and optional processing mechanisms. |
| Containment | Calibrate nodes, discover experiment evidence and reach the last room. |
| Final Investigation | Complete required evidence and the five-heart confrontation, transmit case and escape. |

The map is useful for understanding both level design and navigation code. `room_path()` resolves a `Room_ID` to a JSON file; `change_room()` loads that destination and manages arrival and pursuit. The guidance system separately finds an available next passage using the room graph and gate predicates. Adjacency alone never guarantees that a door is unlocked.

## 3. Three presentation techniques

These are the three techniques covered in the final presentation: **finite state machines, data-driven design, and update/render separation**. Each is implemented directly in the project.

### 3.1 Finite state machines — Stalker behaviour

[![Simplified Stalker state machine from the presentation](architecture-diagrams/stalker-fsm.png)](architecture-diagrams/stalker-fsm.png)

*Figure 3. Original presentation illustration of the eight behaviours. This is a conceptual simplification; its direct transitions are not an exact copy of the implementation. The source-accurate normal transition flow is below.*

```mermaid
flowchart TD
    D[Dormant] -->|Respawn timer| P[Patrol]
    P -->|Sees player| S[Suspicious]
    S -->|Sight confirmed| A[Alert]
    S -->|Sight lost| I[Investigate]
    A -->|Confirmation ends| C[Chase]
    A -->|Sight lost| I
    C -->|Lost-player timer expires| I
    I -->|Reaches last seen / timeout| Q[Search]
    I -->|Reacquires player| S
    Q -->|Sees player| S
    Q -->|Search expires| E[Disengage]
    E -->|Sees player| S
    E -->|Returns or times out| D
```

*Normal within-room transitions from `update_enemy_ai()`. Noise attraction, room-entry pursuit, capture and boss-specific overrides are additional paths outside this diagram.*

**Implementation:** [`states.odin`](../src/states.odin) defines `Enemy_State`; [`ai.odin`](../src/ai.odin) defines `Enemy_AI`, `enemy_set_state()`, `enemy_can_see_player()` and `update_enemy_ai()`. The eight states are Dormant, Patrol, Suspicious, Investigate, Alert, Chase, Search and Disengage.

```odin
Enemy_State :: enum {
    DORMANT,
    PATROL,
    SUSPICIOUS,
    INVESTIGATE,
    ALERT,
    CHASE,
    SEARCH,
    DISENGAGE,
}
```

*Exact excerpt: `src/states.odin`.*

Each state defines its own action and conditions for changing behaviour. During a chase, visibility refreshes the last known player position; breaking sight for long enough causes an investigation rather than allowing the creature to know the player's location indefinitely. Searching and disengaging give the player opportunities to hide or escape. Cross-room pursuit uses delayed arrivals and its own checks.

**Why this technique:** The design goal was a believable enemy rather than a permanent homing projectile. An enum and explicit switch make behavioural rules easier to inspect and tune. This demonstrates state machines, conditional transitions, timers and movement steering. A trade-off is that more transitions and special cases make it harder to reason about every possible encounter; transition testing and debug displays become important.

### 3.2 Data-driven design — room definitions and tuning

[![Data-driven design from the presentation](architecture-diagrams/data-driven-design.png)](architecture-diagrams/data-driven-design.png)

*Figure 4. External level and tuning JSON feed the gameplay procedures rather than requiring every coordinate and balance parameter to be hardcoded.*

**Implementation:** [`data.odin`](../src/data.odin) contains `Tuning`, `Level_Data`, `load_tuning()`, `sanitize_tuning()`, `room_path()` and `load_level_file()`. [`balance.odin`](../src/balance.odin) assigns rooms to difficulty stages and derives enemy parameters.

`load_level_file()` reads and unmarshals JSON, resolves string identifiers to enum values, resets the active room entity array and constructs entities. It stores destination rooms and arrival coordinates on door entities. Progress flags remain in `Game`, rather than being reset every time a room is loaded.

| Parameter | Before | After |
| --- | ---: | ---: |
| Player speed | 155 | 155 |
| Stalker base patrol speed | 72 | 70 |
| Stalker base chase speed | 142 | 138 |
| Detection range | 250 | 235 |
| Hearing range | 360 | 340 |
| Alert duration (seconds) | 0.62 | 0.78 |
| Lost-player delay (seconds) | 1.35 | 1.75 |
| Search duration (seconds) | 4.2 | 4.8 |
| Recovery protection (seconds) | 2.6 | 3.2 |

Sources: [`tuning_before.json`](../data/tuning_before.json), [`tuning_after.json`](../data/tuning_after.json). These are configuration values, not measurements of improvement. Effective speeds also depend on room stage and difficulty. The active file is [`tuning_active.json`](../data/tuning_active.json), loaded at startup and reloadable using F5.

**Why this technique:** Room positions and balance can be changed separately from core logic. It supports iteration and controlled tuning comparisons, a key course concept. However, new entity types and puzzle rules still require Odin code; this is not a completely data-authored engine. JSON coordinates must also remain consistent with the art and collision model.

### 3.3 Update and render separation — the frame loop

[![Update and render flow from the presentation](architecture-diagrams/update-render-loop.png)](architecture-diagrams/update-render-loop.png)

*Figure 5. Input and elapsed frame time feed simulation; sound is mixed and the resulting state is drawn each frame.*

**Implementation:** [`main.odin`](../src/main.odin) orchestrates the loop; [`game.odin`](../src/game.odin) contains `update_game()`, `update_playing()` and `render_game()`; [`score.odin`](../src/score.odin) contains `update_sound_mix()`.

```odin
    for !rl.WindowShouldClose() {
        dt := min(rl.GetFrameTime(), 1.0/20.0)


        // Pass 1: gameplay, puzzles, room transitions, survival and enemy AI.
        update_game(&game, dt)
        update_sound_mix(&game,dt)

        // Pass 2: render the resulting state.
        rl.BeginTextureMode(frame)
        render_game(&game)
        rl.EndTextureMode()
        rl.BeginDrawing()
        rl.ClearBackground(rl.BLACK)
        rl.DrawTexturePro(frame.texture, {0,0,WINDOW_WIDTH,-WINDOW_HEIGHT}, presentation_rect(), {0,0}, 0, rl.WHITE)
        rl.EndDrawing()
    }
```

*Exact excerpt: `src/main.odin`.*

The target is 60 FPS. `dt` is variable and capped at 0.05 seconds; this reduces extreme movement jumps but is not a fixed-timestep physics simulation. Input is polled in update procedures. The frame is rendered to a logical 1100 × 656 texture and fitted into the current window using `presentation_rect()`; the native resolution is not the same as the store screenshot resolution.

**Why this technique:** Changing HUD layout or artwork need not change movement or puzzle logic. It makes it easier to isolate gameplay problems and supports the course's game-loop and delta-time concepts. The systems still share a mutable `Game` struct and are not entirely isolated; the design does not imply multithreaded rendering, a pure functional renderer or a fixed timestep.

## 4. Core gameplay systems

### 4.1 Movement, entities and collisions

The player is an entry in the fixed `Entity` array, which supports up to `MAX_ENTITIES = 160` in a loaded room. `Entity_Kind` identifies walls, doors, the player, interactive props and other object types. `Entity` stores a position, size, velocity, active flag and optional target/interaction metadata. This is a straightforward tagged-entity model, **not** a full entity-component-system (ECS).

[`game.odin`](../src/game.odin) uses `update_player_facing_and_velocity()` to read WASD/arrow input and normalize diagonal velocity. `move_player_with_collision()` tries X and then Y separately, using `player_collides_world_at()` and raylib `CheckCollisionRecs()`. A blocked axis can still allow motion along the other axis, producing wall sliding. `resolve_player_overlap()` attempts to move out of small initial overlaps. [`entities.odin`](../src/entities.odin) supplies `entity_rect()` and `add_entity()`.

**Course concepts:** vectors, normalization, delta time, axis-aligned bounding boxes (AABB), collision response and bounded arrays. This avoids the complexity of a general physics engine, but art and hitboxes can disagree and fast movement or unusual geometry need regression checks. F8 displays collision geometry.

### 4.2 Scanner, interactions and puzzles

```mermaid
flowchart TD
    Input[1 / 2 / 3 selects band] --> Mode[Scanner_Mode]
    F[F pulse] --> Pulse[handle_scanner_pulse]
    Mode --> Pulse
    E[E contextual action] --> Target[Active nearby entity]
    Q[Q cycles targets] --> Target
    Target --> Action[handle_entity_interaction or modal selector]
    Pulse --> Rule[Range, band and puzzle-specific rule]
    Action --> Rule
    Rule -->|Valid| Progress[Update flags / items / evidence]
    Rule -->|Wrong or blocked| Feedback[Prompt, sound or clue]
    Progress --> Leads[Recompute active lead and access]
    Progress --> Feedback
```

*Figure 6. Two interaction paths converge on puzzle-specific rules; a musical station uses a modal state machine rather than the ordinary pulse loop.*

[`puzzles.odin`](../src/puzzles.odin) defines `find_interaction_candidates()`, `refresh_interaction_target()`, `cycle_interaction_target()`, `handle_entity_interaction()` and `handle_scanner_pulse()`. Candidate selection uses distance to entity bounds and eligibility checks. Gold brackets and specific prompts show the selected target before E is pressed. On the surface, key 1 toggles the original red barrier; underground, the three keys select red power, blue evidence or yellow access. F pulses; some receivers, panels and doors require E instead.

Puzzle examples include `calibrate_security_sequence()`, `calibrate_lab_receiver()` and `calibrate_containment_node()`. The Lab tracks three independently matched receivers; containment uses individual node completion. [`carrier_lock.odin`](../src/carrier_lock.odin) implements LISTEN/REPLY/REFUSED/ACCEPTED/RELEASED phases and `accept_carrier_note()` validates one tone at a time. Completed calls are retained. [`field_stations.odin`](../src/field_stations.odin) implements scanner commissioning, relay calls and a rover challenge with `update_station()` and `drive_rover()`.

The scanner supplies a consistent input vocabulary while specific puzzles add different rules. Feedback is handled with sounds, progress indicators and contextual messages, and incorrect submissions can be counted or attract the enemy depending on the puzzle. The trade-off is more explicit rule branches and modal interactions to test.

### 4.3 Inventory, evidence and gated progression

[`items.odin`](../src/items.odin) defines typed item and container IDs and handles search, equip, pickup and item-use selection. `inventory_has()`, `inventory_add()`, `inventory_remove()` and `try_use_item_on_target()` manage ownership and valid use. [`evidence.odin`](../src/evidence.odin) provides an evidence index with `evidence_add()` and `evidence_has()`; [`case_story.odin`](../src/case_story.odin) handles the four people and their encounters.

[`case_leads.odin`](../src/case_leads.odin) stores lead definitions, evaluates completion through `lead_done()` and `active_lead()`, and evaluates access using `gate_steps()`, `can_enter_room()` and `passage_open()`. The final evidence check requires the archive records, personal effects, experiment log and all four person leads; the ending has additional encounter and transmission requirements.

This is predicate-based progression: the next action is derived from the current flags instead of only a linear room counter. It allows revisiting rooms but requires careful maintenance of dependencies so no sequence creates a softlock.

### 4.4 Stalker navigation and cross-room chase

In addition to the FSM described above, `enemy_velocity_to_target()` in [`navigation.odin`](../src/navigation.odin) attempts direct collision-clear steering first. If blocked, `build_route()` runs Dijkstra over visible expanded obstacle corners. Each candidate edge checks the enemy footprint using `clear_route()`. A 16-unit grid supports walkable spawn selection; the pursuit algorithm is **not A\***. The cached navigation data is rebuilt when the room or relevant gate/bridge/barrier state changes.

`enemy_on_room_change()` and `spawn_enemy_from_door()` in [`ai.odin`](../src/ai.odin) handle delayed arrivals. [`incident_field.odin`](../src/incident_field.odin) supplies `connected_pursuit()`. Sight and last-known-position memory, fixture lures and hiding interact with the FSM. This supports the intended tension across rooms while avoiding constant full-facility simulation. The corner graph is suitable for authored small rooms; a larger or highly dynamic map would benefit from more scalable navigation and stronger invalidation tests.

### 4.5 Final encounter — Subject C-17 / Evidence Mirror

```mermaid
flowchart TD
    Start[ARM / TRANSFORM] --> Hunt[HUNT]
    Hunt --> Warn[WARN: danger wave]
    Warn -->|More pulses| Warn
    Warn -->|Survive last pulse| Open[EXPOSED]
    Warn -->|Unprotected hit| Capture[Capture / checkpoint recovery]
    Open -->|Window expires| Hunt
    Open -->|Enough valid shots| Stagger[STAGGER]
    Stagger --> Down[DOWN: 5 seconds]
    Down -->|E in range| Listen[LISTEN]
    Down -->|Timer expires| Hunt
    Listen --> Reply[REPLY: echo tones]
    Reply -->|R replay| Listen
    Reply -->|Wrong note| Recover[RECOVER]
    Reply -->|Correct, more hearts| Recover
    Recover --> Hunt
    Reply -->|Fifth correct call| Released[RELEASED]
    Released --> Finish[Complete transmission / escape]
```

*Figure 7. Simplified boss control flow. The fifth reply releases the encounter; transmission and escape are later progression actions. Modal withdrawal is omitted for clarity.*

[`c17_link.odin`](../src/c17_link.odin) defines `Link_Phase` and `Mirror_Link`, with `open_mirror_link()`, `update_link_world()`, `fire_carrier_sidearm()` and `advance_link_modal()`. The five calls use fixed tone patterns of increasing length, so a player can learn them on retries. A shot needs alignment, clear cover and the EXPOSED phase. Hits required per plate are 2, 3, 3, 3, 3. After enough hits, the boss staggers and then grants five seconds to approach and press E. The musical reply itself is not timed. Wrong notes or a missed knockdown window return the player to combat without erasing completed hearts.

[`mirror_waves.odin`](../src/mirror_waves.odin) controls attack placement with `arm_wave()`, `place_mark()`, `wave_contains()` and `wave_exit()`. Five plates have danger-mark caps of 8, 11, 14, 17 and 20 and pulse counts of 1, 2, 2, 3 and 4. Each new pulse starts at the player's position at placement time, rather than following them continuously. The code attempts to reserve a reachable refuge before adding more marks; this is a geometric check, not proof that every player will react in time.

**Concepts:** a second state machine, phase-dependent hit validation, line-of-sight geometry, cooldowns, deterministic note sequences and constrained hazard placement. The boss uses the existing navigation, scanner vocabulary, shared resources and checkpoint systems, rather than requiring a second standalone game.

### 4.6 Difficulty and external tuning

[`balance.odin`](../src/balance.odin) maps rooms to five balance stages and computes effective enemy parameters. The active JSON has stage multipliers 0.75, 0.88, 1.00, 1.12 and 1.06, compared with 1.00 throughout the before profile. Story, Field and Night shift are separate player-selected difficulty modes in [`case_story.odin`](../src/case_story.odin), and the boss also has difficulty-specific warning times and vulnerability windows.

The result is a combination of global tuning, room-stage scaling and selected difficulty. The boss tables remain in code, so not every parameter is externalized. See [playtesting and balancing](playtest.md) for the before/after configuration comparison and its evidence limits.

### 4.7 Objectives, navigation assistance and player feedback

The guidance system uses the same progression flags as the game. [`case_leads.odin`](../src/case_leads.odin) uses breadth-first search in `next_passage()` to find an available next room. [`dispatch_guidance.odin`](../src/dispatch_guidance.odin) locates the next target and builds a collision-aware in-room route through `update_field_route()`. [`adaptive_marker.odin`](../src/adaptive_marker.odin) tracks marker visibility and history; [`dispatch_display.odin`](../src/dispatch_display.odin) renders the objective header and route; [`field_notes.odin`](../src/field_notes.odin) presents clues, scanner notes and evidence.

The later update separates three controls: G changes written guidance (Guided, Assisted, Immersive), J changes marker preference (Always, Adaptive, Off), and K toggles timed nudges. B requests a temporary route cue. N opens Notes; the older standalone H lead control was consolidated into it in this archive. Pursuit can suppress guidance that would distract from survival. This separation helps a first-time player without forcing the same amount of direction on every player.

The system was refined after playtesters became lost or struggled to identify objects. Its main limitation is that guidance quality depends on accurate progression predicates and readable text within limited HUD space.

### 4.8 Rendering, audio and horror effects

World art combines room atlas textures and procedural drawing in [`facility_art.odin`](../src/facility_art.odin), [`annex_art.odin`](../src/annex_art.odin) and [`room_presentation.odin`](../src/room_presentation.odin). `draw_room_background()` and `draw_active_lighting()` give rooms a distinctive appearance. [`ui.odin`](../src/ui.odin) and [`interaction_ui.odin`](../src/interaction_ui.odin) draw the HUD, menus and prompts. [`score.odin`](../src/score.odin) selects music cues using `score_for()` and updates playback in `update_sound_mix()`; [`field_atmosphere.odin`](../src/field_atmosphere.odin) handles positional sounds, lures and room accents. [`field_radio.odin`](../src/field_radio.odin) supports settings feedback and horror controls.

The runtime art layer and collision layer are separate. A polished room image does not itself determine traversability; authored entity bounds do. Audio reacts to state and gameplay actions rather than needing to be loaded again on each encounter. Reduced effects preserve necessary gameplay communication while limiting selected scare effects.

### 4.9 Level loading, capture, checkpoint and ending

```mermaid
flowchart TD
    Boot[New case] --> Load[load_level_file]
    Load --> Play[PLAYING]
    Play -->|Door allowed| Change[change_room]
    Change --> Load
    Play -->|Checkpoint milestone| Check[set_checkpoint stores Room_ID]
    Check --> Play
    Play -->|Ordinary capture| Scare[JUMPSCARE]
    Scare --> Life[resolve_player_capture: deduct life]
    Life -->|Lives left| Respawn[respawn_at_checkpoint]
    Life -->|No lives left| Over[GAME_OVER]
    Over -->|R: restore lives| Respawn
    Over -->|Enter: fresh case| Boot
    Respawn --> Load
    Play -->|Case transmitted| Escape[Timed return to surface]
    Escape -->|Failure| Retry[Escape retry]
    Retry --> Escape
    Escape -->|Surface call box| End[ENDING / credits]
```

*Figure 8. Session recovery and ending flow. This abstracts the intermediate cinematic and modal states; checkpoints reload a room without resetting the entire case.*

[`puzzles.odin`](../src/puzzles.odin) stores the checkpoint room:

```odin
set_checkpoint :: proc(game: ^Game, room: Room_ID) {
    if game.checkpoint_room!=room {game.dispatch.checkpoint_pending=true}
    game.checkpoint_room = room
}
```

*Exact excerpt from `src/puzzles.odin`.*

[`game.odin`](../src/game.odin) manages `begin_jumpscare()`, `resolve_player_capture()` and `respawn_at_checkpoint()`. An ordinary capture removes one life; if lives remain, the game reloads the checkpoint room, ends active pursuit and grants temporary protection. Game Over allows R to retry with three lives or Enter to start over. Inventory and investigation flags survive checkpoint reloads, but quitting does not preserve them to disk.

[`last_call.odin`](../src/last_call.odin) starts a separate 30-second evacuation using `start_flight()`, checks the timer with `advance_escape()` and handles failure with `escape_failed()`. Cinematics and credits are managed in [`case_story.odin`](../src/case_story.odin). The separate ending retry prevents the ordinary capture loop from overriding the return sequence.

## 5. Additional programming techniques

### 5.1 Resource lifetime management

```mermaid
flowchart LR
    A[assets: PNG / WAV / TTF] --> B[load_resources at startup]
    B --> C[Resources struct]
    C --> D[Game holds pointer to Resources]
    D --> E[Draw and play repeatedly]
    E -->|Window closes| F[unload_resources]
    F --> G[Close audio and window]
```

*Figure 9. Resource ownership and lifetime. The render texture is separately owned by `main()`.*

The exact resource initialization in `main.odin` is:

```odin
    // CP3 resource-pipeline requirement remains intact: load once, share everywhere.
    resources := load_resources()
    defer unload_resources(&resources)
```

[`resources.odin`](../src/resources.odin) defines `Resources`, `load_resources()` and `unload_resources()`. Odin's `defer` ensures cleanup on scope exit. Reusing textures and sound handles avoids repeated file I/O in the frame loop, but the entire resource set is loaded up front and memory usage is not profiled in this document. Lazy loading would add complexity for a twelve-room game.

### 5.2 Techniques supported by the implementation

| Technique | Evidence in the code | Value and trade-off |
| --- | --- | --- |
| Modular procedural programming | 41 files in one Odin package; procedures grouped by responsibility. | Easier navigation and smaller changes; no strict module-level access boundaries. |
| Central game state and typed enums | `Game`, `Game_State`, `Room_ID`, `Scanner_Mode`, `Link_Phase`. | Explicit valid states and predictable transitions; shared mutable flags increase coupling. |
| Tagged entities and bounded storage | `Entity`, `Entity_Kind`, `MAX_ENTITIES`, `add_entity()`. | Simple room-local iteration; fixed capacity and type switches need maintenance. |
| Geometry-based collisions | `player_collides_world_at()`, `line_hits_box()`, `clear_route()`. | Predictable rectangular geometry and wall sliding; bounding boxes simplify irregular artwork. |
| Graph traversal and steering | `next_passage()` (BFS), `build_route()` (Dijkstra), `enemy_velocity_to_target()`. | Different graph algorithms suit room adjacency and weighted obstacle routes; invalid paths and stale cache require testing. |
| Timers and cooldowns | Enemy state timers, scanner pulse timers, boss cooldown, respawn protection, evacuation timer. | Non-blocking update logic and readable reaction windows; timer combinations need careful state resets. |
| Input-triggered event handling | `rl.IsKeyPressed()`, `handle_entity_interaction()`, `set_checkpoint()`, telemetry hooks. | Actions update state and notify UI/audio; this is direct procedure dispatch, not a general observer/event bus. |
| Modal state routing | `modal_active()`, early returns in `update_playing()`, `render_game()` branch selection. | Reading and puzzle entry pause ordinary world updates; overlay priority and close/retry transitions must be consistent. |
| State-dependent audio | `score_for()`, `update_sound_mix()`, `field_mix()`. | Music and positional cues reinforce danger; subjective sound quality still needs listening tests. |
| External tuning and instrumentation | `load_tuning()`, `difficulty_scale_for_room()`, `telemetry_update()`, `write_telemetry_snapshot()`. | Repeatable settings and observations; numerical parameters are not a substitute for human playtesting. |
| Guard clauses and validation | Early returns in collision, access, scanner and boss rules; JSON parsing error paths. | Prevents invalid actions without deep nesting; many guards require branch coverage. |

These are concrete programming techniques, not claims that the game implements a formal ECS, MVC architecture, dependency-injection framework, asynchronous event bus or multithreaded engine.

## 6. Complete source module index

All 41 Odin files in the inspected later archive are listed below. Several modules collaborate directly through `Game`; grouping them here is for readability rather than implying independent packages.

| Responsibility | Source files | Implementation focus |
| --- | --- | --- |
| Entry and orchestration | [`main.odin`](../src/main.odin), [`game.odin`](../src/game.odin), [`states.odin`](../src/states.odin) | Window, frame loop, game modes, simulation and capture. |
| World and balance | [`data.odin`](../src/data.odin), [`entities.odin`](../src/entities.odin), [`balance.odin`](../src/balance.odin) | JSON loading, room-local objects, difficulty stages. |
| Enemy and geometry | [`ai.odin`](../src/ai.odin), [`navigation.odin`](../src/navigation.odin), [`incident_field.odin`](../src/incident_field.odin) | Stalker FSM, routes, detection and connected pursuit. |
| Scanner and interactions | [`puzzles.odin`](../src/puzzles.odin), [`items.odin`](../src/items.odin), [`environment.odin`](../src/environment.odin), [`carrier_lock.odin`](../src/carrier_lock.odin), [`field_stations.odin`](../src/field_stations.odin) | Frequency rules, item use, props, calls and rover. |
| Investigation and narrative | [`case_story.odin`](../src/case_story.odin), [`case_leads.odin`](../src/case_leads.odin), [`evidence.odin`](../src/evidence.odin), [`objectives.odin`](../src/objectives.odin), [`interviews.odin`](../src/interviews.odin) | Lead predicates, evidence, story scenes, person panels. |
| Guidance and notebooks | [`dispatch_guidance.odin`](../src/dispatch_guidance.odin), [`dispatch_display.odin`](../src/dispatch_display.odin), [`adaptive_marker.odin`](../src/adaptive_marker.odin), [`hints.odin`](../src/hints.odin), [`field_notes.odin`](../src/field_notes.odin), [`field_desk.odin`](../src/field_desk.odin) | Route search, marker preferences, objective text, clue and menu pages. |
| Boss and ending | [`c17_link.odin`](../src/c17_link.odin), [`mirror_waves.odin`](../src/mirror_waves.odin), [`last_call.odin`](../src/last_call.odin) | Combat, warning waves, note phases, final escape. |
| World presentation | [`facility_art.odin`](../src/facility_art.odin), [`annex_art.odin`](../src/annex_art.odin), [`annex_traces.odin`](../src/annex_traces.odin), [`room_presentation.odin`](../src/room_presentation.odin) | Room artwork, sprites, environmental marks, lighting. |
| UI presentation | [`ui.odin`](../src/ui.odin), [`interaction_ui.odin`](../src/interaction_ui.odin), [`text_ui.odin`](../src/text_ui.odin), [`station_display.odin`](../src/station_display.odin) | HUD, inventory interfaces, text helpers, station views. |
| Resources and sound | [`resources.odin`](../src/resources.odin), [`score.odin`](../src/score.odin), [`field_atmosphere.odin`](../src/field_atmosphere.odin), [`field_radio.odin`](../src/field_radio.odin) | Shared handles, music cues, positional audio, settings. |
| Telemetry | [`telemetry.odin`](../src/telemetry.odin) | Session counters, encounter statistics and CSV snapshots. |

## 7. Architectural decisions and trade-offs

| Decision | Reason / benefit | Cost and potential improvement |
| --- | --- | --- |
| Odin + raylib rather than building an engine | Direct access to game loop, input, drawing and sound suits the course and a small 2D game. | UI and scene tooling must be built manually; more reusable UI layout helpers would reduce fixed-position bugs. |
| Shared `Game` state instead of a full ECS | Keeps a student project accessible and makes room reloads and global progression simple to inspect. | Systems can modify many fields directly. A future version could isolate inventory, progression, simulation and presentation behind narrower procedures. |
| JSON room content + procedural puzzle logic | Separates coordinates and values from gameplay rules without designing a complete scripting language. | Artwork, collision geometry and puzzle predicates can diverge; a unified room authoring schema and automated reachability checks would help. |
| State machines rather than general-purpose planners | Explicit states give the Stalker and boss understandable behaviour and predictable timing. | The growing number of special transitions complicates testing; a transition matrix and trace logs would make debugging easier. |
| Room-local geometry and pursuit | Limits the simulation to the loaded room while preserving the feel of a roaming enemy. | Boundary transitions and pursuit arrivals are important edge cases; stronger cross-room regression coverage would be valuable. |
| Fixed logical render texture | Consistent coordinates for HUD and world art across resizable windows. | Scaling must be inverted for mouse coordinates; different aspect ratios introduce unused space and small text. |
| Optional guidance rather than redesigning exploration | Addresses novice confusion without removing the investigative loop. | More cues can reduce discovery and clutter the HUD. Earlier onboarding prototypes would help establish a better balance. |
| Session checkpoints instead of persistent saves | Avoids serialization of every case flag while allowing retry during a short game. | Quitting loses progress. A versioned save schema would be necessary for a longer campaign. |
| Separate offline validation and telemetry | Makes development evidence available without requiring Python at runtime. | Scripted routes cannot prove readability, perceived difficulty, audio quality or exhaustive correctness. |

## 8. Development evolution

The following reflects the supplied checkpoint material, code comments and developer reflections rather than attributing every final file to a particular historical commit.

| Phase | Architectural evolution |
| --- | --- |
| Early checkpoints | Core 2D movement, red signal barrier, item/door interactions and the initial maze-oriented concept. Early level planning used LDtk. |
| CP2–CP3 | Playable core loop, typed entities, separation of update/render, shared resource loading and external level definitions. |
| CP4 | Expanded enemy behaviour, investigation and room-based progression; the original scanner-spam concept began changing toward narrative exploration. |
| CP5 | External before/after profiles, stage-based difficulty, telemetry and refinement prompted by playtesting. |
| CP6 / final iteration | Twelve-room investigation, richer room art, musical authentication, rover, guidance/Notes, final five-heart boss and evacuation. The larger implementation and refinements used substantial AI assistance, as disclosed in [ATTRIBUTION.md](../ATTRIBUTION.md). |

The project grew substantially after CP4. The main architectural trade-off was keeping the working room, state and resource structure while adding new mechanics. This avoided a late rewrite, but increased the number of flags, modal states and interactions that needed regression testing. See the [postmortem](postmortem.md) for the developer's own design reflections.

## 9. Testing, limitations and maintenance

### Development and verification commands

Run from the project root:

```sh
odin check src
odin run src
python3 tools/validate_levels.py
python3 tools/validate_incidents.py
python3 tools/validate_transmission.py
```

The repository also includes `tools/run_qa.py` and `tests/playback.odin.in` for automated playback. That harness requires the appropriate native build and graphical environment. `F5` reloads the active tuning profile, `F8` toggles collision geometry, and `F9` exports telemetry. Preserve existing CSV snapshots before exporting a new one.

The before/after JSON profiles show real configuration changes; the saved telemetry runs described in [playtest.md](playtest.md) are both AFTER sessions and should not be presented as a controlled human before/after experiment. Earlier automated QA records are historical evidence, not a new test of the current local repository. Checkpoints are session-only and unusual interaction orders, device differences, novice navigation and endgame timing remain worthwhile test areas.

### Maintaining the diagram

The main diagram is a vector SVG with selectable text, generated from [`generate_architecture.py`](architecture-diagrams/generate_architecture.py). It replaces the previous `docs/architecture.svg`; no old copy is added to the repository. To regenerate from the project root:

```sh
python3 docs/architecture-diagrams/generate_architecture.py
```

The generator uses only the Python standard library and is not needed to build or run the game. The four supplied presentation/map images are retained as PNG files in `docs/architecture-diagrams/`. Mermaid diagrams in this document are rendered by GitHub. The original FSM image is intentionally labelled as simplified and accompanied by a source-accurate transition view.

**Related documentation:** [Design](gdd.md) · [Playtesting](playtest.md) · [Postmortem](postmortem.md) · [AI and asset attribution](../ATTRIBUTION.md) · [Repository README](../README.md).
