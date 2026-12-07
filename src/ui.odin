// ui.odin — Main gameplay rendering and HUD: selects screen presentation, draws interaction prompts, scanner status, minimap and messages. F6 diagnostics and F8 collision overlays are rendered here.

package main

import rl "vendor:raylib"
import gl "vendor:raylib/rlgl"

room_name :: proc(room: Room_ID) -> cstring {
    switch room {
    case .ENTRANCE:     return "CEMETERY VISITOR GATE"
    case .RECEPTION:    return "UNDERGROUND RECEPTION"
    case .SECURITY:     return "SECURITY CONTROL"
    case .ARCHIVE:      return "RECORDS ARCHIVE"
    case .LABORATORY:   return "MEDICAL LABORATORY"
    case .DETENTION:    return "DETENTION BLOCK D"
    case .MAINTENANCE:  return "MAINTENANCE TUNNELS"
    case .PROCESSING:   return "HAZARDOUS WASTE PROCESSING"
    case .CONTAINMENT:  return "CONTAINMENT WING C"
    case .FINAL_AREA:   return "FINAL INVESTIGATION"
    case .BATHROOM:     return "STAFF BATHROOM"
    case .STORAGE:      return "SUPPLY STORAGE"
    }
    return "UNKNOWN"
}

render_title :: proc(g:^Game){render_dispatch_title(g)}

render_game_over :: proc(game: ^Game) {
    rl.ClearBackground(rl.Color{8, 6, 7, 255})
    rl.DrawCircle(550, 250, 160, rl.Color{45, 8, 12, 90})
    rl.DrawText("NO SIGNAL", 380, 190, 55, rl.Color{135, 20, 26, 255})
    rl.DrawText("CONTACT LOST. DISPATCH STILL HAS YOUR FIELD NOTES.", 240, 290, 24, rl.GRAY)
    rl.DrawText("R - RETRY FROM CHECKPOINT", 350, 405, 21, rl.RAYWHITE)
    rl.DrawText("ENTER — MAIN MENU", 390, 450, 21, rl.LIGHTGRAY)
}

render_jumpscare :: proc(game: ^Game) {
    rl.ClearBackground(rl.Color{7, 5, 6, 255})
    ox: i32 = 0
    oy: i32 = 0
    if !game.reduced_fx {
        ox = rl.GetRandomValue(-9, 9)
        oy = rl.GetRandomValue(-7, 7)
    }

    // Dedicated 640x640 close-up asset; never reuses or enlarges the gameplay monster.
    source := rl.Rectangle{x=0, y=0, width=640, height=640}
    dest := rl.Rectangle{x=f32(230 + ox), y=f32(-5 + oy), width=640, height=640}
    rl.DrawTexturePro(game.resources.monster_jumpscare_texture, source, dest, rl.Vector2{0, 0}, 0, rl.WHITE)

    if !game.reduced_fx {
        for y: i32 = 70; y < 575; y += 52 {
            jitter := rl.GetRandomValue(-18, 18)
            rl.DrawRectangle(60 + jitter, y, 980, 3, rl.Color{110, 12, 18, 65})
        }
    }
    rl.DrawRectangle(0, 565, 1100, 75, rl.Color{0, 0, 0, 210})
    rl.DrawText("SUBJECT C-17", 455 + ox, 587 + oy, 24, rl.Color{145, 18, 24, 255})

    // Brief cut/fade to black before life resolution; no strobing.
    if game.jumpscare_timer > game.tuning.jumpscare_duration - 0.22 {
        rl.DrawRectangle(0, 0, 1100, 640, rl.Color{0, 0, 0, 220})
    }
}

// Compose the playing scene and overlays using the current runtime state.
render_playing :: proc(game: ^Game) {
    // Screen clearing and the external HUD band are handled by render_game().
    draw_room_background(game)
    draw_incident_traces(game)
    draw_level_entities(game)
    annex_traces(game)
    draw_field_contact(game)
    draw_field_memory(game)
    draw_room_landmark(game)
    draw_blackout(game)
    draw_field_route(game)
    if !game.player_hidden && game.player_index>=0 {draw_player_texture(game,game.entities[game.player_index].position)}

    if game.debug_collision {
        draw_collision_debug(game)
    }

    if game.enemy.active {
        draw_stalker_sprite(game)
    }

    draw_atmosphere(game)
    draw_detection(game)
    draw_link_world(game)

    if game.scanner_pulse_timer > 0 && game.player_index >= 0 {
        p := game.entities[game.player_index].position
        color := scanner_color(game.scanner_mode)
        wave:=1-game.scanner_pulse_timer/game.tuning.scanner_pulse_seconds
        rl.DrawCircleLines(i32(p.x+16),i32(p.y+20),max(5,wave*game.tuning.scanner_range),color)
        if scan:=find_nearest_scanner_prompt_target(game);scan>=0 {draw_target_brackets(&game.entities[scan],color)}
    }

}

draw_playing_interface :: proc(game: ^Game) {
    if game.casework.page!=.NONE {draw_desk(game);return}
    if game.player_hidden && !modal_active(game) {draw_locker_view(game);return}
    if link_evasion(game) && !modal_active(game) {draw_link_hud(game);return}
    draw_interaction_prompt(game)
    if game.exit_run.live && !modal_active(game) {
        panel_type(game,"WASD / ARROWS    Run          E    Door or visitor call box          M    Map          ESC    Pause",24,613,16,PAPER)
        if game.enemy.cross_room_pending {panel_type(game,"Footsteps behind the door",805,613,16,AMBER)}
        else {panel_type(game,"Voss can hear the handset",805,613,16,AMBER)}
        return
    }
    draw_hud(game)
    draw_pocket_note(game)
    draw_bearing_badge(game)
    draw_dispatch_receipt(game)
    draw_settings_feedback(game)
    draw_receiver_echo(game)
    draw_hint_notification(game)

    if game.message_timer > 0 && !modal_active(game) {
        // Keep the officer and the approach to an interactable in view.
        gl.PushMatrix()
        if game.player_index>=0 && game.entities[game.player_index].position.y>350 {
            gl.Translatef(0,-310,0)
        }
        draw_message(game)
        gl.PopMatrix()
    }
    if game.inventory_open {
        draw_inventory_overlay(game)
    }
    if game.objectives_open {
        draw_field_journal(game)
    }
    if game.search_open {
        draw_search_overlay(game)
    }
    if game.item_use_open {
        draw_item_use_overlay(game)
    }

    if game.enemy.active && game.enemy.state == .CHASE && !game.inventory_open && !game.objectives_open && !game.search_open && !game.item_use_open {
        danger:=rl.Color{150,0,0,170}
        if game.reduced_fx {danger={173,83,58,165}}
        rl.DrawRectangleLinesEx(rl.Rectangle{x=4, y=81, width=1092, height=555}, 4, danger)
        // The lower pursuit strip already shows the direction. Keep the north door clear.
    }
}

