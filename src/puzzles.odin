// puzzles.odin — Core scanner and interaction logic: selects nearby interactable objects, handles red/blue/yellow scanner pulses, calibrates puzzles and gates room progression.

package main

import rl "vendor:raylib"

distance_sq :: proc(a, b: rl.Vector2) -> f32 {
    dx := a[0] - b[0]
    dy := a[1] - b[1]
    return dx*dx + dy*dy
}

rect_center :: proc(rect: rl.Rectangle) -> rl.Vector2 {
    return rl.Vector2{rect.x + rect.width * 0.5, rect.y + rect.height * 0.5}
}

closest_point_on_rect :: proc(point: rl.Vector2, rect: rl.Rectangle) -> rl.Vector2 {
    x := point[0]
    y := point[1]
    if x < rect.x { x = rect.x }
    if x > rect.x + rect.width { x = rect.x + rect.width }
    if y < rect.y { y = rect.y }
    if y > rect.y + rect.height { y = rect.y + rect.height }
    return rl.Vector2{x, y}
}

player_interaction_point :: proc(game: ^Game) -> rl.Vector2 {
    if game.player_index < 0 { return rl.Vector2{0, 0} }
    return rect_center(entity_rect(&game.entities[game.player_index]))
}

interaction_distance_sq :: proc(game: ^Game, entity: ^Entity) -> f32 {
    point := player_interaction_point(game)
    nearest := closest_point_on_rect(point, entity_rect(entity))
    return distance_sq(point, nearest)
}

near_entity :: proc(game: ^Game, entity: ^Entity) -> bool {
    if game.player_index < 0 { return false }
    max_dist := game.tuning.interact_distance
    return interaction_distance_sq(game, entity) <= max_dist*max_dist
}

scanner_near_entity :: proc(game: ^Game, entity: ^Entity) -> bool {
    if game.player_index < 0 { return false }
    point := player_interaction_point(game)
    nearest := closest_point_on_rect(point, entity_rect(entity))
    max_dist := game.tuning.scanner_range
    return distance_sq(point, nearest) <= max_dist*max_dist
}

entity_accepts_e_interaction :: proc(game: ^Game, entity: ^Entity) -> bool {
    if game.exit_run.live {return entity.kind==.DOOR_TRIGGER || entity.kind==.TERMINAL}
    #partial switch entity.kind {
    case .FUSE_ITEM:
        return !game.reception_fuse_collected
    case .SCREWDRIVER_ITEM:
        return !game.has_screwdriver
    case .CELL_KEY_ITEM:
        return !game.has_cell_key || !game.detention_locks_bypassed
    case .ARCHIVE_RECORDS:
        return true // remains inspectable after collection for narrative confirmation
    case .LAB_AUDIO_LOG:
        return true
    case .MISSING_EFFECTS:
        return true
    case .PROCESSING_EVIDENCE:
        return true
    case .OPTIONAL_PHOTO:
        return !game.optional_photo
    case .CEMETERY_DOOR:
        return !game.cemetery_door_open
    case .SCANNER_BENCH, .PERSON_SITE, .TERMINAL, .GRAVE_CLUE, .DOOR_TRIGGER,
         .POWER_PANEL, .DETENTION_CONSOLE, .SECURITY_CLUE, .SECURITY_CONSOLE,
         .LAB_RECEIVER_A, .LAB_RECEIVER_B, .LAB_RECEIVER_C,
         .MAINT_PANEL, .NOISE_PIPE, .PROCESSING_CONSOLE,
         .CONTAINMENT_NODE_A, .CONTAINMENT_NODE_B, .CONTAINMENT_NODE_C, .EXPERIMENT_LOG, .FINAL_TERMINAL,
         .OPTIONAL_NOTE, .HIDE_SPOT, .SEARCHABLE_CONTAINER, .INSPECTABLE_PROP:
        return true
    case:
        return false
    }
}

MAX_INTERACTION_CANDIDATES :: 16

