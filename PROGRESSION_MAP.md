# Facility and dependency map

## Last Call access conditions

| Earned state | Required input | What it opens |
| --- | --- | --- |
| Reception power restored | Echo both bench calls | Commissioned scanner and staff reader access |
| Four router channels accepted | Rover takes the card and extracts at the X dock | Security laser release and access to both investigation branches |
| Played Lab reel and aligned A/B/C | Blue F recovers the wrist tape at the cot. Finish Evan’s identification | Isolation cartridge |
| Signed transfer and Cell 04 belongings | Officer hears Leah out and plans the lift | Paired handset and Detention recovery point |
| Opened Relay 3 with the flathead | Red F wakes the line. Echo two interrupted service calls | Inspection lighting, Mateo’s bridge and optional Processing |
| Final evidence assembled and decrypted | Take the locker sidearm, evade, bring the copy down, walk close, press E and echo each call | E sends the evidence after release, then the playable return leads to the reunion |

The M-04 reader grants the service route, the rover grants the Security keycard, and the mirror counter-signal grants permission to transmit. Each uses its own retained completion state.

**Current routing.** The same 41 case leads feed the field guide, task bar, progress count, room map and next-door search. A cross-room lead chooses the first edge of the shortest currently *open* room route. Inside that room, the blue chevrons lead to a walkable approach near the target. During a chase the minimap retains the destination diamond. The map checks the full access path. A visible room can still be locked.

The shortest presentation itinerary has 18 room crossings. It collects both desk credentials before leaving Reception, completes Records and M-04 before Lab, and returns via the authenticated Archive hatch. On the Lab-first branch, inspecting the south lock reprioritizes the missing shelf code. Filing the code clears this detour. Supply Storage and Processing contribute corroborating exhibits. [Both routes and exact inputs](DEVELOPER_COMPLETE_WALKTHROUGH.md)

North is the top of the screen. Door names are the room on the far side. The two paths below let the officer return from Detention by a different route. The optional branches each have a two-way door.

```mermaid
flowchart TD
 G["Cemetery grave"] <--> R["Reception"]
 R <--> S["Security"]
 R <--> A["Archive"]
 R <--> X["Storage"]
 S <--> L["Laboratory"]
 L <--> D["Detention"]
 A <--> B["Staff Bathroom"]
 A <--> M["Maintenance"]
 D <--> M
 M <--> P["Processing"]
 M <--> C["Containment"]
 C <--> F["Final Investigation"]
```

## Room ledger

| Room and entry | Interactions, clue and solution | Reward, exits and threat |
| --- | --- | --- |
| Cemetery. Starting room. | Visitor terminal gives the key. Use 1 at the lower partition, open the iron gate and inspect the cross-marked grave three times. Use E again to descend. On evacuation, return to the same terminal and meet Leah. Toolbox and plaque are optional. | Grave leads down to Reception. Starting checkpoint. Quiet before the transmission, exposed on return. |
| Reception. Discover the grave stair. | Southeast floor fuse → southeast panel using item selector. E at the west bench starts two musical checks. The optional guard strip is in the drawer. Central desk drawer holds staff badge, brass Archive key and optional torn photo. Electrical supply cabinet, telephone, register, brochures and notice provide context. | N Security, E Archive, W Storage, S cemetery. Checkpoint on first descent and power restoration. No resident patrol. A pursuer from Security can follow you here. |
| Security Control. Power, trained scanner and employee badge at north Reception reader. | West desk drawer holds router instructions and night-shift handover. Submit red, blue, yellow, blue with E at the central router, then pilot the rover to the card and return through freight to X. West desk, upper cameras, binder and mug establish the abandoned watch. | Security keycard. S Reception, E Lab. First contact, hiding locker and a delayed pursuit into dangerous rooms. |
| Supply Storage. Reception power. | Photograph on northeast personal-effects table. Optional southwest racks, note, clipboard and personal-effects locker corroborate the meeting. | Optional group photograph. E Reception. Quiet during the investigation. |
| Records Archive. Router keycard and brass key turned at Records door. | Central intake files identify the four. Blue F at rightmost shelving recovers 731. Both open Lena's identification at the east shaft. Filing cabinet has transfer, routing tag and microcassette. Old typewriter and shelf give context. | Lena's signed transfer seal. W Reception, N Staff Bathroom, S Maintenance once three calls are accepted. Checkpoint on first intake collection. Safe until evacuation. |
| Staff Bathroom. North door in Records. | East mirror over the cracked basin is labelled LOST PROPERTY. E opens its cabinet. The badge and return slip identify the M-04 south reader. A handwritten porter note is beside the other basin. | Old Security Badge M-04. S Records. A quiet place to read during the investigation. |
| Medical Laboratory. Router keycard. | Northwest audio gives blue, red, yellow. E at A, B and C with those channels. At the lower-left cot use blue F to read the wrist tape after alignment, then identify Evan. Read the note or inspect the bench, computer and tray. | Evan's isolation cartridge. W Security, S Detention when its checklist is complete. Stalker and hiding locker. |
| Detention Block D. Security keycard, shelf code and all three aligned receivers. | Southwest lock bus accepts yellow F. Take north-centre cell key, then southeast Cell 04 effects and badge. At the east Observation recess, combine identification and Lena's seal to reach Leah and agree on a lift rendezvous. Cell fixtures and the radio note corroborate her account. | Leah's paired handset, Maintenance badge, checkpoint on interview. N Lab, W Maintenance. Stalker and locker. |
| Maintenance. Archive’s M-04 circuit must be authenticated. Detention’s west door also checks for the Cell 04 badge. | Northwest bench holds flathead. Select it at northeast Relay 3, then pulse red and answer both calls. The service recess is now safe enough to examine Mateo. Tool locker, placard and pressure valve explain the repair. Strike the low steam pipe to redirect an investigating Stalker. | Mateo's insulated bridge and checkpoint. N Archive, E Detention, W Processing, S Containment. Stalker and locker. |
| Hazardous Waste Processing. Restored Relay 3. | At the east bridge console submit blue then yellow using E. Cross the centre bridge and recover the sealed report on the west bank. The manifest and note supply the sequence. | Optional incident report confirms Mateo's last job. E Maintenance. Stalker, divided floor and locker. |
| Containment Wing C. Router, Lab alignment, powered Relay 3, isolation cartridge and insulated bridge. | The three marked nodes accept A yellow, B blue, C red using E. Read southeast C-17 archive after release. Glass and gurney corroborate the files. | C-17 log and Voss revelation. N Maintenance, S Final Investigation. Scripted threat, locker and emergency return route. |
| Final Investigation. Three calibrated nodes, C-17 log, Lena's seal and Leah's handset. | Blue F at central evidence mirror combines intake, Cell 04 effects, C-17 log and the four case items. E opens the guard locker. Each plate requires a knockdown, close E and correct echo. Three accepted replies disconnect the copy. A second E after release sends the packet and opens the emergency shutter. Optional purge order, radio and case board identify Vale's cover-up. | Checkpoint on entry. Quiet for reading before transmission. Return N through Containment. Only the cemetery call box ends the flight. |