draw_collision_debug :: proc(game: ^Game) {
    if game.player_index < 0 { return }
    player := &game.entities[game.player_index]
    pr := player_world_rect(player)
    rl.DrawRectangleLinesEx(pr, 2, rl.GREEN)

    for i := 0; i < game.entity_count; i += 1 {
        entity := &game.entities[i]
        if !entity.active || entity.kind == .PLAYER { continue }
        if entity_solid_for_player(game, entity) {
            rl.DrawRectangleLinesEx(entity_rect(entity), 1, rl.Color{180, 45, 45, 180})
        }
    }

    if game.interaction_target_index >= 0 && game.interaction_target_index < game.entity_count {
        target := &game.entities[game.interaction_target_index]
        tr := entity_rect(target)
        rl.DrawRectangleLinesEx(tr, 2, rl.GOLD)
        from := player_interaction_point(game)
        to := closest_point_on_rect(from, tr)
        rl.DrawLineV(from, to, rl.GOLD)
    }
    rl.DrawText("F8 DEBUG: GREEN=PLAYER FOOTBOX  RED=SOLID  GOLD=INTERACTION", 250, 82, 10, rl.YELLOW)
}

scanner_color :: proc(mode: Scanner_Mode) -> rl.Color {
    switch mode {
    case .RED: return rl.RED
    case .BLUE: return rl.SKYBLUE
    case .YELLOW: return rl.GOLD
    }
    return rl.RED
}

draw_hud :: proc(game: ^Game) {
    rl.DrawText("WASD / ARROWS  MOVE     E  INTERACT     Q  TARGET     I  LOG     TAB  ITEMS     M  MAP     N  NOTES / LEAD     ESC  PAUSE", 22, 615, 12, rl.LIGHTGRAY)
    if game.player_hidden { rl.DrawText("HIDDEN", 930, 615, 14, rl.SKYBLUE) }
    if game.show_balance {
        draw_balance_status(game)
        draw_ai_state(game)
    }
}

// Display active tuning diagnostics when enabled; use F6 during normal gameplay.
draw_balance_status :: proc(game: ^Game) {
    // Compact CP5 demo status in the top status bar. It exposes loaded external
    // tuning data without changing gameplay.
    profile := tuning_profile_name(game.tuning.profile_id)
    stage := balance_stage_name(balance_stage_for_room(game.room))

    rl.DrawRectangle(300, 88, 278, 52, rl.Color{8, 8, 9, 220})
    rl.DrawRectangleLines(300, 88, 278, 52, rl.Color{72, 67, 57, 255})
    rl.DrawText("CP5 BALANCE", 312, 96, 10, rl.GOLD)
    rl.DrawText(profile, 402, 96, 10, rl.RAYWHITE)
    rl.DrawText(stage, 462, 96, 10, rl.LIGHTGRAY)
    rl.DrawText("F5 RELOAD  |  F9 CSV", 312, 119, 9, rl.DARKGRAY)
}

draw_lives :: proc(game: ^Game) {
    rl.DrawText("LIVES", 805, 12, 13, rl.GRAY)
    for i := 0; i < 3; i += 1 {
        x := i32(858 + i*30)
        active := i < game.lives
        color := rl.Color{55, 30, 34, 255}
        if active { color = rl.Color{165, 24, 34, 255} }
        rl.DrawCircle(x, 27, 9, color)
        rl.DrawRectangle(x - 5, 27, 10, 10, color)
        if active { rl.DrawLine(x - 3, 20, x + 3, 33, rl.Color{230, 90, 95, 180}) }
    }
}

draw_ai_state :: proc(game: ^Game) {
    if !room_allows_monster(game.room) { return }
    rl.DrawText("STALKER", 965, 92, 12, rl.DARKGRAY)
    switch game.enemy.state {
    case .DORMANT:    rl.DrawText("DORMANT", 958, 111, 12, rl.GRAY)
    case .PATROL:      rl.DrawText("PATROL", 968, 111, 12, rl.GOLD)
    case .SUSPICIOUS:  rl.DrawText("SUSPICIOUS", 940, 111, 12, rl.ORANGE)
    case .INVESTIGATE: rl.DrawText("INVESTIGATE", 936, 111, 12, rl.GOLD)
    case .ALERT:       rl.DrawText("ALERT", 973, 111, 12, rl.ORANGE)
    case .CHASE:      rl.DrawText("CHASE", 973, 111, 12, rl.RED)
    case .SEARCH:     rl.DrawText("SEARCH", 966, 111, 12, rl.ORANGE)
    case .DISENGAGE:  rl.DrawText("LEAVING", 957, 111, 12, rl.GRAY)
    }
}

draw_scanner_hud :: proc(game: ^Game) {
    rl.DrawText("SCANNER", 18, 574, 13, rl.SKYBLUE)
    draw_scanner_box(88, 571, "1 RED", .RED, game.scanner_mode == .RED)
    draw_scanner_box(166, 571, "2 BLUE", .BLUE, game.scanner_mode == .BLUE)
    draw_scanner_box(254, 571, "3 YELLOW", .YELLOW, game.scanner_mode == .YELLOW)
    if game.scanner_select_feedback > 0 {
        color := scanner_color(game.scanner_mode)
        rl.DrawText(scanner_mode_name(game.scanner_mode), 342, 574, 12, color)
        rl.DrawText("SELECTED", 342, 589, 9, rl.LIGHTGRAY)
    }

    if game.room == .SECURITY {
        rl.DrawText("SEQUENCE", 410, 574, 12, rl.GRAY)
        for i := 0; i < 4; i += 1 {
            color := rl.DARKGRAY
            if i < game.security_sequence_step { color = rl.GREEN }
            rl.DrawCircle(i32(485 + i*18), 581, 6, color)
        }
    }

    signals := 0
    if game.security_unlocked { signals += 1 }
    if game.lab_alignment_solved { signals += 1 }
    if game.maintenance_online { signals += 1 }
    rl.DrawText("FACILITY SIGNALS", 620, 574, 12, rl.GRAY)
    for i := 0; i < 3; i += 1 {
        color := rl.DARKGRAY
        if i < signals { color = rl.SKYBLUE }
        rl.DrawRectangle(i32(750 + i*20), 575, 14, 12, color)
    }
}