// Collect nearby eligible objects so E and Q can work on intentional targets.
find_interaction_candidates :: proc(game: ^Game, indices: ^[MAX_INTERACTION_CANDIDATES]int, distances: ^[MAX_INTERACTION_CANDIDATES]f32) -> int {
    count := 0
    for i := 0; i < game.entity_count; i += 1 {
        entity := &game.entities[i]
        if !entity.active || entity.kind == .PLAYER || !entity_accepts_e_interaction(game, entity) || !near_entity(game, entity) {
            continue
        }
        if count >= MAX_INTERACTION_CANDIDATES { break }

        d2 := interaction_distance_sq(game, entity)
        insert_at := count
        for j := 0; j < count; j += 1 {
            if d2 < distances[j] {
                insert_at = j
                break
            }
        }
        if insert_at < count {
            for j := count; j > insert_at; j -= 1 {
                indices[j] = indices[j - 1]
                distances[j] = distances[j - 1]
            }
        }
        indices[insert_at] = i
        distances[insert_at] = d2
        count += 1
    }
    return count
}

// Maintain the current interaction target from the nearby candidates.
refresh_interaction_target :: proc(game: ^Game) {
    indices: [MAX_INTERACTION_CANDIDATES]int
    distances: [MAX_INTERACTION_CANDIDATES]f32
    count := find_interaction_candidates(game, &indices, &distances)
    game.interaction_candidate_count = count

    if count <= 0 {
        game.interaction_target_index = -1
        game.interaction_cycle = 0
        return
    }

    if game.interaction_cycle < 0 { game.interaction_cycle = 0 }
    if game.interaction_cycle >= count { game.interaction_cycle = 0 }
    game.interaction_target_index = indices[game.interaction_cycle]
}

cycle_interaction_target :: proc(game: ^Game) {
    refresh_interaction_target(game)
    if game.interaction_candidate_count <= 1 { return }
    game.interaction_cycle += 1
    if game.interaction_cycle >= game.interaction_candidate_count {
        game.interaction_cycle = 0
    }
    refresh_interaction_target(game)
}

scanner_mode_name :: proc(mode: Scanner_Mode) -> cstring {
    switch mode {
    case .RED:    return "RED"
    case .BLUE:   return "BLUE"
    case .YELLOW: return "YELLOW"
    }
    return "RED"
}

evidence_count :: proc(game: ^Game) -> int {
    count := 0
    if game.archive_records { count += 1 }
    if game.has_personal_effects { count += 1 }
    if game.has_experiment_log { count += 1 }
    if game.optional_photo { count += 1 }
    return count
}

has_required_final_evidence :: proc(game: ^Game) -> bool {
    return game.archive_records && game.has_personal_effects && game.has_experiment_log && lead_done(game,.LENA) && lead_done(game,.MATEO) && lead_done(game,.EVAN) && lead_done(game,.LEAH)
}

set_checkpoint :: proc(game: ^Game, room: Room_ID) {
    if game.checkpoint_room!=room {game.dispatch.checkpoint_pending=true}
    game.checkpoint_room = room
}



entity_requires_item_selection :: proc(game: ^Game, entity: ^Entity) -> bool {
    if entity.kind != .DOOR_TRIGGER { return false }
    if is_archive_reader(game, entity) && !hatch_unlocked(game) {
        return inventory_has(game,.RELAY_BADGE) && !game.hatch.badge_read
    }
    if entity.target_room == .SECURITY {
        return game.reception_power && lead_done(game,.INDUCTION) && inventory_has(game,.EMPLOYEE_BADGE) && !game.security_door_unlocked
    }
    if entity.target_room == .ARCHIVE {
        return game.security_unlocked && game.security_keycard && inventory_has(game,.ARCHIVE_KEY) && !game.archive_door_unlocked
    }
    return false
}

show_door_requirement :: proc(game:^Game,target:Room_ID){
    if target==.MAINTENANCE && !hatch_unlocked(game) {game.hatch.follow_up=true}
    game.casework.lock=target
    game.casework.page=.LOCK
    if target==.DETENTION && game.security_keycard && game.lab_alignment_solved && !game.archive_code_known {
        game.casework.filing_code=true
    }
}

security_expected_mode :: proc(step: int) -> Scanner_Mode {
    switch step {
    case 0: return .RED
    case 1: return .BLUE
    case 2: return .YELLOW
    case 3: return .BLUE
    }
    return .RED
}

