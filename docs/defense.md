# Technical defense • open the project beside this guide

I use one three-band scanner to turn a missing-person investigation into a series of decisions about which signal to send, where to send it and when to listen.

![Frame flow](architecture.svg)

Arrows show control or dependencies. The numbered path is frame order. Gameplay branches describe responsibilities, not a promise that all run in every frame. The dashed arrow repeats until close. Edit architecture.dot and run `dot -Tsvg docs/architecture.dot -o docs/architecture.svg` from the root. Graphviz is optional.

## Three examples to show in VS Code

1. **Finite state machine.** Search src/states.odin for Game_State, then src/game.odin for update_game. TITLE, STORY, PLAYING, JUMPSCARE, GAME_OVER and ENDING select different handlers. A capture can interrupt movement without letting a title key operate a door. A second machine in src/ai.odin uses transitions such as `enemy_set_state(game, .SEARCH)`. Searching after contact breaks gives the player time to hide. Trade-off: the top-level state alone cannot explain every interruption. Inspect open menus and link_modal too.
2. **Separate simulation and presentation.** Open main.odin at `update_game(&game, dt)`. The sound mix runs next, then `render_game(&game)` draws into a texture. presentation_rect fits the same logical world into different windows. This lets playback advance simulation between captures. The cap of 1/20 second reduces giant movement steps after stalls but prolonged slow frames can slow game time. Rendering still uses transient text buffers, so this is not a guarantee of pure functions.
3. **Data-driven levels and tuning.** Show `load_tuning("data/tuning_active.json")`, sanitize_tuning in data.odin, then `load_level_file(game, room_path(target), target)` in change_room. Spawn records supply positions and bounds. Compare data/levels/security.json with F8. Moving furniture and changing patrol pressure need no new executable. The cost is keeping art, blockers and IDs aligned. A valid JSON file can still block a doorway. Boss DENSITY and PULSES remain compiled rules.

## Questions to rehearse

- **What stops pursuit from crossing a desk?** In ai.odin, enemy_can_see_player tests perception. In navigation.odin, clear_route checks obstruction, build_route and enemy_velocity_to_target support detours. enemy_move_with_collision checks the actual move. enemy_on_room_change handles a possible delayed arrival. Demonstrate breaking sight, then hiding. Hearing can still trigger investigation.
- **Why can a door work after leaving a room?** change_room loads room entities while case progress and inventory remain in Game. items.odin uses item IDs, inventory_has and add_item_with_progress. Demonstrate the badge and authenticated hatch. A new case resets progress. Session recovery is not disk saving.
- **How do interactions communicate failure?** Q changes the gold target. E submits a contextual action. Compare a locked access prompt with a musical reader. The latter separates listening from input, permits replay and retains completed rounds. Use N to retrieve a found clue.
- **What happens on contact?** In game.odin compare move_player_with_collision and player_collides_world_at with begin_jumpscare and resolve_player_capture. A blocked step is different from being caught. Ordinary capture costs a life. Game Over offers checkpoint recovery or title.
- **Why is the final attack escapable?** mirror_waves.odin arm_wave places marks. wave_exit checks travel time with a 0.36 s reserve, endpoint, clear segment and 16 units of padding. wave_contains includes the sweep. c17_link.odin update_link_world handles action while advance_link_modal handles replies. The test covers a sample of starting positions, not human choices.
- **Who owns resources?** main creates window, render target, audio device and shared resources. Deferred cleanup runs in reverse so unload_resources executes before audio closes. data.odin releases temporary input bytes. This ordering reduces lifetime bugs. No heap profiler was used.
- **What would you demonstrate live?** Start Guided, show E and Q, then a received call and its answer. Open M, show F8 briefly, turn it off and explain one obstacle. Keep the spoiler guide separate. If asked about evidence, distinguish the CSV snapshot from human comments and automated tests.
