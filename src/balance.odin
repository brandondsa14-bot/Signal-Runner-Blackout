// balance.odin — Difficulty and pacing: translates the active JSON tuning profile into room-specific enemy speed, sensing, reaction and pursuit durations. Story, Field and Night add their own modifiers.

package main

Balance_Stage :: enum {
    INTRODUCTION,
    INVESTIGATION,
    RISING_DANGER,
    PEAK_TENSION,
    RESOLUTION,
}

balance_stage_for_room :: proc(room: Room_ID) -> Balance_Stage {
    switch room {
    case .ENTRANCE, .RECEPTION:
        return .INTRODUCTION
    case .SECURITY, .ARCHIVE, .LABORATORY, .BATHROOM:
        return .INVESTIGATION
    case .DETENTION, .MAINTENANCE, .PROCESSING, .STORAGE:
        return .RISING_DANGER
    case .CONTAINMENT:
        return .PEAK_TENSION
    case .FINAL_AREA:
        return .RESOLUTION
    }
    return .INTRODUCTION
}

balance_stage_name :: proc(stage: Balance_Stage) -> cstring {
    switch stage {
    case .INTRODUCTION: return "INTRO"
    case .INVESTIGATION: return "INVESTIGATION"
    case .RISING_DANGER: return "RISING"
    case .PEAK_TENSION: return "PEAK"
    case .RESOLUTION: return "RESOLUTION"
    }
    return "INTRO"
}

balance_stage_name_string :: proc(stage: Balance_Stage) -> string {
    switch stage {
    case .INTRODUCTION: return "INTRO"
    case .INVESTIGATION: return "INVESTIGATION"
    case .RISING_DANGER: return "RISING"
    case .PEAK_TENSION: return "PEAK"
    case .RESOLUTION: return "RESOLUTION"
    }
    return "INTRO"
}

// Select the authored room-stage multiplier from the active profile.
difficulty_scale_for_room :: proc(tuning: ^Tuning, room: Room_ID) -> f32 {
    switch balance_stage_for_room(room) {
    case .INTRODUCTION: return tuning.difficulty_intro_scale
    case .INVESTIGATION: return tuning.difficulty_investigation_scale
    case .RISING_DANGER: return tuning.difficulty_rising_scale
    case .PEAK_TENSION: return tuning.difficulty_peak_scale
    case .RESOLUTION: return tuning.difficulty_resolution_scale
    }
    return 1.0
}

// Base patrol speed multiplied by difficulty and room-stage factors.
monster_patrol_speed_for_room :: proc(game: ^Game) -> f32 {
    return game.tuning.monster_patrol_speed * encounter_speed(game) * difficulty_scale_for_room(&game.tuning, game.room)
}

// Base chase speed multiplied by difficulty and room-stage factors, plus a 1.035 chase factor.
monster_chase_speed_for_room :: proc(game: ^Game) -> f32 {
    return 1.035 * game.tuning.monster_chase_speed * encounter_speed(game) * difficulty_scale_for_room(&game.tuning, game.room)
}

monster_detection_range_for_room :: proc(game: ^Game) -> f32 {
    scale:=[Difficulty]f32{.STORY=1.16,.FIELD=1.39,.NIGHT=1.55}
    return scale[game.casework.difficulty]*game.tuning.monster_detection_range * difficulty_scale_for_room(&game.tuning, game.room)
}

monster_hearing_range_for_room :: proc(game: ^Game) -> f32 {
    return game.tuning.monster_hearing_range * difficulty_scale_for_room(&game.tuning, game.room)
}

monster_alert_seconds_for_room :: proc(game: ^Game) -> f32 {
    scale := difficulty_scale_for_room(&game.tuning, game.room)
    if scale <= 0.01 { scale = 1.0 }
    reaction:=[Difficulty]f32{.STORY=1.08,.FIELD=0.86,.NIGHT=0.71}
    return reaction[game.casework.difficulty]*game.tuning.monster_alert_seconds / scale
}

monster_investigate_seconds_for_room :: proc(game: ^Game) -> f32 {
    return game.tuning.monster_investigate_seconds * difficulty_scale_for_room(&game.tuning, game.room)
}

TRAIL_SEARCH_SCALE := [Difficulty]f32{.STORY=0.84,.FIELD=1,.NIGHT=1.13}

monster_lost_seconds_for_room :: proc(game: ^Game) -> f32 {
    return game.tuning.monster_lost_seconds * TRAIL_SEARCH_SCALE[game.casework.difficulty] * difficulty_scale_for_room(&game.tuning, game.room)
}

monster_search_seconds_for_room :: proc(game: ^Game) -> f32 {
    return game.tuning.monster_search_seconds * TRAIL_SEARCH_SCALE[game.casework.difficulty] * difficulty_scale_for_room(&game.tuning, game.room)
}

monster_disengage_seconds_for_room :: proc(game: ^Game) -> f32 {
    return game.tuning.monster_disengage_seconds * difficulty_scale_for_room(&game.tuning, game.room)
}

monster_cross_room_delay_for_room :: proc(game: ^Game) -> f32 {
    scale := difficulty_scale_for_room(&game.tuning, game.room)
    if scale <= 0.01 { scale = 1.0 }
    return game.tuning.monster_cross_room_delay / scale
}

monster_respawn_min_for_room :: proc(game: ^Game) -> f32 {
    scale := difficulty_scale_for_room(&game.tuning, game.room)
    if scale <= 0.01 { scale = 1.0 }
    return game.tuning.monster_respawn_min / scale
}

monster_respawn_max_for_room :: proc(game: ^Game) -> f32 {
    scale := difficulty_scale_for_room(&game.tuning, game.room)
    if scale <= 0.01 { scale = 1.0 }
    return game.tuning.monster_respawn_max / scale
}

// Story uses 0.70x enemy speed, Field 1.00x and Night 1.12x before room modifiers.
encounter_speed :: proc(g:^Game)->f32 {
    switch g.casework.difficulty {case .STORY:return 0.70;case .FIELD:return 1;case .NIGHT:return 1.12}
    return 1
}
