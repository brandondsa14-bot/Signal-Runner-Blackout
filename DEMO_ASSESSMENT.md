# Release assessment | Signal Runner: Blackout

**Release judgment.** The main barrier in Resonance was finding the right physical interaction after understanding the story clue. The Reception drawer contains two credentials, Records has three different exits, and a correctly solved terminal can still leave a player asking which door to take. The new build carries the current case lead into the room, minimap and next open doorway. The officer still has to interpret the evidence, operate the scanner, survive the return and meet Leah. The most important remaining question is how long an uncoached player takes to read, decide and reorient after a capture.

The original evidence for confusion is the supplied playtester’s report. The baseline was inspected and played by automated input before editing. Release results are automated, code-inspected or estimated as identified below. No new human tester, Mac hardware session or physical speaker test was available.

## Marking estimate

The assignment specifies 8 + 6 marks. The individual weights below are my proposed allocation for assessment. Only the professor determines the grade.

| Mechanics and creativity | Max | Resonance | This build | Evidence, weakness and action |
| --- | ---: | ---: | ---: | --- |
| Identifiable core mechanic | 2 | 1.70 | 1.90 | The west bench physically teaches red power, blue evidence and yellow access. Field returns now strengthen near hidden evidence and provide a bearing. Early on, switching between E to tune and F to pulse still costs attention. The target prompt and Assisted verbs distinguish the two. |
| Creative twist | 2 | 1.75 | 1.80 | A police scanner serves as a forensics tool, machinery control and instrument for a former operator’s three-call protocol. The blue return also connects people and evidence. The ID and brass-key readers retain familiar lock-and-key interactions. |
| Exploration across the game | 2 | 1.70 | 1.80 | The player changes how they use the same device at the gate, bench, covert shelf, router, musical hatch, power relay and final mirror. Some deliberate repetition remains at Lab and Containment. The room clues distinguish their purposes. |
| Engagement | 2 | 1.35 | 1.50 | Optional corroboration, the branch through the Lab, unhurried audio memory and cover-based pursuit offer different decisions. The new guide reduces route guessing. Whether it leaves enough discovery for a first-time player needs observation. |
| **Subtotal** | **8** | **6.50** | **7.00** | |

| Content and completeness | Max | Resonance | This build | Evidence, weakness and action |
| --- | ---: | ---: | ---: | --- |
| Title screen | 0.50 | 0.50 | 0.50 | The title starts the case, explains difficulty and exposes G. Left/Right and Enter were exercised through the normal input path. |
| Replay | 0.50 | 0.50 | 0.50 | The post-credits scene returns to title. Starting again clears evidence, inventory, room progression and the musical latch. Current guidance preferences survive a new case within the same session. |
| Teaches itself | 1.50 | 0.85 | 1.25 | Opening controls, the bench, gold E brackets, a graduated field guide, door checklists and reachable turn markers cover the route. An automated operator followed all 40 leads. Human comprehension, especially at the first overlapping drawer/phone and the M-04 handoff, remains open. |
| Reachable goal and failure | 1.00 | 1.00 | 1.00 | The four identifications and three case exhibits unlock transmission. Physical return and the terminal interaction trigger the conclusion. Capture, last life, checkpoint retry and fresh start were exercised. |
| Audio integration | 0.75 | 0.60 | 0.70 | Musical calls retain lights for muted play. Three kinds of room emitter, footsteps, evidence and checkpoint sounds locate activity. Stereo direction was sampled from the mixer. Audibility on the presentation laptop is unmeasured. |
| Approximately ten minutes | 1.00 | 0.55 | 0.65 | The estimated first-time Guided route spans 8:44–13:25. Known-solution input is considerably faster. Human pacing is the largest uncertainty in the score. |
| Complete playable build | 0.75 | 0.60 | 0.70 | Full source, art, audio and levels accompany a runnable Linux x86-64 build. The normal window and package are exercised. macOS ARM64 was type-checked. A native Mac launch still needs the presenter’s machine. |
| **Subtotal** | **6** | **4.60** | **5.30** | |
| **Combined estimate** | **14** | **11.10** | **12.30** | |

**Stability is a release condition across both sections.** Three full input campaigns, both route orders, every room and indexed exhibit, failure cases and the true ending are reachable. Finite tests cannot exhaust every free movement path or OS configuration. [Test evidence](QA_TEST_REPORT.md)

## First-time player review by room and system