// Check the scanner sequence used by the security router.
calibrate_security_sequence :: proc(game: ^Game, entity: ^Entity) {
    if game.security_unlocked {
        show_message(game, 26)
        return
    }

    if game.security_sequence_step>=4 {start_station(game,.VENT);return}
    expected := security_expected_mode(game.security_sequence_step)
    if game.scanner_mode == expected {
        game.security_sequence_step += 1
        rl.PlaySound(game.resources.scanner_success)
        if game.security_sequence_step >= 4 {
            start_station(game,.VENT)
        } else {
            show_message(game, 24)
        }
    } else {
        game.security_sequence_step = 0
        telemetry_record_wrong_submission(game)
        show_message(game, 25)
        rl.PlaySound(game.resources.scanner_fail)
        enemy_attract_to(game, entity.position, true)
    }
}

// Apply the laboratory receiver calibration rules.
calibrate_lab_receiver :: proc(game: ^Game, kind: Entity_Kind) {
    expected: Scanner_Mode = .RED
    already := false

    #partial switch kind {
    case .LAB_RECEIVER_A:
        expected = .BLUE
        already = game.lab_receiver_a
    case .LAB_RECEIVER_B:
        expected = .RED
        already = game.lab_receiver_b
    case .LAB_RECEIVER_C:
        expected = .YELLOW
        already = game.lab_receiver_c
    case:
        return
    }

    if already {
        show_message(game, 31)
        return
    }

    if game.scanner_mode == expected {
        #partial switch kind {
        case .LAB_RECEIVER_A: game.lab_receiver_a = true
        case .LAB_RECEIVER_B: game.lab_receiver_b = true
        case .LAB_RECEIVER_C: game.lab_receiver_c = true
        case: {}
        }
        rl.PlaySound(game.resources.scanner_success)
        show_message(game, 31)
    } else {
        telemetry_record_wrong_submission(game)
        rl.PlaySound(game.resources.scanner_fail)
        show_message(game, 32)
        enemy_attract_to(game, game.entities[game.player_index].position, false)
    }

    if game.lab_receiver_a && game.lab_receiver_b && game.lab_receiver_c && !game.lab_alignment_solved {
        game.lab_alignment_solved = true
        show_message(game, 33)
        rl.PlaySound(game.resources.pickup_sound)
    }
}

processing_expected_mode :: proc(step: int) -> Scanner_Mode {
    if step <= 0 { return .BLUE }
    return .YELLOW
}

// Advance the processing-console sequence toward bridge access.
calibrate_processing_console :: proc(game: ^Game) {
    if game.processing_bridge_extended {
        show_message(game, 95)
        return
    }
    expected := processing_expected_mode(game.processing_console_step)
    if game.scanner_mode == expected {
        game.processing_console_step += 1
        rl.PlaySound(game.resources.scanner_success)
        if game.processing_console_step >= 2 {
            game.processing_bridge_extended = true
            show_message(game, 93)
        } else {
            show_message(game, 92)
        }
    } else {
        telemetry_record_wrong_submission(game)
        show_message(game, 94)
        rl.PlaySound(game.resources.scanner_fail)
    }
}

node_info :: proc(g:^Game, k:Entity_Kind)->(Scanner_Mode,bool,cstring,cstring) {
    #partial switch k {
    case .CONTAINMENT_NODE_A:return .YELLOW,g.containment_node_a,"A","3 YELLOW"
    case .CONTAINMENT_NODE_B:return .BLUE,g.containment_node_b,"B","2 BLUE"
    case .CONTAINMENT_NODE_C:return .RED,g.containment_node_c,"C","1 RED"
    }
    return .RED,false,"",""
}

node_count :: proc(g:^Game)->i32 {
    return i32(g.containment_node_a)+i32(g.containment_node_b)+i32(g.containment_node_c)
}

// F has an independent target. A document, locker or door can still own E.
pulse_node_index :: proc(g:^Game)->int {
    best:=-1
    // The HUD and F share this target. A linked node is only a fallback.
    limit:=g.tuning.scanner_range*g.tuning.scanner_range
    distance:=limit
    best_done:=false
    for i in 0..<g.entity_count {
        e:=&g.entities[i]
        if !e.active {continue}
        _,done,letter,_:=node_info(g,e.kind)
        if letter=="" {continue}
        d:=interaction_distance_sq(g,e)
        if d>limit {continue}
        if best<0 || (best_done && !done) || (best_done==done && d<distance) {
            best=i;distance=d;best_done=done
        }
    }
    return best
}

