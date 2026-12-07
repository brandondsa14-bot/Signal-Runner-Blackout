// incident_field.odin — Incident presentation and pursuit helpers: blackout cues, detection feedback, witness input and rules for carrying pursuit across connected rooms.

package main

import rl "vendor:raylib"

WITNESS_TOPICS := [4]cstring{"Reassure her and plan the lift","Ask about the caller","Ask about the others","Ask about the guard"}
WITNESS_ANSWERS := [4]cstring{
    "Officer: You said, 'The marker with the cross.' That's why I'm here. Keep my channel open. You take the stretcher lift. I'll release the shutter and meet you at the visitor call box.",
    "Leah: I called from under that lift. I said the same six words until my throat hurt. Then I heard my own voice answer from the empty cell.",
    "Leah: Lena wrote everyone's name down so nobody could erase us. Evan heard bells through the wall. Mateo killed the feed long enough for me to crawl into the lift recess.",
    "Leah: I stayed still behind the carriage. He searched where he'd last heard me. The glass learnt his voice. If the copy falls, get close. Press E and echo its call. He used to tap twice so I'd know he was still in there."}
witness_input :: proc(g:^Game,advance,close:bool) {
    s:=&g.stations
    if close {g.casework.page=.NONE;s.witness_choice=false;s.witness_reply=false;return}
    if s.witness_reply {
        if advance {
            s.witness_reply=false
            if s.witness_topic==0 {s.witness_choice=false;g.casework.speech=1}
        }
        return
    }
    if rl.IsKeyPressed(.UP)||rl.IsKeyPressed(.W) {s.witness_topic=(s.witness_topic+3)%4}
    if rl.IsKeyPressed(.DOWN)||rl.IsKeyPressed(.S) {s.witness_topic=(s.witness_topic+1)%4}
    if advance {s.witness_reply=true;rl.PlaySound(g.resources.radio_tick)}
}
draw_blackout :: proc(g:^Game) {
    if g.room!=.RECEPTION || g.player_index<0 || g.reception_power_transition>=1 {return}
    p:=player_interaction_point(g)
    fade:=clamp(1-g.reception_power_transition,0,1)
    amount:=f32(144);if g.reduced_fx {amount=66}
    for k in 0..<12 {
        inner:=f32(95+k*13)
        rl.DrawRing(p,inner,inner+13,0,360,60,{9,15,20,u8(amount*fade*f32(k+1)/12)})
    }
    rl.DrawRing(p,251,1500,0,360,96,{9,15,20,u8(amount*fade)})
    // Fixed service lights keep the approach legible outside the beam.
    rl.DrawRectangle(882,451,7,3,{208,126,85,u8(180*fade)})
}
blackout_beacon :: proc(g:^Game,dt:f32) {
    if g.room!=.RECEPTION || g.reception_power || g.scanner_mode!=.RED || g.player_hidden {return}
    source:=rl.Vector2{905,474}
    distance:=rl.Vector2Distance(player_interaction_point(g),source)
    if distance>425 {return}
    g.beacon_time-=dt
    if g.beacon_time<=0 {
        volume:=f32(0.28);if g.reduced_fx {volume=0.14}
        positional_sound(g,g.resources.beacon,source,600,volume)
        g.beacon_time=0.32+0.9*clamp(distance/425,0,1)
    }
}
draw_detection :: proc(g:^Game) {
    if !g.enemy.active || g.enemy.growl_notice<=0 || modal_active(g) {return}
    at:=g.enemy.position
    x:=clamp(i32(at.x)-12,70,943);y:=clamp(i32(at.y)-27,111,515)
    rl.DrawRectangle(x,y,111,22,INK)
    rl.DrawText("!  SPOTTED",x+7,y+4,14,NOTE_LIGHT[.RED])
}
connected_pursuit :: proc(g:^Game,to:Room_ID)->bool {
    if to==g.room {return false}
    linked:=false
    for p in PASSAGES {if (p.a==g.room && p.b==to)||(p.b==g.room&&p.a==to) {linked=true;break}}
    if !linked || !passage_open(g,g.room,to) {return false}
    e:=&g.enemy
    // The initial transmission is audible from the adjoining wing while the mirror alarm rings.
    if g.exit_run.live {return true}
    // Quiet evidence rooms and the witness lift cut ordinary pursuit. Reception
    // permits one carried search from Security; it never starts a local patrol.
    if !(room_allows_monster(to)||to==.RECEPTION||g.case_transmitted) || !e.active {return false}
    return e.state==.CHASE || e.state==.ALERT || (e.trail_time>0 && (e.state==.INVESTIGATE||e.state==.SEARCH))
}