| Priority and location | What a blind player could infer, and why that causes trouble | Change or retained response | What to check in a live demo |
| --- | --- | --- | --- |
| High · Title and dispatch | Difficulty could sound like a puzzle hint setting. Skipping the call removes the officer’s reason to investigate. | G sets guidance independently of the pursuit setting. Four player-paced story panels identify the missing group, the call and the grave. Gold/Mint controls are introduced at dispatch. | Ask what brought the officer to St. Mercy before opening the guide. |
| High · Cemetery | The solid vertical partition looks like the direct route to the grave. Digging and descending are separate actions. | The active lead moves from terminal to partition, iron gate and cross-marked stone. The walkable arrow takes the lower gap. Finding the stair changes the next action to descent. | Watch whether the player presses E again after uncovering the steps. |
| Critical · Dark Reception | The floor fuse, panel and nearby phone can all claim attention. From behind the counter the drawer is visually close on the other side of a solid. | Distinct floor/panel tasks, gold E target, Q, reachable approach and bench lesson. Staff ID immediately exposes the brass-key task while the officer is still at the drawer. | Check which object they expect E to act on and whether they recover from selecting a wrong item. |
| High · Scanner induction and menus | Selecting a carrier, sending F and submitting E are three different actions. The next target often still sits in an open selector. | Bench labels change after each pulse. Assisted names the action. The last lesson introduces the proximity bars. Menus pause threats and hide the world arrows. | Ask the player to explain blue F after the bench. |
| High · Security | Reading only one desk document leaves the router order unknown. A player might approach the Stalker to interact or mistake the desk for a bug. | Both desk leads remain until read. The router shows four accepted inputs. The real desk and router footprints are used for guidance. Alert replaces the arrow with threat direction. The optional locker requires broken sight. | Walk up from the south side of the desk, then around its drawn edge. |
| Critical · Records/Lab branch | Solving the Lab first presents a locked Detention door, then a long reverse trip. A direct arrow could point through a locked shortcut. | Door checklist, actual gate-aware facility routing, marked next exit and map share the active requirement. Solved Lab receivers persist when visiting Records. | Approach the south door before the shelf code, then return after blue-scanning the shelf. |
| High · Records | Intake, shelf, filing cabinet and Lena are close in purpose. A key in hand can appear to finish the room. | The shelf gives a blue proximity return and a pulse confirmation. Lena’s filing increments the person count. The Archive map marks the next relevant side of the room. | Does the player separate obtaining a document from filing a person? |
| Critical · Bathroom / M-04 | Both employee ID and M-04 look like security credentials. Players can approach the south hatch before the Bathroom. | Access feedback sends the player to the north exit and east mirror. The three original calls accept visual or audio input, replay, retry and resume. No puzzle answers appear on the route. | Watch for a player tapping keys during LISTEN or mistaking the release panel for a room transition. |
| High · Lab, Detention | Solved receivers do not identify Evan on their own. Opening Cell 04 does not locate Leah. | A new object lead names the cot, then the bus, key, belongings and Observation recess. Authored floor traces visually connect the cot and recess to their incident. | Check whether all four interviews reach the filing page. |
| High · Maintenance, Processing | The blue/yellow bridge sounds like another mandatory lock. The relay needs both physical and scanner work. | Flathead → cover → red pulse → Mateo has four separate leads. Processing stays optional. Its west-bank report explains his last job. A foot trail stops at his service recess. | The compact route should bypass Processing with the report unfiled. |
| High · Containment and Final | E at the tank can look like the climax. At the mirror a sent packet can look like victory. | C-17 names Voss. Its revelation links the packet to Vale’s purge. Transmission changes the main objective and points uphill through the already open hatch. | Confirm the player keeps moving after transmission. |
| High · Escape and cemetery | A player may wait for a cutscene at the stair, or stand in a doorway during pursuit. | Route persists across rooms. World arrows yield to the chase warning. The normal return destination is the original west call box. Leah’s spoken confirmation starts the ending. | Reach the terminal, read the dispositions, credits and repeater scene. |
| Medium · Navigation, readability and control | Two arrows or identical markers might compete with the E target. A large map or long prompt can obscure the officer. | Gold brackets identify the selected interaction, mint chevrons indicate floor, hollow diamond indicates a lead, lettered numbers communicate carriers. Task, prompt and receipt occupy separate screen bands. Existing art and level scale carry room identity. | Read the HUD at the actual projector distance. The 800×480 test covers layout, and small labels are still a risk at that size. |
| Medium · Recovery and sound | A quiet room can sound broken. A last-life reset could appear to erase the case. | A quiet envelope separates safe reading rooms from machinery and pursuit. Checkpoint receipts accompany new recovery locations. Evidence, credentials and accepted calls survive retry. | Demonstrate the speaker level and one muted musical reply. R resumes a case at Game Over. |

## Human pacing budget

These are **design estimates in seconds**, for a first visit on Story difficulty with Guided on, normal reading, no optional detours and no capture. Doors and essential walking are charged to the next stop. The photo and the bridge are excluded. The lower bound assumes steady movement and no repeated call. The upper bound includes re-reading and one musical replay. The estimates were built from the individual actions, 18 obligatory room crossings on the compact itinerary, timed musical call playback, text volume and the observed amount of keyboard travel.

