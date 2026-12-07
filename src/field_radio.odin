// field_radio.odin — Player settings and feedback: horror reduction, audio controls, guidance preferences and remembered field cues. V changes horror effects; the pause interface exposes settings.

package main

import rl "vendor:raylib"

radio_key :: proc(g:^Game,k:cstring,x,y,w:i32,active:bool) {
    bg:=rl.Color{46,66,73,255};fg:=PAPER
    if active {bg=MINT;fg=INK}
    rl.DrawRectangle(x,y+3,w,27,{9,17,23,255});rl.DrawRectangle(x,y,w,26,bg)
    rl.DrawRectangleLines(x,y,w,26,SLATE)
    width:=rl.MeasureTextEx(g.resources.body,k,16,0).x
    panel_type(g,k,x+(w-i32(width))/2,y+4,16,fg)
}
setting_feedback :: proc(g:^Game,label:cstring) {
    g.dispatch.settings_label=label;g.dispatch.settings_time=3.2
    rl.PlaySound(g.resources.radio_tick)
}
// Toggle reduced horror effects and show setting feedback; this is distinct from enemy difficulty.
cycle_horror :: proc(g:^Game) {
    g.reduced_fx=!g.reduced_fx
    mix_fx(g)
    if g.reduced_fx {stop_room_accents(g)}
    if g.reduced_fx {setting_feedback(g,"REDUCED / less shake, flashes and loud accents")}
    else {setting_feedback(g,"FULL / original horror intensity")}
}
draw_settings_feedback :: proc(g:^Game) {
    if g.dispatch.settings_time<=0 || modal_active(g) || guidance_threat(g) || g.player_hidden {return}
    rl.DrawRectangle(16,568,294,41,INK);rl.DrawRectangle(16,568,3,41,MINT)
    rl.DrawText("FIELD RADIO / SETTING CHANGED",26,573,11,MINT)
    objective_line(g,g.dispatch.settings_label,26,588,276,14,PAPER)
}
pause_choice :: proc(g:^Game,i:int) {
    switch i {case 0:cycle_guidance(g);case 1:cycle_marker(g);case 2:cycle_horror(g)
    case 3:g.hints_enabled=!g.hints_enabled;g.hint_notification_timer=0
        if g.hints_enabled {setting_feedback(g,"TIMED HINTS / on")} else {setting_feedback(g,"TIMED HINTS / off")}}
}
draw_pause_radio :: proc(g:^Game) {
    rl.DrawRectangle(40,45,1020,508,INK);rl.DrawRectangleLines(40,45,1020,508,SLATE)
    panel_type(g,"MARSHALL POLICE   /   FIELD RADIO",67,66,15,AMBER)
    panel_type(g,"Investigation paused",65,89,31,PAPER)
    for i in 0..<2 {x:=i32(68+i*239);label:cstring="Settings";if i==1 {label="Field controls"}
        if g.casework.pause_tab==i {rl.DrawRectangle(x,141,227,38,{49,73,76,255});rl.DrawRectangle(x,177,227,3,MINT)}
        panel_type(g,label,x+14,149,18,PAPER)}
    panel_type(g,"Tab   Switch page",797,149,16,SLATE)
    if g.casework.pause_tab==0 {
        labels:=[4]cstring{"Route guidance","Objective marker","Horror effects","Automatic hints"}
        hot:=[4]cstring{"G","J","V","K"}
        fx:cstring="Full";if g.reduced_fx {fx="Reduced"}
        hints:cstring="On";if !g.hints_enabled {hints="Off"}
        modes:=[4]cstring{GUIDANCE_NAME[g.dispatch.mode],MARKER_NAMES[g.bearing.pref],fx,hints}
        direction:cstring="Names targets; shows essential controls."
        if g.dispatch.mode==.ASSISTED {direction="Exact locations and extra directions."}
        else if g.dispatch.mode==.IMMERSIVE {direction="Goals and controls; explore independently."}
        horror:cstring="Original flashes, shake and loud accents."
        if g.reduced_fx {horror="Less motion, flashes and horror accents."}
        help:=[4]cstring{direction,"Independent floor arrows / markers.",horror,"Timed clues; independent of route guidance."}
        for label,i in labels {
            y:=i32(198+i*52);selected:=i==g.casework.pause_row
            if selected {rl.DrawRectangle(65,y-5,969,52,{40,59,63,255});rl.DrawRectangle(65,y-5,4,52,MINT)}
            radio_key(g,hot[i],83,y+4,39,selected);panel_type(g,label,141,y+4,20,PAPER)
            panel_type(g,modes[i],430,y+6,18,MINT);draw_text_wrapped(help[i],626,y+4,399,15,17,SLATE,2,g.resources.body)
        }
        panel_type(g,rl.TextFormat("Music    %d%%",i32(g.score.music*10)),142,419,18,PAPER)
        panel_type(g,"Left / Right",300,420,16,MINT)
        panel_type(g,rl.TextFormat("Effects    %d%%",i32(g.score.fx*10)),560,419,18,PAPER)
        panel_type(g,"A / D",746,420,16,MINT)
        panel_type(g,"Up / Down   Select       Space   Change       Esc / Enter   Resume",79,477,17,PAPER)
    } else {
        keys:=[14]cstring{"WASD","E","Q","1 2 3","F","B","N","I","Tab","M","Up/Down","R","Space","Esc"}
        actions:=[14]cstring{"Move (or arrow keys)","Use the gold-bracketed target","Cycle nearby targets","Select carrier / play a note","Send a scanner pulse","Show the route for 7 seconds","Open notes; Enter reveals a clue","Read case file / evidence","Open carried items in a room","Inspect the facility map","Switch notebook sections","Replay call / reload in combat","Fire during mirror encounter","Resume or leave a puzzle"}
        for k,i in keys {col:=i/7;row:=i%7;x:=i32(76+col*480);y:=i32(199+row*39)
            if i==0 || i==3 {
                letters:=[4]cstring{"W","A","S","D"};n:=4
                if i==3 {letters={"1","2","3",""};n=3}
                for j in 0..<n {radio_key(g,letters[j],x+i32(j*27),y,24,false)}
            } else {radio_key(g,k,x,y,105,k=="B")}
            objective_line(g,actions[i],x+117,y+4,345,17,PAPER)}
        panel_type(g,"L     Ring a marked fixture to draw Voss away after breaking sight.",79,463,16,MINT)
        panel_type(g,"Tab   Settings       Esc / Enter   Resume",79,490,17,SLATE)
    }
    if link_evasion(g) {panel_type(g,"X   Withdraw to the mirror. Broken shields stay recorded.",79,522,15,AMBER)}
    else {panel_type(g,rl.TextFormat("Difficulty   %s        Checkpoints last for this play session.",field_difficulty(g.casework.difficulty)),79,522,15,SLATE)}
}
draw_bearing_badge :: proc(g:^Game) {
    if modal_active(g) || g.player_hidden {return}
    rl.DrawRectangle(863,610,229,29,INK)
    radio_key(g,"B",870,611,31,true)
    label:cstring="Show route  /  7 sec"
    if guidance_threat(g) {label="Route after pursuit"}
    else if g.bearing.shown>0 {label=rl.TextFormat("Route active   %d s",i32(g.bearing.shown+0.99))}
    panel_type(g,label,910,615,15,PAPER)
}

