# Signal Runner: Blackout • Final design

A single-player top-down investigative horror game in Odin and raylib. A Marshall officer follows a 2:14 a.m. call to St. Mercy Cemetery. Four missing people connect the cemetery to Project Resonance. The goal is to recover their stories, transmit the case and return to the surface. The early concept is preserved in history/gdd-cp1.md.

## Player experience and loop

Teach one action at a time. Frame a question, find the object in gold, inspect it, interpret a clue, tune or echo a signal, then follow the newly available route. Blue guides movement while gold confirms the actual action. Let the player read evidence without racing a pursuit. Give failure a local retry wherever possible. Target a first investigation of roughly ten minutes or longer including reading and discovery. Measure it with a blind player.

## World and progression

1. Entrance and Reception introduce the barrier, hidden route, fuse and bench calls. Darkness gives restoring power a visible consequence.
2. Security combines a router order with a two-leg rover route. Records and the Staff Bathroom separate the hatch from its M-04 credential. The Archive calls test longer sequences. Storage rewards optional searching.
3. Lena’s transfer seal, Evan’s laboratory wrist tape, Leah’s Detention interview and Mateo’s Maintenance job tape turn names into evidence and tools. The handset and bridge are useful beyond their discovery rooms. Processing is optional. Items have stable IDs. The case log tracks evidence separately from the equipped item.
4. Containment connects the clues to C-17. Final Investigation tests evasion and listening together. The Voss copy has five hearts. Each cycle goes from marked floor to an opening, knockdown, close interaction and a numbered reply. Wrong replies restart the current plate. Completed hearts persist across withdrawal. The cap rises from eight to twenty marks and one to four pulses. Transmit and complete the timed return to win.

The Stalker investigates disturbances and pursues across eligible doors. Solid objects break sight. A witnessed hiding attempt is risky. Story offers the longest reaction budget, Field the baseline and Night the shortest. Guidance is independent. Replay on another difficulty or seek all twelve exhibits. See [balance notes](playtest.md).

## Presentation

Dark industrial rooms, working terminals and localized light distinguish routes. Footsteps, the search mix and music signal changes of pressure. Numbered lamps accompany pitch so the reply can be learned visually. Reduced effects and adjustable sound support individual comfort.

## Controls and failure

Press **Enter** on the title screen. Left/Right selects **Field**, **Story** or **Night shift**. Story slows the Stalker while retaining the entire investigation. Enter advances each cinematic caption at your reading speed. Esc skips the current scene. During play Esc pauses.

| Control | Action |
| --- | --- |
| Arrows or WASD | Walk. The officer slides along solid furniture. |
| E | Interact with the object in gold brackets. In a locker, E always leaves. |
| Q | Cycle nearby E targets while standing still. |
| 1 / 2 / 3 | Select red power, blue evidence or yellow access. At the cemetery, 1 toggles the surface barrier. |
| 1 / 2 / 3 during calls | Play red low, blue middle or yellow high when the screen says YOUR TURN. R replays the current call. Esc leaves. Accepted calls stay filed for this case. |
| F | Send a carrier pulse. Use E on the Security router, Lab receivers and bridge. In Containment, use F near a node or E on its gold brackets, in any order. |
| G | Guided (default), Assisted, Immersive. The pause screen also shows the selected mode. |
| N / I then N | Open the scanner notebook. Left/Right browses sources, I returns to the log. |
| J / B | Change the objective marker between Always on, Adaptive and Off / briefly show a direction. J works on the title and pause screens as well. |
| Esc, then Tab | Switch between Settings and Field controls. In Settings use Up / Down then Space or press the highlighted shortcut. Enter or Esc resumes. |
| Rover | Arrows drive, 1/2/3 tune on rings, E picks up or docks. B gives a tip. R restarts this leg and Esc leaves with progress. |
| Mirror | Space aims at Voss and fires, click aims manually, R replenishes rounds. Esc then X withdraws. During a call R replays. Fire during the mint ring. Approach the fallen copy and press E within five seconds or repeat the current plate. Echo the numbers in order. A wrong note wakes it and preserves broken hearts. |
| L | Break sight, then ring a marked fixture to misdirect a nearby patrol. |
| Esc settings | Left / Right adjusts music. A / D adjusts effects. V reduces motion. |
| Final escape | Follow blue arrows and use E at doors and the surface call box. R or Enter retries the escape after failure. |
| H | Open the current lead. Enter reveals destination, object, then procedure. Left steps back. |
| M | Facility connections. Left/Right inspects a visited room's filed point of interest. |
| I | Investigation log. Left/Right switches between lead and evidence. Up/Down pages the evidence index. |
| Tab | Inventory. Arrows/W/S or wheel selects. E or Enter equips. |
| Arrows/W/S or wheel, E or Enter, I or Esc | Select, confirm and leave a drawer or item-use menu. Mouse selection also works. |
| Esc / V / K | Pause or resume / reduce horror effects / toggle timed nudges. Manual H stays available. |
| F5 / F6 / F8 / F9 | Reload the active CP5 profile / show balance diagnostics / show collision geometry / export telemetry. |

Search, inventory, item selection, the log, map, interviews, access readouts, field guide and pause menu freeze the simulation. A short pickup or scanner notification appears during play. Ordinary capture costs one life. The timed return has its own retry. R at Game Over retries the checkpoint with the case intact. Enter at Game Over returns to the title for a fresh investigation.