| Objective | Short | Longer | Main source of variation |
| --- | ---: | ---: | --- |
| Title and four opening panels | 25 | 45 | Reading, choosing settings |
| Cemetery investigation and stair | 30 | 45 | Lower crossing and repeated grave input |
| Reception power, bench and both desk credentials | 55 | 78 | E/F distinction and drawer scrolling |
| Security contact, documents and router | 45 | 70 | Cover and reading the handover |
| Records intake, concealed code and Lena | 45 | 65 | Approaching the correct shelf and filing |
| Bathroom badge and return | 20 | 32 | Recognising the east mirror |
| M-04 authentication | 44 | 70 | Listening, answering and replay |
| Return through Reception/Security, Lab and Evan | 50 | 72 | Walking branch connection and tuning |
| Detention and Leah | 45 | 65 | Key, bag, Observation interview |
| Maintenance and Mateo | 44 | 62 | Tool use and testimony |
| Containment and revelation | 37 | 58 | Tank cover and Voss panels |
| Final mirror and transmission | 22 | 35 | Understanding the extra E input |
| Uphill escape and surface terminal | 37 | 63 | Five doors and cover |
| Reunion, dispositions, credits and repeater | 25 | 45 | Reading all five panels |
| **Total** | **524 s / 8:44** | **805 s / 13:25** | **Midpoint about 11:05.** |

| Player profile | Estimated title to post-credits | Assumption |
| --- | --- | --- |
| Developer who knows every solution | 4–6 min | Direct inputs, brief pauses for captions, no optional rooms. |
| Experienced player using guidance | 6½–9½ min | Follows prompts, reads key documents, rarely repeats a sequence. |
| First-time player in Immersive | 13–20 min | Limited use of H, self-navigation, some retracing. |
| First-time player in Guided | 8:44–13:25 | Story pace in the table. Eight to ten minutes is plausible towards the faster end. |
| First-time player exploring optional content | About 11–18½ min | Add roughly 2–5 min for both branches, exhibits and incidental conversations. |
| Player experiencing captures | Guided estimate plus roughly 30–90 s per capture | Cost depends on checkpoint and the distance already travelled. Repeated captures can extend the upper bound. |

The automated operator advances immediately and already knows how to interact. Its simulated seconds are reported in QA. It cannot time discovery, emotional pacing or reading. The appropriate test of the ten-minute brief is an unprompted title-to-epilogue run. Start the timer at Enter on title and stop at the post-credits scene. Record room, last lead and seconds spent at stalls longer than 30 s. If most runs exceed ten minutes, first inspect the drawer and Lab/Records return. If runs finish early, allow the personal testimonies and closing captions time to land before considering more content.

## Release choices and further recommendations

| Priority / decision | Specific addition and location | System and benefit | Complexity / risk / measure |
| --- | --- | --- | --- |
| Critical · implemented | Physical turn markers, next open door and task bar throughout the case | Existing case flags drive all views. Local paths use the officer’s actual collision body, so a lead can be approached from an aisle. | Medium. Marker oscillation at the Reception desk was found and fixed in keyboard playback. Monitor wrong-door time. |
| Critical · implemented | Distinguish gold E selection from the mint case lead in dense workspaces | Keeps Q and existing interaction priority. Respecting the selected object avoids silently choosing an unrelated drawer or door. | Low. Two cues have different shapes and text. Check projector legibility. |
| High · implemented | Independent G modes on title, in play and on pause | Guided supplies direction. Assisted adds verbs and earlier optional nudges. Immersive removes directional instructions while H remains available. | Low. Main risks were stale state after a capture or overwriting difficulty. Both paths are covered. |
| High · implemented | Matching-band strength and bearing on hidden evidence, people and equipment | Blue reveals the east shelf and personal traces. Red and yellow also report on their own unresolved machinery. F can produce a real distant return without filing a clue out of range. | Low/medium. Wrong-frequency and already-filed returns were exercised. The gold prompt still owns E. |
| High · implemented | Filed and checkpoint receipts, room-relative stereo, quiet evidence reading | Existing audio device, room flags and listener position determine what is audible. The musical reader retains numbered lights and both backgrounds are muted there. | Medium. Visual receipt and bearing provide alternatives. Physical laptop reproduction remains a listening task. |
| Optional polish · implemented | Dried boot, drag and smear marks at the cot, Observation, Relay 3 and C-17 tank | Render-only floor evidence connects each incident to a particular object. Other rooms keep their own material and lighting. | Low. Four bounded placements add no entities, texture loads or collisions. |
| Optional polish · future | Magnify only the selected field-guide text at projector distance | If viewers struggle at the rear of the room, a larger guide font can reuse paragraph wrapping and preserve the room view. | Low/medium. Longer lines may crowd the panel. First measure at the presentation resolution. |
| Future expansion · defer | Cross-session resume at the existing checkpoints | Would help players interrupted while returning to the cemetery. Requires versioning case flags, every exhibit and accepted M-04 calls together. | High. Partial restores can misreport who is accounted for. Little benefit for a single short demonstration. |
| Future expansion · defer | Post-credits evidence comparison on replay | The existing two-tap buffer and optional Mateo report could motivate a second pass through Processing. Completion already works without optional exhibits. | Medium. A mandatory “best” ending would undermine the current four-person resolution. Study optional-branch visits first. |
