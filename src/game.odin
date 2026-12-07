// game.odin — Central game controller: holds the shared Game state, room transitions, checkpoints, player movement, collision, input and update/render dispatch. F5 reloads tuning_active.json during normal play.

package main

import rl "vendor:raylib"

STORY_COUNT  :: 7
ENDING_COUNT :: 7

// Shared runtime state. Keeping progression flags here lets different systems read the same case progress.
Game :: struct {
    score:Score,
    scene:Cutaway,
    exit_run:Evacuation,
    casework: Casework,
    hatch: Carrier_Lock,
    dispatch: Dispatch,
    stations:Case_Stations,
    link:Mirror_Link,
    inscribed:bit_set[Note],
    note_cursor:Note,
    bearing:Bearing_History,
    beacon_time:f32,
    acoustics: Room_Acoustics,
    state: Game_State,
    room:  Room_ID,

    entities:     [MAX_ENTITIES]Entity,
    entity_count: int,
    player_index: int,

    resources: ^Resources,
    tuning:    Tuning,

    story_page:  int,
    ending_page: int,

    // Surface sequence preserved from CP2/CP3.
    has_cemetery_key:    bool,
    cemetery_door_open:  bool,
    red_signal_on:       bool,
    grave_dialogue_step: int,
    hidden_stair_found:  bool,

    // Scanner and investigation systems.
    scanner_mode:        Scanner_Mode,
    scanner_pulse_timer: f32,
    scanner_select_feedback: f32,

    // Facility progression / inventory.
    has_spare_fuse:          bool,
    reception_fuse_collected: bool,
    reception_power:         bool,
    security_sequence_step:  int,
    security_unlocked:       bool,
    security_keycard:        bool,
    security_intro_seen:     bool,
    security_instructions_read: bool,
    security_clue_read:      bool,
    security_router_seen:    bool,
    security_laser_shutdown: f32,
    archive_records:         bool,
    archive_code_known:      bool,
    lab_audio_log:           bool,
    lab_receiver_a:          bool,
    lab_receiver_b:          bool,
    lab_receiver_c:          bool,
    lab_alignment_solved:    bool,
    detention_locks_bypassed: bool,
    has_cell_key:            bool,
    has_personal_effects:    bool,
    maintenance_badge:       bool,
    has_screwdriver:         bool,
    maintenance_panel_open:  bool,
    maintenance_online:      bool,
    processing_console_step: int,
    processing_bridge_extended: bool,
    processing_evidence:     bool,
    containment_node_a:      bool,
    containment_node_b:      bool,
    containment_node_c:      bool,
    containment_solved:      bool,
    score_gain:f32,
    containment_event_started: bool,
    has_experiment_log:      bool,
    final_decrypted:         bool,
    optional_photo:          bool,

    // Detective-case clue state. These are independent discoveries so the final
    // report can distinguish confirmed facts from unresolved questions.
    case_lena_clue:          bool,
    case_mateo_clue:         bool,
    case_evan_clue:          bool,
    case_leah_clue:          bool,
    evidence:                [EVIDENCE_COUNT]bool,
    investigation_tab:       int,
    prop_interactions:       [PROP_COUNT]u8,
    prop_event_timer:        f32,
    prop_event_id:           Prop_ID,

    // Reusable inventory / searchable-container systems.
    inventory:          [ITEM_COUNT]bool,
    equipped_item:      Item_ID,
    inventory_cursor:   int,
    search_open:        bool,
    active_container:   Container_ID,
    search_cursor:      int,
    search_feedback:    int,
    search_object_taken:[SEARCH_OBJECT_COUNT]bool,
    item_use_open:      bool,
    item_use_target_index: int,
    item_use_cursor:    int,
    item_use_feedback:  int,
    security_door_unlocked: bool,
    archive_door_unlocked:  bool,

    // Player animation, interaction targeting, collision diagnostics and persistent Reception power presentation.
    player_moving:      bool,
    player_walk_phase:  f32,
    interaction_target_index: int,
    interaction_candidate_count: int,
    interaction_cycle: int,
    debug_collision: bool,
    show_balance: bool,
    reception_power_transition: f32,
    reception_power_flicker:    f32,

    // Reusable progressive hint system. State is kept per puzzle context so
    // leaving/re-entering a room does not erase accumulated hint progress.
    hints_enabled:             bool,
    hint_elapsed: [Lead]f32,
    hint_stage: [Lead]int,
    hint_notification_timer:f32,

    // Player presentation / survival.
    player_facing:       Facing_Direction,
    player_hidden:       bool,
    inventory_open:      bool,
    objectives_open:     bool,
    explored_rooms:      [ROOM_COUNT]bool,
    case_transmitted:    bool,
    lives:               int,
    checkpoint_room:     Room_ID,
    respawn_protection:  f32,
    reduced_fx:          bool,

    // Jumpscare / atmosphere.
    jumpscare_timer:     f32,
    world_time:          f32,
    ambient_event_timer: f32,

    // Enemy AI.
    enemy: Enemy_AI,

    // CP5 balancing telemetry. Instrumentation is observational only and does not
    // change normal gameplay rules.
    telemetry: Telemetry,

    // Shared dialogue/message system.
    message_timer: f32,
    message_kind:  int,
    custom_message_line1: cstring,
    custom_message_line2: cstring,
}

