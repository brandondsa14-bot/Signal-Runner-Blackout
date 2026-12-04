# Final QA • uploaded Storm source

The submitted src folder matched the previous Storm implementation. No reproduced gameplay defect warranted changing it. The stale walkthrough, outdated design material, missing store kit, unverified audio inclusion and capture workflow were release issues. The root src.bin and embedded architectural patch are historical files. Compile src only.

## Reproduce from the root

Run `odin check src`, `odin build src -o:speed -out:SignalRunner` and `./SignalRunner`. Python 3 runs tools/validate_levels.py, tools/validate_incidents.py and tools/validate_transmission.py separately. Run `python3 tools/run_qa.py --frames ../captures` on a graphical desktop with Odin on PATH. Playback builds a temporary entry point using the project source and a temporary telemetry directory. See [raw output](playback.txt).

| Area | Evidence and limit |
|---|---|
| Startup and resources | Linux x86-64 optimized build, packaged launch under Xvfb/software graphics with null ALSA. Audio handles and cue logic checked, listening still required. The environment logged socket permission messages. Window stayed open through a timed launch. main defers resource cleanup before closing devices. No leak profiling or long soak. |
| Geometry | Level validator reported 12 active rooms, 24 directed arrivals, 102 reachable interactions and 44 clear markers. Playback checked 144 ordered crossings, three Cell 04 routes, desk/router geometry, hiding, delayed pursuit and eight AI states. Use F8 to inspect any new blocker. |
| Progression | Story playback collected all 12 indexed exhibits. Field and Night completed 41 leads each. Checkpoints, capture, new case, reader retries, rover resume, interviews and transmission were exercised. Rover analysis reported 369 reachable states with extraction possible. No exhaustive inventory permutation proof. |
| Endgame | Five replies, wrong answer, withdrawal, recovery and final escape exercised. 14,184 sampled warnings, zero empty or trimmed attacks. No observed progression blocker in completed routes. Check overlapping marks with a real player. |
| Feedback | Title, pursuit, music changes, sliders, credits and post-credits tested programmatically. A 240-frame sample measured median 6.32 ms and p95 14.72 ms in this environment. No performance guarantee. |
| Capture | Resizing the QA window initially broke fixed-pixel lamp assertions. Final capture renders gameplay into the logical texture, fits it to a separate 1920×1080 target and exports it without changing lamp coordinates. Six selected PNGs checked for dimensions and visually reviewed. The game retains its native aspect ratio. |
| Timing | Automated Story 338.65, Field 275.93, Night 263.22 simulated seconds. Scripted inputs skip human reading and discovery. These times cannot verify ten minutes for a novice. |
| Distribution | Darwin ARM64 type check passed. No Mac execution, Windows test, second physical machine, external clean clone, signed release or authenticated remote review. |

## Manual acceptance

Start with no coaching. Check gold E against Q at Reception, deliberately submit a wrong call, leave and return to the hatch, revisit a searched drawer, hide before and after being seen, exhaust lives, retry and return to title. Listen for clipping at music changes and try V with sound off. Resize on the presentation laptop. Watch the last pulse, transmit, deliberately time out once, retry and check the credits. Record the first misunderstood cue and the exact input sequence for any stall.

## Repository audit

All supplied JSON parsed. A pattern scan for common token prefixes, private keys and literal passwords found no matches in the project snapshot. This is not a history scan. No .git directory was provided. Review tracked files, archived binaries, old patches, screenshots, telemetry and rights before publication. .gitignore has no effect on files already tracked. Do not run the old merge script for this documentation edition.
