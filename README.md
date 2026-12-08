# Signal Runner: Blackout

![Signal Runner: Blackout — promotional cover](store/Blackout-Reveal.png)

> **Uncover the mystery. Fight the impossible. Survive the blackout.**

A 2D investigative survival-horror adventure developed by **Brandon D'sa** for **CSCI 4160U — Game Development, Ontario Tech University (Fall 2026)**.

**[How to play](#getting-started) · [Controls](#controls) · [Gameplay trailer](store/trailer.mp4) · [Architecture](docs/architecture.md) · [Releases](https://github.com/brandondsa14-bot/Signal-Runner-Blackout/releases)**

*Cover artwork is promotional material based on gameplay, not an in-game screenshot.*

---

## Table of contents

- [About the game](#about-the-game)
- [Gameplay features](#gameplay-features)
- [Gameplay screenshots](#gameplay-screenshots)
- [System requirements](#system-requirements)
- [Getting started](#getting-started)
  - [Option A — Play a packaged build](#option-a--play-a-packaged-build)
  - [Option B — Build from source](#option-b--build-from-source)
- [Your first investigation](#your-first-investigation)
- [Controls](#controls)
- [Difficulty and accessibility](#difficulty-and-accessibility)
- [World layout](#world-layout)
- [Technical architecture](#technical-architecture)
- [Repository structure](#repository-structure)
- [Balancing and testing](#balancing-and-testing)
- [Create a playable package](#create-a-playable-package)
- [Troubleshooting](#troubleshooting)
- [Known limitations](#known-limitations)
- [Project documentation](#project-documentation)
- [Credits and attribution](#credits-and-attribution)

## About the game

At 2:14 a.m., a mysterious phone call draws a Marshall police officer to St. Mercy Cemetery in Nebraska. Four people have disappeared. A concealed entrance leads beneath the cemetery into a research facility where the power has failed, evidence has been abandoned, and something is still listening.

Equipped with a three-frequency police scanner, the player investigates the facility, recovers clues, solves environmental and musical puzzles, and evades the Stalker. The investigation builds toward a final encounter that tests the skills learned throughout the game, followed by an attempt to return to the surface.

The core design combines the exploration and environmental interactions of an adventure RPG with the tension of a room-based indie horror game. The scanner is both a tool for solving problems and a potential source of danger.

| Project information | Details |
| --- | --- |
| Developer | Brandon D'sa |
| Genre | Investigative survival horror / mystery / puzzle adventure |
| Perspective | 2D top-down |
| Game mode | Single-player, self-contained campaign |
| Game world | 12 interconnected rooms |
| Programming language | [Odin](https://odin-lang.org/) |
| Graphics, input and audio | [raylib](https://www.raylib.com/) via `vendor:raylib` |
| Level and balancing data | JSON |
| Development and QA tools | Git, GitHub, LDtk (early design), Python 3 (optional developer tooling) |
| Intended play time | Approximately 10 minutes or longer, depending on reading, exploration and retries; not a measured novice average |

## Gameplay features

- **Three-frequency scanner:** select red for power, blue for evidence and yellow for access. Apply these rules to different devices and puzzles.
- **Investigation and exploration:** search the facility, examine documents, collect items, unlock routes and discover the stories of four missing people.
- **Musical authentication:** listen to and repeat sequences using three numbered notes. Visual lamps and replay controls support players who cannot identify pitches by ear.
- **Security rover:** navigate a grid-based security challenge, switch frequencies at designated rings and retrieve a credential.
- **Dynamic Stalker AI:** an eight-state enemy responds to sight and disturbances, searches for the player and can pursue through connected rooms.
- **Final encounter:** dodge telegraphed attacks, use a firearm during vulnerability windows and solve musical replies across five hearts.
- **Player assistance:** independently adjustable difficulty, objective guidance, route markers, timed hints and an investigation notebook.
- **Recovery and replay:** three lives, session-based checkpoints, retry options and a complete title-to-ending campaign.

## Gameplay screenshots

| Investigation | Security rover |
| --- | --- |
| ![Underground exploration](store/screenshots/01_underground_exploration.png) | ![Security rover puzzle](store/screenshots/02_security_rover.png) |
| Search rooms, inspect evidence and follow the case. | Navigate a frequency-dependent security puzzle. |
| **Stealth and hiding** | **Stalker pursuit** |
| ![Hiding from the Stalker](store/screenshots/03_hiding_from_stalker.png) | ![Stalker pursuing the officer](store/screenshots/04_stalker_pursuit.png) |
| Use the environment to avoid detection. | React to a threat that follows the player through the facility. |

The [full store page](store/store.md) includes more screenshots, the final encounter and promotional information. [Watch the gameplay trailer](store/trailer.mp4) (MP4; download if GitHub does not play it inline).

## System requirements

| Component | Requirement / verification status |
| --- | --- |
| macOS (Apple Silicon) | Source build and launch reported on Apple M4; recommended Mac target. Standalone package on a second Mac remains unverified. |
| Linux (x86-64) | Earlier optimized build and automated launch tested under Xvfb with software graphics and silent audio. A normal X11-capable desktop is needed for interactive play. |
| Windows / Intel Mac / other targets | Game builds not verified. No compatibility guarantee; the portable builder supports macOS and Linux only. |
| Graphics | Desktop OpenGL-capable environment and appropriate graphics drivers. Logical render size: 1100 × 656; window is resizable. |
| Audio | Working audio output recommended; headphones recommended for atmosphere. Musical puzzles include visual cues. |
| Input | Keyboard required; mouse optional. Controller support is not implemented as a complete input scheme. |
| CPU, RAM and storage | Minimum hardware has not been benchmarked. Keep all runtime assets and data, and leave space for builds and telemetry. |
| Source build | Git (for cloning), full Odin distribution with `vendor:raylib`, native linker and platform libraries. |
| Optional developer tools | Python 3 for validation and packaging; not required for playing or compiling the game normally. |

## Getting started

Choose **Option A** if you only want to play a prebuilt release. Choose **Option B** if you want to inspect, compile or modify the source code. For grading from a fresh clone, Option B is the reproducible source-build route.

### Option A — Play a packaged build

1. Visit the [GitHub Releases page](https://github.com/brandondsa14-bot/Signal-Runner-Blackout/releases).
2. If a native playable ZIP has been uploaded, download the **release asset** that matches your operating system and CPU architecture (not GitHub's automatically generated source-code ZIP). If no matching package is available, use Option B.
3. Extract the entire archive into a normal writable folder. Do not run the executable inside the ZIP or move it away from its accompanying `assets/` and `data/` directories.
4. Launch using the instructions for your operating system below.

**macOS**

Open `Play.command` in the extracted folder. Alternatively, open Terminal, navigate to that folder (type `cd ` and drag the folder into Terminal, then press Return), and run:

```sh
sh ./Play.command
```

If the executable has lost its permission bits during extraction, run `chmod +x ./SignalRunner ./Play.command` first. macOS may block an unsigned downloaded executable; use the source-build route if you cannot verify the package's origin. Do not disable system-wide security protections.

**Linux**

Open a terminal in the extracted folder and run:

```sh
chmod +x ./SignalRunner ./play.sh
sh ./play.sh
```

The native package includes the game executable, launcher, media, level and tuning data, and attribution information. It does not require an Odin compiler, but still depends on compatible system graphics, audio and runtime libraries. A binary built for one operating system or CPU is not automatically portable to another.

### Option B — Build from source

#### Step 1 — Install the prerequisites

<details open>
<summary><strong>macOS setup (Apple Silicon recommended)</strong></summary>

Open Terminal and install Apple's Command Line Tools if not already installed:

```sh
xcode-select --install
```

Complete the installation dialog, then verify the tools and your processor:

```sh
xcode-select -p
git --version
clang --version
uname -m
```

`arm64` identifies a native Apple Silicon environment. Download a compatible **complete Odin distribution** from the [official Odin releases](https://github.com/odin-lang/Odin/releases). See the [official installation guide](https://odin-lang.org/docs/install/) for release requirements.

Extract the distribution and place the entire folder in a location you control, for example `~/Developer/odin`. The `odin` executable must remain alongside its `base`, `core` and `vendor` directories. The folder should look like this:

```text
~/Developer/odin/
├── odin
├── base/
├── core/
└── vendor/
    └── raylib/
```

If you used the example location, add it to the current terminal's PATH:

```sh
export PATH="$HOME/Developer/odin:$PATH"
odin version
```

To retain this PATH in new macOS zsh terminals, add it once to your shell configuration:

```sh
printf '\nexport PATH="$HOME/Developer/odin:$PATH"\n' >> ~/.zshrc
source ~/.zshrc
```

If you installed Odin elsewhere, use that actual directory instead. If `odin version` already works with a full distribution, skip the PATH changes. The game imports Odin's bundled raylib bindings, so a separate Homebrew raylib installation is not normally needed.

</details>

<details>
<summary><strong>Linux setup (Ubuntu/Debian example)</strong></summary>

Install the compiler/linker tools and the common desktop graphics, windowing and audio development packages. Package names vary by distribution and version.

```sh
sudo apt update
sudo apt install git build-essential clang \
  libasound2-dev libx11-dev libxrandr-dev libxi-dev \
  libgl1-mesa-dev libglu1-mesa-dev libxcursor-dev \
  libxinerama-dev libwayland-dev libxkbcommon-dev
```

Download the matching full Linux distribution from the [Odin releases page](https://github.com/odin-lang/Odin/releases). Extract its contents into a directory such as `~/Developer/odin`, retaining the compiler and library directories together. For that example location:

```sh
export PATH="$HOME/Developer/odin:$PATH"
odin version
git --version
clang --version
```

For a Bash terminal, you can add the export line once to `~/.bashrc` to retain it. Consult the [Odin installation guide](https://odin-lang.org/docs/install/) and [raylib Linux setup guide](https://github.com/raysan5/raylib/wiki/Working-on-GNU-Linux) for other distributions or dependency errors. Use a graphical desktop session for gameplay, not a headless SSH terminal.

</details>

<details>
<summary><strong>Windows and other unverified platforms</strong></summary>

This project has not been validated as a Windows game. Odin's [Windows installation instructions](https://odin-lang.org/docs/install/) explain the MSVC C++ toolchain and Windows SDK requirements, but installing those tools does not establish that this game's source or native bindings will build and run. No Windows executable or unsupported-platform instructions are promised. Use a documented Mac or Linux environment for assessment where possible.

</details>

**Compiler compatibility:** Earlier Linux QA records identify Odin `dev-2026-11-nightly` (`9a69916`), and the author's Apple Silicon launch log reports raylib 6.0. These are recorded environments, not a universal minimum-version claim. If a newer Odin version changes `vendor:raylib` or standard-library APIs, prefer a compatible full compiler distribution from the [release archive](https://github.com/odin-lang/Odin/releases) and record the output of `odin version` when reporting errors.

#### Step 2 — Clone the repository

Open a terminal and choose where you want to store the project:

```sh
mkdir -p "$HOME/Developer"
cd "$HOME/Developer"
git clone https://github.com/brandondsa14-bot/Signal-Runner-Blackout.git
cd Signal-Runner-Blackout
```

Check that you are in the game root:

```sh
pwd
ls
git remote -v
```

You should see `src/`, `assets/`, `data/` and `README.md`. If you already cloned the repository, open your existing clone rather than cloning into the same directory again. If you downloaded a source ZIP, extract it and navigate into the folder containing those files; skip `git clone` and the remote check.

#### Step 3 — Verify the source and launch the game

From the repository root:

```sh
odin version
odin check src
odin run src
```

`odin check src` checks the game source without launching it. `odin run src` compiles and starts the game in one step. A successful launch should open the title screen. Enable sound, select a difficulty, and press **Enter** to begin.

The application is a native desktop game. No web server, API keys, database, Python environment or asset-generation step is necessary for normal gameplay.

#### Step 4 — Optional optimized executable

To build a standalone executable for your current computer instead of compiling on every launch:

```sh
odin build src -o:speed -out:SignalRunner
./SignalRunner
```

Keep the executable in the repository root when launching this way. Asset paths and `data/tuning_active.json` are relative to the working directory. Do not run from `src/` or move only the executable into another folder.

#### Step 5 — Optional VS Code workflow

Open the project root using **File → Open Folder** in VS Code. Open **Terminal → New Terminal**. Run the same commands from the integrated terminal; no editor-specific build extension is required. If you installed Odin after opening VS Code, restart its terminal or reload the application so the updated PATH is available.

## Your first investigation

For a first playthrough, select **Story** difficulty and **Guided** assistance. These settings retain the story and puzzles while making pursuit and navigation more approachable.

1. On the title screen, use the Left/Right arrow keys to choose difficulty. Press **G** to change the guidance mode if needed, then **Enter** to begin.
2. Read the opening captions. Enter advances a caption; Esc skips the current scene.
3. Explore the cemetery, investigate the marked objects and follow the current lead into the facility.
4. Approach an object until gold brackets appear. Press **E** to interact; if the wrong object is selected, stand still and press **Q**.
5. Select the required scanner frequency and use the contextual action shown on screen. Some devices accept **E**, others require **F**.
6. If you become lost, press **N** to open Notes, **B** for temporary direction or **M** for the facility map. **J** changes the objective marker visibility.
7. When pursued, use furniture, corners, doors and hiding lockers to break the Stalker's line of sight. Do not assume a room transition always ends a chase.

> **Checkpoint warning:** Progress is retained when retrying within the current session. There is no permanent save-and-load feature. Quitting the application loses the current case.

### Reading the interface

| Indicator | Meaning |
| --- | --- |
| Gold brackets | The object currently selected for interaction with E. |
| Blue direction marker / route | Guidance toward the current objective; distinct from the selected interaction target. |
| Red, blue, yellow scanner indicators | Current signal band. |
| Three lives | Remaining opportunities before ordinary Game Over. |
| Case and people counters | Progress through the investigation and missing-person discoveries. |
| Facility links | Overall facility milestones, not the number of receivers calibrated in a single puzzle. |
| SPOTTED / pursuit warnings | The Stalker has detected the player or an encounter is escalating. |

## Controls

Controls are context-dependent. The prompt shown in the active game screen is the authority for the current action, especially when a key has different meanings in exploration, a puzzle, combat or a menu.

### Movement and environmental interactions

| Key | Action |
| --- | --- |
| `W A S D` / Arrow keys | Move the officer. Separate-axis collision handling allows sliding along solid obstacles. |
| `E` | Interact with the gold-highlighted target; enter an available hiding spot or leave a locker. |
| `Q` | Cycle nearby interaction targets while standing still. |
| `L` | After breaking line of sight, activate a marked fixture to misdirect a nearby patrol. |
| `Esc` | Pause during normal play; skip the current cinematic scene when applicable. |

### Signal scanner

| Key | Frequency / action | Purpose |
| --- | --- | --- |
| `1` | Red — Power | Electrical interactions. At the cemetery, toggles the surface barrier. |
| `2` | Blue — Evidence | Reveals or interacts with concealed information. |
| `3` | Yellow — Access | Security and access-related interactions. |
| `F` | Carrier pulse | Sends the selected signal into the environment. |
| `E` | Device-specific submission | Use at the Security router, Lab receivers and bridge as prompted. Containment accepts either E on a selected node or F nearby, in any order across nodes. |

### Investigation, guidance and inventory

| Key | Action |
| --- | --- |
| `G` | Cycle Guided, Assisted and Immersive written guidance. Independent of markers and timed hints. |
| `J` | Cycle objective markers: Always on, Adaptive, Off. Also available in title and pause screens. |
| `B` | Briefly display route direction; contextual tip in the rover. |
| `K` | Toggle timed hints. Manual hints remain available in Notes. |
| `N` / `I` then `N` | Open Notes. Up/Down changes lead, scanner notes and evidence; Enter/Right reveals a lead detail; Left steps back or browses pages; I returns to the log. |
| `I` | Investigation log. Left/Right changes lead/evidence view; Up/Down pages the evidence index. |
| `M` | Facility connections map. Left/Right inspects a visited room's filed point of interest. |
| `Tab` | Inventory. Arrows, W/S or wheel select an item; E or Enter equips. |
| Arrows / `W` / `S` / wheel | Navigate search and item-use menus; E or Enter confirms; I or Esc closes. Mouse selection also works. |

### Musical puzzles and security rover

| Context | Action |
| --- | --- |
| Musical call: `1` / `2` / `3` | Play low/red, middle/blue or high/yellow when YOUR TURN appears. |
| Musical call: `R` / `Esc` | Replay the current call / leave the device. Accepted calls remain filed during this case. |
| Rover: Arrow keys | Drive the rover. |
| Rover: `1` / `2` / `3` | Tune at frequency rings. |
| Rover: `E` | Pick up or dock as prompted. |
| Rover: `B` / `R` / `Esc` | Get a tip / restart the current leg / leave with progress. |

<details>
<summary><strong>Final encounter and escape controls — minor gameplay spoilers</strong></summary>

| Key | Action |
| --- | --- |
| WASD / arrows | Move and dodge danger warnings. |
| `Space` | Automatically aim at Voss and fire during the mint vulnerability window. |
| Mouse click | Manual aiming and firing. |
| `R` | Replenish ammunition; replay the current musical call when that screen is active. |
| `E` | Approach and interact with the fallen copy within five seconds, then echo its numbered call. Missing the window or giving a wrong reply restarts the current plate; broken hearts are retained. |
| `Esc`, then `X` | Withdraw from the encounter. |
| Timed escape | Follow blue arrows and use E at doors and the surface call box. R or Enter retries an escape failure. |

</details>

### Menus, settings and recovery

| Key | Action |
| --- | --- |
| Left / Right on title | Select difficulty: Field, Story or Night shift. |
| `Enter` | Begin the case or advance cinematic captions. |
| `Esc`, then `Tab` | Pause and switch between Settings and Field controls. |
| Up / Down, then `Space` | Navigate and toggle settings, or use the displayed shortcut. Enter or Esc resumes. |
| Left / Right in Settings | Adjust music volume. |
| `A` / `D` in Settings | Adjust effects volume. |
| `V` | Toggle reduced horror effects. |
| `R` on Game Over | Restore three lives and retry the checkpoint with the case intact. |
| `Enter` on Game Over | Return to the title for a new investigation. |

Search, item selection, inventory, Notes, log, map, interviews, access readouts and pause menus freeze the ordinary world simulation. The timed escape has its own recovery rules. Ordinary capture costs one life; the game returns the player to a safe checkpoint with temporary protection if lives remain.

## Difficulty and accessibility

| Difficulty | Design intention |
| --- | --- |
| Story | More forgiving pursuit and reaction time for first-time players. |
| Field | Standard investigation and survival pressure. |
| Night shift | More demanding threat behaviour and narrower reaction windows. |

Guidance is separate from threat difficulty:

| Assistance | What it provides |
| --- | --- |
| Guided (default) | Targets, next steps and contextual controls. |
| Assisted | More explicit target details and directions. |
| Immersive | Goals and essential controls, with less written guidance. |

Marker visibility (J) and timed hints (K) can be adjusted independently. Musical puzzles use numbered visual lamps as well as audio. The pause menu provides music and effects volume settings; V reduces flashes, shake and nonessential horror audio.

**Content note:** Fictional disappearances, distress, depictions of deceased people, bloodstains, disturbing creature imagery, pursuit, jumpscares, sudden sounds, flashing effects and fictional gunfire. Reduced effects do not remove all horror content or guarantee photosensitivity safety.

## World layout

The twelve-room facility is interconnected rather than a strictly linear corridor. Reception acts as an early hub; keys, evidence, scanner puzzles and story prerequisites determine which routes are available.

![Facility connection map — all twelve rooms](docs/architecture-diagrams/facility-map.png)

*Physical connections between the rooms. This is a schematic map, not a single contiguous floor plan or a guarantee that every door is initially unlocked.*

The [Game Design Document](docs/gdd.md) explains each room's purpose and the investigation's narrative progression. It contains full story spoilers.

## Technical architecture

The implementation uses Odin and raylib with external JSON configuration and a shared game state. The main loop updates gameplay and audio before rendering the resulting state. The game does not rely on a separate commercial game engine or a full entity-component-system framework.

![Signal Runner: Blackout system architecture](docs/architecture.svg)

*Overview of application startup, gameplay systems, shared state, rendering, audio and data flow.*

### Core programming techniques

| Technique | Implementation | Why it matters |
| --- | --- | --- |
| Finite state machines | [`ai.odin`](src/ai.odin), [`states.odin`](src/states.odin) | Separates eight Stalker behaviours and their transitions, making pursuit easier to reason about and tune. |
| Data-driven design | [`data.odin`](src/data.odin), [`balance.odin`](src/balance.odin), [`data/`](data/) | Room geometry and balancing parameters are externalized in JSON for iteration and testing. |
| Update/render separation | [`main.odin`](src/main.odin), [`game.odin`](src/game.odin) | Processes gameplay and sound before drawing the current frame, separating simulation from presentation. |
| Resource lifecycle | [`resources.odin`](src/resources.odin), [`main.odin`](src/main.odin) | Loads assets once, reuses them throughout the session and releases them on shutdown. |
| Collision and navigation | [`game.odin`](src/game.odin), [`navigation.odin`](src/navigation.odin) | Uses bounding rectangles and axis-separated player movement; enemy routing accounts for obstacles. |
| Boss phase management | [`c17_link.odin`](src/c17_link.odin), [`mirror_waves.odin`](src/mirror_waves.odin) | Coordinates vulnerability, attacks, timed knockdown and musical counterplay. |

For the actual frame loop, state diagrams, source excerpts, module index and architectural trade-offs, see **[architecture.md](docs/architecture.md)**.

## Repository structure

```text
Signal-Runner-Blackout/
├── src/                     # Odin source code and gameplay systems
├── assets/                  # Runtime artwork, music, sound and fonts
├── data/
│   ├── levels/              # JSON rooms, objects and collision geometry
│   ├── tuning_active.json   # Profile loaded by the running game
│   ├── tuning_before.json   # Earlier balancing configuration
│   ├── tuning_after.json    # Revised balancing configuration
│   └── tuning.json          # Additional retained tuning data
├── docs/
│   ├── architecture.md      # Technical design and module guide
│   ├── architecture.svg     # High-level system diagram
│   ├── architecture-diagrams/ # Supporting architecture images
│   ├── gdd.md               # Final game design document
│   ├── playtest.md          # External feedback and balancing evidence
│   ├── postmortem.md        # Development reflection
│   ├── postmortem-images/   # Development comparison screenshots
│   └── history/             # Earlier checkpoint and QA records
├── store/
│   ├── Blackout-Reveal.png  # Promotional cover
│   ├── screenshots/         # Five gameplay captures
│   ├── trailer.mp4          # Gameplay trailer
│   └── store.md             # Steam-style store information
├── telemetry/               # Exported gameplay measurements
├── tests/                   # Automated input-playback harness
├── tools/                   # Validators and native package builder
├── ATTRIBUTION.md           # AI disclosure and asset licensing records
└── README.md                # You are here
```

## Balancing and testing

The game was refined using external playtesting feedback, before-and-after tuning configurations and automated validation. Feedback informed the objective tracker, interaction highlighting, UI, puzzle variety and threat pacing. See [playtest.md](docs/playtest.md) for the named player observations, configuration comparisons and evidence limitations.

### Developer shortcuts

These are diagnostic tools, not necessary for ordinary gameplay.

| Key | Purpose |
| --- | --- |
| `F5` | Reload `data/tuning_active.json`. |
| `F6` | Show balance diagnostics. |
| `F8` | Show collision geometry. |
| `F9` | Export telemetry under `telemetry/`; existing snapshots may be overwritten. |

Before changing balancing values or exporting new data, preserve a copy of the existing evidence. The BEFORE and AFTER JSON profiles are reference configurations. The recorded CSV runs are not a controlled matched human BEFORE/AFTER experiment.

### Validation commands

From the repository root, with Python 3 and Odin installed as appropriate:

```sh
odin check src
python3 tools/validate_levels.py
python3 tools/validate_incidents.py
python3 tools/validate_transmission.py
```

To run the automated input-playback suite in a suitable graphical environment:

```sh
python3 tools/run_qa.py
```

Optional screenshot export (outside the repository):

```sh
python3 tools/run_qa.py --frames ../qa-captures
```

Earlier QA records cover room connectivity, reachable interactions, enemy behaviours, puzzle progression, boss phases and evacuation. They do not guarantee that every input sequence, platform or new source revision is bug-free. The developer's Mac launch confirms startup, not a full independent acceptance playthrough. Consult the historical QA report under `docs/history/` (or `docs/` in earlier snapshots) for the original test conditions.

## Create a playable package

This is a developer/release step, not required to play from source. Use the intended target computer with Odin and Python 3 installed. From the project root:

```sh
python3 --version
python3 tools/build_portable.py
```

Or provide a fresh output filename:

```sh
python3 tools/build_portable.py ../Signal-Runner-Native-Build.zip
```

The script builds a native optimized executable, gathers runtime files and attribution, creates the platform launcher and verifies the ZIP. The default output filename includes the OS and processor. It refuses to overwrite an existing archive. It is not a cross-compiler.

After packaging, extract the ZIP to a separate folder and test it using Option A. Verify the title screen, sound, a puzzle, checkpoint recovery and the ending. Review attribution and outstanding asset rights before public redistribution, and upload only a tested, appropriately licensed build to GitHub Releases.

## Troubleshooting

| Symptom | What to check |
| --- | --- |
| `odin: command not found` | Run `command -v odin`. Ensure the directory containing the Odin executable is on PATH; open a fresh terminal if necessary. |
| Cannot find `vendor:raylib` or core packages | Install the full Odin distribution, not just its executable. Keep `base/`, `core/` and `vendor/` together. Check the compiler version and architecture. |
| macOS linker or SDK error | Verify `xcode-select -p` and `clang --version`. Install or repair Apple's Command Line Tools as needed. |
| Linux linker / missing X11 or OpenGL libraries | Install the appropriate distribution packages from the Linux setup section; check graphics drivers and run on a graphical desktop. |
| `src` directory not found or missing assets | Use `pwd` and `ls` to confirm the working directory is the repository root (or the extracted package root). Keep all runtime folders intact. |
| Executable permission denied | In a trusted extracted package, restore executable permission with `chmod +x ./SignalRunner`. Use the platform launcher. |
| Cannot create native package because the output exists | Supply a different filename rather than overwriting the previous release. |
| Packaging reports missing `assets.csv` | Check the inventory location expected by `tools/build_portable.py`: older snapshots use `docs/assets.csv`, reorganized versions use `docs/history/assets.csv`. The script and inventory path must agree. |
| No sound | Check system output and in-game music/effect volume. Musical replies can be completed using numbered visual cues. |
| Not sure what to do next | Switch to Assisted (G), open Notes (N), show direction (B), or change marker visibility (J). Read the prompt for the current object. |
| Lost all lives | Press R to retry the checkpoint. Enter starts over from the title. |

When reporting a defect, include the OS, `uname -m` where applicable, `odin version`, commit (`git rev-parse --short HEAD`), exact error or steps to reproduce, and room/difficulty if relevant.

## Known limitations

- Checkpoints are session-only; there is no persistent save/load system.
- Full Windows, Intel Mac and second-machine native package compatibility has not been established.
- Human follow-up testing is limited; the late boss, collision edge cases and first-time guidance would benefit from additional blind playtests.
- Automated tests and prior successful launches do not establish that the latest build is free of defects.
- Formal accessibility certification and hardware performance minima have not been established.
- Some asset provenance and redistribution permissions still require confirmation; refer to `ATTRIBUTION.md` before distributing the project or a packaged build.

## Project documentation

| Document | What it covers |
| --- | --- |
| [Game Design Document](docs/gdd.md) | Premise, mechanics, narrative, design pillars, player experience and scope. |
| [Technical architecture](docs/architecture.md) | Source-level systems, programming techniques and engineering trade-offs. |
| [Architecture diagram](docs/architecture.svg) | Visual overview of the game systems and their relationships. |
| [Playtest notes](docs/playtest.md) | External player feedback, before/after parameters and recorded evidence. |
| [Postmortem](docs/postmortem.md) | Personal reflection on successes, challenges, limitations and lessons learned. |
| [Development history](docs/history/) | Earlier checkpoint documents, balancing and QA evidence where retained. |
| [Store kit](store/store.md) | Promotional description, trailer, screenshots and player information. |
| [Attribution](ATTRIBUTION.md) | AI use, asset origins, licences and outstanding rights verification. |
| [Telemetry guide](telemetry/README.md) | Gameplay measurement exports and interpretation. |

## Credits and attribution

**Created by Brandon D'sa** — Ontario Tech University, Computer Science, Fall 2026.

Thank you to the external playtesters whose feedback helped refine the game's interactions, guidance, pacing and presentation.

Design influences include *Ao Oni*, *The Legend of Zelda: Ocarina of Time*, *Pokémon X and Y*, and the enemy-pattern learning of *Dark Souls* and *Elden Ring*. These are creative references, not claims that the project uses their assets or is affiliated with their creators.

AI assistance was used extensively for development, including implementation and refinement of gameplay systems, debugging, artwork, documentation and testing support, particularly after Checkpoint 4. This README was also prepared with ChatGPT assistance. See [ATTRIBUTION.md](ATTRIBUTION.md) for the detailed disclosure and asset-by-asset records. Public access to the repository does not itself grant a licence to redistribute third-party assets.

---

*Signal Runner: Blackout — CSCI 4160U final game development project.*