new_game :: proc(resources: ^Resources, tuning: Tuning) -> Game {
    game := Game{
        state = .TITLE,
        room = .ENTRANCE,
        entity_count = 0,
        player_index = -1,
        resources = resources,
        tuning = tuning,
        story_page = 0,
        ending_page = 0,
        scanner_mode = .RED,
        player_facing = .DOWN,
        lives = 3,
        checkpoint_room = .ENTRANCE,
        enemy = Enemy_AI{state=.DORMANT, active=false, room=.ENTRANCE},
    }

    game.score.music=8;game.score.fx=8;mix_fx(&game)
    reset_progress(&game)
    game.state = .TITLE
    return game
}

// Reset a case for a new investigation; checkpoint retries use a separate path.
reset_progress :: proc(game: ^Game) {
    game.exit_run={};game.scene={}
    game.dispatch = Dispatch{mode=game.dispatch.mode}
    game.bearing=Bearing_History{pref=game.bearing.pref,custom=game.bearing.custom}
    game.stations={};game.link={};game.inscribed={};game.note_cursor=.GATE;game.beacon_time=0
    stop_room_accents(game)
    game.acoustics = {}
    game.hatch = {}
    game.casework=Casework{difficulty=game.casework.difficulty}
    game.has_cemetery_key = false
    game.cemetery_door_open = false
    game.red_signal_on = false
    game.grave_dialogue_step = 0
    game.hidden_stair_found = false

    game.scanner_mode = .RED
    game.scanner_pulse_timer = 0
    game.scanner_select_feedback = 0

    game.has_spare_fuse = false
    game.reception_fuse_collected = false
    game.reception_power = false
    game.security_sequence_step = 0
    game.security_unlocked = false
    game.security_keycard = false
    game.security_intro_seen = false
    game.security_instructions_read = false
    game.security_clue_read = false
    game.security_router_seen = false
    game.security_laser_shutdown = 0
    game.archive_records = false
    game.archive_code_known = false
    game.lab_audio_log = false
    game.lab_receiver_a = false
    game.lab_receiver_b = false
    game.lab_receiver_c = false
    game.lab_alignment_solved = false
    game.detention_locks_bypassed = false
    game.has_cell_key = false
    game.has_personal_effects = false
    game.maintenance_badge = false
    game.has_screwdriver = false
    game.maintenance_panel_open = false
    game.maintenance_online = false
    game.processing_console_step = 0
    game.processing_bridge_extended = false
    game.processing_evidence = false
    game.containment_node_a = false
    game.containment_node_b = false
    game.containment_node_c = false
    game.containment_solved = false
    game.containment_event_started = false
    game.has_experiment_log = false
    game.final_decrypted = false
    game.optional_photo = false
    game.case_lena_clue = false
    game.case_mateo_clue = false
    game.case_evan_clue = false
    game.case_leah_clue = false
    for i := 0; i < EVIDENCE_COUNT; i += 1 { game.evidence[i] = false }
    game.investigation_tab = 0
    for i := 0; i < PROP_COUNT; i += 1 { game.prop_interactions[i] = 0 }
    game.prop_event_timer = 0
    game.prop_event_id = .NONE

    for i := 0; i < ITEM_COUNT; i += 1 { game.inventory[i] = false }
    for i := 0; i < SEARCH_OBJECT_COUNT; i += 1 { game.search_object_taken[i] = false }
    game.equipped_item = .NONE
    game.inventory_cursor = 0
    game.search_open = false
    game.active_container = .NONE
    game.search_cursor = 0
    game.search_feedback = 0
    game.item_use_open = false
    game.item_use_target_index = -1
    game.item_use_cursor = 0
    game.item_use_feedback = 0
    game.security_door_unlocked = false
    game.archive_door_unlocked = false
    game.player_moving = false
    game.player_walk_phase = 0
    game.interaction_target_index = -1
    game.interaction_candidate_count = 0
    game.interaction_cycle = 0
    game.debug_collision = false
    game.reception_power_transition = 0
    game.reception_power_flicker = 0

    game.hints_enabled = true
    game.hint_elapsed={}
    game.hint_stage={}
    game.hint_notification_timer=0

    game.player_facing = .DOWN
    game.player_hidden = false
    game.inventory_open = false
    game.objectives_open = false
    game.case_transmitted = false
    for i := 0; i < ROOM_COUNT; i += 1 {
        game.explored_rooms[i] = false
    }
    game.lives = 3
    game.checkpoint_room = .ENTRANCE
    game.respawn_protection = 0

    game.jumpscare_timer = 0
    game.world_time = 0
    game.message_timer = 0
    game.message_kind = 0
    game.custom_message_line1 = ""
    game.custom_message_line2 = ""
    game.ambient_event_timer = random_ambient_delay(game)
    telemetry_reset(game)

    load_level_file(game, room_path(.ENTRANCE), .ENTRANCE)
    game.enemy = Enemy_AI{state=.DORMANT, active=false, room=.ENTRANCE}
    enemy_on_room_change(game, false, rl.Vector2{0, 0})
}