draw_scanner_box :: proc(x, y: i32, text: cstring, mode: Scanner_Mode, selected: bool) {
    color := scanner_color(mode)
    border := rl.DARKGRAY
    if selected { border = color }
    rl.DrawRectangleLines(x, y, 72, 21, border)
    rl.DrawText(text, x + 6, y + 5, 11, color)
}

draw_target_brackets :: proc(entity: ^Entity, ink: rl.Color) {
    r := entity_rect(entity)
    for side: i32 = 0; side < 2; side += 1 {
        for end: i32 = 0; end < 2; end += 1 {
            x := i32(r.x) - 3 + side*(i32(r.width)+6)
            y := i32(r.y) - 3 + end*(i32(r.height)+6)
            rl.DrawLine(x, y, x+(1-2*side)*8, y, ink)
            rl.DrawLine(x, y, x, y+(1-2*end)*8, ink)
        }
    }
}

draw_prompt_with_cycle :: proc(game: ^Game, text: cstring) {
    draw_target_brackets(&game.entities[game.interaction_target_index], rl.GOLD)
    draw_prompt(text, game.interaction_candidate_count > 1)
}

find_nearest_scanner_prompt_target :: proc(game: ^Game) -> int {
    best := -1
    best_d2: f32 = 99999999
    for i := 0; i < game.entity_count; i += 1 {
        entity := &game.entities[i]
        if !entity.active || !scanner_near_entity(game, entity) { continue }
        valid := false
        #partial switch entity.kind {
        case .SCANNER_BENCH, .ARCHIVE_HIDDEN_CLUE, .DETENTION_CONSOLE:
            valid = true
        case .MAINT_PANEL:
            valid = game.maintenance_panel_open
        case .FINAL_TERMINAL:
            valid = !game.final_decrypted
        case:
        }
        if !valid { continue }
        d2 := interaction_distance_sq(game, entity)
        if d2 < best_d2 {
            best_d2 = d2
            best = i
        }
    }
    return best
}

