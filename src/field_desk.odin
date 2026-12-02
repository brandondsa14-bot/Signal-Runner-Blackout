package main

import rl "vendor:raylib"

INK := rl.Color{15,24,29,255}
PAPER := rl.Color{229,229,211,255}
AMBER := rl.Color{221,173,97,255}
MINT := rl.Color{135,210,182,255}
SLATE := rl.Color{159,180,182,255}

field_difficulty :: proc(d:Difficulty)->cstring {
 switch d {case .STORY:return "Story";case .FIELD:return "Field";case .NIGHT:return "Night shift"}
 return ""
}
modal_active :: proc(g:^Game)->bool {return g.hatch.open || g.casework.page!=.NONE || g.inventory_open || g.objectives_open || g.item_use_open || g.search_open}
update_desk :: proc(g:^Game)->bool {
 p:=g.casework.page
 if p==.NONE{return false}
 close:=rl.IsKeyPressed(.ESCAPE)
 advance:=rl.IsKeyPressed(.ENTER)||rl.IsKeyPressed(.E)||rl.IsKeyPressed(.SPACE)
 switch p {
 case .PERSON:
   if advance {advance_person(g)} else if close {g.casework.page=.NONE}
 case .PAUSE:
   if advance || close {g.casework.page=.NONE}
   else if rl.IsKeyPressed(.G){cycle_guidance(g)}
   else if rl.IsKeyPressed(.V){g.reduced_fx=!g.reduced_fx}
   else if rl.IsKeyPressed(.M){g.casework.map_focus=g.room;g.casework.page=.MAP}
 case .MAP:
   if close||rl.IsKeyPressed(.M)||advance{g.casework.page=.NONE}
   else if rl.IsKeyPressed(.LEFT)||rl.IsKeyPressed(.RIGHT) {
       delta:=1;if rl.IsKeyPressed(.LEFT){delta=-1}
       for unused in 0..<ROOM_COUNT {g.casework.map_focus=Room_ID((int(g.casework.map_focus)+delta+ROOM_COUNT)%ROOM_COUNT)
           if g.explored_rooms[int(g.casework.map_focus)] {break}}
   }
 case .GUIDE:
   if close||rl.IsKeyPressed(.H)||rl.IsKeyPressed(.I){g.casework.page=.NONE}
   else if advance||rl.IsKeyPressed(.RIGHT){g.casework.guide_depth=min(3,g.casework.guide_depth+1)}
   else if rl.IsKeyPressed(.LEFT){g.casework.guide_depth=max(0,g.casework.guide_depth-1)}
 case .LOCK:
   if close||advance {g.casework.page=.NONE}
   else if rl.IsKeyPressed(.M){g.casework.map_focus=g.room;g.casework.page=.MAP}
 case .NONE:
 }
 return true
}
desk_frame :: proc(eyebrow,title:cstring){
 rl.DrawRectangle(0,0,1100,640,{5,11,14,193})
 rl.DrawRectangle(94,76,912,486,INK)
 rl.DrawRectangleLines(94,76,912,486,{85,110,115,255})
 rl.DrawRectangle(94,76,6,486,AMBER)
 rl.DrawText(eyebrow,122,99,13,AMBER)
 rl.DrawText(title,122,126,26,PAPER)
 rl.DrawLine(123,168,972,168,{73,93,98,255})
}
desk_footer :: proc(s:cstring){rl.DrawText(s,126,527,14,SLATE)}
draw_guide :: proc(g:^Game){
 s:=active_lead(g); l:=LEADS[s]
 desk_frame("FIELD GUIDE   /   INVESTIGATION PAUSED",l.title)
 draw_text_wrapped(l.clue,126,190,812,19,24,PAPER,2,g.resources.body)
 labels:=[3]cstring{"DESTINATION","POINT OF INTEREST","PROCEDURE"}
 values:=[3]cstring{room_name(l.room),l.object,l.action}
 for i in 0..<3 {
   y:=i32(242+i*81)
   if i<g.casework.guide_depth {rl.DrawText(labels[i],126,y,13,AMBER);draw_text_wrapped(values[i],126,y+23,800,18,22,PAPER,2,g.resources.body)}
 }
 if g.casework.guide_depth<3 {desk_footer("ENTER  Reveal one more detail       LEFT  Previous       H / ESC  Close")}
 else {desk_footer("All details shown       LEFT  Previous       H / ESC  Close")}
}
draw_access :: proc(g:^Game){
 desk_frame("ACCESS READER   /   INVESTIGATION PAUSED",room_name(g.casework.lock))
 steps:=gate_steps(g.room, g.casework.lock)
 first:=active_lead(g);seen:=false
 for s,i in steps {
   ok:=lead_done(g,s);mark:cstring="MISSING";c:=AMBER
   if ok {mark="READY";c=MINT} else if !seen {first=s;seen=true}
   y:=i32(183+i*30)
   rl.DrawText(mark,130,y,14,c);rl.DrawText(gate_label(s),244,y,16,PAPER)
 }
 // Trace a prerequisite that can actually be completed from this build state.
 if first==.ECHO && !lead_done(g,.WASH_BADGE) {first=.WASH_BADGE}
 if first==.SECURITY_DOOR && !lead_done(g,.BADGE){first=.BADGE}
 if first==.ARCHIVE_DOOR && !lead_done(g,.BRASS){first=.BRASS}

 rl.DrawText("NEXT LEAD",130,414,13,AMBER)
 draw_text_wrapped(rl.TextFormat("%s  /  %s",room_name(LEADS[first].room),LEADS[first].object),130,438,805,19,23,PAPER,2,g.resources.body)
 if g.room!=LEADS[first].room && !can_enter_room(g,LEADS[first].room){
    route:=active_lead(g);draw_text_wrapped(rl.TextFormat("First: %s / %s",room_name(LEADS[route].room),LEADS[route].object),130,480,795,14,17,MINT,2,g.resources.body)
 }
 desk_footer("E / ESC  Close       M  Open facility map")
}
MAP_AT := [Room_ID][2]i32{.ENTRANCE={0,0},.RECEPTION={1,0},.STORAGE={2,0},.BATHROOM={0,2},.SECURITY={1,1},.LABORATORY={2,1},.DETENTION={3,1},.ARCHIVE={1,2},.MAINTENANCE={3,2},.PROCESSING={4,2},.CONTAINMENT={3,3},.FINAL_AREA={4,3}}
MAP_NAME := [ROOM_COUNT]cstring{"Gate","Reception","Security","Archive","Lab","Detention","Maintenance","Processing","Containment","Mirror","Storage","Bathroom"}
map_pos :: proc(r:Room_ID)->(i32,i32){p:=MAP_AT[r];return 122+p[0]*170,194+p[1]*67}
draw_facility_map :: proc(g:^Game){
 desk_frame("FIELD SURVEY   /   INVESTIGATION PAUSED","Facility connections")
 known:[Room_ID]bool
 for p in PASSAGES {
    va,vb:=g.explored_rooms[int(p.a)],g.explored_rooms[int(p.b)]
    if !va && !vb {continue}
    if (p.a==.ENTRANCE || p.b==.ENTRANCE) && !g.hidden_stair_found {continue}
    known[p.a],known[p.b]=true,true
    ax,ay:=map_pos(p.a);bx,by:=map_pos(p.b)
    // The Archive service shaft runs outside the Security stack.
    if p.a==.RECEPTION && p.b==.ARCHIVE {
       for y:=ay+16;y<=by+16;y+=1 {rl.DrawPixel(ax-12,y,SLATE)}
       rl.DrawLine(ax-12,ay+16,ax,ay+16,SLATE);rl.DrawLine(ax-12,by+16,bx,by+16,SLATE)
    } else {rl.DrawLine(ax+64,ay+16,bx+64,by+16,SLATE)}
 }
 lead:=active_lead(g);known[g.room]=true
 next,_,has_next:=next_passage(g,LEADS[lead].room)
 for room in Room_ID {
    if !known[room]{continue}
    x,y:=map_pos(room); visited:=g.explored_rooms[int(room)]
    label:=MAP_NAME[int(room)];c:=SLATE;status:cstring="OPEN"
    if visited {status="VISITED"}
    _,_,accessible:=next_passage(g,room)
    if !accessible && room!=g.room {status="LOCKED";c=AMBER}
    if has_next && next==room && g.dispatch.mode!=.IMMERSIVE {status="NEXT EXIT";c=MINT}
    if room==g.room {status="YOU";c=MINT}
    rl.DrawRectangle(x,y,130,38,INK);rl.DrawRectangleLines(x,y,130,38,c)
    rl.DrawText(label,x+5,y+3,13,PAPER);rl.DrawText(status,x+5,y+21,10,c)
    if room==g.casework.map_focus{rl.DrawLine(x+2,y+38,x+127,y+38,PAPER)}
    if LEADS[lead].room==room{rl.DrawText("*",x+108,y+8,19,AMBER)}
 }
 focus:=g.casework.map_focus; poi:cstring="Surveyed passage"
 for s in Lead {if LEADS[s].room==focus && lead_done(g,s) {poi=LEADS[s].object}}
 if focus==.STORAGE && g.optional_photo {poi="Group photograph / personal effects"}
 if focus==.PROCESSING && g.processing_evidence {poi="Relay 3 incident report / far bank"}
 rl.DrawText(rl.TextFormat("Filed in %s  /  %s",MAP_NAME[int(focus)],poi),126,461,14,SLATE)
 draw_text_wrapped(rl.TextFormat("Lead  /  %s",LEADS[lead].object),126,490,810,15,18,PAPER,1,g.resources.body)
 desk_footer("M / ESC  Close       LEFT / RIGHT  Inspect visited rooms       *  Current lead")
}
draw_person_panel :: proc(g:^Game) {
 p:=g.casework.speaking;f:=PEOPLE[p]
 desk_frame("CASE INTERVIEW   /   SIMULATION PAUSED",f.name)
 draw_actor(g,int(p),0,{132,189,140,196})
 rl.DrawText(f.sign,166,399,17,AMBER)
 words:=[4]cstring{f.evidence,f.voice,f.finding,f.revisited}
 rl.DrawText(f.site,324,213,16,MINT)
 draw_text_wrapped(words[g.casework.speech],324,252,575,22,31,PAPER,6,g.resources.body)
 if g.casework.speech==2{rl.DrawText(item_def(f.reward).name,324,447,17,AMBER);desk_footer("E / ENTER  File encounter and take item")}else{desk_footer("E / ENTER  Continue       ESC  Return to room")}
}
draw_field_journal :: proc(g:^Game){
 if g.investigation_tab==1 {draw_evidence_pages(g);return}
 s:=active_lead(g);l:=LEADS[s]
 desk_frame("MARSHALL PD   /   CASE 04-17","Investigation log")
 rl.DrawText(l.title,126,192,21,PAPER)
 rl.DrawText(room_name(l.room),126,233,14,AMBER)
 draw_text_wrapped(l.clue,126,262,795,18,23,SLATE,2,g.resources.body)
 rl.DrawText(lead_location(g,s),126,315,16,MINT)
 for p in Person {
   x:=i32(126+int(p)*211);f:=PEOPLE[p];rl.DrawText(f.name,x,386,16,PAPER)
   state:cstring="Missing"
   if inventory_has(g,f.reward){if p==.LEAH {state="Located alive"}else{state="Identified"}}
   rl.DrawText(state,x,416,14,SLATE)
 }
 desk_footer("I  Close       RIGHT  Evidence index       TAB  Inventory")
}
draw_desk :: proc(g:^Game){
 switch g.casework.page {
 case .NONE:
 case .MAP:draw_facility_map(g)
 case .LOCK:draw_access(g)
 case .GUIDE:draw_guide(g)
 case .PERSON:draw_person_panel(g)
 case .PAUSE:
   desk_frame("FIELD RADIO   /   SIMULATION PAUSED","Investigation paused")
   rl.DrawText("WASD or arrows   Move",128,205,18,PAPER)
   rl.DrawText("E   Interact      Q   Cycle target      1 / 2 / 3   Carrier      F   Pulse",128,248,17,PAPER)
   rl.DrawText("I   Case log      TAB   Inventory      H   Guided lead      M   Facility map",128,290,17,PAPER)
   fx:cstring="Full";if g.reduced_fx{fx="Reduced"}
   rl.DrawText(rl.TextFormat("V   Effects: %s       Difficulty: %s",fx,field_difficulty(g.casework.difficulty)),128,346,17,MINT)
   rl.DrawText(rl.TextFormat("G   Route guidance: %s",GUIDANCE_NAME[g.dispatch.mode]),128,375,17,MINT)
   rl.DrawText("Checkpoints and case evidence last for this session.",128,404,16,SLATE)
   desk_footer("ESC / ENTER  Resume")
 }
}


draw_evidence_pages :: proc(g:^Game){
    desk_frame("CASE 04-17   /   FILED EXHIBITS","Evidence index")
    offset:=g.casework.evidence_page*4
    for i in 0..<4 {
        id:=Evidence_ID(offset+i)
        y:=i32(185+81*i)
        if !evidence_has(g,id){rl.DrawText("Unfiled exhibit",126,y,15,SLATE);continue}
        d:=evidence_def(id)
        rl.DrawText(d.title,126,y,18,AMBER);rl.DrawText(d.location,665,y,14,MINT)
        draw_text_wrapped(d.summary,126,y+25,825,14,17,PAPER,3,g.resources.body)
    }
    desk_footer(rl.TextFormat("UP / DOWN  Page %d of 3       LEFT  Current lead       I  Close",g.casework.evidence_page+1))
}
