package main

import rl "vendor:raylib"

// The large gold brackets continue to name the action bound to E. Blue chevrons
// describe an approach on clear floor; a hollow diamond is its destination.
ROUTE_BLUE := rl.Color{125,203,238,255}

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
        rl.DrawLineEx(a,tip,2.5,ROUTE_BLUE)
    }
}
draw_field_route :: proc(g:^Game) {
    r:=&g.dispatch.route
    if !r.valid || modal_active(g) || g.player_hidden || (!g.exit_run.live && (guidance_threat(g) || !marker_visible(g))) {return}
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
        route_diamond(anchor,7,INK);route_diamond(anchor,5,ROUTE_BLUE)
        if g.dispatch.mode==.ASSISTED {
            s:=active_lead(g);verb:cstring="INSPECT"
            if LEADS[s].room!=g.room {verb="EXIT"}
            else {
                #partial switch s {
                case .BARRIER:verb="1  ENABLE"
                case .COATING,.LOCK_BUS,.RELAY,.DECRYPT,.EVAN:verb="F  PULSE"
                case .INDUCTION:verb="E  CALL DISPATCH"
                case .BADGE,.BRASS,.MANUAL,.CARD,.WASH_BADGE:verb="E  SEARCH"
                case .SECURITY_DOOR,.ARCHIVE_DOOR,.ECHO:verb="E  READER"
                case .ROUTER,.A,.B,.C,.NODE_A,.NODE_B,.NODE_C:verb="E  TUNE"
                case:verb="E  INSPECT"
                }
            }
            if s==.ROUTER && g.room==.SECURITY && g.security_sequence_step==4 && !g.security_keycard {verb="E  DEPLOY ROVER"}
            if r.arrived && e.kind!=.SIGNAL_BARRIER && entity_accepts_e_interaction(g,e) &&
                near_entity(g,e) && g.interaction_target_index!=r.target &&
                verb!="F  PULSE" {verb="Q  SELECT TARGET"}
            world_tag(clamp(i32(anchor.x)+12,75,1008-rl.MeasureText(verb,11)),
                      clamp(i32(anchor.y)-8,114,521),verb,ROUTE_BLUE)
        }
    }
}

draw_dispatch_header :: proc(g:^Game) {
    s:=active_lead(g);l:=LEADS[s]
    mission:cstring="FIND THE FOUR"
    if filed_people(g)==4 {mission="PROTECT THE PROOF"}
    if g.case_transmitted {mission="MEET LEAH"}
    panel_type(g,rl.TextFormat("%s   /   %s",mission,case_chapter(g)),16,5,15,AMBER)
    if g.dispatch.new_lead>0 && !guidance_threat(g) {
        rl.DrawRectangle(9,25,446,23,{37,62,62,255});rl.DrawRectangle(8,25,3,23,MINT)
    }
    draw_text_wrapped(l.title,16,28,443,19,20,PAPER,1,g.resources.body)
    {
        route:=l.object
        if g.room==l.room {
            #partial switch s {
            case .INDUCTION:route="E   Call dispatch at the west bench"
            case .EVAN:route="2 then F   Read the wrist tape at the southwest cot"
            case .RELAY:route="1 RED then F   /   Northeast panel"
            case .NODE_A,.NODE_B,.NODE_C:
                if !note_known(g,.NODES) {route="Check the tank glass for colours. F links a node."}
            case .COUNTER:route="E   Open the mirror locker and confront Voss"
            case .RELEASE:route="E   Send the evidence from the centre mirror"
            case .ROUTER:if g.security_sequence_step==4 {route="E   Resume the rover at the central router"}
            }
        }
        if g.room!=l.room {
            to,side,ok:=next_passage(g,l.room)
            if ok {route=rl.TextFormat("Take %s exit to %s",side,room_name(to))}
            else {route="Check the door reader or open H for the missing requirement."}
        }
        draw_text_wrapped(route,16,51,437,15,16,MINT,1,g.resources.body)
        draw_text_wrapped(lead_reason(s),16,71,437,13,15,SLATE,1,g.resources.body)
    }
    count:=0
    for objective in Lead {if lead_done(g,objective) {count+=1}}
    rl.DrawText(rl.TextFormat("CASE  %d / %d     PEOPLE  %d / 4",i32(count),i32(len(Lead)),i32(filed_people(g))),632,78,11,PAPER)
}
draw_dispatch_receipt :: proc(g:^Game) {
    if g.dispatch.time<=0 || modal_active(g) || g.player_hidden || guidance_threat(g) {return}
    // The spare band between the door sill and the controls is outside the walkable floor.
    rl.DrawRectangle(16,568,294,41,INK)
    label:cstring="DISPATCH  /  FILED"
    ribbon:=MINT
    #partial switch g.dispatch.receipt_lead {
    case .LENA,.MATEO,.EVAN:label="CASE FILE   /   IDENTIFICATION";ribbon=AMBER
    case .LEAH:label="LIVE WITNESS   /   RESCUE";ribbon=NOTE_LIGHT[.BLUE]
    case .ECHO,.ROUTER,.RELAY,.SECURITY_DOOR,.ARCHIVE_DOOR,.LOCK_BUS:label="ACCESS   /   UNLOCKED"
    case .LOG,.INTAKE,.COATING,.TAPE,.BAG:label="EVIDENCE   /   RECOVERED";ribbon=AMBER
    }
    if g.dispatch.receipt_checkpoint && g.dispatch.receipt=="Recovery point updated" {label="DISPATCH  /  CHECKPOINT"}
    rl.DrawRectangle(16,568,3,41,ribbon)
    rl.DrawText(label,26,573,11,ribbon)
    draw_text_wrapped(g.dispatch.receipt,26,588,276,14,17,PAPER,1,g.resources.body)
}

lead_reason :: proc(s:Lead)->cstring {
    if s<=.STAIRS {return "The only caller named a grave. Find the source."}
    if s<=.INDUCTION {return "Power the receiver to trace the call underground."}
    if s<=.ARCHIVE_DOOR {return "The camera network controls access to the files."}
    if s<=.LENA {return "Match an intake name to the east shaft."}
    if s<=.ECHO {return "The service hatch connects both investigation wings."}
    if s<=.EVAN {return "Recover a name from the patient recording."}
    if s<=.LEAH {return "Someone is still answering from the cells."}
    if s<=.MATEO {return "Isolate the live bus to reach the missing electrician."}
    if s<=.LOG {return "Find out who authorised the trials."}
    return "Dispatch needs the signed order before the purge."
}
