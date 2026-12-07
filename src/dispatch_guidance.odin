// dispatch_guidance.odin — Guidance system: chooses an objective target and computes a walkable route to an interaction point. G cycles Guided, Assisted and Immersive presentation.

package main

import rl "vendor:raylib"

// All progress is read through active_lead and lead_done. This state is only
// a disposable path cache and a receipt for the last displayed dispatch event.
Guidance :: enum { GUIDED, ASSISTED, IMMERSIVE }
GUIDANCE_NAME := [Guidance]cstring{.GUIDED="Guided", .ASSISTED="Assisted", .IMMERSIVE="Immersive"}
Field_Layout :: struct {room:Room_ID, signal, gate, laser, bridge:bool, size:rl.Vector2, count:int}
Field_Route :: struct {
    ready:bool,
    layout:Field_Layout,
    target:int,
    walkable:[NAV_N]bool,
    next:[NAV_N]i16, // -1 for disconnected floor, self for a usable approach
    waypoint, last_position, segment_origin:rl.Vector2,
    valid, arrived:bool,
}
Dispatch :: struct {
    mode:Guidance,
    route:Field_Route,
    filed:bit_set[Lead],
    receipt:cstring, receipt_lead,current:Lead, new_lead:f32,
    pending, checkpoint_pending, receipt_checkpoint:bool,
    time:f32,
    initialized:bool,
    arrived_leads, notified_leads:bit_set[Lead],
    step:int,
    update_pending:bool,
    settings_time:f32,
    settings_label:cstring,
}
// Cycle player-selected guidance modes independently of marker and hint settings.
cycle_guidance :: proc(g:^Game) {
    g.dispatch.mode=Guidance((int(g.dispatch.mode)+1)%3)
    g.dispatch.route.valid=false
    // G only controls written guidance; J owns marker preference and K owns hints.
    switch g.dispatch.mode {
    case .GUIDED:setting_feedback(g,"GUIDED / targets and controls")
    case .ASSISTED:setting_feedback(g,"ASSISTED / exact directions and controls")
    case .IMMERSIVE:setting_feedback(g,"IMMERSIVE / goals and essential controls")
    }
}
case_chapter :: proc(g:^Game)->cstring {
    if g.case_transmitted {return "VI   LAST ESCAPE"}
    if g.has_experiment_log {return "V   THE MIRROR"}
    if inventory_has(g,.HANDSET) || g.has_personal_effects {return "IV   THE CALLER"}
    if g.security_keycard {return "III   THE MISSING"}
    if g.room!=.ENTRANCE || g.explored_rooms[int(Room_ID.RECEPTION)] {return "II   BELOW ST. MERCY"}
    return "I   TRACE THE CALL"
}
filed_people :: proc(g:^Game)->int {
    n:=0
    for p in Person {if inventory_has(g,PEOPLE[p].reward) {n+=1}}
    return n
}
dispatch_receipt :: proc(l:Lead)->cstring {
    #partial switch l {
    case .SHAFT:return "Grave stair uncovered"
    case .POWER:return "Reception power restored"
    case .INDUCTION:return "Scanner commissioned"
    case .ROUTER:return "Security keycard issued"
    case .SECURITY_DOOR:return "Staff entrance unlocked"
    case .ARCHIVE_DOOR:return "Records entrance unlocked"
    case .LOCK_BUS:return "Cell locks released"
    case .TAPE:return "Calibration recording filed"
    case .BAG:return "Cell 04 belongings recovered"
    case .INTAKE:return "Four intake sheets filed"
    case .COATING:return "Detention code recovered"
    case .WASH_BADGE:return "M-04 badge recovered"
    case .ECHO:return "Maintenance hatch released"
    case .LENA:return "Lena Park identified"
    case .EVAN:return "Evan Cole identified"
    case .LEAH:return "Leah Morrison located alive"
    case .MATEO:return "Mateo Ruiz identified"
    case .RELAY:return "Relay 3 online"
    case .LOG:return "C-17 record filed"
    case .COUNTER:return "C-17 carrier released"
    case .RELEASE:return "Packet transmitted / evacuate"
    }
    return LEADS[l].title
}
locate_dispatch_target :: proc(g:^Game, s:Lead)->int {
    kind:Entity_Kind
    box:=Container_ID.NONE
    door:=Room_ID.ENTRANCE
    dest:=LEADS[s].room
    if g.room!=dest {
        to,_,ok:=next_passage(g,dest)
        if !ok {return -1}
        if g.room==.ENTRANCE {kind=.GRAVE_CLUE}
        else {kind=.DOOR_TRIGGER; door=to}
    } else {
        switch s {
        case .TERMINAL,.SURFACE:kind=.TERMINAL
        case .BARRIER:kind=.SIGNAL_BARRIER
        case .GATE:kind=.CEMETERY_DOOR
        case .SHAFT,.STAIRS:kind=.GRAVE_CLUE
        case .FUSE:kind=.FUSE_ITEM
        case .POWER:kind=.POWER_PANEL
        case .INDUCTION:kind=.SCANNER_BENCH
        case .BADGE,.BRASS:kind=.SEARCHABLE_CONTAINER;box=.RECEPTION_DESK
        case .SECURITY_DOOR:kind=.DOOR_TRIGGER;door=.SECURITY
        case .MANUAL,.CARD:kind=.SEARCHABLE_CONTAINER;box=.SECURITY_DESK
        case .ROUTER:kind=.SECURITY_CONSOLE
        case .ARCHIVE_DOOR:kind=.DOOR_TRIGGER;door=.ARCHIVE
        case .INTAKE:kind=.ARCHIVE_RECORDS
        case .COATING:kind=.ARCHIVE_HIDDEN_CLUE
        case .LENA,.EVAN,.LEAH,.MATEO:kind=.PERSON_SITE
        case .WASH_BADGE:kind=.SEARCHABLE_CONTAINER;box=.MIRROR_CABINET
        case .ECHO:kind=.DOOR_TRIGGER;door=.MAINTENANCE
        case .TAPE:kind=.LAB_AUDIO_LOG
        case .A:kind=.LAB_RECEIVER_A
        case .B:kind=.LAB_RECEIVER_B
        case .C:kind=.LAB_RECEIVER_C
        case .LOCK_BUS:kind=.DETENTION_CONSOLE
        case .CELL_KEY:kind=.CELL_KEY_ITEM
        case .BAG:kind=.MISSING_EFFECTS
        case .DRIVER:kind=.SCREWDRIVER_ITEM
        case .COVER,.RELAY:kind=.MAINT_PANEL
        case .NODE_A:kind=.CONTAINMENT_NODE_A
        case .NODE_B:kind=.CONTAINMENT_NODE_B
        case .NODE_C:kind=.CONTAINMENT_NODE_C
        case .LOG:kind=.EXPERIMENT_LOG
        case .DECRYPT,.COUNTER,.RELEASE:kind=.FINAL_TERMINAL
        }
    }
    for i in 0..<g.entity_count {
        e:=&g.entities[i]
        if e.active && e.kind==kind && (kind!=.DOOR_TRIGGER || e.target_room==door) &&
           (kind!=.SEARCHABLE_CONTAINER || e.container_id==box) {return i}
    }
    return -1
}

