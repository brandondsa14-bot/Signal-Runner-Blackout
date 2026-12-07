// field_desk.odin — Modal investigation interfaces: pause, facility map, access readouts, field journal and evidence. Reports whether a modal consumes input so world simulation can pause.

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
modal_active :: proc(g:^Game)->bool {return g.scene.kind!=.NONE || g.stations.open!=.NONE || link_modal(g) || g.hatch.open || g.casework.page!=.NONE || g.inventory_open || g.objectives_open || g.item_use_open || g.search_open}
// Return true when a modal screen consumes the frame, preventing world updates.
update_desk :: proc(g:^Game)->bool {
 p:=g.casework.page
 if p==.NONE{return false}
 close:=rl.IsKeyPressed(.ESCAPE)
 advance:=rl.IsKeyPressed(.ENTER)||rl.IsKeyPressed(.E)||rl.IsKeyPressed(.SPACE)
 switch p {
 case .NOTES:
   if close || rl.IsKeyPressed(.N) {g.casework.page=.NONE}
   else if rl.IsKeyPressed(.I) {g.casework.page=.NONE;g.objectives_open=true}
   else if rl.IsKeyPressed(.UP) {g.casework.notes_tab=(g.casework.notes_tab+2)%3}
   else if rl.IsKeyPressed(.DOWN) {g.casework.notes_tab=(g.casework.notes_tab+1)%3}
   else if g.casework.notes_tab==0 {
       if advance || rl.IsKeyPressed(.RIGHT) {
           if g.casework.guide_depth<3 {
               g.casework.guide_depth+=1
               if !g.casework.notes_hint_recorded {telemetry_record_hint(g);g.casework.notes_hint_recorded=true}
           }
       } else if rl.IsKeyPressed(.LEFT) {g.casework.guide_depth=max(0,g.casework.guide_depth-1)}
   } else if g.casework.notes_tab==1 {
       if rl.IsKeyPressed(.LEFT) {g.note_cursor=Note((int(g.note_cursor)+len(Note)-1)%len(Note))}
       else if rl.IsKeyPressed(.RIGHT) {g.note_cursor=Note((int(g.note_cursor)+1)%len(Note))}
   } else {
       if rl.IsKeyPressed(.LEFT) {g.casework.notes_evidence_page=max(0,g.casework.notes_evidence_page-1)}
       else if rl.IsKeyPressed(.RIGHT) {g.casework.notes_evidence_page=min(2,g.casework.notes_evidence_page+1)}
   }
 case .PERSON:
   if g.stations.witness_choice {witness_input(g,advance,close);return true}
   if advance {advance_person(g)} else if close {g.casework.page=.NONE}
 case .PAUSE:
   if rl.IsKeyPressed(.ENTER) || close {g.casework.page=.NONE}
   else if rl.IsKeyPressed(.TAB){g.casework.pause_tab=1-g.casework.pause_tab}
   else if g.casework.pause_tab==0 && rl.IsKeyPressed(.LEFT){g.score.music=max(0,g.score.music-1)}
   else if g.casework.pause_tab==0 && rl.IsKeyPressed(.RIGHT){g.score.music=min(10,g.score.music+1)}
   else if g.casework.pause_tab==0 && rl.IsKeyPressed(.A){g.score.fx=max(0,g.score.fx-1);mix_fx(g);rl.PlaySound(g.resources.radio_tick)}
   else if g.casework.pause_tab==0 && rl.IsKeyPressed(.D){g.score.fx=min(10,g.score.fx+1);mix_fx(g);rl.PlaySound(g.resources.radio_tick)}
   else if g.casework.pause_tab==0 && rl.IsKeyPressed(.UP){g.casework.pause_row=(g.casework.pause_row+3)%4}
   else if g.casework.pause_tab==0 && rl.IsKeyPressed(.DOWN){g.casework.pause_row=(g.casework.pause_row+1)%4}
   else if g.casework.pause_tab==0 && rl.IsKeyPressed(.SPACE){pause_choice(g,g.casework.pause_row)}
   else if rl.IsKeyPressed(.K){pause_choice(g,3)}
   else if rl.IsKeyPressed(.G){cycle_guidance(g)}
   else if rl.IsKeyPressed(.J){cycle_marker(g)}
   else if rl.IsKeyPressed(.X) && link_evasion(g) {end_link(g);g.casework.page=.NONE}
   else if rl.IsKeyPressed(.V){cycle_horror(g)}
   else if rl.IsKeyPressed(.M){g.casework.map_focus=g.room;g.casework.page=.MAP}
 case .MAP:
   if close||rl.IsKeyPressed(.M)||advance{g.casework.page=.NONE}
   else if rl.IsKeyPressed(.LEFT)||rl.IsKeyPressed(.RIGHT) {
       delta:=1;if rl.IsKeyPressed(.LEFT){delta=-1}
       for unused in 0..<ROOM_COUNT {g.casework.map_focus=Room_ID((int(g.casework.map_focus)+delta+ROOM_COUNT)%ROOM_COUNT)
           if g.explored_rooms[int(g.casework.map_focus)] {break}}
   }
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
 s:=active_lead(g);l:=LEADS[s]
 desk_frame("MARSHALL PD / NOTES / CURRENT LEAD",l.title)
 draw_text_wrapped(l.clue,126,215,812,18,21,PAPER,2,g.resources.body)
 labels:=[3]cstring{"DESTINATION","POINT OF INTEREST","PROCEDURE"}
 procedure:=l.action
 if n,has:=note_for_lead(s);has && !note_known(g,n) {procedure=FIELD_NOTES[n].source}
 if s==.ROUTER && g.security_sequence_step==4 && !g.security_keycard {procedure="Press E at the router to resume the rover. Tune on rings. Press E at the card, then again at the freight dock marked X."}
 values:=[3]cstring{room_name(l.room),l.object,procedure}
 for i in 0..<3 {
   y:=i32(269+i*75)
   if i<g.casework.guide_depth {rl.DrawText(labels[i],126,y,13,AMBER);draw_text_wrapped(values[i],126,y+18,820,17,20,PAPER,3,g.resources.body)}
 }
 desk_footer("ENTER / RIGHT Reveal clue     LEFT Previous     I Log     N / ESC Close")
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
    if has_next && next==room && marker_visible(g) {status="NEXT EXIT";c=MINT}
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
draw_field_journal :: proc(g:^Game){
 if g.investigation_tab==1 {draw_evidence_pages(g);return}
 s:=active_lead(g);l:=LEADS[s]
 desk_frame("MARSHALL PD  /  CASE 04-17","Find all four. Bring survivors home.")
 panel_type(g,rl.TextFormat("%d / 4 accounted for",i32(filed_people(g))),740,132,17,MINT)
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
 desk_footer("I  Close       RIGHT  Evidence index       N  Notes       TAB  Inventory")
}
draw_desk :: proc(g:^Game){
 switch g.casework.page {
 case .NONE:
 case .NOTES:draw_note_book(g)
 case .MAP:draw_facility_map(g)
 case .LOCK:draw_access(g)
 case .PERSON:draw_person_panel(g)
 case .PAUSE:
   draw_pause_radio(g)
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