random_ambient_delay :: proc(game: ^Game) -> f32 {
    lo := i32(game.tuning.ambient_event_min * 10)
    hi := i32(game.tuning.ambient_event_max * 10)
    if hi < lo { hi = lo }
    return f32(rl.GetRandomValue(lo, hi)) / 10.0
}

show_message :: proc(game: ^Game, kind: int) {
    game.message_kind = kind
    game.message_timer = game.tuning.message_duration
}

// Load the target room and carry forward the relevant case and pursuit state.
change_room :: proc(game: ^Game, target: Room_ID, target_position: rl.Vector2) {
    pursuit_carried:=connected_pursuit(game,target)
    first_visit:=!game.explored_rooms[int(target)]

    if load_level_file(game, room_path(target), target) {
        marker_room(game,target,first_visit)
        stop_room_accents(game)
        game.acoustics={}
        game.ambient_event_timer=game.tuning.ambient_event_min
        // Inspection feedback belongs to the room that issued it.
        game.message_timer = 0
        game.prop_event_timer = 0
        game.scanner_pulse_timer = 0
        game.hint_notification_timer = 0
        rl.PlaySound(game.resources.door_sound)
        if game.player_index >= 0 && (target_position[0] != 0 || target_position[1] != 0) {
            game.entities[game.player_index].position = target_position
        }
        if game.player_index >= 0 {
            _ = resolve_player_overlap(game, &game.entities[game.player_index])
        }
        game.interaction_target_index = -1
        game.interaction_candidate_count = 0
        game.interaction_cycle = 0
        game.player_hidden = false
        enemy_on_room_change(game, pursuit_carried, target_position)
        if game.exit_run.live {game.respawn_protection=0.72}
        queue_site(game)
        _=reveal_site(game)

        if target == .RECEPTION && game.checkpoint_room == .ENTRANCE {
            set_checkpoint(game, .RECEPTION)
        }
        if target == .SECURITY && !game.security_intro_seen {
            game.security_intro_seen = true
            start_scene(game,.CONTACT)
        }
        if target == .CONTAINMENT {
            enemy_force_containment_event(game)
        }
        if target == .FINAL_AREA {
            // Final Investigation is a deliberate safe room and becomes the latest checkpoint.
            set_checkpoint(game, .FINAL_AREA)
        }
    }
}

