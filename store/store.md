# Signal Runner: Blackout

*Uncover the mystery. Fight the impossible. Survive the blackout.*

**Built by Brandon D'sa**

## Short description

At 2:14 a.m., a mysterious call leads a police officer to a cemetery and a case involving four missing people. Explore a dark underground facility, tune your scanner, solve signal-based puzzles, evade a relentless Stalker and fight to bring the truth back to the surface.

## About this game

Four people have vanished in Marshall, Nebraska. When a mysterious late-night call leads a police officer to St. Mercy Cemetery, a hidden passage reveals an underground facility where the power has failed and something is still listening.

**Signal Runner: Blackout** is a single-player, top-down survival horror adventure that combines investigation, exploration, stealth, puzzles and action. Search twelve interconnected environments, collect evidence and use a three-frequency scanner to restore systems, reveal hidden clues and unlock new routes. Navigate a remote-controlled security rover, listen to and repeat musical signals, and piece together the stories of the missing civilians.

But you are not alone. The Stalker responds to disturbances and can pursue you between rooms. Break its line of sight, hide in lockers or create distractions to survive. As the investigation escalates, face a multi-stage combat encounter that challenges your timing, movement and memory.

Choose from three difficulty settings and independent guidance options. Follow the signals, uncover what happened beneath the cemetery and find your way back before the facility goes silent.

## Steam-style tags

Survival Horror, Psychological Horror, Mystery, Puzzle, Exploration, Stealth, Top-Down, Pixel Graphics, Atmospheric, Singleplayer

## Similar games and design inspirations

| Game | Design influence |
| --- | --- |
| Ao Oni | Top-down horror, pursuit through connected rooms, hiding and player vulnerability. |
| INSIDE | Unsettling atmosphere, environmental storytelling and readable hazards. |
| Mark of the Ninja | Stealth feedback, enemy awareness and line-of-sight mechanics. |
| Portal | Introducing individual puzzle rules before combining them into more complex challenges. |
| The Legend of Zelda: Ocarina of Time | Listening to and reproducing short musical phrases as interactive puzzle input. |

These are design references rather than claims of equivalent scope or direct adaptations. Pokémon imagery also served as a visual reference for action readability. Radio-frequency scanning, emergency lighting and radar-inspired detection informed the game's original scanner concept.

## Controls

On the title screen, use **Left/Right** to select **Field**, **Story** or **Night shift**, then press **Enter** to begin. Story is recommended for first-time players: it gives more reaction time while retaining the investigation. Guidance can be adjusted independently of difficulty. Enter advances cinematic captions; Esc skips the current scene or pauses during play.

### Core gameplay

| Control | Action |
| --- | --- |
| WASD / Arrow keys | Move the officer. |
| E | Interact with the object in gold brackets; leave a hiding locker. |
| Q | Cycle nearby interaction targets while standing still. |
| 1 / 2 / 3 | Select the red (power), blue (evidence) or yellow (access) scanner band. At the cemetery, 1 toggles the surface barrier. |
| F | Emit a scanner pulse to reveal or activate compatible objects. Use E at the Security router, Laboratory receivers and bridge; Containment nodes accept E or a nearby F pulse. |
| L | After breaking line of sight, activate a marked fixture to distract a nearby patrol. |
| G | Cycle Guided, Assisted and Immersive written guidance, independently of objective markers and timed hints. |
| J / B | Change objective-marker visibility / briefly reveal route direction. |
| M | Open the facility map; Left/Right browses visited rooms. |
| I | Open the investigation log; Left/Right changes lead/evidence view, Up/Down pages the evidence index. |
| N / I then N | Open Notes; Up/Down switches lead, scanner notes and evidence. Enter/Right reveals lead details. Left steps back or browses pages; I returns to the log. |
| Tab | Open inventory; arrows, W/S or mouse wheel select an item, E or Enter equips it. |
| Arrows / W/S / Wheel; E / Enter; I / Esc | Navigate, confirm or close search and item-use menus. Mouse selection is also supported. |
| Esc | Pause/resume; Tab in pause switches between Settings and Field controls. |
| V / K | Toggle reduced horror effects / timed hints. Manual guidance remains available in Notes (N). |

### Puzzle and combat controls

| Context | Controls |
| --- | --- |
| Musical calls | Press 1, 2 or 3 for low, middle or high notes when YOUR TURN appears; R replays the call, Esc exits. |
| Security rover | Arrow keys or WASD drive; 1/2/3 tune at rings; E picks up or docks; B gives a tip; R restarts the current leg; Esc exits with progress. |
| Final encounter | Move with WASD/arrows, Space auto-aims and fires, left-click aims manually and fires, R reloads. Dodge warnings and shoot during the mint vulnerability ring. Approach the fallen opponent and press E within five seconds, then echo the call. Esc then X withdraws. |
| Timed escape | Follow blue arrows and interact with doors and the surface call box using E; R or Enter retries after failure. |
| Pause settings | Left/Right adjusts music; A/D adjusts sound effects; Up/Down and Space navigate/toggle settings. Enter or Esc resumes. |
| Game Over | R retries the checkpoint with case progress intact; Enter returns to the title for a new case. |