// Resolve the selected containment node against its required scanner mode.
calibrate_containment_node :: proc(game: ^Game, kind: Entity_Kind) {
    expected,solved,letter,_:=node_info(game,kind)
    if letter=="" {return}
    if solved {
        show_custom_message(game,"Already linked. This node stays active.","Check the other nodes or read the archive once all three are lit.")
        return
    }

    if game.scanner_mode == expected {
        #partial switch kind {
        case .CONTAINMENT_NODE_A: game.containment_node_a = true
        case .CONTAINMENT_NODE_B: game.containment_node_b = true
        case .CONTAINMENT_NODE_C: game.containment_node_c = true
        case: {}
        }
        show_message(game, 42)
        rl.PlaySound(game.resources.scanner_success)
        enemy_force_containment_event(game)
        enemy_attract_to(game, game.entities[game.player_index].position, true)
    } else {
        telemetry_record_wrong_submission(game)
        show_message(game, 43)
        rl.PlaySound(game.resources.scanner_fail)
        enemy_attract_to(game, game.entities[game.player_index].position, true)
    }

    if game.containment_node_a && game.containment_node_b && game.containment_node_c && !game.containment_solved {
        game.containment_solved = true
        show_message(game, 44)
        rl.PlaySound(game.resources.pickup_sound)
    }
}

// Core mechanic: apply the selected scanner band to nearby puzzle targets and update progression.
handle_scanner_pulse :: proc(game: ^Game) {
    if game.player_index < 0 || game.room == .ENTRANCE {
        return
    }

    game.scanner_pulse_timer = game.tuning.scanner_pulse_seconds
    rl.PlaySound(game.resources.carrier[game.scanner_mode])
    rl.PlaySound(game.resources.keys[game.scanner_mode])
    handled := false
    if game.room==.CONTAINMENT {
        if i:=pulse_node_index(game); i>=0 {
            calibrate_containment_node(game,game.entities[i].kind)
            return
        }
    }
    returned:=record_field_echo(game)

    // Scanner noise is useful but dangerous: active monsters can investigate the pulse.
    enemy_attract_to(game, game.entities[game.player_index].position, false)

    for i := 0; i < game.entity_count; i += 1 {
        entity := &game.entities[i]
        if !entity.active || !scanner_near_entity(game, entity) {
            continue
        }

        #partial switch entity.kind {
        case .SCANNER_BENCH:
            handled=true
            test_carrier(game)
        case .PERSON_SITE:
            if game.room==.LABORATORY && person_ready(game,.EVAN) && !game.stations.reconstructed {
                handled=true
                if game.scanner_mode==.BLUE {
                    game.stations.reconstructed=true;rl.PlaySound(game.resources.accepted);open_person(game);return
                }
                show_custom_message(game,"EC / Wrist tape unreadable","Try the blue evidence carrier at the cot.")
            }
        case .ARCHIVE_HIDDEN_CLUE:
            handled = true
            if game.scanner_mode == .BLUE {
                if !game.archive_code_known {
                    game.archive_code_known = true
                    show_message(game, 28)
                    rl.PlaySound(game.resources.scanner_success)
                } else {
                    show_message(game, 58)
                }
            } else {
                telemetry_record_wrong_submission(game)
                show_message(game, 29)
                rl.PlaySound(game.resources.scanner_fail)
            }

        case .DETENTION_CONSOLE:
            handled = true
            if game.detention_locks_bypassed {
                show_custom_message(game,"Cell-lock bus already released.","No further pulse needed.")
            } else if !game.archive_code_known {
                show_custom_message(game,"Missing archive code.","Scan the coated shelf in Records Archive.")
            } else if !game.security_keycard {
                show_custom_message(game,"Security clearance missing.","Return to Security Control for the keycard.")
            } else if game.scanner_mode == .YELLOW {
                game.detention_locks_bypassed = true
                show_message(game, 34)
                rl.PlaySound(game.resources.scanner_success)
            } else {
                telemetry_record_wrong_submission(game)
                show_message(game, 35)
                rl.PlaySound(game.resources.scanner_fail)
            }

        case .MAINT_PANEL:
            handled = true
            if !game.maintenance_panel_open {
                show_message(game, 39)
                rl.PlaySound(game.resources.scanner_fail)
            } else if game.scanner_mode == .RED {
                if !game.maintenance_online {
                    start_station(game,.RELAY)
                    return
                } else {
                    show_message(game, 59)
                }
            } else {
                telemetry_record_wrong_submission(game)
                show_custom_message(game,"R3 needs the red carrier.","Press 1, then F beside the exposed panel.")
                rl.PlaySound(game.resources.scanner_fail)
            }

        case .FINAL_TERMINAL:
            handled = true
            if !has_required_final_evidence(game) {
                show_message(game, 46)
                rl.PlaySound(game.resources.scanner_fail)
            } else if game.scanner_mode != .BLUE {
                telemetry_record_wrong_submission(game)
                show_message(game, 47)
                rl.PlaySound(game.resources.scanner_fail)
            } else {
                game.final_decrypted = true
                // The final mirror correlates the mandatory exhibits with its sealed
                // transfer logs. This confirms the call source without making an
                // optional hidden item necessary for the main ending.
                game.case_leah_clue = true
                evidence_add(game, .LEAH_RADIO_LOG)
                show_message(game, 48)
                rl.PlaySound(game.resources.scanner_success)
            }

        case:
            // Other objects are either E interactions or environmental props.
        }
    }

    if game.room==.CONTAINMENT && !game.containment_solved && !handled {
        show_custom_message(game,"Out of range. Approach a circular node.","A, B and C accept any order. Read the tank glass for colours.")
        return
    }
    if !handled && !returned && (game.room==.SECURITY || game.room==.LABORATORY || game.room==.PROCESSING) {
        show_custom_message(game,"No pulse response. Consoles use E.","Choose 1, 2 or 3. Approach the control and press E on its gold brackets.")
        return
    }
    if !handled && !returned {
        show_message(game, 60)
    }
}