reload_room_without_enemy_pursuit :: proc(game: ^Game, room: Room_ID) {
    if load_level_file(game, room_path(room), room) {
        stop_room_accents(game)
        game.acoustics={}
        game.ambient_event_timer=game.tuning.ambient_event_min
        game.player_hidden = false
        enemy_on_room_change(game, false, rl.Vector2{0, 0})
    }
}

// Re-enter the saved checkpoint after capture without starting an entirely new case.
respawn_at_checkpoint :: proc(game: ^Game) {
    end_link(game)
    game.scene.waiting=false
    game.stations.open=.NONE;game.stations.witness_choice=false;game.casework.page=.NONE
    game.bearing.shown=0;game.bearing.age=0;game.bearing.score=0
    marker_room(game,game.checkpoint_room,false)
    reload_room_without_enemy_pursuit(game, game.checkpoint_room)
    game.respawn_protection = game.tuning.respawn_protection_seconds
    game.state = .PLAYING
    show_message(game, 50)
}

begin_jumpscare :: proc(game: ^Game) {
    if game.state != .PLAYING || game.respawn_protection > 0 {
        return
    }

    if game.exit_run.live {escape_failed(game,true);return}
    telemetry_record_capture(game)
    game.state = .JUMPSCARE
    game.jumpscare_timer = 0
    stop_enemy_audio(game)
    if !game.reduced_fx {
        rl.PlaySound(game.resources.jumpscare_sound)
    }
}

// Apply capture consequences and choose the appropriate continuation.
resolve_player_capture :: proc(game: ^Game) {
    game.lives -= 1
    game.enemy.active = false
    game.enemy.state = .DORMANT
    game.enemy.cross_room_pending = false

    if game.lives <= 0 {
        game.lives = 0
        game.state = .GAME_OVER
        stop_enemy_audio(game)
        _ = write_telemetry_snapshot(game)
        return
    }

    respawn_at_checkpoint(game)
}

// Top-level state dispatch: only the current game state receives its update.
update_game :: proc(game: ^Game, dt: f32) {
    if game.state != .PLAYING || !modal_active(game) {game.world_time += dt}

    switch game.state {
    case .TITLE:
        update_title(game)
    case .STORY:
        update_cinema(game,dt)
    case .PLAYING:
        update_playing(game, dt)
    case .JUMPSCARE:
        update_jumpscare(game, dt)
    case .GAME_OVER:
        update_game_over(game)
    case .ENDING:
        update_cinema(game,dt)
    }
    update_dispatch(game,dt)
}

update_title :: proc(game:^Game){
    if rl.IsKeyPressed(.J) {cycle_marker(game)}
    if rl.IsKeyPressed(.G) {cycle_guidance(game)}
    if rl.IsKeyPressed(.V){cycle_horror(game)}
    if rl.IsKeyPressed(.LEFT){game.casework.difficulty=Difficulty((int(game.casework.difficulty)+2)%3)}
    if rl.IsKeyPressed(.RIGHT){game.casework.difficulty=Difficulty((int(game.casework.difficulty)+1)%3)}
    if rl.IsKeyPressed(.ENTER){reset_progress(game);start_scene(game,.DISPATCH)}
}

update_game_over :: proc(game: ^Game) {
    if rl.IsKeyPressed(.R) {
        game.lives=3
        respawn_at_checkpoint(game)
        return
    }
    if rl.IsKeyPressed(.ENTER) {
        reduced := game.reduced_fx
        reset_progress(game)
        game.reduced_fx = reduced
        game.state = .TITLE
    }
}

update_jumpscare :: proc(game: ^Game, dt: f32) {
    game.jumpscare_timer += dt
    if game.jumpscare_timer >= game.tuning.jumpscare_duration {
        resolve_player_capture(game)
    }
}

