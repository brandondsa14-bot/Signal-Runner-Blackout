package main

import rl "vendor:raylib"

// The large gold brackets continue to name the action bound to E. Mint chevrons
// describe an approach on clear floor; a hollow diamond is its destination.
route_diamond :: proc(p:rl.Vector2,size:f32,c:rl.Color) {
    up:=p-rl.Vector2{0,size}; left:=p-rl.Vector2{size,0}
    down:=p+rl.Vector2{0,size}; right:=p+rl.Vector2{size,0}
    rl.DrawLineEx(up,right,2,c);rl.DrawLineEx(right,down,2,c)
    rl.DrawLineEx(down,left,2,c);rl.DrawLineEx(left,up,2,c)
}
field_arrow :: proc(at,forward:rl.Vector2,size:f32) {
    side:=rl.Vector2{-forward.y,forward.x}
    tip:=at+forward*size;tail:=at-forward*size
    for s in ([2]f32{-1,1}) {
        a:=tail+side*s*size
        rl.DrawLineEx(a,tip,5,INK)
        rl.DrawLineEx(a,tip,2.5,MINT)
    }
}
draw_field_route :: proc(g:^Game) {
    r:=&g.dispatch.route
    if !r.valid || modal_active(g) || g.player_hidden || guidance_threat(g) || g.dispatch.mode==.IMMERSIVE {return}
    e:=&g.entities[r.target]
    actor:=&g.entities[g.player_index]
    if !r.arrived {
        distance:=rl.Vector2Distance(r.waypoint,actor.position)
        if distance>4 {
            direction:=(r.waypoint-actor.position)/distance
            foot:=actor.position+rl.Vector2{16,33}
            field_arrow(foot+direction*min(distance,24),direction,4)
            if distance>=49 {field_arrow(foot+direction*47,direction,4)}
        }
    }
    if r.arrived || g.dispatch.mode==.ASSISTED || e.kind==.DOOR_TRIGGER {
        anchor:=rl.Vector2{e.position.x+e.size.x*0.5,clamp(e.position.y-8,115,532)}
        route_diamond(anchor,7,INK);route_diamond(anchor,5,MINT)
        if g.dispatch.mode==.ASSISTED {
            s:=active_lead(g);verb:cstring="INSPECT"
            if LEADS[s].room!=g.room {verb="EXIT"}
            else {
                #partial switch s {
                case .BARRIER:verb="1  ENABLE"
                case .COATING,.LOCK_BUS,.RELAY,.DECRYPT,.INDUCTION:verb="F  PULSE"
                case .BADGE,.BRASS,.MANUAL,.CARD,.WASH_BADGE:verb="E  SEARCH"
                case .SECURITY_DOOR,.ARCHIVE_DOOR,.ECHO:verb="E  READER"
                case .ROUTER,.A,.B,.C,.NODE_A,.NODE_B,.NODE_C:verb="E  TUNE"
                case:verb="E  INSPECT"
                }
            }
            if r.arrived && e.kind!=.SIGNAL_BARRIER && entity_accepts_e_interaction(g,e) &&
                near_entity(g,e) && g.interaction_target_index!=r.target &&
                verb!="F  PULSE" {verb="Q  SELECT TARGET"}
            world_tag(clamp(i32(anchor.x)+12,75,1008-rl.MeasureText(verb,11)),
                      clamp(i32(anchor.y)-8,114,521),verb,MINT)
        }
    }
}

draw_dispatch_header :: proc(g:^Game) {
    s:=active_lead(g);l:=LEADS[s]
    rl.DrawText(rl.TextFormat("%s     /     %s",case_chapter(g),MAP_NAME[int(g.room)]),16,8,13,AMBER)
    if g.dispatch.time>2.05 && !guidance_threat(g) {rl.DrawRectangle(8,29,3,17,MINT)}
    draw_text_wrapped(l.title,16,28,443,19,20,PAPER,1,g.resources.body)
    if g.dispatch.mode==.IMMERSIVE {
        draw_text_wrapped("H   Field guide       M   Facility map",16,58,441,14,16,SLATE,1,g.resources.body)
    } else {
        route:=l.object
        if g.room!=l.room {
            to,side,ok:=next_passage(g,l.room)
            if ok {route=rl.TextFormat("Take %s exit to %s",side,room_name(to))}
            else {route="Check the door reader or open H for the missing requirement."}
        }
        draw_text_wrapped(route,16,51,437,15,16,MINT,1,g.resources.body)
        draw_text_wrapped(rl.TextFormat("Destination  /  %s",room_name(l.room)),16,71,437,13,15,SLATE,1,g.resources.body)
    }
    count:=0
    for objective in Lead {if lead_done(g,objective) {count+=1}}
    rl.DrawText(rl.TextFormat("CASE  %d / %d     PEOPLE  %d / 4",i32(count),i32(len(Lead)),i32(filed_people(g))),632,78,11,PAPER)
}
draw_dispatch_receipt :: proc(g:^Game) {
    if g.dispatch.time<=0 || modal_active(g) || g.player_hidden || guidance_threat(g) {return}
    // The spare band between the door sill and the controls is outside the walkable floor.
    rl.DrawRectangle(16,568,294,41,INK)
    rl.DrawRectangle(16,568,3,41,MINT)
    label:cstring="DISPATCH  /  FILED"
    if g.dispatch.receipt_checkpoint {label="DISPATCH  /  CHECKPOINT"}
    rl.DrawText(label,26,573,11,MINT)
    draw_text_wrapped(g.dispatch.receipt,26,588,276,14,17,PAPER,1,g.resources.body)
}
