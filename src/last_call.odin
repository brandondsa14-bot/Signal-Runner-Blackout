// last_call.odin — Ending sequence: missing-person cutaways, final proof receipt, timed escape and retry. movement_speed is the actual player speed accessor, with an escape-specific minimum of 215.

package main

import rl "vendor:raylib"
import "core:math"

Cut_Kind :: enum { NONE, SITE, PROOF, RETURN, RETRY }
Cutaway :: struct {
    kind: Cut_Kind,
    clock: f32,
    subject: Person,
    focus: rl.Vector2,
    seen: bit_set[Person],
    waiting, caught: bool,
}
Evacuation :: struct { live:bool, left:f32, spawn:rl.Vector2 }
// Normal movement reads player_speed from tuning_active.json. The timed escape uses max(215, player_speed).
movement_speed :: proc(g:^Game)->f32 {
    if g.exit_run.live {return max(215,g.tuning.player_speed)}
    return g.tuning.player_speed
}

queue_site :: proc(g:^Game) {
    p:=person_for_room(g.room)
    g.scene.waiting=p!=.LEAH && p not_in g.scene.seen && !inventory_has(g,PEOPLE[p].reward) && !g.case_transmitted
}
reveal_site :: proc(g:^Game)->bool {
    s:=&g.scene
    if !s.waiting || g.enemy.cross_room_pending || (g.enemy.active && g.enemy.state!=.PATROL) || g.player_hidden || modal_active(g) {return false}
    s.waiting=false
    p:=person_for_room(g.room)
    if inventory_has(g,PEOPLE[p].reward) {return false}
    for i in 0..<g.entity_count {
        e:=&g.entities[i]
        if !e.active || e.kind!=.PERSON_SITE {continue}
        s.kind=.SITE;s.clock=0;s.subject=p;s.seen+=bit_set[Person]{p}
        s.focus=rect_center(entity_rect(e));g.player_moving=false
        sounds:=[Person]Accent_Hit{.LENA=.SHUTTER,.EVAN=.BELL,.MATEO=.ARC,.LEAH=.TICK}
        accent_hit(g,sounds[p])
        return true
    }
    return false
}
begin_receipt :: proc(g:^Game) {
    g.exit_run={spawn=g.entities[g.player_index].position,left=30}
    g.scene.kind=.PROOF;g.scene.clock=0;g.scene.waiting=false
    g.player_moving=false;g.message_timer=0;g.enemy.active=false;g.enemy.cross_room_pending=false
    rl.PlaySound(g.resources.dispatch_chime)
}
place_return :: proc(g:^Game) {
    hint:=rl.Vector2{215,453}
    if g.exit_run.spawn.x<550 {hint.x=860}
    pos,ok:=snap_spawn(g,hint,180)
    if !ok {pos,ok=snap_spawn(g,{550,482},100)}
    e:=&g.enemy
    e.active=ok;e.cross_room_pending=false;e.position=pos;e.nav.ready=false
    e.room=g.room;e.state=.CHASE;e.last_seen=g.exit_run.spawn;e.state_timer=0;e.velocity={}
    g.scene.focus=pos+rl.Vector2{16,23}
}
// Start the final 30-second return sequence and refresh the surface route.
start_flight :: proc(g:^Game) {
    g.scene.kind=.NONE;g.exit_run.live=true;g.exit_run.left=30
    g.respawn_protection=1.25;g.dispatch.route.valid=false;g.dispatch.time=0
    g.interaction_target_index=-1;g.interaction_cycle=0
    refresh_interaction_target(g);update_field_route(g,.SURFACE)
}
escape_failed :: proc(g:^Game,caught:bool) {
    g.exit_run.live=false;g.scene.kind=.RETRY;g.scene.clock=0;g.scene.caught=caught
    g.enemy.active=false;g.enemy.cross_room_pending=false;g.player_moving=false
    accent_hit(g,.RUPTURE)
}
// Countdown is measured in real elapsed simulation time; expiration triggers the retry sequence.
advance_escape :: proc(g:^Game,dt:f32)->bool {
    if !g.exit_run.live {return false}
    old:=g.exit_run.left;g.exit_run.left=max(0,old-dt)
    beat:=f32(2)
    if old<=20 {beat=1}
    if old<=10 {beat=0.5}
    if int(old/beat)>int(g.exit_run.left/beat) {accent_hit(g,.TICK)}
    if g.exit_run.left<=0 {escape_failed(g,false);return true}
    return false
}
cut_length :: proc(k:Cut_Kind)->f32 {
    if k==.SITE {return 3.3}
    if k==.PROOF {return 4.4}
    return 4
}
update_cutaway :: proc(g:^Game,dt:f32) {
    s:=&g.scene;s.clock+=dt
    if s.kind==.RETRY {
        if rl.IsKeyPressed(.R)||rl.IsKeyPressed(.ENTER) {
            reload_room_without_enemy_pursuit(g,.FINAL_AREA)
            g.entities[g.player_index].position=g.exit_run.spawn
            _=resolve_player_overlap(g,&g.entities[g.player_index])
            g.acoustics={};place_return(g);start_flight(g)
        }
        return
    }
    if s.clock<cut_length(s.kind) && !rl.IsKeyPressed(.ENTER) && !rl.IsKeyPressed(.SPACE) {return}
    s.clock=0
    switch s.kind {
    case .NONE,.RETRY:
    case .SITE:
        s.kind=.NONE;g.respawn_protection=max(g.respawn_protection,1.4)
        switch s.subject {
        case .LENA:show_custom_message(g,"Identify the photographer at the east shaft.","Read the files. Use the blue scanner at the marked shelf.")
        case .MATEO:show_custom_message(g,"Investigate Relay 3. The bus is still live.","Isolate it at the northeast panel before approaching the coat.")
        case .EVAN:show_custom_message(g,"Identify the patient on the observation cot.","Start with the recording in the northwest corner.")
        case .LEAH:
        }
    case .PROOF:
        s.kind=.RETURN;place_return(g);accent_hit(g,.RUPTURE)
        positional_sound(g,g.resources.growl,g.enemy.position,1000,0.55)
    case .RETURN:start_flight(g)
    }
}
cut_camera :: proc(g:^Game,camera:^rl.Camera2D) {
    s:=&g.scene
    if g.reduced_fx || (s.kind!=.SITE && s.kind!=.RETURN) {return}
    v:=clamp(min(s.clock,cut_length(s.kind)-s.clock)/0.77,0,1)
    v=v*v*(3-2*v)
    base:=rl.Vector2{550,301}
    camera.offset={550,317};camera.target=base+(s.focus-base)*v;camera.zoom=1+v*1.28
    // Prevent black margins on the shelf and relay close-ups.
    half:=550/camera.zoom
    camera.target.x=clamp(camera.target.x,half,1100-half)
    camera.target.y=clamp(camera.target.y,301/camera.zoom,640-339/camera.zoom)
}
draw_cutaway :: proc(g:^Game) {
    s:=&g.scene
    if s.kind==.PROOF || s.kind==.RETRY {
        rl.DrawRectangle(0,0,1100,656,{5,13,20,218})
        rl.DrawRectangle(113,139,874,377,INK)
        c:=MINT
        if s.kind==.RETRY {c=AMBER}
        rl.DrawRectangle(113,139,874,4,c)
        panel_type(g,"MARSHALL PD     /     CASE 04-17     /     DISPATCH",156,182,18,c)
        if s.kind==.PROOF {
            panel_type(g,"Investigation complete",154,225,46,PAPER)
            panel_type(g,rl.TextFormat("%d / 4 accounted for     +     %d exhibits received",i32(filed_people(g)),i32(evidence_collected_count(g))),156,305,23,MINT)
            panel_type(g,"Vale's signed order is on record. Leah made it to the gate.",156,354,21,PAPER)
            panel_type(g,"DISPATCH    We have your evidence. Now come home.",156,442,19,AMBER)
        } else {
            reason:cstring="The lower vault detonated."
            if s.caught {reason="Voss caught up to the signal."}
            panel_type(g,reason,154,238,37,PAPER)
            panel_type(g,"Your evidence is safe. Only the escape restarts.",156,313,22,MINT)
            panel_type(g,"Follow the blue arrows. Press E at doors and the visitor call box.",156,355,20,PAPER)
            panel_type(g,"R  /  ENTER     Retry with 30 seconds",156,439,22,AMBER)
        }
        return
    }
    rl.DrawRectangle(0,0,1100,91,INK);rl.DrawRectangle(0,543,1100,113,INK)
    title:cstring="FIRST CONTACT    /    FIELD RECORDING"
    line:cstring=""
    if s.kind==.RETURN {
        title="EMERGENCY    /    LOWER VAULT DETONATION IN 30 SECONDS"
        line="That was the copy in the glass. Voss is still here. Run!"
        panel_type(g,"Follow blue arrows. E at each door. Reach the cemetery call box.",43,606,19,MINT)
    } else {
        words:=[Person]cstring{
            .LENA="Her camera is still rewinding. How long has she been here?",
            .MATEO="He cut the power from this side. He knew he couldn't get out.",
            .EVAN="That's the chapel bell. Why can I hear it through his monitor?",
            .LEAH=""}
        line=words[s.subject]
        panel_type(g,"OFFICER    /    Body found. Identity unconfirmed.",43,606,18,SLATE)
    }
    panel_type(g,title,43,33,20,AMBER)
    panel_type(g,line,43,561,24,PAPER)
    panel_type(g,"ENTER   Skip",925,34,16,SLATE)
}
draw_escape_clock :: proc(g:^Game) {
    rl.DrawRectangle(0,0,1100,96,INK)
    c:=AMBER
    if g.exit_run.left<=20 {c=NOTE_LIGHT[.RED]}
    t:=i32(math.ceil(g.exit_run.left*10))
    panel_type(g,"DETONATION",22,9,15,c)
    panel_type(g,rl.TextFormat("%02d.%d",t/10,t%10),19,26,48,c)
    panel_type(g,"ACT VI    /    REACH LEAH AT THE CEMETERY",192,13,18,PAPER)
    to,side,ok:=next_passage(g,.ENTRANCE)
    text:cstring="West through the lower gap. E at the call box."
    if ok {text=rl.TextFormat("%s exit to %s    /    E to pass",side,MAP_NAME[int(to)])}
    panel_type(g,text,192,46,21,MINT)
    rl.DrawRectangle(0,92,i32(1100*g.exit_run.left/30),4,c)
    if g.exit_run.left<=10 {
        alpha:=f32(100)
        if !g.reduced_fx {alpha+=48*math.sin(g.exit_run.left*6.28)}
        c.a=u8(alpha);rl.DrawRectangleLinesEx({0,96,1100,507},3,c)
    }
    draw_minimap(g)
}