// Decide which active entities block movement, including conditional barriers.
entity_solid_for_player :: proc(game: ^Game, entity: ^Entity) -> bool {
    #partial switch entity.kind {
    case .WALL, .BLOCKER, .HIDE_SPOT, .DOOR_TRIGGER, .SEARCHABLE_CONTAINER, .SCANNER_BENCH:
        return true
    case .PROCESSING_BRIDGE_LOCK:
        return !game.processing_bridge_extended
    case .SIGNAL_BARRIER:
        return !game.red_signal_on
    case .CEMETERY_DOOR:
        return !game.cemetery_door_open
    case .LASER_BARRIER:
        return !game.security_unlocked
    case:
        return false
    }
}

// Use the collision footprint rather than treating every visible sprite pixel as solid.
player_world_rect_at :: proc(player: ^Entity, position: rl.Vector2) -> rl.Rectangle {
    // Top-down movement uses a lower-body collision box. The full sprite remains
    // visible, but shoulders/hair no longer snag on furniture the player has
    // visibly cleared.
    inset_x: f32 = 4
    inset_top: f32 = 10
    return rl.Rectangle{
        x = position[0] + inset_x,
        y = position[1] + inset_top,
        width = player.size[0] - inset_x * 2,
        height = player.size[1] - inset_top,
    }
}

player_world_rect :: proc(player: ^Entity) -> rl.Rectangle {
    return player_world_rect_at(player, player.position)
}

player_collides_world_at :: proc(game: ^Game, player: ^Entity, position: rl.Vector2) -> bool {
    rect := player_world_rect_at(player, position)
    if game.room == .ENTRANCE && (rect.x < 76 || rect.y < 110 || rect.x+rect.width > 1052 || rect.y+rect.height > 547) {return true}
    for i := 0; i < game.entity_count; i += 1 {
        entity := &game.entities[i]
        if !entity.active || entity.kind == .PLAYER || !entity_solid_for_player(game, entity) {
            continue
        }
        if rl.CheckCollisionRecs(rect, entity_rect(entity)) {
            return true
        }
    }
    return false
}

player_collides_world :: proc(game: ^Game, player: ^Entity) -> bool {
    return player_collides_world_at(game, player, player.position)
}

// Try to recover a player already overlapping solid geometry.
resolve_player_overlap :: proc(game: ^Game, player: ^Entity) -> bool {
    if !player_collides_world(game, player) { return true }

    origin := player.position
    // Recover from small spawn/rounding overlaps instead of leaving the player
    // trapped against invisible geometry. Search nearest positions first.
    for radius: i32 = 1; radius <= 18; radius += 1 {
        r := f32(radius)
        candidates := [8]rl.Vector2{
            rl.Vector2{origin[0] + r, origin[1]},
            rl.Vector2{origin[0] - r, origin[1]},
            rl.Vector2{origin[0], origin[1] + r},
            rl.Vector2{origin[0], origin[1] - r},
            rl.Vector2{origin[0] + r, origin[1] + r},
            rl.Vector2{origin[0] - r, origin[1] + r},
            rl.Vector2{origin[0] + r, origin[1] - r},
            rl.Vector2{origin[0] - r, origin[1] - r},
        }
        for candidate in candidates {
            if !player_collides_world_at(game, player, candidate) {
                player.position = candidate
                return true
            }
        }
    }
    player.position = origin
    return false
}

// Read movement input using movement_speed (last_call.odin), which reads player_speed from the live profile.
update_player_facing_and_velocity :: proc(game: ^Game, player: ^Entity) {
    player.velocity = rl.Vector2{0, 0}
    if game.player_hidden { return }

    speed := movement_speed(game)
    if rl.IsKeyDown(.W) || rl.IsKeyDown(.UP) {
        player.velocity[1] -= speed
        game.player_facing = .UP
    }
    if rl.IsKeyDown(.S) || rl.IsKeyDown(.DOWN) {
        player.velocity[1] += speed
        game.player_facing = .DOWN
    }
    if rl.IsKeyDown(.A) || rl.IsKeyDown(.LEFT) {
        player.velocity[0] -= speed
        game.player_facing = .LEFT
    }
    if rl.IsKeyDown(.D) || rl.IsKeyDown(.RIGHT) {
        player.velocity[0] += speed
        game.player_facing = .RIGHT
    }

    // Preserve the configured speed on diagonals instead of making diagonal
    // movement ~41% faster than cardinal movement.
    if player.velocity[0] != 0 && player.velocity[1] != 0 {
        direction := rl.Vector2Normalize(player.velocity)
        player.velocity = rl.Vector2{direction[0] * speed, direction[1] * speed}
    }
}