Reading evidence, inspecting inventory, solving modal puzzles and using the map, log or pause menu freeze ordinary world simulation. Ordinary capture costs one life. Checkpoints are session-only; quitting the game loses current case progress.

Developer/debug shortcuts: **F5** reloads the active balance profile, **F6** displays balance diagnostics, **F8** displays collision geometry and **F9** exports telemetry. These are optional testing tools, not required to play.

## System requirements

The game is built using **Odin and raylib** and is intended for desktop play.

| Component | Requirement or verification status |
| --- | --- |
| Operating system | macOS (Apple Silicon source launch reported by the developer); Linux x86-64 (optimized build and launch tested under Xvfb). Windows and Intel Mac builds have not been verified. |
| Processor / RAM | Minimum and recommended hardware have not been benchmarked. |
| Graphics | OpenGL-compatible desktop graphics environment; X11 on Linux. Linux QA used software rendering. Dedicated GPU requirements have not been established. |
| Audio | System audio support recommended for the intended horror experience. The Linux automated test used silent audio output; musical puzzles also provide numbered visual cues. |
| Input | Keyboard required; mouse optional. |
| Storage | Keep the complete extracted game, including `assets/` and `data/`. Allow additional space for builds and telemetry; a minimum storage requirement has not been measured. |
| Building from source | Full Odin distribution with `vendor:raylib`, native linker and platform development libraries. On macOS, install Xcode Command Line Tools. Python is not required to play. |

The standalone Mac package still requires independent second-machine testing. No minimum FPS, hardware or cross-platform compatibility guarantee is claimed. See the [build and run instructions](../README.md) and [final QA notes](../docs/history/qa-final.md).

## Content note

Contains fictional abduction and missing-person themes, distress, depictions of deceased people, bloodstains, unsettling creature imagery, stalking and pursuit, jumpscares, sudden sounds, flashing effects and fictional gunfire. Press **V** to reduce horror/motion effects; music and effects volumes can be adjusted separately in the pause menu. Reduced effects do not remove all horror content.

## AI disclosure

- **AI tool and development approach:** I used OpenAI Codex (Sol 6.1, High reasoning setting, as used during my development) as an AI development assistant. Once I had established the game's initial structure, police investigation premise and scanner concept, I used AI to help expand and refine the design using Ao Oni and the other documented inspirations above.
- **Gameplay programming and systems:** AI assisted with writing, modifying and debugging Odin/raylib code for interactions, scanner puzzles, inventory, navigation, enemy AI, difficulty settings and combat. It helped develop and iterate on the security rover, musical authentication, pursuit and multi-stage final encounter rather than serving only as a source of general programming explanations.
- **UI/UX and level design:** AI reviewed screenshots and source/level files, identified confusing objectives, overlapping prompts, lighting and object-placement issues, and proposed or helped implement improvements to the HUD, room layouts, interaction feedback and player guidance. These reviews informed successive refinements to the game's presentation and usability.
- **Narrative and game design:** AI helped brainstorm and adapt the storyline, write dialogue, develop cinematic sequences, structure clues and connect investigation mechanics to the horror experience. The project's original premise and creative direction guided these additions.
- **Visual assets:** OpenAI image generation and AI-assisted code contributed project-specific sprite art, portraits, industrial fixtures, room textures and other visual assets. The cover is an AI-assisted promotional montage based on gameplay; the five store screenshots are actual gameplay captures resized for presentation.
- **Music and sound design:** AI assisted with procedural synthesis scripts, music loops, scanner notes, ambient sounds and horror effects. Earlier third-party audio identified in the attribution notes was excluded from this release; inherited asset provenance and distribution permissions still require review where not established.
- **Debugging, balancing and testing:** AI helped investigate collision and progression problems, refine enemy and boss behaviour, review difficulty balance and create automated validation and playback tests. Automated results are not a substitute for independent human playtesting or platform compatibility tests.
- **Documentation and promotional material:** AI assisted with the README, design and technical documentation, attribution, release review and this store page. ChatGPT also edited the gameplay trailer from my recorded footage, added cinematic captions and mixed existing original synthesized game audio with new synthesized horror effects; no AI-generated gameplay footage was substituted for the recordings.

See [ATTRIBUTION.md](../ATTRIBUTION.md) and the [asset inventory](../docs/history/assets.csv) for further credits, asset provenance and outstanding rights checks. AI assistance does not establish third-party redistribution permission.

## Gameplay trailer

[Watch or download the official gameplay trailer (MP4)](trailer.mp4)

57 seconds · 1920 × 1080 · 60 FPS · H.264 / AAC · approximately 20.2 MB. The trailer uses actual gameplay footage with AI-assisted cinematic editing and sound design.

## Gameplay screenshots

### Underground exploration
![Underground exploration](screenshots/01_underground_exploration.png)

### Security rover puzzle
![Security rover puzzle](screenshots/02_security_rover.png)

### Hiding from the Stalker
![Hiding from the Stalker](screenshots/03_hiding_from_stalker.png)

### Stalker pursuit
![Stalker pursuit in Containment](screenshots/04_stalker_pursuit.png)

### Boss encounter
![Boss danger zones](screenshots/05_boss_danger_zones.png)

[View the promotional cover artwork](Blackout-Reveal.png)