Ordinary room entry uses the same state as door feedback. The staff and brass locks also need the player to select their key at the reader once. Credentials, completed receivers, recognised people and exhibits persist through room changes and checkpoint retries. The single-use fuse is removed only after correct installation. The game resets the case after the post-credits scene or a fresh start from the title.

## Dependency blueprint

1. Terminal key + red surface barrier → iron gate → grave → stair.
2. Floor fuse → restored Reception → two calls at the bench → staff badge authentication → Security desk and router → rover retrieves and docks the keycard.
3. **Records branch** requires that card and Reception's brass key. Intake files + blue shelf code → Lena's seal. The intake papers are permanent evidence. Records north → Staff Bathroom → east mirror badge → Records south reader → three accepted carrier calls release Maintenance.
4. **Lab branch** requires the keycard. Recording + three receivers → read the wrist tape with blue F → Evan's cartridge. Both branches are reachable through Reception and Security before Detention.
5. Card + lab alignment + archive code → Detention. Yellow lock bus → cell key → Cell 04 bag and badge. Bag + Lena's seal → Leah's handset.
6. Authenticated hatch from Records, or authenticated circuit + Cell 04 badge from Detention → flathead → panel → red pulse and two motor calls → Mateo's bridge. Relay power also opens optional Processing.
7. Router + alignment + relay + Evan's cartridge + Mateo's bridge → Containment. Yellow/blue/red nodes → C-17 log → revelation.
8. Nodes + log + seal + handset → mirror. Three exhibits + four encounters + blue decrypt → locker and three mirror shields → independent police copy and evacuation release.
9. Retrace the facility to Reception, take the south stair, cross the visitor gate and contact dispatch at the western terminal → homecoming → case disposition → credits → repeater epilogue.

The state graph is monotonic apart from selecting carriers, a wrong local sequence restarting and reversible hiding. An acquired key or filed interview cannot be discarded. Declining an interview before the last page leaves the site available. Optional documents never substitute for a required person.

## Failure and recovery paths

| State | Retry | Progress retained |
| --- | --- | --- |
| Rover beam contact | Return to safe tile. R restarts the current leg | Card once collected |
| Station mismatch | Repeat the current phrase | Accepted phrases |
| Mirror mismatch | Return to pursuit, reopen current plate and press E nearby | Broken hearts and case items |
| Mirror cleared | Interact with the evidence mirror again | All three broken hearts |
| Dispatch receipt | Guard reveal, then control and 30 seconds | Signed packet and four outcomes |
| Timeout or capture after transmission | R or Enter at the failed escape | All investigation progress and a fresh clock |
| Call box success | Reunion, report, credits, two taps, title | New game clears the case |

The three site shots are first-visit presentation flags. None awards items. Entering a room while the guard is following delays its discovery until it is safe. The exterior is a destination during evacuation, so the goal is the visitor terminal inside the west gatehouse.