player_segment_clear :: proc(g:^Game,p:^Entity,from,to:rl.Vector2)->bool {
    // Sweep the actual lower-body box, including when cutting a diagonal corner.
    body:=player_world_rect_at(p,{})
    for i in 0..<g.entity_count {
        e:=&g.entities[i]
        if !e.active || !entity_solid_for_player(g,e) {continue}
        b:=entity_rect(e)
        b.x-=body.x+body.width; b.y-=body.y+body.height
        b.width+=body.width; b.height+=body.height
        if line_hits_box(from,to,b) {return false}
    }
    return true
}

build_approaches :: proc(r:^Field_Route,p:^Entity,goal:rl.Rectangle,radius:f32) {
    // Reverse breadth-first search. Doors/large cabinets are reached from a
    // free interaction position; their centre can be inside solid furniture.
    queue:[NAV_N]i16
    count:=0
    for free,i in r.walkable {
        r.next[i]=-1
        if !free {continue}
        point:=nav_pos(i)+p.size*0.5
        if distance_sq(point,closest_point_on_rect(point,goal))<=radius*radius {
            r.next[i]=i16(i); queue[count]=i16(i); count+=1
        }
    }
    for head:=0; head<count; head+=1 {
        k:=int(queue[head])
        for d in ([4]int{-1,1,-NAV_W,NAV_W}) {
            j:=k+d
            if j<0 || j>=NAV_N || abs(k%NAV_W-j%NAV_W)>1 || !r.walkable[j] || r.next[j]>=0 {continue}
            // Cardinal neighbours are 16 units apart. The 24x30 player body
            // overlaps both samples, so a positive-width solid cannot sit between them.
            r.next[j]=i16(k); queue[count]=i16(j);count+=1
        }
    }
}