// Show the relevant action for the selected nearby object.
draw_interaction_prompt :: proc(game: ^Game) {
    if game.player_index < 0 || game.inventory_open || game.objectives_open || game.search_open || game.item_use_open { return }

    index := game.interaction_target_index
    // A nearby document may own E while a different object still responds to F.
    if index >= 0 && game.room == .ARCHIVE && !game.archive_code_known {
        scan := find_nearest_scanner_prompt_target(game)
        if scan >= 0 {
            draw_target_brackets(&game.entities[scan], rl.SKYBLUE)
            rl.DrawText("2 BLUE THEN F  SCAN SHELF", 830, 633, 10, rl.SKYBLUE)
        }
    }
    if index >= 0 && index < game.entity_count {
        entity := &game.entities[index]
        if entity.active && near_entity(game, entity) {
            #partial switch entity.kind {
            case .DETENTION_CONSOLE:
                prompt:cstring="E  READ LOCK PLATE    /    3 YELLOW THEN F"
                if game.detention_locks_bypassed {prompt="BUS RELEASED   /   E  READ LOCK PLATE"}
                else if !game.archive_code_known {prompt="E  READ LOCK PLATE   /   NEED ARCHIVE CODE"}
                else if !game.security_keycard {prompt="E  READ LOCK PLATE   /   NEED SECURITY CARD"}
                draw_prompt_with_cycle(game,prompt);return
            case .SCANNER_BENCH:draw_prompt_with_cycle(game,bench_instruction(game));return
            case .PERSON_SITE:
                if game.room==.LABORATORY && person_ready(game,.EVAN) && !game.stations.reconstructed {
                    draw_prompt_with_cycle(game,"2 + F  READ WRIST TAPE    /    E  INSPECT COT");return
                }
                f:=PEOPLE[person_for_room(game.room)]
                draw_prompt_with_cycle(game,rl.TextFormat("E  INVESTIGATE  /  %s",f.site));return
            case .TERMINAL:
                if game.case_transmitted {draw_prompt_with_cycle(game,"E  MEET LEAH / CONTACT DISPATCH")}else{draw_prompt_with_cycle(game,"E  ACCESS VISITOR TERMINAL")};return
            case .CEMETERY_DOOR:
                if !game.cemetery_door_open { draw_prompt_with_cycle(game, "E  USE CEMETERY DOOR"); return }
            case .GRAVE_CLUE:
                if game.hidden_stair_found { draw_prompt_with_cycle(game, "E  DESCEND HIDDEN STAIRWAY") } else { draw_prompt_with_cycle(game, rl.TextFormat("E  INSPECT GRAVESTONE  /  %d OF 3",i32(game.grave_dialogue_step))) }
                return
            case .DOOR_TRIGGER:
                if is_archive_reader(game,entity) && !hatch_unlocked(game) {
                    prompt:cstring="E  INSPECT  /  M-04 SERVICE HATCH"
                    if inventory_has(game,.RELAY_BADGE) {prompt="E  PRESENT BADGE  /  M-04 READER"}
                    if game.hatch.badge_read {prompt="E  RESUME  /  CARRIER AUTHENTICATION"}
                    draw_prompt_with_cycle(game,prompt)
                    return
                }
                action: cstring = "LOCKED"
                if can_enter_room(game, entity.target_room) { action = "ENTER" }
                else if entity_requires_item_selection(game, entity) {
                    action="EXAMINE LOCK"
                    if entity.target_room==.SECURITY {action="SELECT EMPLOYEE BADGE"}
                    if entity.target_room==.ARCHIVE {action="SELECT BRASS ARCHIVE KEY"}
                }
                draw_prompt_with_cycle(game, rl.TextFormat("E  %s  /  %s", action, room_name(entity.target_room)))
                return
            case .FUSE_ITEM:
                if !game.reception_fuse_collected { draw_prompt_with_cycle(game, "E  TAKE 20A CERAMIC FUSE"); return }
            case .POWER_PANEL:
                if game.reception_power { draw_prompt_with_cycle(game, "E  INSPECT POWER PANEL") } else { draw_prompt_with_cycle(game, "E  SELECT 20A CERAMIC FUSE") }
                return
            case .SECURITY_CLUE: draw_prompt_with_cycle(game, "E  READ SECURITY NOTE"); return
            case .SECURITY_CONSOLE:
                if game.security_sequence_step==4 && !game.security_keycard {draw_prompt_with_cycle(game,"E  DEPLOY THE SECURITY ROVER");return}
                text:cstring="1-3 SELECT   /   E SUBMIT   /   N NOTES"
                if !game.security_unlocked && game.security_sequence_step>=4 {text="E  DEPLOY SECURITY ROVER"}
                draw_prompt_with_cycle(game,text);return
            case .ARCHIVE_RECORDS: draw_prompt_with_cycle(game, "E  INSPECT INTAKE RECORDS"); return
            case .LAB_AUDIO_LOG: draw_prompt_with_cycle(game, "E  PLAY RECORDING"); return
            case .LAB_RECEIVER_A, .LAB_RECEIVER_B, .LAB_RECEIVER_C:
                letter: cstring = "A"
                if entity.kind == .LAB_RECEIVER_B { letter = "B" }
                if entity.kind == .LAB_RECEIVER_C { letter = "C" }
                if game.lab_audio_log {
                    band:cstring="2 BLUE"
                    if entity.kind==.LAB_RECEIVER_B {band="1 RED"}
                    if entity.kind==.LAB_RECEIVER_C {band="3 YELLOW"}
                    draw_prompt_with_cycle(game,rl.TextFormat("RECEIVER %s   /   %s THEN E",letter,band))
                    return
                }
                draw_prompt_with_cycle(game, rl.TextFormat("E  TUNE RECEIVER %s  /  %s", letter, scanner_mode_label(game.scanner_mode)))
                return
            case .CELL_KEY_ITEM: draw_prompt_with_cycle(game, "E  INSPECT CELL KEY"); return
            case .MISSING_EFFECTS: draw_prompt_with_cycle(game, "E  INSPECT CELL 04 BELONGINGS"); return
            case .SCREWDRIVER_ITEM:
                if !game.has_screwdriver { draw_prompt_with_cycle(game, "E  TAKE SCREWDRIVER"); return }
            case .MAINT_PANEL:
                if game.maintenance_panel_open && !game.maintenance_online {draw_prompt_with_cycle(game,"1 RED THEN F  CALL R3    /    E  CHECK PANEL")}
                else if game.maintenance_panel_open { draw_prompt_with_cycle(game, "E  INSPECT OPEN RELAY PANEL") } else { draw_prompt_with_cycle(game, "E  SELECT FLATHEAD SCREWDRIVER") }
                return
            case .NOISE_PIPE: draw_prompt_with_cycle(game, "E  STRIKE STEAM PIPE (DISTRACTION)"); return
            case .PROCESSING_CONSOLE:
                if game.processing_bridge_extended {draw_prompt_with_cycle(game,"BRIDGE EXTENDED")}
                else if note_known(game,.BRIDGE) {
                    if game.processing_console_step==0 {draw_prompt_with_cycle(game,"2 BLUE THEN E   /   VENT LINE")}
                    else {draw_prompt_with_cycle(game,"3 YELLOW THEN E   /   EXTEND BRIDGE")}
                } else {draw_prompt_with_cycle(game,"1-3 SELECT   /   E SUBMIT TO BRIDGE   /   N NOTES")}
                return
            case .PROCESSING_EVIDENCE: draw_prompt_with_cycle(game, "E  RECOVER SEALED INCIDENT REPORT"); return
            case .CONTAINMENT_NODE_A, .CONTAINMENT_NODE_B, .CONTAINMENT_NODE_C:
                _,done,id,key:=node_info(game,entity.kind)
                if done {draw_prompt_with_cycle(game,rl.TextFormat("NODE %s LINKED   /   %d OF 3",id,node_count(game)))}
                else if note_known(game,.NODES) || game.dispatch.mode==.ASSISTED {
                    draw_prompt_with_cycle(game,rl.TextFormat("NODE %s   /   %s THEN F OR E",id,key))
                } else {draw_prompt_with_cycle(game,rl.TextFormat("NODE %s   /   1-3 SELECT   F OR E LINK   /   CHECK TANK GLASS",id))}
                return
            case .EXPERIMENT_LOG: draw_prompt_with_cycle(game, "E  INSPECT C-17 ARCHIVE"); return
            case .FINAL_TERMINAL:
                if game.final_decrypted && game.link.broken<len(LINK_CALLS) {draw_prompt_with_cycle(game,"E  CONFRONT C-17 AT THE MIRROR");return}
                if game.case_transmitted {draw_prompt_with_cycle(game,"E  CHECK DISPATCH RECEIPT");return}
                if game.final_decrypted { draw_prompt_with_cycle(game, "E  TRANSMIT / RELEASE SURFACE SHUTTER") } else { draw_prompt_with_cycle(game, "E  INSPECT MIRROR   /   2 BLUE THEN F TO DECRYPT") }
                return
            case .OPTIONAL_NOTE: draw_prompt_with_cycle(game, "E  READ DOCUMENT"); return
            case .OPTIONAL_PHOTO: draw_prompt_with_cycle(game, "E  INSPECT PHOTOGRAPH"); return
            case .SEARCHABLE_CONTAINER: draw_prompt_with_cycle(game, rl.TextFormat("E  SEARCH %s", container_name(entity.container_id))); return
            case .INSPECTABLE_PROP:
                if game.room==.CONTAINMENT && game.containment_solved && game.has_experiment_log {
                    draw_prompt_with_cycle(game,rl.TextFormat("OPTIONAL / %s",prop_prompt(entity.prop_id)));return
                }
                draw_prompt_with_cycle(game, prop_prompt(entity.prop_id)); return
            case .HIDE_SPOT:
                if game.player_hidden { draw_prompt_with_cycle(game, "E  LEAVE HIDING PLACE") } else { draw_prompt_with_cycle(game, "E  HIDE") }
                return
            case:
            }
        }
    }

    if game.exit_run.live {return}
    // Scanner-only interactions use the same edge-distance test, but never steal E input.
    scan_index := find_nearest_scanner_prompt_target(game)
    if scan_index >= 0 {
        entity := &game.entities[scan_index]
        draw_target_brackets(entity, rl.SKYBLUE)
        #partial switch entity.kind {
        case .SCANNER_BENCH:draw_prompt(bench_instruction(game))
        case .ARCHIVE_HIDDEN_CLUE: draw_prompt("2 BLUE THEN F  SCAN COATING")
        case .DETENTION_CONSOLE:   draw_prompt("3 YELLOW THEN F  SCAN CELL-LOCK BUS")
        case .MAINT_PANEL:         draw_prompt("1 RED THEN F  CALL R3")
        case .FINAL_TERMINAL:      draw_prompt("2 BLUE THEN F  DECRYPT MIRROR")
        case:
        }
    }
}