// Apply velocity using delta time and test each axis independently for wall sliding.
move_player_with_collision :: proc(game: ^Game, player: ^Entity, dt: f32) -> bool {
    before := player.position
    _ = resolve_player_overlap(game, player)

    // X then Y produces natural wall sliding while preserving top-down controls.
    candidate_x := rl.Vector2{player.position[0] + player.velocity[0] * dt, player.position[1]}
    if !player_collides_world_at(game, player, candidate_x) {
        player.position[0] = candidate_x[0]
    }

    candidate_y := rl.Vector2{player.position[0], player.position[1] + player.velocity[1] * dt}
    if !player_collides_world_at(game, player, candidate_y) {
        player.position[1] = candidate_y[1]
    }

    dx := player.position[0] - before[0]
    dy := player.position[1] - before[1]
    return dx*dx + dy*dy > 0.01
}

update_ambient_events :: proc(game: ^Game, dt: f32) {
    if game.room == .ENTRANCE || game.state != .PLAYING {
        return
    }
    if game.enemy.state == .SUSPICIOUS || game.enemy.state == .INVESTIGATE ||
       game.enemy.state == .ALERT || game.enemy.state == .CHASE || game.enemy.state == .SEARCH {
        return
    }

    game.ambient_event_timer -= dt
    if game.ambient_event_timer <= 0 {
        room_accent(game)
        game.ambient_event_timer = random_ambient_delay(game)
        if game.case_transmitted {game.ambient_event_timer*=0.65}
    }
}