draw_field_memory :: proc(g:^Game) {
    t:=g.acoustics.memory_time
    #partial switch g.room {
    case .ARCHIVE:
        if g.casework.archive_seen && t>0 && !g.reduced_fx {
            draw_actor(g,5,0,{77,322,27,39});rl.DrawRectangle(76,321,31,43,{16,22,28,144})
        }
    case .STORAGE:
        for i in 0..<3 {x:=i32(700+i*8);rl.DrawLine(x,290,x+3,299,{154,128,93,200})}
    case .BATHROOM:
        rl.DrawRectangle(849,240,3,18,{121,152,144,166});rl.DrawRectangle(858,242,2,12,{121,152,144,155})
    case .DETENTION:
        if !inventory_has(g,.HANDSET) {
            rl.DrawLine(854,306,865,307,MINT);rl.DrawLine(869,307,875,305,MINT)
            if t>0 {world_tag(730,279,"Tap. Tap. From the lift.",PAPER)}
        }
    case .CONTAINMENT:
        if t>0 {world_tag(588,384,"Two taps through the tank.",PAPER)}
    case .FINAL_AREA:
        rl.DrawRectangle(477,371,60,12,{53,67,65,255});rl.DrawRectangleLines(477,371,60,12,AMBER)
        rl.DrawText("GUARD 17",482,374,8,PAPER)
        for side in ([2]i32{156,766}) {rl.DrawLine(side+5,418,side+171,418,{127,144,129,255})}
    }
}
field_memory_tick :: proc(g:^Game,dt:f32) {
    a:=&g.acoustics;a.memory_time=max(0,a.memory_time-dt)
    if modal_active(g)||g.player_hidden||guidance_threat(g) {return}
    heard:=false
    if g.room==.ARCHIVE && !g.casework.archive_seen && lead_done(g,.LENA) && g.explored_rooms[int(Room_ID.BATHROOM)] {g.casework.archive_seen=true;heard=true}
    if g.room==.DETENTION && !g.casework.lift_seen && g.detention_locks_bypassed {g.casework.lift_seen=true;heard=true}
    if g.room==.CONTAINMENT && !g.casework.tank_seen && g.containment_node_b {g.casework.tank_seen=true;heard=true}
    if heard {a.memory_time=2.3;vol:=f32(0.4);if g.reduced_fx {vol=0.20}
        rl.SetSoundVolume(g.resources.two_taps,vol*f32(g.score.fx)/10);rl.PlaySound(g.resources.two_taps)}
}