// Build or refresh the route to a reachable interaction approach.
update_field_route :: proc(g:^Game,s:Lead) {
    r:=&g.dispatch.route
    if (!g.exit_run.live && g.bearing.pref==.OFF && g.bearing.shown<=0) || g.link.phase!=.IDLE || g.player_index<0 || modal_active(g) || g.player_hidden {r.valid=false;return}
    target:=locate_dispatch_target(g,s)
    if target<0 {r.valid=false;return}
    p:=&g.entities[g.player_index]
    key:=Field_Layout{g.room,g.red_signal_on,g.cemetery_door_open,g.security_unlocked,g.processing_bridge_extended,p.size,g.entity_count}
    if r.valid && r.layout==key && r.target==target && r.last_position==p.position {return}
    was_moving:=r.valid && !r.arrived && r.layout==key && r.target==target
    r.valid,r.arrived=false,false
    r.last_position=p.position
    if !r.ready || r.layout!=key {
        r.ready=true; r.layout=key; r.target=-1
        for i in 0..<NAV_N {r.walkable[i]=!player_collides_world_at(g,p,nav_pos(i))}
    }
    goal:=entity_rect(&g.entities[target])
    radius:=min(f32(64),g.tuning.interact_distance)
    if r.target!=target {
        r.target=target
        build_approaches(r,p,goal,radius)
    }
    centre:=player_interaction_point(g)
    if distance_sq(centre,closest_point_on_rect(centre,goal))<=radius*radius {
        r.valid,r.arrived=true,true; r.waypoint=p.position
        return
    }
    // Keep a clear turn stable at an aisle corner. Re-rounding the player's
    // coordinates every frame can alternate between two sides of a desk.
    if was_moving && distance_sq(p.position,r.waypoint)>3*3 &&
       rl.Vector2Distance(p.position,r.waypoint)<=rl.Vector2Distance(r.segment_origin,r.waypoint)+12 &&
       player_segment_clear(g,p,p.position,r.waypoint) {
        r.valid=true
        return
    }
    r.segment_origin=p.position
    // Connect an off-grid officer to the nearest node on the same side of walls.
    ox,oy:=int(p.position.x)/NAV_CELL,int(p.position.y)/NAV_CELL
    rx:=clamp(int((p.position.x+NAV_CELL/2)/NAV_CELL),0,NAV_W-1)
    ry:=clamp(int((p.position.y+NAV_CELL/2)/NAV_CELL),0,NAV_H-1)
    near:=ry*NAV_W+rx
    if r.next[near]<0 || !player_segment_clear(g,p,p.position,nav_pos(near)) {
        near=-1
        best:=f32(1e12)
        for y in max(oy-2,0)..=min(oy+2,NAV_H-1) {
            for x in max(ox-2,0)..=min(ox+2,NAV_W-1) {
                k:=y*NAV_W+x
                if r.next[k]<0 {continue}
                pt:=nav_pos(k);dist:=distance_sq(p.position,pt)
                if dist<best && player_segment_clear(g,p,p.position,pt) {near=k;best=dist}
            }
        }
    }
    if near<0 {return}
    r.waypoint=nav_pos(near);r.valid=true
    for _ in 0..<5 {
        step:=int(r.next[near])
        if step==near {break}
        pt:=nav_pos(step)
        if !player_segment_clear(g,p,p.position,pt) {break}
        r.waypoint=pt;near=step
    }
}

guidance_threat :: proc(g:^Game)->bool {
    return g.enemy.active && (g.enemy.state==.ALERT || g.enemy.state==.CHASE)
}
// Refresh the active objective and guidance state as the case progresses.
update_dispatch :: proc(g:^Game,dt:f32) {
    if g.state!=.PLAYING {g.dispatch.route.valid=false; return}
    d:=&g.dispatch
    for s in Lead {
        if s in d.filed || !lead_done(g,s) {continue}
        d.filed+=bit_set[Lead]{s}
        g.bearing.score=0;g.bearing.age=0;g.bearing.uses=0;g.bearing.progress_quiet=4
        label:=dispatch_receipt(s)
        if len(string(label))>0 {d.receipt=label;d.receipt_lead=s;d.pending=true}
    }
    lead:=active_lead(g)
    step:=0
    #partial switch lead {
    case .SHAFT:step=g.grave_dialogue_step
    case .INDUCTION:step=g.casework.induction
    case .ROUTER:step=g.security_sequence_step
    case .NODE_A,.NODE_B,.NODE_C:step=int(node_count(g))
    case:
    }
    if !d.initialized || lead!=d.current {
        d.initialized=true;d.current=lead;d.step=step
        if lead not_in d.notified_leads {
            d.notified_leads+=bit_set[Lead]{lead};d.new_lead=3.2;d.update_pending=true
        } else {d.new_lead=0;d.update_pending=false}
    } else if step!=d.step {
        if step>d.step {d.new_lead=3.2}
        d.step=step
    }
    if g.room==LEADS[lead].room && lead not_in d.arrived_leads {
        d.arrived_leads+=bit_set[Lead]{lead};d.new_lead=3.2;d.update_pending=true
    }
    update_field_route(g,lead)
    update_bearing(g,dt)
    if modal_active(g) || g.player_hidden || guidance_threat(g) || link_evasion(g) || g.exit_run.live {return}
    d.settings_time=max(0,d.settings_time-dt)
    d.new_lead=max(0,d.new_lead-dt)
    if d.settings_time<=0 {d.time=max(0,d.time-dt)}
    if d.pending || d.checkpoint_pending {
        d.receipt_checkpoint=d.checkpoint_pending
        if !d.pending {d.receipt="Recovery point updated"}
        d.pending=false;d.checkpoint_pending=false;d.time=3.2
        if d.receipt_checkpoint {rl.PlaySound(g.resources.checkpoint_chime)}
        else {rl.PlaySound(g.resources.dispatch_chime)}
        d.update_pending=false
    } else if d.update_pending {
        d.update_pending=false;rl.PlaySound(g.resources.dispatch_chime)
    }
}