// Main world update: modal screens return early; normal play handles input, movement, puzzles and enemy AI.
update_playing :: proc(game: ^Game, dt: f32) {
    if game.scene.kind!=.NONE {update_cutaway(game,dt);return}
    // Only one modal interface may be active at a time. All modal screens pause world simulation.
    if game.stations.open!=.NONE {update_station(game,dt);return}
    if link_modal(game) {advance_link_modal(game,dt);return}
    if game.hatch.open {
        update_carrier_lock(game, dt)
        return
    }
    if game.casework.page==.PERSON {game.casework.interview_time+=dt}
    if update_desk(game) { return }
    if game.search_open {
        update_search_interface(game)
        return
    }
    if game.item_use_open {
        update_item_selector(game)
        return
    }
    if game.objectives_open {
        if rl.IsKeyPressed(.N) {open_note_book(game);return}
        if rl.IsKeyPressed(.I) || rl.IsKeyPressed(.ESCAPE) {
            game.objectives_open = false
        } else if rl.IsKeyPressed(.TAB) {
            game.objectives_open = false
            game.inventory_open = true
        } else if game.investigation_tab==1 && rl.IsKeyPressed(.DOWN) {game.casework.evidence_page=min(2,game.casework.evidence_page+1)
        } else if game.investigation_tab==1 && rl.IsKeyPressed(.UP) {game.casework.evidence_page=max(0,game.casework.evidence_page-1)
        } else if rl.IsKeyPressed(.LEFT) || rl.IsKeyPressed(.A) {
            game.investigation_tab = 0
        } else if rl.IsKeyPressed(.RIGHT) || rl.IsKeyPressed(.D) {
            game.investigation_tab = 1
        }
        return
    }

    if game.inventory_open {
        update_inventory_interface(game)
        return
    }

    if rl.IsKeyPressed(.N) {open_note_book(game);return}
    if rl.IsKeyPressed(.B) {game.bearing.shown=7}
    if rl.IsKeyPressed(.M) {game.casework.map_focus=game.room;game.casework.page=.MAP;return }
    if rl.IsKeyPressed(.I) {
        game.objectives_open = true
        game.inventory_open = false
        return
    }

    if rl.IsKeyPressed(.TAB) {
        game.inventory_open = true
        game.objectives_open = false
        return
    }

    if rl.IsKeyPressed(.ESCAPE) {
        game.casework.page=.PAUSE
        return
    }

    if rl.IsKeyPressed(.V) {
        cycle_horror(game)
    }

    if rl.IsKeyPressed(.J) {cycle_marker(game)}
    if rl.IsKeyPressed(.G) {cycle_guidance(game)}
    if rl.IsKeyPressed(.K) {
        pause_choice(game,3)
    }

    // CP5 live tuning demonstration: edit/copy data/tuning_active.json and press
    // F5. No recompilation is required.
    if rl.IsKeyPressed(.F6) { game.show_balance = !game.show_balance }
    if rl.IsKeyPressed(.F5) {
        old_profile := game.tuning.profile_id
        game.tuning = load_tuning("data/tuning_active.json")
        rl.SetMusicVolume(game.resources.ambience_music, game.tuning.ambient_volume)

        if old_profile != game.tuning.profile_id {
            telemetry_reset(game)
        } else {
            game.telemetry.enabled = game.tuning.telemetry_enabled
        }
        show_message(game, 90)
    }

    // F9 writes an observational CP5 snapshot; it does not alter gameplay.
    if rl.IsKeyPressed(.F9) {
        if write_telemetry_snapshot(game) {
            show_message(game, 91)
        }
    }

    game.acoustics.echo_time=max(0,game.acoustics.echo_time-dt)
    if game.message_timer > 0 { game.message_timer -= dt }
    if game.scanner_pulse_timer > 0 { game.scanner_pulse_timer -= dt }
    if game.scanner_select_feedback > 0 { game.scanner_select_feedback -= dt }
    if game.respawn_protection > 0 { game.respawn_protection -= dt }
    if game.reception_power_flicker > 0 { game.reception_power_flicker -= dt }
    if game.security_laser_shutdown > 0 { game.security_laser_shutdown -= dt }
    if game.hint_notification_timer > 0 { game.hint_notification_timer -= dt }
    if game.prop_event_timer > 0 { game.prop_event_timer -= dt }
    if game.reception_power && game.reception_power_transition < 1.0 {
        game.reception_power_transition += dt * 0.72
        if game.reception_power_transition > 1.0 { game.reception_power_transition = 1.0 }
    }

    if reveal_site(game) || advance_escape(game,dt) {return}
    telemetry_update(game, dt)
    update_ambient_events(game, dt)
    field_memory_tick(game,dt)

    if game.inventory_open {
        return
    }

    if game.player_index < 0 {
        return
    }

    if game.player_hidden {
        game.player_moving=false
        if rl.IsKeyPressed(.E) {game.player_hidden=false;game.respawn_protection=max(game.respawn_protection,0.6);rl.PlaySound(game.resources.radio_tick)}
        game.casework.locker_notice-=dt
        if game.enemy.active && game.casework.locker_notice<=0 {rl.PlaySound(game.resources.locker_beat);game.casework.locker_notice=1.4}
        update_enemy_ai(game,dt)
        return
    }
    // Surface preserves the original red-signal gate. Underground uses three scanner frequencies.
    if game.room == .ENTRANCE {
        if rl.IsKeyPressed(.ONE) {
            game.red_signal_on = game.case_transmitted || !game.red_signal_on
            show_message(game, 3)
        }
    } else {
        if rl.IsKeyPressed(.ONE) { game.scanner_mode = .RED; game.scanner_select_feedback = 1.25 }
        if rl.IsKeyPressed(.TWO) { game.scanner_mode = .BLUE; game.scanner_select_feedback = 1.25 }
        if rl.IsKeyPressed(.THREE) { game.scanner_mode = .YELLOW; game.scanner_select_feedback = 1.25 }
        if rl.IsKeyPressed(.F) && !game.exit_run.live && !link_evasion(game) {
            handle_scanner_pulse(game)
            if modal_active(game) {return}
        }
    }

    player := &game.entities[game.player_index]
    update_player_facing_and_velocity(game, player)
    game.player_moving = move_player_with_collision(game, player, dt)
    if game.player_moving {
        cycle_speed := movement_speed(game) / 18.0
        if game.enemy.state == .CHASE { cycle_speed *= 1.35 }
        game.player_walk_phase += dt * cycle_speed
        if game.player_walk_phase > 1000 { game.player_walk_phase = 0 }
    } else {
        game.player_walk_phase = 0
    }

    if game.player_moving {
        game.casework.step_time+=dt
        if game.casework.step_time>=0.48 {game.casework.step_time=0;rl.PlaySound(game.resources.boot)
            if game.enemy.active && game.enemy.state==.PATROL && distance_sq(game.enemy.position,player.position)<105*105 {enemy_attract_to(game,player.position,false)}
        }
    }
    if game.player_moving {game.interaction_cycle=0}
    if link_evasion(game) {update_link_world(game,dt);return}
    game.acoustics.lure_cooldown=max(0,game.acoustics.lure_cooldown-dt)
    if rl.IsKeyPressed(.L) && can_ring_fixture(game) {ring_fixture(game)}
    blackout_beacon(game,dt)
    refresh_interaction_target(game)
    if game.exit_run.live && game.dispatch.route.valid {
        idx:=game.dispatch.route.target
        if idx>=0 && idx<game.entity_count && near_entity(game,&game.entities[idx]) {game.interaction_target_index=idx}
    }
    if rl.IsKeyPressed(.Q) {
        cycle_interaction_target(game)
    }

    if rl.IsKeyPressed(.F8) {
        game.debug_collision = !game.debug_collision
    }

    if rl.IsKeyPressed(.E) && !(game.room==.CONTAINMENT && rl.IsKeyPressed(.F) && !game.exit_run.live) {
        old_room := game.room
        i := game.interaction_target_index
        if i >= 0 && i < game.entity_count {
            entity := &game.entities[i]
            if entity.active && near_entity(game, entity) {
                marker_use(game,i)
                if entity.kind == .SEARCHABLE_CONTAINER {
                    open_search_container(game, entity.container_id)
                } else if entity.kind == .POWER_PANEL && !game.reception_power {
                    open_item_selector(game, i)
                } else if entity.kind == .MAINT_PANEL && !game.maintenance_panel_open {
                    open_item_selector(game, i)
                } else if entity.kind == .DOOR_TRIGGER && entity_requires_item_selection(game, entity) {
                    open_item_selector(game, i)
                } else {
                    handle_entity_interaction(game, entity)
                }
                if game.room != old_room || modal_active(game) || game.state!=.PLAYING { return }
            }
        }
    }

    update_enemy_ai(game, dt)
    update_hint_system(game, dt)
}

// Choose the renderer for the current state; drawing is kept separate from simulation.
render_game :: proc(game: ^Game) {
    switch game.state {
    case .TITLE:      render_title(game)
    case .STORY:      render_cinema(game)
    case .PLAYING:
        if game.stations.open!=.NONE {draw_station(game);return}
        if link_modal(game) {draw_link_modal(game);return}
        if game.hatch.open {
            draw_carrier_lock(game)
            return
        }
        // The header reuses the empty strip above the authored room bounds.
        rl.ClearBackground(rl.Color{7, 8, 9, 255})
        camera := rl.Camera2D{
            offset = rl.Vector2{0, WORLD_OFFSET_Y},
            target = rl.Vector2{0, 0},
            rotation = 0,
            zoom = 1,
        }
        cut_camera(game,&camera)
        rl.BeginMode2D(camera)
        render_playing(game)
        rl.EndMode2D()
        if game.scene.kind!=.NONE {draw_cutaway(game);return}
        draw_external_hud(game)
        rl.BeginMode2D(camera)
        draw_playing_interface(game)
        rl.EndMode2D()
    case .JUMPSCARE:  render_jumpscare(game)
    case .GAME_OVER:  render_game_over(game)
    case .ENDING:     render_cinema(game)
    }
}
