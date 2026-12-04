# Game design and release review

## Last Call design

Three receiver stations teach the same input language. Reception pairs a short dispatch exchange with the meaning of each band. Records tests a longer phrase on the operator’s line. Mateo’s damaged motor feed asks the player to hear past a rest. Security uses those three keys to tune a rover at marked bays. The south freight line opens only after recovery. The keycard enters the officer’s inventory at extraction.

The officer can read Evan’s authentic time sequence directly at the cot. Leah challenges the officer to quote the caller before she trusts the lift. At the mirror the guard’s locker gives the officer a way to expose the transformed shell. Get close to the fallen copy and press E. A wrong reply wakes it. Returning each broadcast in order releases its shield. The emergency escape and surface reunion follow a deliberate second interaction with the mirror.

The professor can change the world arrow independently of difficulty and guidance text. An automatic bearing needs fifteen active seconds plus signs of repeated unsuccessful navigation. N shows remembered evidence for a specific device. Breaks for reading, pressing through dialogue, studying a circuit and hiding pause guidance. The visual review, room-by-room pacing budget and outstanding playtest questions are in [DEMO_ASSESSMENT.md](DEMO_ASSESSMENT.md).

## December release review

The reported usability failure occurred after the player had read a clue and still had to translate it into a doorway or a walkable aisle. The tracker now uses existing case flags to show the current act, immediate task, next door or local object, named destination and filed people. Guided is the first-run default. Assisted labels interactions and shortens the nudge interval. Immersive retains the main task, manual guide and evidence index. Gold still identifies the object E will use. The room presentation keeps its architecture and aspect ratio.

The scanner now reports a matching trace by strength and compass direction. Closer field returns can invite inspection before a player opens a hint. The case still requires local interaction, listening, calibration and testimony. New fixed floor marks tell four local stories and have no collision. Audio sources are positioned in the room and mixed in stereo. Remaining design questions, criterion-level marks and human time estimates are in the [release assessment](DEMO_ASSESSMENT.md).

## Player contract

The player can answer three questions at any ordinary point in play. What am I investigating? Which room or object can advance that lead? How much of the solution do I want explained? The HUD names one case action and its next local landmark or exit. The log remembers each person's disposition. The reader on a locked door accounts for each remaining condition. The four discoveries change what the officer can do.

## Archive service intercom and environment pass

| Priority | First-time player problem | Implementation and player benefit |
| --- | --- | --- |
| Critical | Maintenance has entrances in two rooms. Adding a puzzle to one trigger would let the other door silently bypass it. | Both readers ask the same circuit whether three calls have been accepted. The Detention reader also checks its physical badge. The map and H use the same conditions. |
| High | The name “Old security badge” on a Reception drawer item could send players to the wrong desk. | The drawer says Reception staff ID, and its inventory entry keeps the existing name. M-04 is stamped on the bathroom badge, the south door and the terminal. A denied reader and the case lead both identify the east mirror. |
| High | A pitch-only lock would be guesswork on a muted recording or for someone who cannot distinguish a pair of notes. | Each key has a number, shape, height and pitch. The highlighted key and upper staff show the whole call, then the lower staff records the answer. R gives another listen, a wrong input restarts only that call, and accepted rounds survive leaving. |
| High | Broad tint rectangles and repeated blocks made furniture blend into the walkable floor. | Directional shading, contact shadows and solid feet match the rectangles in the level files. At the cemetery, wet stone gives way to grass. Reception has low red emergency lamps and a warmer powered state. Archive shelves frame the intake desk, cold basins and stalls mark the Bathroom, and rails frame the gap in Processing. |
| Medium | A fast descent could carry the grave’s last caption into Reception and cover the place to look for the fuse. | Crossing a doorway clears the departing room’s transient caption, pulse and inspection effects. The new room’s objective and persistent case log stay available. |

The dedicated console borrows the readable action area from the first reference and the visible musical response from the second. Its operator, staff graphics, motifs and sounds were made for the annex. The third reference guided the room lighting and proportions. The main HUD still belongs to Signal Runner. The precomputed architectural layer is separate from live doors, lamps, collectibles, puzzle instruments, characters and brackets.

In the current campaign, Records Archive and Detention Block D fill the reading-room and cellblock roles. Library and Dungeon were course checkpoint layouts. The historical material remains in the project.

## Original issues and release decisions