draw_prompt :: proc(text: cstring, cycle := false) {
    rl.DrawRectangle(322, 568, 758, 41, rl.Color{16, 20, 22, 250})
    rl.DrawRectangle(322, 568, 3, 41, rl.GOLD)
    width: i32 = 724
    if cycle {
        width -= 142
        rl.DrawText("Q  NEXT TARGET", 944, 582, 12, rl.BEIGE)
    }
    draw_text_wrapped(text, 337, 580, width, 14, 15, rl.RAYWHITE, 2)
}

draw_external_hud :: proc(game: ^Game) {
    rl.DrawRectangle(0, 0, WINDOW_WIDTH, HUD_BAND_HEIGHT, rl.Color{19, 23, 25, 255})
    rl.DrawRectangle(0, 93, WINDOW_WIDTH, 3, rl.Color{129, 104, 63, 255})
    if game.exit_run.live {draw_escape_clock(game);return}
    if link_evasion(game) {draw_encounter_header(game);return}
    draw_dispatch_header(game)
    if game.room == .ENTRANCE {
        status: cstring = "1   RED  /  OFF"
        if game.red_signal_on { status = "1   RED  /  ON" }
        rl.DrawText(status, 472, 15, 13, rl.BEIGE)
    } else {
        draw_compact_scanner_box(472, 8, "1 R", .RED, game.scanner_mode == .RED)
        draw_compact_scanner_box(519, 8, "2 B", .BLUE, game.scanner_mode == .BLUE)
        draw_compact_scanner_box(566, 8, "3 Y", .YELLOW, game.scanner_mode == .YELLOW)
        rl.DrawText(rl.TextFormat("F   %s",scanner_mode_label(game.scanner_mode)),472,39,11,rl.SKYBLUE)
        if game.room == .SECURITY {
            rl.DrawText("SEQUENCE", 472, 63, 10, rl.LIGHTGRAY)
            for i in 0..<4 {
                c := rl.DARKGRAY
                if i < game.security_sequence_step { c = rl.GREEN }
                rl.DrawCircle(i32(550+i*13), 68, 4, c)
            }
        } else {
            rl.DrawText("FACILITY LINKS", 472, 63, 10, rl.LIGHTGRAY)
            links := [3]bool{game.security_unlocked, game.lab_alignment_solved, game.maintenance_online}
            for online, i in links {
                c := rl.DARKGRAY
                if online { c = rl.SKYBLUE }
                rl.DrawRectangle(i32(568+i*12), 64, 8, 7, c)
            }
        }
    }
    rl.DrawText("LIVES", 632, 12, 11, rl.LIGHTGRAY)
    for i in 0..<3 {
        c := rl.DARKGRAY
        if i < game.lives { c = rl.RED }
        rl.DrawCircle(i32(684+15*i), 18, 5, c)
    }
    draw_equipped_item_hud(game)
    hint: cstring = "N  NOTES / LEAD"
    if !game.hints_enabled {hint="N NOTES / K OFF"}
    rl.DrawText(hint, 755, 12, 10, rl.BEIGE)
    draw_minimap(game)
}

draw_compact_scanner_box :: proc(x, y: i32, text: cstring, mode: Scanner_Mode, selected: bool) {
    c := rl.GRAY
    if selected { c = scanner_color(mode) }
    rl.DrawRectangleLines(x, y, 42, 22, c)
    rl.DrawText(text, x+7, y+5, 12, c)
}

minimap_structure_color :: proc(kind: Entity_Kind) -> rl.Color {
    #partial switch kind {
    case .WALL:
        return rl.Color{97, 88, 71, 255}
    case .BLOCKER, .HIDE_SPOT:
        return rl.Color{61, 58, 52, 255}
    case .DOOR_TRIGGER, .CEMETERY_DOOR, .SIGNAL_BARRIER, .LASER_BARRIER, .PROCESSING_BRIDGE_LOCK:
        return rl.Color{132, 91, 58, 255}
    case:
        return rl.Color{0, 0, 0, 0}
    }
}

minimap_draws_structure :: proc(kind: Entity_Kind) -> bool {
    #partial switch kind {
    case .WALL, .BLOCKER, .HIDE_SPOT, .DOOR_TRIGGER, .CEMETERY_DOOR, .SIGNAL_BARRIER, .LASER_BARRIER, .PROCESSING_BRIDGE_LOCK:
        return true
    case:
        return false
    }
}

