// adaptive_marker.odin — Adaptive objective marker: tracks recent movement and interactions to decide when directional help should appear. J cycles marker preferences; B can request a bearing.

package main

import rl "vendor:raylib"

Marker_Pref :: enum {ALWAYS,ADAPTIVE,OFF}
MARKER_NAMES := [Marker_Pref]cstring{.ALWAYS="Always on",.ADAPTIVE="Adaptive",.OFF="Off"}
Bearing_History :: struct {
    pref:Marker_Pref,
    custom:bool,
    shown,cooldown,age,sample,score,progress_quiet:f32,
    lead:Lead,
    room:Room_ID,
    quiet_visit:bool,
    best:int,
    last_cell:[2]int,
    cells:[10][2]int,
    count,slot:int,
    last_use:int,
    uses:int,
    recent_use:f32,
    rooms:[3]Room_ID,
    rooms_n:int,
    movement_seen:bool,
}
cycle_marker :: proc(g:^Game) {
    t:=&g.bearing
    t.pref=Marker_Pref((int(t.pref)+1)%len(Marker_Pref));t.custom=true
    t.shown=0;t.age=0;t.score=0;t.uses=0;t.best=0;t.count=0;t.slot=0
    switch t.pref {
    case .ALWAYS:setting_feedback(g,"OBJECTIVE MARKER / always on")
    case .ADAPTIVE:setting_feedback(g,"OBJECTIVE MARKER / adaptive")
    case .OFF:setting_feedback(g,"OBJECTIVE MARKER / off; B for a route")
    }
}
marker_visible :: proc(g:^Game)->bool {return g.bearing.pref==.ALWAYS || g.bearing.shown>0}
marker_use :: proc(g:^Game,index:int) {
    t:=&g.bearing
    if t.pref!=.ADAPTIVE || t.quiet_visit || g.link.phase!=.IDLE || guidance_threat(g) {return}
    e:=&g.entities[index]
    if t.uses>0 && index==t.last_use {
        t.score=min(8,t.score+1.5)
        if e.kind==.DOOR_TRIGGER && !passage_open(g,g.room,e.target_room) {t.score=min(8,t.score+1)}
    } else {t.uses=0}
    t.last_use=index;t.uses+=1;t.recent_use=2.25
}
marker_room :: proc(g:^Game,room:Room_ID,first:bool) {
    t:=&g.bearing
    t.quiet_visit=first && (room==.PROCESSING||room==.STORAGE)
    if t.pref==.ADAPTIVE && !first && !t.quiet_visit {
        for i in 0..<min(t.rooms_n,3) {if t.rooms[i]==room {t.score=min(8,t.score+2);break}}
    }
    t.rooms[t.rooms_n%3]=room;t.rooms_n+=1
    t.room=room;t.best=0;t.count=0;t.slot=0;t.uses=0;t.movement_seen=false
}
// Remaining path length follows the same walkable graph as the arrow. A person
// taking the longer side of a cabinet can still make forward progress.
marker_path_cost :: proc(g:^Game)->int {
    r:=&g.dispatch.route;if !r.valid{return 0}
    if r.arrived{return 1}
    x:=clamp(int((r.waypoint.x+8)/NAV_CELL),0,NAV_W-1)
    y:=clamp(int((r.waypoint.y+8)/NAV_CELL),0,NAV_H-1)
    k:=y*NAV_W+x;n:=1
    for n<NAV_N && r.next[k]>=0 && int(r.next[k])!=k {k=int(r.next[k]);n+=1}
    return n+int(rl.Vector2Distance(g.entities[g.player_index].position,r.waypoint)/NAV_CELL)
}
// Update adaptive marker visibility using recent movement and interaction history.
update_bearing :: proc(g:^Game,dt:f32) {
    t:=&g.bearing
    if modal_active(g)||g.player_hidden||guidance_threat(g)||g.link.phase!=.IDLE||g.state!=.PLAYING {return}
    s:=active_lead(g)
    if s!=t.lead {
        t.lead=s;t.age=0;t.score=0;t.best=0;t.count=0;t.slot=0;t.uses=0;t.rooms_n=0;t.shown=0;t.progress_quiet=0
    }
    t.shown=max(0,t.shown-dt);t.cooldown=max(0,t.cooldown-dt)
    if t.pref!=.ADAPTIVE || t.quiet_visit || g.message_timer>0 {return}
    t.movement_seen=t.movement_seen||g.player_moving
    t.recent_use=max(0,t.recent_use-dt)
    if g.player_moving || (t.uses>=2 && t.recent_use>0) {t.age+=dt}
    t.sample+=dt;t.progress_quiet=max(0,t.progress_quiet-dt)
    if t.sample<0.75 {return}
    t.sample=0
    if t.movement_seen {
        t.movement_seen=false
        cost:=marker_path_cost(g)
        if cost>0 && (t.best==0||cost<t.best-1) {
            if t.best!=0 {t.score=max(0,t.score-2);t.progress_quiet=4}
            t.best=cost
        }
        p:=g.entities[g.player_index].position;cell:=[2]int{int(p.x)/64,int(p.y)/64}
        if t.count==0 || cell!=t.last_cell {
            repeated:=false
            for i in 0..<t.count {if t.cells[i]==cell {repeated=true;break}}
            if repeated && t.progress_quiet<=0 {t.score=min(8,t.score+1)}
            t.cells[t.slot]=cell;t.slot=(t.slot+1)%len(t.cells)
            t.count=min(t.count+1,len(t.cells));t.last_cell=cell
        }
    }
    if t.age>=15 && t.score>=3.5 && t.progress_quiet<=0 && t.cooldown<=0 && t.shown<=0 {
        t.shown=7;t.cooldown=35;t.age=0;t.score=0;t.uses=0
    }
}