// Handle entering or leaving a hiding location.
handle_hide_spot :: proc(game: ^Game, entity: ^Entity) {
    if game.player_hidden {
        game.player_hidden = false
        show_message(game, 62)
        return
    }

    if game.enemy.active && enemy_can_see_player(game) && (game.enemy.state==.CHASE || game.enemy.state==.ALERT || distance_sq(game.enemy.position, game.entities[game.player_index].position) < 100*100) {
        show_custom_message(game,"It saw you reach for the latch.","Break sight around cover first, then try the locker again.")
        return
    }

    game.player_hidden = true
    rl.PlaySound(game.resources.radio_tick)
    show_message(game, 62)
}

// Central E-interaction dispatcher; routes an entity kind to its puzzle or progression behavior.
handle_entity_interaction :: proc(game: ^Game, entity: ^Entity) {
    switch entity.kind {
    case .SCANNER_BENCH:
        if game.reception_power {
            game.inscribed+=bit_set[Note]{.BENCH}
            test_carrier(game)
        } else {show_custom_message(game,bench_instruction(game),"The unlit faceplate is unreadable.")}
    case .PERSON_SITE:open_person(game)
    case .TERMINAL:
        if game.case_transmitted {
            game.exit_run.live=false;game.casework.escaped=true;_=write_telemetry_snapshot(game);start_scene(game,.HOMECOMING);return
        }
        if !game.has_cemetery_key {
            game.has_cemetery_key = true
            add_item_with_progress(game, .CEMETERY_KEY)
            show_message(game, 1)
            rl.PlaySound(game.resources.pickup_sound)
        } else {
            show_message(game, 4)
        }

    case .CEMETERY_DOOR:
        if game.has_cemetery_key {
            game.cemetery_door_open = true
            show_message(game, 2)
            rl.PlaySound(game.resources.pickup_sound)
        } else {
            show_message(game, 5)
        }

    case .GRAVE_CLUE:
        switch game.grave_dialogue_step {
        case 0:
            show_message(game, 6)
            game.grave_dialogue_step = 1
        case 1:
            show_message(game, 7)
            game.grave_dialogue_step = 2
        case 2:
            show_message(game, 8)
            game.grave_dialogue_step = 3
            game.hidden_stair_found = true
            rl.PlaySound(game.resources.pickup_sound)
        case 3:
            change_room(game, .RECEPTION, rl.Vector2{505, 465})
        }

    case .DOOR_TRIGGER:
        if is_archive_reader(game,entity) && game.hatch.badge_read && !hatch_unlocked(game) {
            enter_carrier_lock(game)
            return
        }
        if can_enter_room(game, entity.target_room) {
            change_room(game, entity.target_room, entity.target_position)
        } else {
            show_door_requirement(game, entity.target_room)
        }

    case .FUSE_ITEM:
        if !game.reception_fuse_collected {
            game.reception_fuse_collected = true
            game.has_spare_fuse = true
            add_item_with_progress(game, .REPLACEMENT_FUSE)
            show_message(game, 20)
            rl.PlaySound(game.resources.pickup_sound)
        }

    case .POWER_PANEL:
        if game.reception_power { show_message(game, 63) }
        else { show_message(game, 22) }

    case .SECURITY_CLUE:
        game.security_clue_read = true
        show_message(game, 23)

    case .SECURITY_CONSOLE:
        if !game.security_router_seen && !game.security_instructions_read {
            game.security_router_seen = true
            show_message(game, 86)
        } else {
            calibrate_security_sequence(game, entity)
        }

    case .ARCHIVE_RECORDS:
        if !game.archive_records {
            game.archive_records = true
            add_item_with_progress(game, .ARCHIVE_RECORDS)
            evidence_add(game, .INTAKE_RECORDS)
            game.case_lena_clue = true
            show_message(game, 27)
            rl.PlaySound(game.resources.pickup_sound)
            set_checkpoint(game, .ARCHIVE)
        } else {
            show_message(game, 64)
        }

    case .LAB_AUDIO_LOG:
        game.lab_audio_log = true
        evidence_add(game, .RESONANCE_RECORDING)
        game.case_evan_clue = true
        show_message(game, 30)

    case .LAB_RECEIVER_A, .LAB_RECEIVER_B, .LAB_RECEIVER_C:
        calibrate_lab_receiver(game, entity.kind)

    case .CELL_KEY_ITEM:
        if !game.detention_locks_bypassed {
            show_message(game, 65)
        } else if !game.has_cell_key {
            game.has_cell_key = true
            add_item_with_progress(game, .CELL_KEY)
            show_message(game, 36)
            rl.PlaySound(game.resources.pickup_sound)
        }

    case .MISSING_EFFECTS:
        if !game.detention_locks_bypassed {
            show_message(game, 65)
        } else if !game.has_cell_key {
            show_message(game, 66)
        } else if !game.has_personal_effects {
            game.has_personal_effects = true
            game.maintenance_badge = true
            add_item_with_progress(game, .PERSONAL_EFFECTS)
            evidence_add(game, .CELL04_EFFECTS)
            game.case_mateo_clue = true
            add_item_with_progress(game, .MAINTENANCE_BADGE)
            show_message(game, 37)
            rl.PlaySound(game.resources.pickup_sound)
        } else {
            show_message(game, 67)
        }

    case .SCREWDRIVER_ITEM:
        if !game.has_screwdriver {
            game.has_screwdriver = true
            add_item_with_progress(game, .SCREWDRIVER)
            show_message(game, 38)
            rl.PlaySound(game.resources.pickup_sound)
        }

    case .MAINT_PANEL:
        if game.maintenance_panel_open { show_message(game, 68) }
        else { show_message(game, 39) }

    case .NOISE_PIPE:
        show_message(game, 69)
        rl.PlaySound(game.resources.distant_metal)
        enemy_attract_to(game, entity.position, true)

    case .PROCESSING_CONSOLE:
        calibrate_processing_console(game)

    case .PROCESSING_EVIDENCE:
        if !game.processing_evidence {
            game.processing_evidence = true
            game.case_mateo_clue = true
            evidence_add(game, .MATEO_RELAY_INCIDENT)
            show_message(game, 96)
            rl.PlaySound(game.resources.pickup_sound)
        } else {
            show_custom_message(game, "The Relay 3 incident report is already bagged as evidence.", "Mateo Ruiz's maintenance assignment is confirmed.")
        }

    case .CONTAINMENT_NODE_A, .CONTAINMENT_NODE_B, .CONTAINMENT_NODE_C:
        calibrate_containment_node(game, entity.kind)

    case .EXPERIMENT_LOG:
        if !game.containment_solved {
            show_message(game, 70)
        } else if !game.has_experiment_log {
            game.has_experiment_log = true
            add_item_with_progress(game, .EXPERIMENT_LOG)
            evidence_add(game, .C17_EXPERIMENT_LOG)
            start_scene(game,.REVELATION)
            rl.PlaySound(game.resources.pickup_sound)
        } else {
            show_message(game, 71)
        }

    case .FINAL_TERMINAL:
        if game.case_transmitted {show_custom_message(game,"Packet already acknowledged.","Follow the emergency bars to the visitor terminal.");return}
        game.inscribed+=bit_set[Note]{.MIRROR}
        if game.final_decrypted && has_required_final_evidence(game) {
            if game.link.broken<len(LINK_CALLS) {open_mirror_link(game);return}
            game.case_transmitted = true
            _ = write_telemetry_snapshot(game)
            game.red_signal_on=true
            begin_receipt(game)
        } else if !has_required_final_evidence(game) {
            show_message(game, 46)
        } else {
            show_message(game, 47)
        }

    case .OPTIONAL_NOTE:
        switch game.room {
        case .RECEPTION:
            evidence_add(game, .ANNEX_OPERATIONS_NOTICE)
            show_message(game, 74)
        case .ARCHIVE:     game.inscribed+=bit_set[Note]{.SHELF};show_message(game, 75)
        case .LABORATORY:  show_message(game, 76)
        case .DETENTION:
            game.case_leah_clue = true
            evidence_add(game, .LEAH_RADIO_LOG)
            show_message(game, 77)
        case .MAINTENANCE: show_message(game, 78)
        case .PROCESSING:  game.inscribed+=bit_set[Note]{.BRIDGE};show_custom_message(game, "HAZARDOUS WASTE: bridge actuator requires BLUE vent / YELLOW drive.", "A handwritten note: 'Mateo refused to restore Relay 3.'")
        case .BATHROOM:    show_custom_message(game,"LOST PROPERTY / M-04","Night porter: check the cabinet over the cracked east basin. The relay operator needs his badge back.")
        case .STORAGE:     show_message(game, 79)
        case .FINAL_AREA:
            evidence_add(game, .VALE_PURGE_ORDER)
            show_message(game, 80)
        case .ENTRANCE, .SECURITY, .CONTAINMENT: show_message(game, 49)
        }

    case .OPTIONAL_PHOTO:
        if !game.optional_photo {
            game.optional_photo = true
            add_item_with_progress(game, .GROUP_PHOTO)
            evidence_add(game, .GROUP_PHOTO)
            show_message(game, 72)
            rl.PlaySound(game.resources.pickup_sound)
        } else {
            show_message(game, 73)
        }

    case .DETENTION_CONSOLE:
        game.inscribed+=bit_set[Note]{.DETENTION}
        show_custom_message(game,"CELL LOCKS / Yellow authorization bus. Pulse with 3 then F.","Use the personnel code from Records and the Security keycard.")
    case .INSPECTABLE_PROP:
        handle_environment_prop(game, entity.prop_id, entity.position)

    case .HIDE_SPOT:
        handle_hide_spot(game, entity)

    case .PLAYER, .WALL, .BLOCKER, .SIGNAL_BARRIER, .MONSTER_SPAWN, .MONSTER_ENTRY, .SEARCHABLE_CONTAINER,
         .LASER_BARRIER, .ARCHIVE_HIDDEN_CLUE, .PROCESSING_BRIDGE_LOCK,
         .LIBRARY_TRIGGER, .SIDE_ROOM_TRIGGER, .DUNGEON_DOOR, .RETURN_TRIGGER,
         .LIBRARY_KEY_ITEM, .STAFF_LOCKER, .WARDEN_DESK, .ENDING_EXIT:
        // These use movement, rendering, or scanner-pulse logic instead of E.
    }
}

bench_instruction :: proc(g:^Game)->cstring {
    if !g.reception_power{return "CARRIER BENCH / Restore Reception power first"}
    if g.casework.induction==3 {return "Carrier commissioned / Three channels available"}
    return "E  CALL DISPATCH  /  ECHO THE LIT NOTES"
}
test_carrier :: proc(g:^Game){
    if !g.reception_power || g.casework.induction==3 {show_custom_message(g,bench_instruction(g),"");return}
    g.inscribed+=bit_set[Note]{.BENCH}
    start_station(g,.INDUCTION)
}
