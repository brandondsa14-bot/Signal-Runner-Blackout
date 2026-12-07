// hints.odin — Timed hint system: tracks lack of progress and raises a hint notification after the configured interval, without replacing manual notes.

package main

import rl "vendor:raylib"

scanner_mode_label :: proc(mode:Scanner_Mode)->cstring {return scanner_mode_name(mode)}

update_hint_system :: proc(g:^Game,dt:f32){
    lead:=active_lead(g)
    if g.casework.idle_lead!=lead {g.hint_notification_timer=0;g.casework.idle_lead=lead}
    if !g.hints_enabled || modal_active(g) || g.message_timer>0 || g.enemy.state==.CHASE || g.player_hidden {return}
    g.hint_elapsed[lead]+=dt
    interval:=g.tuning.hint_interval_seconds
    if g.hint_elapsed[lead]>=interval {
        g.hint_elapsed[lead]=0
        g.hint_stage[lead]=min(3,g.hint_stage[lead]+1)
        g.hint_notification_timer=g.tuning.hint_notification_seconds
        telemetry_record_hint(g)
    }
}
draw_hint_notification :: proc(g:^Game){
    if guidance_threat(g) || g.hint_notification_timer<=0 || !g.hints_enabled || modal_active(g){return}
    s:=active_lead(g); l:=LEADS[s];hint:=l.clue
    if g.hint_stage[s]==2 {hint=room_name(l.room)}
    if g.hint_stage[s]>=3 {hint=l.object}
    rl.DrawRectangle(171,105,757,36,INK)
    rl.DrawText("FIELD NOTE",184,116,12,AMBER)
    draw_text_wrapped(hint,290,113,620,14,15,PAPER,2)
}