// Render the current room structure and player context.
draw_minimap :: proc(game: ^Game) {
    panel_x: i32 = 854
    rl.DrawText("ROOM MAP", panel_x, 9, 11, rl.BEIGE)
    scale_x := f32(80)/SCREEN_HEIGHT
    scale_y := scale_x
    map_x := panel_x + 75
    map_y: i32 = 5
    rl.DrawRectangle(map_x, map_y, i32(SCREEN_WIDTH*scale_x), 80, rl.Color{12,16,18,255})

    for i := 0; i < game.entity_count; i += 1 {
        entity := &game.entities[i]
        if !entity.active || !minimap_draws_structure(entity.kind) { continue }

        mx := map_x + i32(entity.position[0] * scale_x)
        my := map_y + i32(entity.position[1] * scale_y)
        mw := i32(entity.size[0] * scale_x)
        mh := i32(entity.size[1] * scale_y)
        if mw < 1 { mw = 1 }
        if mh < 1 { mh = 1 }
        rl.DrawRectangle(mx, my, mw, mh, minimap_structure_color(entity.kind))
    }

    if game.dispatch.route.valid && marker_visible(game) && !modal_active(game) && !game.player_hidden {
        target:=rect_center(entity_rect(&game.entities[game.dispatch.route.target]))
        route_diamond({f32(map_x)+target.x*scale_x,f32(map_y)+target.y*scale_y},4,ROUTE_BLUE)
        rl.DrawText("LEAD",panel_x+11,71,10,ROUTE_BLUE)
        route_diamond({f32(panel_x+4),75},3,ROUTE_BLUE)
    }
    if game.player_index >= 0 {
        player := &game.entities[game.player_index]
        px := map_x + i32((player.position[0] + player.size[0] * 0.5) * scale_x)
        py := map_y + i32((player.position[1] + player.size[1] * 0.5) * scale_y)
        rl.DrawCircle(px, py, 3, rl.Color{205, 211, 198, 255})
        rl.DrawCircleLines(px, py, 4, rl.Color{95, 130, 125, 255})
    }

    for i in 0..<ROOM_COUNT {
        c := rl.DARKGRAY
        if game.explored_rooms[i] { c = rl.BEIGE }
        if int(game.room) == i { c = rl.GOLD }
        rl.DrawRectangle(panel_x+i32(i%6)*10, 42+i32(i/6)*10, 7, 5, c)
    }
}

