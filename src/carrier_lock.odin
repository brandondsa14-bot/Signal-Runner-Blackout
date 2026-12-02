package main

import rl "vendor:raylib"

Carrier_Phase :: enum { LISTEN, REPLY, REFUSED, ACCEPTED, RELEASED }

Carrier_Lock :: struct {
    // The case retains successful rounds across exits and captures.
    badge_read, follow_up, open: bool,
    completed: int,
    phase: Carrier_Phase,
    clock, light_time: f32,
    sounded, entered: int,
    response: [5]Scanner_Mode,
    last: Scanner_Mode,
}

Carrier_Call :: struct { name: cstring, tones: []Scanner_Mode }
CARRIER_CALLS := [?]Carrier_Call{
    {"Line check",      {.RED, .YELLOW, .BLUE}},
    {"Return channel",  {.BLUE, .RED, .BLUE, .YELLOW}},
    {"Release call",    {.YELLOW, .RED, .RED, .BLUE, .YELLOW}},
}
PITCHES := [Scanner_Mode]cstring{.RED="A / LOW", .BLUE="B / MID", .YELLOW="C / HIGH"}
NOTE_LIGHT := [Scanner_Mode]rl.Color{.RED={248,133,111,255}, .BLUE={114,203,224,255}, .YELLOW={247,207,108,255}}
CALL_LEAD_IN :: 0.60
CALL_BEAT :: 0.67
CALL_LIGHT :: 0.43

is_archive_reader :: proc(g:^Game, e:^Entity) -> bool {
    return g.room == .ARCHIVE && e.kind == .DOOR_TRIGGER && e.target_room == .MAINTENANCE
}
hatch_unlocked :: proc(g:^Game) -> bool { return g.hatch.completed == len(CARRIER_CALLS) }

begin_carrier_call :: proc(h:^Carrier_Lock) {
    h.clock, h.light_time = 0, 0
    h.sounded, h.entered = 0, 0
    h.response = {}
    h.phase = .LISTEN
}
enter_carrier_lock :: proc(g:^Game) {
    if !g.hatch.badge_read || hatch_unlocked(g) { return }
    g.hatch.open = true
    g.player_moving = false
    begin_carrier_call(&g.hatch)
}
carrier_round :: proc(h:^Carrier_Lock) -> int {
    if h.phase == .ACCEPTED || h.phase == .RELEASED { return h.completed-1 }
    return h.completed
}
play_note :: proc(g:^Game, mode:Scanner_Mode) {
    h:=&g.hatch
    h.last, h.light_time = mode, CALL_LIGHT
    rl.PlaySound(g.resources.keys[mode])
}
accept_carrier_note :: proc(g:^Game, mode:Scanner_Mode) {
    h:=&g.hatch
    pattern:=CARRIER_CALLS[h.completed].tones
    play_note(g,mode)
    h.response[h.entered] = mode
    h.entered += 1
    if mode != pattern[h.entered-1] {
        h.phase, h.clock = .REFUSED, 0
        telemetry_record_wrong_submission(g)
        rl.PlaySound(g.resources.mismatch)
        return
    }
    if h.entered!=len(pattern) {return}
    h.completed += 1
    h.phase, h.clock = .ACCEPTED, 0
    if hatch_unlocked(g) {
        h.phase = .RELEASED
        g.hatch.follow_up = false
        rl.PlaySound(g.resources.door_sound)
    }
    rl.PlaySound(g.resources.accepted)
}
leave_carrier_lock :: proc(g:^Game) {
    g.hatch.open = false
    for mode in Scanner_Mode {rl.StopSound(g.resources.keys[mode])}
    if hatch_unlocked(g) {
        show_custom_message(g,"M-04 AUTHENTICATED / MAINTENANCE HATCH OPEN","The bolts have retracted. E enters the tunnels. The hatch stays open for this case.")
    }
}
update_carrier_lock :: proc(g:^Game, dt:f32) {
    h:=&g.hatch
    if rl.IsKeyPressed(.ESCAPE) {leave_carrier_lock(g); return}
    h.clock += dt
    h.light_time = max(0, h.light_time-dt)
    if h.phase == .RELEASED {
        if h.clock>=2.4 || rl.IsKeyPressed(.ENTER) || rl.IsKeyPressed(.E) {leave_carrier_lock(g)}
        return
    }
    if h.phase==.ACCEPTED {
        if h.clock>=1.05 || rl.IsKeyPressed(.ENTER) {begin_carrier_call(h)}
        return
    }
    if rl.IsKeyPressed(.R) || (h.phase==.REFUSED && rl.IsKeyPressed(.ENTER)) {
        for mode in Scanner_Mode {rl.StopSound(g.resources.keys[mode])}
        begin_carrier_call(h)
        return
    }
    switch h.phase {
    case .LISTEN:
        pattern:=CARRIER_CALLS[h.completed].tones
        if h.sounded<len(pattern) && h.clock>=CALL_LEAD_IN+f32(h.sounded)*CALL_BEAT {
            play_note(g,pattern[h.sounded])
            h.sounded+=1
        }
        if h.clock>=CALL_LEAD_IN+f32(len(pattern))*CALL_BEAT {h.phase, h.clock = .REPLY, 0}
    case .REPLY:
        if rl.IsKeyPressed(.ONE)        {accept_carrier_note(g,.RED)}
        else if rl.IsKeyPressed(.TWO)   {accept_carrier_note(g,.BLUE)}
        else if rl.IsKeyPressed(.THREE) {accept_carrier_note(g,.YELLOW)}
    case .REFUSED,.ACCEPTED,.RELEASED:
    }
}

