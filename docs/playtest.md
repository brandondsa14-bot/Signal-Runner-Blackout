# Signal Runner: Blackout — Playtesting and Balancing

**Developer:** Brandon D'sa  
**Course:** CSCI 4160U — Game Development  
**Semester:** Fall 2026

## 1. Purpose of playtesting

I wanted the game to become more challenging as the player progressed, but I did not want difficulty to come from unclear instructions, awkward controls or technical problems. Early rooms were meant to teach exploration and scanner use, while the deeper areas would introduce more demanding puzzles and enemy encounters, leading to the final boss.

As the developer, I knew where every item was and what every puzzle required. Having other people play the game helped me see where that knowledge was affecting my judgment. I collected feedback about navigation, interactions, enemy pressure, puzzle variety and the overall presentation, and used it to guide changes during the later checkpoints and final development.

## 2. External playtesters

The following are my qualitative notes from two friends who played earlier versions of the game. Exact dates, build identifiers, difficulty settings and individual run times were not retained with these notes. The feedback is paraphrased rather than presented as direct quotations.

### 2.1 Daniel Gregic — Enemy encounters and environmental interactions

**What went well.** Daniel enjoyed the mob's ability to follow him between rooms. He liked having to make quick decisions about whether to keep running, escape into another room or hide. This made exploring the facility feel more tense than simply walking around collecting items.

**What did not go well.** He struggled to identify which drawers, desks and cabinets he was interacting with when several objects were close together. The generic interaction prompts did not always distinguish the selected object. He also encountered what appeared to be an invisible wall after the mob passed through an area, temporarily preventing movement toward certain objects. These issues were especially frustrating during a chase.

**Changes made in response:**

- Added gold corner highlights around the selected interactive object so the player can see what pressing `E` will affect.
- Improved contextual prompts to identify the object or action rather than relying only on generic labels.
- Provided `Q` to cycle through nearby targets and revised overlapping object positions and interaction bounds.
- Investigated player collision, nearby objects and the Stalker's navigation; revised relevant geometry and interaction logic.

I wanted to retain cross-room pursuit because it was one of the features Daniel enjoyed. The goal was to remove unnecessary frustration without taking away the pressure created by the Stalker. The available notes do not establish that the exact mob-related invisible-wall case was subsequently reproduced and resolved in a human retest.

### 2.2 Binyam Yohannes — Objectives, navigation and onboarding

**What went well.** Binyam enjoyed the investigative concept, exploring rooms, collecting evidence and using the scanner. He liked gradually learning more about the missing individuals and discovering how different rooms contributed to the investigation.

**What did not go well.** He was frequently unsure where to go next or which item was required. In Reception, locating the ceramic fuse was not obvious. When doors required a badge, key or code, he sometimes returned to rooms he had already searched because he did not know whether he had missed something. The problem was often finding the next puzzle rather than solving it.

**Changes made in response:**

- Reworked objective and hint wording to identify the relevant room, item and next interaction, including the fuse near the southeast power panel in Reception.
- Improved directions for the staff badge, Archive key, hidden scanner clue and transitions between the main investigation rooms.
- Improved locked-door feedback so players could understand the remaining access requirements.
- Refined the HUD, objective tracker and navigation assistance, including the later Guided, Assisted and Immersive options.

This was one of the most important lessons from playtesting. I had designed the game so players discover their next step by interacting with the environment, but I underestimated how easily a new player could get lost. I went through several iterations of the objective text, font, layout and marker system. I wanted something clear without revealing every answer or taking up too much of the screen.

## 3. Broader feedback and late-development changes

In addition to the individual feedback above, earlier playtesting and my own review revealed that the scanner loop could become repetitive. Players wanted more to do than repeatedly scan rooms, locate evidence and unlock another area. This feedback was recorded qualitatively; it was not assigned to a particular tester or measured as a separate survey result.

I felt I owed it to myself to make the game closer to the adventure RPG I originally wanted to create. Drawing on the horror atmosphere of *Ao Oni* and the musical interactions of *The Legend of Zelda: Ocarina of Time*, I expanded the scanner into a more varied puzzle system. Musical authentication sequences, receiver calibration, the security rover challenge and a final combat-and-musical encounter gave players additional ways to engage with the investigation. The story also became more developed instead of ending immediately after a fixed number of collected evidence items.

The visual presentation needed improvement as well. Earlier versions had large HUD bands, overlapping text, simple room artwork and harsh rectangular lighting. I refined the objective hierarchy, interaction highlighting, scanner feedback, room artwork and lighting to make the underground facility more readable and immersive. AI assistance was extensive during these revisions; the implementation and asset assistance are disclosed in [ATTRIBUTION.md](../ATTRIBUTION.md).

### Qualitative before-and-after design changes

