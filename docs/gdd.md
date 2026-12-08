# Signal Runner: Blackout

**Game Design Document — Final Release**  
**Developer:** Brandon D'sa · **Revision:** December 2026 · **Status:** Final implemented design / feature freeze

> Four people missing. One late-night call. An investigation that becomes a fight for survival.

![Signal Runner: Blackout promotional cover](../store/Blackout-Reveal.png)

*Promotional artwork based on gameplay, not an in-game screenshot. The [store page](../store/store.md) contains the official trailer and gameplay gallery.*

## Contents

1. [Game overview](#1-game-overview)
2. [Creative vision and design pillars](#2-creative-vision-and-design-pillars)
3. [Narrative, worldbuilding and characters](#3-narrative-worldbuilding-and-characters)
4. [Core gameplay loop](#4-core-gameplay-loop)
5. [Mechanic hierarchy](#5-mechanic-hierarchy)
6. [Player experience and emotional progression](#6-player-experience-and-emotional-progression)
7. [World design and progression](#7-world-design-and-progression)
8. [Investigation and puzzle design](#8-investigation-and-puzzle-design)
9. [Survival, enemy AI and final encounter](#9-survival-enemy-ai-and-final-encounter)
10. [Difficulty, balance and accessibility](#10-difficulty-balance-and-accessibility)
11. [Interface and interaction feedback](#11-interface-and-interaction-feedback)
12. [Visual and audio direction](#12-visual-and-audio-direction)
13. [Creative influences](#13-creative-influences)
14. [Technical constraints and production approach](#14-technical-constraints-and-production-approach)
15. [Design evolution and playtesting](#15-design-evolution-and-playtesting)
16. [Scope, risk and production freeze](#16-scope-risk-and-production-freeze)
17. [Final design vision and project references](#17-final-design-vision-and-project-references)

---

## 1. Game overview

*Signal Runner: Blackout* is a single-player investigative survival horror game in which a police officer follows a mysterious 2:14 a.m. call to St. Mercy Cemetery in Marshall, Nebraska. Four missing-person cases lead him into a concealed research annex during a blackout. Equipped with a three-band scanner, the officer must reconstruct what happened, overcome the facility's security systems, evade a persistent creature and transmit the evidence before returning to the surface.

The central design proposition is that the tool used to uncover the truth can also expose the investigator to danger. The scanner is not simply a key for locked doors: it connects electrical systems, hidden evidence, security devices and musical signals into a single gameplay language. The player begins by learning how to investigate a room and ends by applying familiar rules under considerably greater pressure.

| Design specification | Final release |
| --- | --- |
| Genre | Investigative survival horror, mystery and puzzle adventure |
| Perspective | 2D top-down, room-based exploration |
| Format | Single-player, self-contained narrative campaign |
| Platform | Desktop; Apple Silicon macOS source build and Linux x86-64 are the documented test environments. Windows and Intel Mac builds remain unverified. |
| Technology | Odin, raylib, JSON level and balance data, Git/GitHub |
| Input | Keyboard-first; optional mouse interaction and manual combat aiming |
| Content | Twelve active rooms, three scanner bands, a persistent Stalker, five-heart final encounter and timed evacuation |
| Intended session | A compact investigation, originally scoped to 8–12 minutes; the final design targets ten minutes or longer with reading and discovery. Neither is a measured novice average. |

### Target audience

The game is intended for players who enjoy compact, atmospheric indie horror experiences, interconnected rooms, clue-based mysteries and tense encounters rather than sustained action combat. It particularly serves discovery-oriented players who want to understand a place and mastery-oriented players who enjoy learning routes and improving their responses to threats. The original GDD describes these as Explorer and Achiever motivations; the final game remains a single-player experience rather than a competitive or social one.

## 2. Creative vision and design pillars

The officer should feel capable of investigating but vulnerable when the investigation is interrupted. The facility is not a series of unrelated puzzle chambers: its rooms have recognizable functions, and its abandoned objects are the remains of people whose experiences matter to the case. Progress should feel like understanding the environment, not merely finding another key.

| Pillar | Design commitment |
| --- | --- |
| **Investigation with purpose** | Significant evidence changes the player's understanding of the missing people, the facility or the next objective. A puzzle should have a reason to exist in its location. |
| **One language, many applications** | Three numbered frequencies support environmental interaction, evidence recovery, security and musical replies. New challenges build on familiar inputs rather than accumulating unrelated controls. |
| **Vulnerability through uncertainty** | Pursuit, limited visibility and sound create tension. The player learns to break sight and manage risk instead of treating the Stalker as an ordinary enemy to eliminate. |
| **Readable consequences** | Gold targets, blue guidance, device lights, audible cues and attack telegraphs make actions and outcomes legible. Difficulty should come from decisions, not from an ambiguous interaction target. |
| **Escalation through mastery** | Early tasks introduce isolated rules; later encounters combine them. The finale tests observation, movement, timing and listening rather than abandoning the investigation's established mechanics. |

A practical design test follows from these pillars: a new interaction should reinforce the case, deepen an existing mechanic or improve readability. If it does none of these, it does not justify the additional scope.

## 3. Narrative, worldbuilding and characters

**Internal design section — contains full story and ending spoilers.**

### Premise and setting

The officer receives a call from beneath St. Mercy Cemetery at 2:14 a.m. The caller directs him to a cross-marked grave and hears a voice identical to their own. A second police unit is delayed by flooding, leaving the officer to investigate ahead. The grave conceals access to a former civil-defense annex reactivated under Project Resonance.

The facility's equipment, intake records and experiment logs reveal an operation involving human nervous systems and signal carriers. The project preserves or reproduces traces of voices and behaviour beyond their original source. Dr. Adrian Vale authorized the experiments and orders the evidence destroyed if police reach the annex. The setting uses recognizable institutional spaces — reception desks, archives, medical equipment and service relays — to make an extraordinary threat feel grounded in an ordinary place.

### Characters and evidence

| Character | Narrative role and gameplay connection |
| --- | --- |
| The officer | Player character and investigator. His objective is to account for the missing people, rescue survivors and deliver evidence; the script does not assign him a personal name. |
| Lena Park — reporter | Investigated the annex and recorded evidence of Vale's involvement. Her body is found at the Archive service shaft; her transfer seal establishes access to the Observation recess. |
| Evan Cole — groundskeeper | Connected to the cemetery and subjected to fatal calibration. His wrist recording and Laboratory investigation reveal the human cost of Resonance and provide the isolation cartridge. |
| Leah Morrison — EMT | The surviving civilian, associated with the hidden maintenance radio and the initial call. The Detention interview, recovered belongings and transfer seal establish trust and enable her evacuation. She leaves the officer a handset and a two-tap signal. |
| Mateo Ruiz — electrician | Forced to maintain Relay 3 and killed in the electrical arc while attempting to interrupt the operation. His job tape and insulated bridge connect the investigation to the Containment release. |
| Elias Voss / C-17 | Former security officer subjected to the neural-matrix procedure; the experiment log connects him to the Clay Stalker. The mirror's Voss copy becomes the final combat and authentication encounter. |
| Dr. Adrian Vale | The person responsible for authorizing the experiments and the purge order. He is established through evidence rather than a separate playable boss encounter. |

The four civilian investigations are deliberately different: an archival discovery, a reconstructed medical recording, a conversation with a living witness and an industrial incident. The player recovers practical tools through these discoveries, so narrative and progression support each other. The people are more than names on a checklist.

### Resolution and themes

Once the officer has assembled the evidence, the mirror reveals the connection between Voss and Resonance. Defeating the copy is not equivalent to destroying the underlying threat. The officer transmits the case and must flee the annex while Voss remains a danger. The ending confirms Leah's safety, recovery of the three deceased civilians, delivery of named reports to their families, Vale's arrest and closure of the annex. A post-credits signal from a disconnected handset plays tomorrow's dispatch in the officer's voice, preserving the central uncertainty after the case has been resolved.

The design uses three recurring themes: the responsibility to identify and remember the missing, the abuse of institutional authority, and the unreliability of a signal separated from its source. The repeated two taps, carrier replies and evidence recordings reinforce these themes through interactions and sound rather than through exposition alone. The ending answers the missing-person mystery without claiming that every supernatural implication has been explained.

## 4. Core gameplay loop

The principal loop is an investigation cycle supported by an intermittent survival layer. The player reads the room, determines what information is missing, selects an appropriate interaction, and uses the resulting evidence or access to move the case forward.

```mermaid
flowchart TD
    A[Enter a room and assess the current lead] --> B[Observe and inspect evidence]
    B --> C[Interpret a clue or device rule]
    C --> D[Select scanner, item or musical reply]
    D --> E{Interaction resolved?}
    E -->|Not yet| B
    E -->|Yes| F[File evidence or unlock access]
    F --> G{Case ready to transmit?}
    G -->|No| A
    G -->|Yes| H[Complete final encounter and transmit]
    H --> I[Evacuate to the surface]
    T[Threat: sight, sound or pursuit] -. During exploration .-> S[Evade, hide or misdirect]
    S --> A
    D -. Wrong input may attract attention .-> T
```

A meaningful cycle should yield new information, an altered environment or a newly accessible route. The loop is not intended to require combat in every room. Quieter interfaces pause the simulation so the player can read evidence, examine the inventory or plan a route at their own pace. Threat pressure returns when they re-enter active exploration.

The longer campaign loop adds a narrative objective: account for the four civilians, assemble enough evidence, confront the mirror, transmit the case and reach the surface. Optional exhibits deepen the investigation but do not replace the mandatory conclusion.

## 5. Mechanic hierarchy

The hierarchy below classifies mechanics by their role in the experience, not by implementation complexity. Primary mechanics define what the player repeatedly does; secondary mechanics support those actions or create new circumstances; tertiary mechanics improve control, recovery, comfort and replay.

| Tier | Implemented mechanics | Purpose |
| --- | --- | --- |
| **Primary** | Explore connected rooms; inspect and interpret evidence; tune and apply scanner frequencies; solve access and signal puzzles | Establish the identity of the investigative adventure and advance the case. |
| **Secondary** | Inventory and item use; musical authentication; rover navigation; hiding, evasion and sound misdirection; contextual dialogue; late-game shooting and dodging | Vary how the core investigative verbs are applied and create decisions under pressure. |
| **Tertiary** | Target cycling, map, notebook, evidence log, progressive hints, objective marker settings, difficulty selection, checkpoint retry and optional exhibit collection | Reduce unnecessary friction, accommodate different players and reward a more complete investigation. |

### Three-band scanner

| Band | Input | Role in the final design |
| --- | --- | --- |
| Red — Power | `1` | Electrical systems, surface barrier and relay interactions. |
| Blue — Evidence | `2` | Concealed information, recorded traces and encrypted evidence. |
| Yellow — Access | `3` | Security confirmation and access-related devices. |

Only one band is selected at a time. The device determines whether the selected band is submitted with a carrier pulse (`F`) or an interaction (`E`). The cemetery barrier has a specific `1` shortcut. Containment accepts `F` near a node or `E` on the selected node. Incorrect inputs may draw the Stalker and are accompanied by feedback rather than silently discarding progress.

The three inputs double as low, middle and high notes during musical calls. This is a deliberate economy of controls: the player's knowledge of a frequency becomes useful in another context, and the scanner remains recognizable even as the difficulty increases.

The original concept used Reveal, Disable and Jam as the signal identities. These are historical design roles, not the final band names or a promise that the earlier light-radius and jamming rules still exist.

## 6. Player experience and emotional progression

The intended emotional trajectory is **curiosity → unease → fear → urgency → mastery → relief with residual uncertainty**. Fear is most effective when it interrupts a goal the player already cares about. The first minutes therefore establish the reason for entering the annex before demanding survival mastery.

| Campaign phase | Intended feeling | Design mechanism |
| --- | --- | --- |
| Trace the Call | Curiosity and isolation | Dispatch, rain, cemetery gate and concealed descent. |
| Below St. Mercy | Unease and discovery | Reception blackout, restoring power, introduction to the scanner. |
| The Missing | Suspicion and fear | First Stalker encounter, records, rover and medical evidence. |
| The Caller | Empathy and urgency | Detention testimony and Maintenance incident; discoveries acquire personal stakes. |
| The Mirror | Escalating pressure and mastery | Containment, the C-17 record, overlapping attacks and musical counterplay. |
| Last Escape | Urgency, release and lingering doubt | Evidence transmission, timed pursuit, surface resolution and final signal. |

These are the intended experience and chapter labels, not measured emotional responses. A blind playtest should determine whether new players actually recognize the transitions and can explain the goal without external coaching.

## 7. World design and progression

The annex is an interconnected facility. Reception is the early hub, while Archive and Laboratory form parallel investigative branches whose findings converge in Detention and Maintenance. Optional spaces provide a change of pace and additional corroborating evidence. Backtracking is purposeful: new credentials and information change what a previously visited location allows the player to do.

```mermaid
flowchart TD
    E[Cemetery Visitor Gate] <--> R[Underground Reception]
    R <--> S[Security]
    R <--> A[Records Archive]
    R <--> ST[Supply Storage - optional]
    A <--> B[Staff Bathroom]
    S <--> L[Medical Laboratory]
    L <--> D[Detention]
    A <--> M[Maintenance]
    D <--> M
    M <--> P[Processing - optional]
    M <--> C[Containment]
    C <--> F[Final Investigation]
```

*Diagram represents physical room connections, not their initial unlocked state or a walkthrough. Evidence, credentials, scanner puzzles and story prerequisites control actual access.*

| Room | Function in the design | Player learning or narrative payoff |
| --- | --- | --- |
| Cemetery Visitor Gate | Surface introduction and concealed entrance | Movement, interaction, key/barrier rules, inspection and the mystery beneath the grave. |
| Underground Reception | Early hub and blackout | Restore power, learn scanner calls and obtain staff credentials. Power restoration visibly transforms the environment. |
| Security | Threat introduction and electronic access | Interpret router instructions, negotiate coloured beams with the rover and experience the Stalker's first scripted introduction. |
| Records Archive | Documentary investigation | Intake sheets, concealed code, Lena's discovery and musical authentication. |
| Staff Bathroom | Small environmental clue space | Search lost property for the M-04 badge needed at the Archive hatch; link a mundane room to the larger case. |
| Supply Storage | Optional personal-effects space | Find the group photograph and strengthen corroboration without blocking the main route. |
| Medical Laboratory | Calibration and forensic reconstruction | Match three receivers, reconstruct Evan's recording and recover the isolation cartridge. |
| Detention | Convergence of evidence and human stakes | Release cell locks, recover belongings and interview Leah to enable her evacuation. |
| Maintenance | Industrial repair and evidence recovery | Expose Relay 3, apply the power carrier, answer longer calls and recover Mateo's bridge. |
| Processing | Optional industrial branch | Apply familiar scanner verbs to the service bridge and discover further evidence about Mateo. |
| Containment | Peak exploration pressure | Connect the three nodes and the experiment log to C-17 while managing pursuit. |
| Final Investigation | Combined mechanical and narrative climax | Decrypt the mirror, survive its five stages, authenticate the case and escape. |

![Underground investigation and player interface](../store/screenshots/01_underground_exploration.png)

*Gameplay capture — room layout, interaction cues and route information support the investigation.*

The room definitions, return paths and progression gates are data-driven. This supports revisions to furniture, arrival points and accessibility without turning the design document into a coordinate-level walkthrough. The exact dependencies are maintained in the game's lead system and validated through the progression tests.

## 8. Investigation and puzzle design

### Teach, vary, combine

The puzzle structure introduces an action, demonstrates its consequence, and then asks the player to recognize when the rule applies again. Reception teaches power restoration and musical replies; Security combines frequency ordering with a rover; Archive and Laboratory turn evidence into knowledge of device rules; Maintenance and Containment combine item use, scanner feedback and prior discoveries. The mirror reuses listening and reply mechanics under combat pressure.

The player should be able to form a hypothesis before acting. Router instructions, calibration recordings, device labels and recovered items provide clues. A failed attempt should explain the mismatch or permit another attempt without resetting unrelated case progress. Some mistakes also create a disturbance, linking the puzzle system to the survival layer.

### Distinctive interaction systems

| System | Rule and design rationale |
| --- | --- |
| Frequency routing | Select and submit channels in a clue-defined order. Tests interpretation of a device rather than precision movement. |
| Two-leg security rover | Drive through a grid, change bands at rings, retrieve the credential and navigate a return leg. Reuses frequency recognition within a compact spatial challenge; the return prevents the pickup from being the entire puzzle. |
| Musical call-and-response | Observe numbered/coloured lamps and hear a short phrase, then reproduce it after the prompt. Replay supports learning without requiring perfect pitch. Longer calls increase memory demand. |
| Forensic reconstruction | Calibrate equipment and recover otherwise inaccessible recordings. Links an electronic action directly to a civilian's story. |
| Item-based access | Search containers, select credentials or tools and use them on appropriate devices. Objects acquired in one room retain relevance elsewhere. |
| Containment nodes | Match channels to three nodes in any order. E and F use different targeting rules but share the calibration result. The design rewards understanding each node, not memorizing a mandatory order. |
| Optional processing bridge | Vent and drive machinery with the existing scanner actions. Adds optional depth without introducing jumping physics or another movement system. |

![Security rover puzzle](../store/screenshots/02_security_rover.png)

*Gameplay capture — the rover changes the scale of interaction while retaining the same three-band vocabulary.*

### Evidence and investigative completeness

The evidence index contains twelve exhibits, including intake records, calibration information, Cell 04 belongings, the C-17 log and optional corroboration such as the group photograph and Relay 3 incident report. The four civilian discoveries also provide persistent case items. The log separates evidence from the currently equipped object so collecting a clue does not require managing it as a consumable. Required evidence establishes the ending; optional records add context and a reason to revisit the facility.

## 9. Survival, enemy AI and final encounter

### The Stalker

The Clay Stalker is the primary roaming threat. Its presence changes how the player uses the facility: a desk becomes cover, a locker becomes a potential refuge, and a doorway may offer only temporary safety. The threat reacts to line of sight and environmental disturbances, uses authored navigation markers and steering, and can pursue the officer through eligible doorways after a delay. It searches around the last known position rather than automatically knowing where the player is at all times.

Its eight implemented states are Dormant, Patrol, Suspicious, Investigate, Alert, Chase, Search and Disengage. These are a set of behaviours, not a mandatory linear sequence. The design uses changes in movement, audio and warning cues to help the player recognize escalating awareness. Hiding before being seen is useful; hiding while observed is risky. A marked fixture can be used to misdirect a nearby patrol after breaking sight.

![Hiding from the Stalker](../store/screenshots/03_hiding_from_stalker.png)

*Gameplay capture — vulnerability is expressed through concealment and the threat of discovery, rather than constant combat.*

### Failure and recovery

The officer begins with three lives. Ordinary capture costs one life, triggers a horror presentation and returns the officer to a safe checkpoint with temporary protection. Collected evidence and solved case progression are retained. Exhausting lives produces Game Over; the player can retry the checkpoint or begin a fresh investigation from the title screen. Checkpoints are session-only, so quitting loses the current case.

Recovery is intentionally local. The player should learn from an encounter without repeatedly collecting the same evidence. This is particularly important for a narrative game where repeated reading would undermine the pacing and discourage investigation.

### The mirror encounter

The final opponent is a copy of Voss held by the evidence mirror. The encounter changes the role of the officer from evasion to controlled counterattack, without making combat the main activity of the campaign. Shooting alone does not resolve it: the player must read warnings, recognize an opening, reach the fallen creature and answer its signal.

```mermaid
flowchart TD
    A[Read floor warnings and evade] --> B[Mint vulnerability ring]
    B --> C[Fire with clear line of sight]
    C --> D[Creature falls]
    D --> E{Interact within five seconds?}
    E -->|No| A
    E -->|Yes| F[Listen and echo the call]
    F --> G{Correct reply?}
    G -->|No| A
    G -->|Yes| H[Break one heart]
    H --> I{Five hearts broken?}
    I -->|No - next plate| A
    I -->|Yes| J[Resolve and transmit evidence]
```

The five-second interaction timer starts after the fall animation. The bar and shell turn amber and an audio cue warns during its last 1.5 seconds. Expiry or a wrong reply returns the current plate to pursuit; already broken hearts are retained. The player can replay a call and replenish ammunition. Withdrawal preserves broken hearts, making it possible to recover without repeating the entire fight.

| Plate | Attack pattern | Mark cap per pulse | Pulses | Required hits | Reply length |
| --- | --- | ---: | ---: | ---: | ---: |
| 1 | Cluster | 8 | 1 | 2 | 3 |
| 2 | Cross | 11 | 2 | 3 | 4 |
| 3 | Sweep and discs | 14 | 2 | 3 | 5 |
| 4 | Pursuit | 17 | 3 | 3 | 6 |
| 5 | Lockdown | 20 | 4 | 3 | 7 |

These mark caps are upper limits, not guaranteed counts in every wave. Placement attempts to retain a reachable escape route; the later patterns use denser, overlapping and player-oriented warnings. Whether a new player can identify that route quickly enough remains a human playtesting question.

![Final encounter danger zones](../store/screenshots/05_boss_danger_zones.png)

*Gameplay capture — the climax combines increasingly dense attack telegraphs with movement, timing and the scanner's established reply mechanic.*

### Victory condition

Breaking all five hearts opens the route to evidence transmission, not an immediate win screen. After transmission the return sequence starts a 30-second timer, with increased movement speed and a pursuing threat. Blue route guidance directs the officer through the facility to the surface call box. Capture or timeout has its own retry, independent of repeating the full mirror encounter. The case concludes only when the player returns and completes the surface interaction.

## 10. Difficulty, balance and accessibility

Challenge has two independently adjustable dimensions: threat difficulty and investigative assistance. A player who wants to interpret clues independently should not be forced into faster pursuit; a player who wants guidance should not lose access to the full story.

| Difficulty | Intended use | Cross-room delay floor | Mirror opening |
| --- | --- | ---: | ---: |
| Story | First investigation; more forgiving pursuit and reaction time | 2.30 s | 7 s |
| Field | Standard survival-horror balance | 1.85 s | 6 s |
| Night shift | More demanding pursuit, detection and reaction windows | 1.60 s | 5 s |

The actual cross-room delay also depends on the room balance calculation. The final encounter's post-knockdown interaction window is five seconds on all three difficulties. Story retains the puzzles, narrative and final encounter rather than removing the main content.

The assistance modes are **Guided** (default), **Assisted** (more explicit prompts and target detail) and **Immersive** (goals and essential controls). Objective markers and timed hints are independent settings. Manual lead help remains available in Notes.

### Encounter pressure over time

The CP5 balancing work replaces a flat encounter-pressure scale with a room-dependent curve. The intention is to establish controls safely, increase the pressure as the player understands the rules, peak in Containment and allow the finale to supply its own escalation.

| Stage | Rooms | Before scale | Final AFTER scale |
| --- | --- | ---: | ---: |
| Introduction | Entrance, Reception | 1.00 | 0.75 |
| Investigation | Security, Archive, Laboratory, Bathroom | 1.00 | 0.88 |
| Rising Danger | Detention, Maintenance, Storage, Processing | 1.00 | 1.00 |
| Peak Tension | Containment | 1.00 | 1.12 |
| Resolution | Final Investigation | 1.00 | 1.06 |

These are configuration multipliers, not direct difficulty scores or player success rates. Individual difficulty and encounter state modify the actual runtime behaviour. The complete numeric comparison belongs in [playtest notes](playtest.md) and the [CP5 report](history/CP5_BALANCING_REPORT.md).

### Comfort and accessibility

- Player-paced cinematic captions and pausable reading, inventory and planning interfaces avoid penalizing reading speed during ordinary exploration.
- Numbered and coloured musical lamps communicate replies visually as well as through pitch; `R` replays a call.
- Gold target brackets, explicit prompts, objective direction settings and staged hints support players who need additional orientation.
- Reduced horror effects (`V`) and independent music/effects volume controls allow the presentation to be adjusted. The reduced-effects option should not be interpreted as a guarantee that all flashing or startling content is removed.
- The campaign is keyboard-first, with WASD or arrows and optional mouse input in supported interactions. Full controller support and formal accessibility certification are outside the final scope.

Replay is supported by difficulty and assistance selection, improved route knowledge and collecting every indexed exhibit. There is no persistent cross-session save system or claim of a branching campaign.

## 11. Interface and interaction feedback

The interface is organized around three questions: *Where am I? What can I do here? What changed when I acted?* Room labels, the minimap and current lead establish context; interaction prompts identify the available action; device lights, receipts, sound cues and the evidence log confirm its result.

The most important distinction is between **blue route guidance and gold interaction brackets**. A blue marker points toward a relevant destination, while gold identifies the actual object controlled by `E`. Nearby targets can be cycled with `Q` while stationary. This separates finding a destination from choosing an interaction and avoids asking players to infer which of several overlapping objects will respond.

The inventory holds usable items; the evidence log records investigative findings; the scanner notebook preserves relevant signal information. The map describes connected rooms and the manual lead system progressively exposes destination, object and procedure. They serve different decisions rather than duplicating a single interface.

### Control vocabulary

The full context-dependent control reference is maintained in the [README](../README.md) and [store page](../store/store.md). The following is the design-level input map, emphasizing the actions the player needs to learn.

| Action family | Principal inputs |
| --- | --- |
| Movement and interaction | WASD / arrows, `E` interact, `Q` cycle target, `Tab` inventory |
| Signal and puzzles | `1` / `2` / `3` select band or play notes; `F` pulse; `E` device-specific submission; `R` replay a call |
| Investigation and navigation | `I` log, `N` notebook and staged hints, `M` map, `B` direction, `J` marker mode, `G` assistance |
| Survival and combat | `E` hide or exit locker; `L` misdirect; `Space` fire during the mirror opening, mouse optional; `R` replenish rounds in combat |
| Presentation and recovery | `Esc` pause/skip as appropriate, `V` reduced effects, `K` timed hints; `Enter` advance captions, retry or begin depending on context |

Context-specific meanings are intentional: `R` can replay a musical call, replenish ammunition or retry a failure depending on the active interface. The current prompt is therefore the authority for which action is available. Development diagnostics are kept in the field-control reference rather than treated as ordinary gameplay verbs.

## 12. Visual and audio direction

### Visual identity

The art direction combines top-down pixel-art characters and props with an industrial facility, restrained lighting and distinct material palettes. The cemetery introduces outdoor isolation; Reception uses darkness and restored electricity as a visible change in state; Archive's wood and records contrast with the clinical Laboratory and the industrial Maintenance and Containment areas.

Interactive objects should read at gameplay scale. A power panel, cassette recorder or cabinet is both an environmental prop and an affordance. Art, collision and interaction bounds must agree: decoration should not conceal a route or imply an action that does not exist. Bloodstains, handprints, damaged fixtures, bodies and abandoned belongings establish events that happened before the officer arrived. Short in-game discovery cutaways direct attention to significant evidence without replacing the interactive investigation.

![Stalker pursuit in Containment](../store/screenshots/04_stalker_pursuit.png)

*Gameplay capture — environmental detail, threat feedback and legible movement space coexist within the same room.*

### Audio direction

Sound has two complementary responsibilities: creating dread and communicating changes in gameplay. Rain, ventilation and machinery establish place; footsteps, growls and changes in the chase mix convey threat; scanner tones and note sequences teach interaction rules; confirmation cues acknowledge case progress. Quiet investigation should contrast with active pursuit and the louder climax.

The final exploration score, **After Hours**, is a synthesized 48-second loop that continues across room transitions. It ducks for overlays and fades under special music, pause or listening sequences before returning to exploration. Separate cues accompany the hunt, mirror, evacuation and ending. The recurring two taps connect narrative and sound design, culminating in the post-credits sequence.

This direction describes implemented cues and intended mix behaviour. It does not substitute for listening to the complete game on the intended presentation hardware. The [asset attribution](../ATTRIBUTION.md) records asset provenance and AI assistance; the [release review](history/Release-review.md) records the audio changes and remaining validation needs.

## 13. Creative influences

The following are documented design references. They informed individual principles rather than defining an ambition to reproduce the content, scope or assets of another game.

| Game reference | Contribution to the design |
| --- | --- |
| *Ao Oni* | Top-down horror, interconnected-room pursuit, hiding and vulnerability. A particularly important reference for the later investigative survival-horror direction. |
| *INSIDE* | Atmosphere, environmental storytelling, readable hazards and restraint in presentation. |
| *Mark of the Ninja* | Legible enemy awareness, sight-based stealth and the relationship between player actions and detection. |
| *Portal* | Teaching a rule in isolation before varying and combining it with other rules. |
| *The Legend of Zelda: Ocarina of Time* | Listening to and reproducing short musical phrases as meaningful interaction. |
| *Pokémon* | A supplementary visual reference for readability of actions, not a reference for collecting creatures or turn-based combat. |

Non-game inspirations recorded in the original design include radio-frequency scanning, emergency lighting during a power outage, and sonar/radar systems in which gaining information can also reveal a position. They inform the three-band vocabulary, blackout and relationship between information and risk. The police-dispatch framing, investigative records and industrial signage use familiar real-world forms to support the fictional case. No specific film, novel or television adaptation is documented as a direct influence.

## 14. Technical constraints and production approach

Odin and raylib provide a lightweight desktop implementation with explicit control of input, rendering, collision and sound. The logical gameplay view is 1100 × 656. Room definitions and tuning data are external JSON; evidence and case flags preserve the investigation within a session. This allows geometry and balance to be adjusted without inventing new player mechanics for each room.

The architecture separates game state, input/update, world loading, resources, interactions, puzzle progression, AI and presentation. Authored navigation markers and steering support the Stalker. The [architecture documentation](architecture.md) and [system diagram](architecture.svg) are the dedicated technical references; the GDD focuses on the design reasons for these systems rather than reproducing the implementation.

The source has compiled and launched successfully on the developer's Apple Silicon Mac; the QA records also document Linux x86-64 validation. A packaged Mac build on a second machine, Windows and Intel Mac compatibility, hardware minima and full human performance remain unverified. The [README](../README.md) contains current build and packaging instructions. No cross-platform release guarantee is made here.

## 15. Design evolution and playtesting

The GDD is a record of decisions, not a claim that the final game was fully specified before development. The original checkpoint document remains unchanged in [the historical GDD](history/gdd-cp1.md). The final design builds on its foundation while recording the substantial revisions that occurred later.

| Phase | Design decision and outcome |
| --- | --- |
| CP1 — Concept | Defined a compact stealth-puzzle game about darkness, three frequencies, information risk and an emergency transmitter. Established must-have mechanics and a cut line. |
| CP2–CP3 — Prototype and data pipeline | Established movement, collision, interaction, room loading and external level/tuning data. These systems made later changes to environments and progression practical. |
| CP4 and subsequent redesign | Shifted from isolated signal challenges toward a police investigation in a connected facility. The final Power/Evidence/Access roles, evidence-led progression, persistent Stalker and local checkpoints established the new identity. |
| CP5 — Balance | Preserved core rules and adjusted threat pacing through external profiles. Added a progression curve rather than treating every encounter as equally demanding. |
| Later quality passes | Improved object selection, room presentation, feedback, route guidance, civilian evidence, musical replies and the coherence of the investigation. The final mirror combined established mechanics with late-game combat. |
| Final release | Increased boss variety and pressure, corrected interaction targeting and recovery feedback, refined the exploration score, completed QA and prepared promotional materials. The final archive excludes older duplicate patches and obsolete rooms. |

### Feedback and resulting decisions

Earlier developer notes identify human testers Brandon and Abirami and report difficulty keeping up with harder pursuit in an earlier build. A complete dated, individual CP6 record and a matched BEFORE/AFTER human trial were not available in the final archive. The feedback therefore informs the direction of balancing, but it does not establish that the final build was approved by those testers or that a particular numeric change produced a measured improvement.

| Problem identified during development | Design response |
| --- | --- |
| Early pursuit could interrupt a player still learning a room. | Reduced early encounter pressure, lengthened base alert and recovery protection, and made Story a more forgiving entry point. |
| A generic interaction prompt made nearby objects difficult to distinguish. | Gold target brackets, target cycling, context-specific prompts and consistent feedback make the intended action visible. |
| Visible open floor and collision could disagree. | Reviewed furniture/blocker placement and arrival geometry; retained collision diagnostics and regression checks. |
| Scanner devices could be unclear about which band or interaction they accepted. | Refined labels, wrong-band feedback and targeting; made Containment's `E` and `F` paths resolve through the same calibration rules. |
| Early boss patterns did not deliver the intended intensity, while denser patterns risked trapping the player. | Increased mark caps and pulses across five plates; reserved an escape route and added explicit vulnerability, knockdown timing and recovery feedback. |

The supplied QA and release-review records document twelve active rooms, twenty-four directed arrivals, 102 reachable interactions, 369 rover states, all three difficulty routes and 14,184 sampled wave warnings. They also describe sixty boss-recovery timing cases spanning fifteen plate/difficulty combinations and four update rates. These are automated results from the recorded builds; some final logic checks used simulated inputs and silent audio rather than a live graphical session. They support regression confidence, not measured player satisfaction. A later Mac launch log confirms startup and resource initialization for the synchronized source, not a complete new playthrough.

### Remaining design validation

The release should be evaluated with unfamiliar players who can complete the first investigation without coaching, identify the correct scanner action, recover from pursuit, interpret late boss patterns and explain the case's outcome. First-run duration, hesitation, captures, retries and comprehension should be recorded. Configuration comparisons and actual human measurements should remain separate. The [playtest notes](playtest.md), [QA report](history/qa-final.md), [release review](history/Release-review.md) and [postmortem](postmortem.md) contain the detailed evidence and limitations.

## 16. Scope, risk and production freeze

The original CP2 scope lock established a small set of essential features and a cut line for optional work. The subsequent facility redesign deliberately revisited that scope; it is recorded in the historical GDD rather than presented as part of the original locked specification. The final release freezes the implemented campaign, its twelve rooms, scanner vocabulary, evidence structure and ending.

### Release scope and cut line

| Priority | Final design boundary |
| --- | --- |
| Must-have | Complete playable case from dispatch to surface resolution; movement/collision; three-band scanner; mandatory puzzles and evidence; Stalker and local recovery; five-heart encounter and evacuation; functional feedback, assets and build instructions. |
| Supporting quality | Independent guidance/difficulty options, reduced effects, music and sound feedback, map, log, notebook, clear prompts and documented tests. These features are implemented and should be preserved. |
| Optional player content | Supply Storage, Processing and optional exhibits. These enrich the case without gating the required ending. |
| Outside release scope | Fourth frequency, battery economy, new movement physics, additional campaigns, multiplayer, full controller support and cross-session saves. These are not advertised as implemented features. |

The freeze is a design and production decision, not a claim that the final game contains no defects. New mechanics, rooms or narrative branches should not be added to this release without a revised scope, explicit time allocation and regression plan. Post-freeze work is limited to fixes, readability, documented balance changes and release preparation.

### Risk register

| Risk | Control and remaining concern |
| --- | --- |
| Progression blocker | Validate credentials, evidence gates, wrong inputs and return paths. Reproduce any reported stall before changing rules. |
| Unfair pursuit or boss wave | Preserve readable warnings, checkpoint recovery and reachable routes. Human reaction and perception still need verification. |
| Interface and collision disagreement | Keep art, active targets and walkable geometry consistent; use regression routes and the collision view. |
| Platform or asset failure | Test a clean build on the intended hardware; retain required media and record actual rights and licenses. Do not assume a successful local launch proves portable distribution. |
| Scope creep or late regression | Reuse established verbs, freeze the campaign and make isolated changes with before/after evidence and a rollback point. |

A post-freeze change should identify the observed issue, the affected design pillar, the smallest necessary correction, its impact on schedule and a reproducible acceptance check. Update the affected documentation and preserve the previous configuration or commit. A change without an identified problem and available validation time belongs in a future revision, not the submission build.

## 17. Final design vision and project references

The final release retains the original idea that information and risk are connected, but gives that idea a specific human purpose. The officer's scanner leads from a small mystery at a cemetery to the consequences of Project Resonance. Puzzles reveal evidence, pursuit interrupts the search, and the final confrontation tests the same listening and observation skills the player has developed throughout the case. The timed escape completes the obligation established by the opening call.

The success criterion is not the number of mechanics or rooms. It is whether a player understands why the officer is there, can learn and combine the game's rules, feels threatened without feeling arbitrarily blocked, and reaches the surface with a clear understanding of what happened. The remaining validation work should protect that experience rather than expand it.

### Related project documents

| Document | Purpose |
| --- | --- |
| [Historical GDD](history/gdd-cp1.md) | Original concept, checkpoint scope and later addenda; retained as development history. |
| [Architecture documentation](architecture.md) and [diagram](architecture.svg) | System relationships and frame flow. |
| [Playtest notes](playtest.md) and [CP5 balancing report](history/CP5_BALANCING_REPORT.md) | Configuration comparisons, recorded observations and validation plan. |
| [QA report](history/qa-final.md) and [release review](history/Release-review.md) | Test results, release changes and limitations. |
| [Postmortem](postmortem.md) | Developer reflection, successes, setbacks and lessons. |
| [README](../README.md) | Build, launch and full control reference. |
| [Attribution](../ATTRIBUTION.md) and [asset inventory](history/assets.csv) | AI use, asset sources and license records. |
| [Store Kit](../store/store.md) | Public-facing description, screenshots and trailer. |