panel_type :: proc(g:^Game,s:cstring,x,y,size:i32,c:rl.Color) {
    rl.DrawTextEx(g.resources.body,s,{f32(x),f32(y)},f32(size),0,c)
}
note_mark :: proc(x,y:i32, mode:Scanner_Mode, ink:rl.Color) {
    cx,cy:=f32(x),f32(y)
    switch mode {
    case .RED: rl.DrawEllipse(x,y,8,6,ink)
    case .BLUE: rl.DrawTriangle({cx-9,cy},{cx,cy+7},{cx+9,cy},ink)
                rl.DrawTriangle({cx-9,cy},{cx+9,cy},{cx,cy-7},ink)
    case .YELLOW: rl.DrawTriangle({cx-9,cy+5},{cx+9,cy+5},{cx,cy-8},ink)
    }
    rl.DrawRectangle(x+6,y-18,2,19,ink)
    rl.DrawLine(x+7,y-18,x+13,y-15,ink)
}
draw_call_staff :: proc(h:^Carrier_Lock, label:cstring, y:i32, terminal:bool) {
    const_x :: 403
    rl.DrawText(label,const_x,y,13,SLATE)
    start:=y+34
    for lane in 0..<3 {
        sy:=start+i32(lane)*12
        rl.DrawLine(const_x,sy,1018,sy,{64,83,83,255})
    }
    pattern:=CARRIER_CALLS[carrier_round(h)].tones
    for _,i in pattern {
        cx:=i32(457+i*117)
        mode:Scanner_Mode
        visible:=false
        if terminal {
            visible = h.phase==.LISTEN && i<h.sounded || h.phase==.ACCEPTED || h.phase==.RELEASED
            mode = pattern[i]
        } else {
            visible=i<h.entered
            mode=h.response[i]
        }
        if visible {
            sy:=start+24-i32(int(mode))*12
            ink:=NOTE_LIGHT[mode]
            if terminal && h.phase==.LISTEN && i==h.sounded-1 && h.light_time>0 {
                rl.DrawCircleLines(cx,sy,15,ink)
            }
            note_mark(cx,sy,mode,ink)
            rl.DrawText(rl.TextFormat("%d",i32(int(mode)+1)),cx-3,start+34,12,ink)
        } else {
            rl.DrawRectangle(cx-4,start+12,8,2,{105,124,118,255})
        }
    }
}
draw_carrier_lock :: proc(g:^Game) {
    h:=&g.hatch
    rl.ClearBackground({11,19,23,255})
    rl.DrawRectangle(30,26,1040,602,{19,31,34,255})
    rl.DrawRectangleLines(30,26,1040,602,{71,89,86,255})
    rl.DrawText("RECORDS ARCHIVE    /    SERVICE INTERCOM M-04",55,49,14,AMBER)
    panel_type(g,"Carrier authentication",53,71,36,PAPER)
    rl.DrawText(rl.TextFormat("AUTHENTICATED   %d / 3",i32(h.completed)),812,64,15,MINT)
    for i in 0..<3 {
        c:=rl.Color{58,75,77,255};if i<h.completed {c=MINT}
        rl.DrawRectangle(i32(814+i*69),92,60,5,c)
    }
    rl.DrawLine(54,122,1045,122,{66,84,82,255})
    // In-game illustration of the officer operating the same receiver as the player.
    rl.DrawTexturePro(g.resources.reader_art,{0,0,f32(g.resources.reader_art.width),f32(g.resources.reader_art.height)},
                      {55,145,302,369},{},0,rl.WHITE)
    rl.DrawRectangleLines(55,145,302,369,{78,93,84,255})
    rl.DrawRectangle(55,469,302,45,{8,17,21,238})
    rl.DrawText("M-04   /   OPERATOR BADGE VERIFIED",64,485,13,MINT)
    round:=carrier_round(h)
    rl.DrawText(rl.TextFormat("CALL %02d  /  %s",i32(round+1),CARRIER_CALLS[round].name),403,148,18,AMBER)
    status:cstring="LISTEN"; instruction:cstring="Watch the lamps. The terminal plays first."; ink:=MINT
    switch h.phase {
    case .LISTEN:
    case .REPLY: status="YOUR TURN";instruction="Play the same notes in order. Take your time."
    case .REFUSED: status="TRY AGAIN";instruction="Mismatch. Press R or Enter to hear this call again.";ink=NOTE_LIGHT[.RED]
    case .ACCEPTED: status="CALL ACCEPTED";instruction="The next circuit is coming online."
    case .RELEASED: status="HATCH UNLOCKED";instruction="Three contacts made. The Maintenance door is open."
    }
    rl.DrawText(status,403,181,25,ink)
    panel_type(g,instruction,403,217,18,PAPER)
    draw_call_staff(h,"TERMINAL  /  LISTEN",264,true)
    draw_call_staff(h,"YOUR SCANNER  /  ECHO",378,false)
    for mode in Scanner_Mode {
        i:=int(mode);x:=i32(401+i*210);c:=NOTE_LIGHT[mode]
        active:=h.last==mode && h.light_time>0
        bg:=rl.Color{27,43,46,255};if active{bg={59,73,69,255}}
        rl.DrawRectangle(x,486,196,52,bg);rl.DrawRectangleLines(x,486,196,52,c)
        if active{rl.DrawRectangle(x,486,196,4,c)}
        rl.DrawText(rl.TextFormat("%d",i32(i+1)),x+13,502,19,PAPER)
        note_mark(x+47,518,mode,c)
        rl.DrawText(PITCHES[mode],x+73,504,15,c)
    }
    rl.DrawLine(54,557,1045,557,{66,84,82,255})
    if h.phase==.RELEASED {rl.DrawText("ENTER   Return to the hatch",56,581,17,MINT)}
    else if h.phase==.ACCEPTED {rl.DrawText("ENTER   Next call",56,581,16,MINT)}
    else {rl.DrawText("R   Replay current call",56,581,16,PAPER)}
    rl.DrawText("ESC   Leave receiver",403,581,16,SLATE)
    rl.DrawText("Completed calls are saved",818,582,14,SLATE)
}