| Priority | Where and what a first-time player encountered | Consequence | Change and player benefit |
| --- | --- | --- | --- |
| Critical | Security had a solid rectangle on open floor below the search desk and a monster marker inside it. A line of sight could be clear for a point while the creature's body could not fit through. | Up looked broken. The threat appeared inert or stuck on furniture. | Place the solid on the router. Move obstructed markers. Use footprint-aware grid navigation, swept shortcuts, clear spawns and matching visible furniture bases. The officer can approach the desk and the enemy goes around it. |
| Critical | Lab calibration could finish before the Archive pass. A short refusal at the south door competed with a generic case objective. | The player could reasonably assume the lab puzzle was broken or search the lab for a code it never contained. | The same milestone predicates drive the checklist and the gate. It itemizes the missing Archive code, names the eastern shelf and shows an earlier actionable lead if the door into Records is still locked. H and the map work immediately. |
| Critical | Civilians existed mainly in paperwork. Using the last terminal jumped directly to reports. | The officer's mission to find people was fulfilled off-screen. | Require four physical identifications or conversations, each with an associated puzzle and carried component. The mirror opens an actual multi-room escape. Only the surface call box resolves the case. |
| High | The three channels appeared together underground. F and E could seem interchangeable. | A correct channel on the wrong input looked like a failed puzzle. | Two short musical calls at a labelled bench introduce the three keys. The completion message ties red to power, blue to evidence and yellow to access. Later equipment spells out whether it expects a pulse or a submitted channel. |
| High | The map depicted one room. Small, unlabelled progress marks offered little help with a return trip. | Players had to remember unmarked connections under pressure. | M draws known connections, visited/open/locked rooms, the current lead, your location and a filed point of interest. During evacuation the next return door has mint exit bars. |
| High | Inventory, hiding and loss states competed with ambient movement and sound. The default Esc behavior could close the window. | Reading under pressure discouraged exploration, and a wrong key could abandon the run. | Explicit pause/resume; safe reading overlays; hidden-player input isolation; a witnessed locker attempt gives an explanation. Checkpoint retry retains evidence and interviews. |
| High | The opening and aftermath were static text. Outside music and pickup audio lacked redistribution permission in the supplied attribution. | The required recording had little visual narrative and could contain uncleared audio. | Original illustrated plates, animated rain, carrier waveforms, monitor movement, paced captions and synchronized radio clicks. Original room tone, rain and pickup tones replace the two commercial sample paths. |
| Medium | Repeated furniture rectangles and floor grids had similar values and weak silhouettes. | A drawer could disappear into a bench or into the floor. | Per-room pixel materials, fixture details, contact shadows, equipment labels and a common case portrait palette. Keep the gold interaction brackets and add a blue scan outline. |
| Low | Limited runtime controls for a recording setup. | Small changes in lighting or difficulty could require relaunching or editing files. | Select the threat speed at title, keep reduced effects available in pause, and preserve the academic diagnostic hotkeys. Headphone and projector checks remain worthwhile before recording. |

## Controls, objectives and feedback

The case runs in three acts. First the officer traces the surface call and commissions the scanner. Underground, a successful investigation yields a named piece of evidence, a person or a usable credential. The route forks at Security. The final release turns known exploration paths into an evacuation route.

A gold bracket binds one verb to one world object. Q cycles alternatives. A scanner ring and a distinct channel chirp provide immediate feedback even with the wrong channel. Symbols, channel names, numbers, access status words and interview dispositions make the information usable without colour. Reading panels pause enemy simulation. Environmental effects and short transient notifications continue during ordinary movement.

The two optional spaces provide contrast. Storage is a quiet room with the group photograph. Processing asks the player to restore the bridge, cross the divided room and recover an incident report. Neither blocks finishing the case.

## Threat and failure

The Clay Stalker is Elias Voss, a guard left responsive to the annex carriers. Its finite-state machine separates patrol, suspicion, confirmation, chase, investigation of a sound or last visible position, search, disengagement and dormancy. It hears scanner pulses and close footsteps. Sight checks real obstacles. Cover, distance, a noisy steam pipe and lockers give the player options. A witnessed entry is refused with a readable cue. When hidden the player can hear a muffled pulse and see whether movement continues outside.

A following creature must wait at the entry the officer used until there is sufficient separation. Archive, Storage and the Staff Bathroom give the player a break during the investigation. Reception has no patrol, but a pursuer can follow from Security. The mirror room is calm until the confrontation starts. After transmission the pursuit can follow into those rooms. No countdown erases progress. The shortest exit route is marked even if a player takes a detour.

## Implementation

Odin's explicit game states own update and rendering. Casework, scene timing and modal focus live in Game. Entities and doors come from JSON. Runtime textures, streamed audio and sounds load once. Three carried components authenticate doors or observation access automatically. The handset also authorizes transmission. The existing physical item selector remains for the fuse, brass key, employee badge, M-04 operator badge and screwdriver. The clay creature uses a bounded 16-unit cell grid only when its collision footprint cannot travel directly. The grid is rebuilt when collision conditions change. The old CP5 objective counters and tuning profiles remain available for comparing historical playtests.

The source of current player guidance is src/case_leads.odin. The route calculator and map use the same passage table. The geometry validator checks that table against the authored JSON, including the unusual hand-operated cemetery stair. Actual content, dependencies and checkpoint positions are documented in PROGRESSION_MAP.md.

## Six movements of the case

1. **The call.** A stranger hears her own voice coming back. The cross identifies the way below St. Mercy.
2. **Below the cemetery.** Power, the bench and Security teach how the three carriers work. The unplugged microphone repeats two taps.
3. **The missing.** The officer matches names to a camera, a wrist tape and a damaged service line. The player can follow either investigation branch first.
4. **The caller.** Leah asks for proof the officer heard her. The paired handset keeps a promise to meet her above ground.
5. **The mirror.** The signed experiment order gives the guard a name. Each successful reply silences one heart of the copy.
6. **The last escape.** The transmission succeeds before the original guard returns. The handset that connected the officer to Leah now leads the guard to the officer. Thirty active seconds end at the visitor call box.

The first three discovery shots pause movement. The player still has to identify each person and file the finding. The ending distinguishes the family's reports, Leah's testimony and the unresolved recording.