draw_message :: proc(game: ^Game) {
    rl.DrawRectangle(175, 438, 750, 112, rl.Color{0, 0, 0, 232})
    rl.DrawRectangleLines(175, 438, 750, 112, rl.GRAY)

    if game.message_kind >= 6 && game.message_kind <= 8 {
        rl.DrawTextureEx(game.resources.player_portrait, rl.Vector2{188, 441}, 0, 0.82, rl.WHITE)
    }

    x: i32 = 210
    if game.message_kind >= 6 && game.message_kind <= 8 { x = 300 }

    switch game.message_kind {
    case 1: rl.DrawText("YOU OBTAINED: CEMETERY KEY", x, 476, 22, rl.GOLD)
    case 2: rl.DrawText("The cemetery door unlocks.", x, 476, 21, rl.LIGHTGRAY)
    case 3: rl.DrawText("The RED frequency shifts the surface barrier.", x, 476, 19, rl.RED)
    case 4: rl.DrawText("The visitor terminal has nothing else.", x, 476, 19, rl.GRAY)
    case 5: rl.DrawText("Locked. The terminal key should fit this door.", x, 476, 18, rl.LIGHTGRAY)
    case 6: panel_type(game,"OFFICER  /  ST. MERCY",x,452,15,AMBER);panel_type(game,"Fresh mud under the cross. Someone moved this tonight.",x,483,20,PAPER)
    case 7: panel_type(game,"OFFICER  /  ST. MERCY",x,452,15,AMBER);panel_type(game,"A cold draft. There is a stair under this stone.",x,483,20,PAPER)
    case 8:
        rl.DrawText("There's a hidden stairway here...", x, 458, 20, rl.RAYWHITE)
        rl.DrawText("Better take a look.", x, 493, 20, rl.RAYWHITE)
    case 20: rl.DrawText("OBTAINED: 20A CERAMIC FUSE", x, 476, 21, rl.GOLD)
    case 21:
        rl.DrawText("Partial power restored.", x, 462, 21, rl.GREEN)
        rl.DrawText("Security control is receiving power again.", x, 497, 17, rl.LIGHTGRAY)
    case 22: rl.DrawText("The power panel is missing a 20A fuse.", x, 476, 19, rl.LIGHTGRAY)
    case 23:
        rl.DrawText("SHIFT NOTE: 'Stabilize RED. Route BLUE.", x, 458, 18, rl.BEIGE)
        rl.DrawText("Confirm YELLOW. Seal on BLUE.'", x, 492, 18, rl.BEIGE)
    case 24:
        if game.security_sequence_step == 1 { rl.DrawText("SIGNAL ACCEPTED — 1/4 frequencies confirmed.", x, 476, 18, rl.SKYBLUE) }
        else if game.security_sequence_step == 2 { rl.DrawText("SIGNAL ACCEPTED — 2/4 frequencies confirmed.", x, 476, 18, rl.SKYBLUE) }
        else if game.security_sequence_step == 3 { rl.DrawText("SIGNAL ACCEPTED — 3/4 frequencies confirmed.", x, 476, 18, rl.SKYBLUE) }
        else { rl.DrawText("Frequency accepted. Continue the sequence.", x, 476, 18, rl.SKYBLUE) }
    case 25:
        rl.DrawText("FREQUENCY MISMATCH — ROUTER RESET TO 0/4.", x, 462, 18, rl.RED)
        rl.DrawText("Read the handover card in the Security officer desk. The alarm echoed down the corridor...", x, 495, 16, rl.GRAY)
    case 26:
        rl.DrawText("SECURITY FREQUENCY LOCK DISABLED.", x, 458, 19, rl.GREEN)
        rl.DrawText("Laser grid shutting down. Security keycard ejected; lab route open.", x, 493, 15, rl.SKYBLUE)
    case 27:
        rl.DrawText("EVIDENCE: MISSING-PERSON INTAKE RECORDS", x, 458, 19, rl.GOLD)
        rl.DrawText("Lena Park, Mateo Ruiz, Evan Cole, Leah Morrison.", x, 493, 17, rl.LIGHTGRAY)
    case 28:
        rl.DrawText("BLUE TRACE FOUND: 7 - 3 - 1", x, 458, 21, rl.SKYBLUE)
        rl.DrawText("Someone tried to chemically erase this access code.", x, 493, 17, rl.LIGHTGRAY)
    case 29: rl.DrawText("The coating reacts, but not to this frequency.", x, 476, 18, rl.LIGHTGRAY)
    case 30:
        rl.DrawText("AUDIO LOG: 'Receiver order: BLUE, RED, YELLOW.'", x, 458, 18, rl.SKYBLUE)
        rl.DrawText("A second voice whispers: 'Don't let C-17 hear it.'", x, 493, 17, rl.GRAY)
    case 31: rl.DrawText("Receiver calibrated.", x, 476, 20, rl.GREEN)
    case 32: rl.DrawText("Frequency mismatch. The receiver rejects the signal.", x, 476, 18, rl.RED)
    case 33:
        rl.DrawText("LABORATORY ALIGNMENT COMPLETE.", x, 458, 20, rl.GREEN)
        rl.DrawText("A second facility transmitter comes online.", x, 493, 17, rl.SKYBLUE)
    case 34: rl.DrawText("YELLOW BYPASS ACCEPTED — CELL LOCK BUS OPEN.", x, 476, 18, rl.GREEN)
    case 35:
        rl.DrawText("BYPASS DENIED.", x, 458, 20, rl.RED)
        rl.DrawText("The bus expects the archive code and YELLOW carrier.", x, 493, 17, rl.LIGHTGRAY)
    case 36: rl.DrawText("OBTAINED: DETENTION CELL KEY", x, 476, 20, rl.GOLD)
    case 37:
        rl.DrawText("EVIDENCE: CELL 04 PERSONAL EFFECTS", x, 458, 19, rl.GOLD)
        rl.DrawText("A maintenance badge is clipped inside the bag.", x, 493, 17, rl.LIGHTGRAY)
    case 38: rl.DrawText("OBTAINED: FLATHEAD SCREWDRIVER", x, 476, 20, rl.GOLD)
    case 39: rl.DrawText("Relay Panel 3 is screwed shut.", x, 476, 19, rl.LIGHTGRAY)
    case 40:
        rl.DrawText("The panel is open.", x, 458, 20, rl.LIGHTGRAY)
        rl.DrawText("A RED resonance trace is pulsing across the relay.", x, 493, 17, rl.RED)
    case 41:
        rl.DrawText("RELAY 3 ONLINE.", x, 458, 21, rl.GREEN)
        rl.DrawText("Relay online. Investigate the three nodes in Containment.", x, 493, 17, rl.SKYBLUE)
    case 42: rl.DrawText(rl.TextFormat("NODE LINKED  /  %d OF 3",node_count(game)), x, 476, 19, rl.GREEN)
    case 43:
        rl.DrawText("WRONG FREQUENCY.", x, 458, 20, rl.RED)
        rl.DrawText("Progress saved. Check the tank glass for the three colours.", x, 493, 17, rl.GRAY)
    case 44:
        rl.DrawText("CONTAINMENT LOCK RELEASED.", x, 458, 20, rl.GREEN)
        rl.DrawText("All three linked. Read the C-17 log southeast of the tank.", x, 493, 17, rl.LIGHTGRAY)
    case 45:
        rl.DrawText("EVIDENCE: PROJECT RESONANCE / SUBJECT C-17", x, 458, 18, rl.GOLD)
        rl.DrawText("Former security officer Elias Voss. Neural resonance failure.", x, 493, 16, rl.LIGHTGRAY)
    case 46: rl.DrawText("The evidence mirror requires three critical case exhibits.", x, 476, 17, rl.LIGHTGRAY)
    case 47: rl.DrawText("Encryption carrier detected. BLUE frequency required.", x, 476, 18, rl.SKYBLUE)
    case 48:
        rl.DrawText("EVIDENCE MIRROR DECRYPTED.", x, 458, 20, rl.GREEN)
        rl.DrawText("Press E at the mirror to confront the carrier before transmitting.", x, 493, 17, rl.LIGHTGRAY)
    case 49:
        rl.DrawText("DOCUMENT: 'Do not transfer C-17 above ground.'", x, 458, 18, rl.BEIGE)
        rl.DrawText("Several signatures have been violently crossed out.", x, 493, 17, rl.GRAY)
    case 50:
        rl.DrawText("I made it back to a secure checkpoint.", x, 458, 19, rl.RAYWHITE)
        rl.DrawText("My evidence is still with me.", x, 493, 17, rl.SKYBLUE)
    case 51: rl.DrawText("No power. This access door is electronically sealed.", x, 476, 17, rl.LIGHTGRAY)
    case 52: rl.DrawText("Security authorization is required for this section.", x, 476, 17, rl.LIGHTGRAY)
    case 53:
        rl.DrawText("DETENTION ACCESS DENIED.", x, 458, 19, rl.RED)
        rl.DrawText("Security card, archive code and lab alignment are required.", x, 493, 16, rl.LIGHTGRAY)
    case 54: rl.DrawText("Maintenance access requires a department badge.", x, 476, 17, rl.LIGHTGRAY)
    case 55: rl.DrawText("Containment requires all three facility signals online.", x, 476, 17, rl.LIGHTGRAY)
    case 56: rl.DrawText("The final wing remains sealed by containment protocol.", x, 476, 17, rl.LIGHTGRAY)
    case 58: rl.DrawText("The hidden archive code is already recorded: 7-3-1.", x, 476, 17, rl.SKYBLUE)
    case 59: rl.DrawText("Relay 3 is already synchronized.", x, 476, 18, rl.GREEN)
    case 60: rl.DrawText("Scanner pulse: no unusual signature nearby.", x, 476, 18, rl.GRAY)
    case 61: rl.DrawText("Too close. It would see me enter the locker.", x, 476, 18, rl.RED)
    case 62:
        if game.player_hidden { rl.DrawText("I hold my breath inside the locker.", x, 476, 18, rl.SKYBLUE) }
        else { rl.DrawText("I step out of the hiding place.", x, 476, 18, rl.LIGHTGRAY) }
    case 63: rl.DrawText("Reception power is already stable.", x, 476, 18, rl.GREEN)
    case 64: rl.DrawText("I already photographed and bagged these intake records.", x, 476, 17, rl.GRAY)
    case 65: rl.DrawText("The item is still behind the electronic cell lock.", x, 476, 18, rl.RED)
    case 66: rl.DrawText("The bag is inside Cell 04. I need the physical cell key.", x, 476, 17, rl.LIGHTGRAY)
    case 67: rl.DrawText("Cell 04 has been searched thoroughly.", x, 476, 18, rl.GRAY)
    case 68: rl.DrawText("The relay panel is open. The scanner can reach the bus now.", x, 476, 17, rl.SKYBLUE)
    case 69:
        rl.DrawText("I strike the steam pipe.", x, 458, 19, rl.LIGHTGRAY)
        rl.DrawText("The metallic crash carries into the corridor.", x, 493, 17, rl.GRAY)
    case 70: rl.DrawText("The C-17 archive drawer is still magnetically locked.", x, 476, 17, rl.RED)
    case 71: rl.DrawText("I already secured the C-17 experiment log.", x, 476, 17, rl.GRAY)
    case 72:
        rl.DrawText("OPTIONAL EVIDENCE: DAMAGED GROUP PHOTOGRAPH", x, 458, 17, rl.GOLD)
        rl.DrawText("The four missing people are standing at the cemetery gate.", x, 493, 16, rl.LIGHTGRAY)
    case 73: rl.DrawText("The photograph is already in my evidence bag.", x, 476, 17, rl.GRAY)
    case 74:
        rl.DrawText("RECEPTION MEMO: Annex built under St. Mercy Cemetery", x, 458, 16, rl.BEIGE)
        rl.DrawText("for RF isolation; old service tunnels conceal the access route.", x, 493, 15, rl.GRAY)
    case 75:
        rl.DrawText("ARCHIVE ADDENDUM: Park, Ruiz, Cole and Morrison", x, 458, 17, rl.BEIGE)
        rl.DrawText("were detained. Margin: east shelf coating responds to BLUE.", x, 493, 16, rl.GRAY)
    case 76:
        rl.DrawText("LAB NOTE: Voss received the prototype resonance matrix", x, 458, 16, rl.BEIGE)
        rl.DrawText("after the accident. C-17 still reacts to carrier noise.", x, 493, 16, rl.GRAY)
    case 77:
        rl.DrawText("DETENTION LOG: Morrison hid a maintenance radio", x, 458, 17, rl.BEIGE)
        rl.DrawText("before transfer to Observation. Badge confiscated separately.", x, 493, 15, rl.GRAY)
    case 78:
        rl.DrawText("MAINTENANCE CARD: Relay 3 requires RED carrier", x, 458, 17, rl.BEIGE)
        rl.DrawText("after the panel is physically opened.", x, 493, 17, rl.GRAY)
    case 79:
        rl.DrawText("STORAGE TAG: Four civilians entered through the cemetery", x, 458, 16, rl.BEIGE)
        rl.DrawText("together. Their cameras and phones were bagged as evidence.", x, 493, 15, rl.GRAY)
    case 80:
        rl.DrawText("VALE: 'If the police reach the mirror, purge everything.'", x, 458, 16, rl.BEIGE)
        rl.DrawText("The purge command was never completed.", x, 493, 17, rl.GRAY)
    case 81:
        rl.DrawText("That won't work here.", x, 458, 20, rl.RED)
        rl.DrawText("The item stays in my inventory.", x, 493, 17, rl.LIGHTGRAY)
    case 82:
        rl.DrawText("There we go. Looks like the power's back on.", x, 458, 19, rl.GREEN)
        rl.DrawText("The reception lighting bus is stabilizing.", x, 493, 17, rl.LIGHTGRAY)
    case 83:
        rl.DrawText("The employee badge still reads.", x, 458, 19, rl.GREEN)
        rl.DrawText("Security Control access unlocked.", x, 493, 17, rl.LIGHTGRAY)
    case 84:
        rl.DrawText("The brass key fits the Records Archive lock.", x, 458, 18, rl.GREEN)
        rl.DrawText("The key remains on my evidence ring.", x, 493, 17, rl.LIGHTGRAY)
    case 85:
        rl.DrawText("The security system is still active.", x, 458, 19, rl.LIGHTGRAY)
        draw_text_wrapped("That Frequency Router controls the lasers. I should search the officer's desk.", x, 493, 590, 15, 18, rl.BEIGE, 2)
    case 86:
        rl.DrawText("The router accepts RED, BLUE and YELLOW scanner signals.", x, 458, 16, rl.SKYBLUE)
        rl.DrawText("Select a colour with 1/2/3, then press E here to submit it.", x, 493, 15, rl.LIGHTGRAY)
    case 90:
        rl.DrawText("CP5 BALANCE PROFILE RELOADED.", x, 458, 18, rl.GREEN)
        rl.DrawText(tuning_profile_name(game.tuning.profile_id), x, 493, 18, rl.GOLD)
    case 91:
        rl.DrawText("CP5 TELEMETRY SNAPSHOT SAVED.", x, 458, 18, rl.SKYBLUE)
        rl.DrawText("See telemetry/latest_before.csv or latest_after.csv.", x, 493, 15, rl.LIGHTGRAY)
    case 92:
        rl.DrawText("PRESSURE VENT ACCEPTED — BLUE CHANNEL STABLE.", x, 458, 17, rl.SKYBLUE)
        draw_text_wrapped("Bridge drive remains offline. The manifest calls for YELLOW next.", x, 493, 590, 15, 18, rl.LIGHTGRAY, 2)
    case 93:
        rl.DrawText("SERVICE BRIDGE EXTENDED.", x, 458, 20, rl.GREEN)
        rl.DrawText("The evidence locker across the runoff is reachable.", x, 493, 16, rl.LIGHTGRAY)
    case 94:
        rl.DrawText("PROCESSING CARRIER REJECTED.", x, 458, 19, rl.RED)
        draw_text_wrapped("The current step is unchanged. Recheck the waste-processing manifest.", x, 493, 590, 15, 18, rl.LIGHTGRAY, 2)
    case 95:
        rl.DrawText("The service bridge is already locked in position.", x, 476, 17, rl.GREEN)
    case 96:
        rl.DrawText("EVIDENCE: RELAY 3 INCIDENT REPORT", x, 458, 18, rl.GOLD)
        draw_text_wrapped("Mateo Ruiz was forced onto Relay 3 and died trying to cut Resonance power.", x, 493, 590, 14, 17, rl.LIGHTGRAY, 2)
    case 97:
        rl.DrawText("The waste-processing hatch has no power.", x, 458, 18, rl.RED)
        rl.DrawText("Relay 3 must be restored before this optional section can open.", x, 493, 15, rl.LIGHTGRAY)
    case 999:
        draw_text_wrapped(game.custom_message_line1, x, 454, 590, 16, 19, rl.LIGHTGRAY, 2)
        draw_text_wrapped(game.custom_message_line2, x, 494, 590, 14, 17, rl.Color{171, 156, 126, 255}, 2)
    }
}