| Area | Before | After / final design direction | Reason for change |
| --- | --- | --- | --- |
| Object selection | Generic prompts; nearby objects difficult to distinguish | Gold target brackets, contextual prompts and `Q` cycling | Reduce unintended interactions, especially during pursuit |
| Navigation | Limited next-step details; repeated searching and backtracking | More specific objectives, contextual hints, route assistance and objective markers | Help first-time players progress independently |
| HUD | Large objective area, overlapping labels, limited visual hierarchy | More compact HUD, clearer action and scanner feedback | Preserve gameplay space and reduce confusion |
| Puzzle variety | Repeated scanner use and evidence collection | Musical challenges, calibration and rover encounters | Provide more meaningful tasks and variety |
| Narrative | Simpler collection-based progression | Missing-person investigation, more developed encounters and ending | Give players a reason to continue exploring |
| Enemy pressure | Cross-room chase was engaging but movement and selection could become frustrating | Retained pursuit, refined collision/targeting and external tuning | Keep intended tension while reducing unfair obstacles |
| Final encounter | Earlier attack patterns and feedback needed refinement | Five-heart encounter with escalating attack waves and musical responses | Create a challenging climax that rewards learning patterns |

These are implementation changes and design intentions, not measured improvements in tester satisfaction or completion time.

### Optional guidance without removing exploration

The final-update source contains three guidance modes (`G`): **Guided** for targets and controls, **Assisted** for more explicit directions and controls, and **Immersive** for goals and essential controls. The objective marker preference (`J`) can be Always, Adaptive or Off; `B` can show a route bearing temporarily. These are separate from the combat difficulty settings. Relevant systems include [`case_leads.odin`](../src/case_leads.odin), [`dispatch_guidance.odin`](../src/dispatch_guidance.odin), [`dispatch_display.odin`](../src/dispatch_display.odin) and [`adaptive_marker.odin`](../src/adaptive_marker.odin).

I deliberately retained the environmental investigation loop. A more direct marker can reduce the feeling of discovering things on your own, but optional help gives a frustrated player a way forward without forcing every player to use it.

## 4. CP5 — Numerical balancing: before and after

The values below were checked directly against the project JSON files. The two profiles change tuning rather than replacing the game's levels or puzzles. The active configuration in the inspected project archives matches the AFTER profile byte for byte.

- [Before profile](../data/tuning_before.json)
- [After profile](../data/tuning_after.json)
- [Active profile](../data/tuning_active.json)
- [Balancing implementation](../src/balance.odin)

### 4.1 Base tuning parameters

| Parameter | Before | After | Intended effect |
| --- | ---: | ---: | --- |
| Player movement speed (units/s) | 155 | 155 | Keep movement familiar |
| Stalker patrol speed (units/s) | 72 | 70 | Slightly reduce base roaming pressure |
| Stalker chase speed (units/s) | 142 | 138 | Give the difficulty curve room to escalate |
| Detection range (units) | 250 | 235 | Reduce accidental early detections |
| Hearing range (units) | 360 | 340 | Reduce early noise-triggered encounters |
| Alert duration (s) | 0.62 | 0.78 | Provide more warning before pursuit |
| Investigation duration (s) | 2.6 | 2.6 | Preserve investigation timing |
| Lost-player delay (s) | 1.35 | 1.75 | Retain pursuit pressure after sight is broken |
| Search duration (s) | 4.2 | 4.8 | Make enemy searching feel more persistent |
| Minimum monster respawn delay (s) | 5.0 | 6.5 | Reduce clustered encounters |
| Maximum monster respawn delay (s) | 10.0 | 11.5 | Allow more breathing room |
| Base cross-room pursuit delay (s) | 0.85 | 1.05 | Increase the configured transition buffer |
| Disengage duration (s) | 2.2 | 2.5 | Make disengagement more readable |
| Player respawn protection (s) | 2.6 | 3.2 | Reduce immediate recapture |
| Hint interval (s) | 60 | 55 | Offer assistance sooner |

These are base configuration values, not measured enemy speeds or guaranteed reaction windows in every room. Runtime difficulty and room scaling modify them. For example, `balance.odin` multiplies chase speed by 1.035, the encounter difficulty factor and the room multiplier. `ai.odin` also applies difficulty-specific minimum cross-room delays (Story 2.30 s, Field 1.85 s, Night 1.60 s). The base delay change should therefore not be interpreted as the exact actual door-arrival delay.

### 4.2 Intended progression curve

| Stage | Representative area | Before | After |
| --- | --- | ---: | ---: |
| Introduction | Entrance / Reception | 1.00 | 0.75 |
| Investigation | Security / Archive / Laboratory | 1.00 | 0.88 |
| Rising danger | Detention / Maintenance | 1.00 | 1.00 |
| Peak tension | Containment | 1.00 | 1.12 |
| Resolution | Final Investigation | 1.00 | 1.06 |

Previously the stage multipliers were flat. The AFTER configuration intentionally starts lower, rises toward Containment and then eases slightly before the separate final encounter. Safe rooms and difficulty selection also affect actual pursuit. Story, Field and Night allow different levels of pressure independently of the guidance mode.

### 4.3 Final boss balancing (separate from CP5)

During final development, I wanted the boss to be challenging but learnable. The musical response patterns repeat on retries so players can learn from mistakes, rather than having to memorize a completely different sequence every time. The prior project notes record earlier maximum danger-mark counts of 3/4/5/6/8; the final `DENSITY` array and `PULSES` array were verified in [`mirror_waves.odin`](../src/mirror_waves.odin).

| Boss heart / phase | Earlier mark cap (documented) | Later mark cap (source) | Later pulses per attack |
| --- | ---: | ---: | ---: |
| 1 | 3 | 8 | 1 |
| 2 | 4 | 11 | 2 |
| 3 | 5 | 14 | 2 |
| 4 | 6 | 17 | 3 |
| 5 | 8 | 20 | 4 |

The counts are caps, not a promise that every attack places exactly that many marks. Increasing the density was meant to make the later phases more demanding while preserving escape opportunities. This was a later design iteration, not a numerical result from Daniel or Binyam's sessions.

## 5. Recorded telemetry and follow-up checks

### 5.1 Actual saved measurements

The archive contains two distinct saved AFTER snapshots, not a matched BEFORE/AFTER test. Both are labelled `manual_keyboard_mac` and `security_to_containment`, but the recorded room coverage and progression differ. No tester identity is embedded in either file, so I cannot attribute them to Daniel or Binyam.

| Recorded metric | Archived AFTER (`docs/CP5-after.csv`) | Later AFTER (`telemetry/latest_after.csv`) |
| --- | ---: | ---: |
| Session seconds | 133.94 | 1,126.16 |
| Wrong puzzle submissions | 0 | 3 |
| Hints shown | 0 | 17 |
| Monster encounters | 3 | 13 |
| Successful escapes | 0 | 8 |
| Captures | 3 | 3 |
| Total chase seconds | 4.08 | 40.93 |
| Checkpoint retries | 3 | 3 |
| Transmission completed | No | No |

The archived session ended in Investigation with Security access incomplete. The later snapshot reached Resolution but did not record completion of the final transmission. These measurements show that captures, escapes and hints were being recorded, but the different routes and session durations prevent a fair comparison of overall difficulty or completion rates. A matched BEFORE telemetry file was not found. I have therefore not calculated an improvement percentage or claimed that the later profile was proven better by these two runs.

### 5.2 Existing automated follow-up evidence

The project archive includes a historical `docs/playback.txt` log. It reports the following automated checks; these were not newly executed for this report and are not a substitute for human retesting.

| Check | Recorded outcome | What this supports |
| --- | --- | --- |
| Level geometry | 12 rooms, 24 directed arrivals, 102 reachable interactions and 44 clear Stalker markers | Authored room connectivity and sampled reachability |
| Path transitions | 144 ordered crossings and three Cell 04 routes | Automated traversal checks |
| Survival | All eight FSM states; office/router geometry, hiding, delayed arrival, capture and retry | Selected movement and enemy recovery cases |
| Guided progression | 41 leads completed in Field and Night | Scripted progression using guidance |
| Dispatch | Three modes and input/reset isolation checked | Guidance mode functionality in the tested build |
| Musical puzzles and rover | Twelve calls; 369 reachable rover states, all able to extract | Puzzle and route validation |
| Final encounter | Five hearts, wrong-note reset, recovery, collapse and evacuation checked; 14,184 sampled warnings, zero trimmed or empty attacks | Sampled boss and escape behaviour |

These results support the presence of follow-up technical checks in an earlier recorded build. They do not prove that a first-time player can follow every instruction, that the specific invisible-wall issue is gone, or that the latest local build passes every check. Scripted timing also cannot establish human completion time.

## 6. Remaining validation and lessons learned

If I were to continue testing, I would ask the same players to repeat the sections where they struggled: Daniel would test crowded interactions and the exact collision location during pursuit, and Binyam would attempt the Reception fuse, locked doors and room transitions without my help. I would also ask a new player to try the musical puzzles and final boss to see whether the cues are understandable before they have learned the patterns.

For a controlled tuning comparison, I would keep the route, difficulty, guidance mode and hardware consistent, use fresh sessions, compare the two profiles, and preserve each `F9` telemetry export under a unique filename. `F5` reloads the active tuning configuration. The original protocol is described in `docs/CP5_PLAYTEST_PROTOCOL.md` in the inspected archive. I would keep AFTER as the submission default unless further evidence supported another change.

The main lesson was that I had to separate intentional difficulty from difficulty caused by unclear design. I want people to struggle with a puzzle, learn the Stalker's behaviour and eventually defeat the boss, not struggle to identify a drawer or figure out where the game expects them to go. Playtesting helped me improve that distinction, although I still want to improve the objective presentation and collect more structured, matched human retest data.

## 7. Evidence and acknowledgement

This report uses my supplied qualitative playtest notes, personal development reflections, the project's preserved CP5 profiles, saved telemetry and historical automated playback records. Exact tester dates, individual numeric measurements and matched human retest results were not available; none have been invented. ChatGPT assisted in organizing this report, comparing the project data and documenting the limitations. The observations attributed to Daniel and Binyam come from my own supplied notes, not AI-generated test sessions.
