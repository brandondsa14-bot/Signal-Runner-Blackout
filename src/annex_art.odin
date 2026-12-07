// annex_art.odin — Draws the actor sprites, Stalker, title screen, locker view, scanner bench and room material overlays. Presentation only; interaction rules live elsewhere.

package main

import rl "vendor:raylib"

draw_actor :: proc(g:^Game,row,frame:int,dst:rl.Rectangle,flip:=false){
 src:=rl.Rectangle{f32(frame%4*32),f32(row*44),32,44}
 if flip {src.width=-32}
 rl.DrawTexturePro(g.resources.actors,src,dst,{},0,rl.WHITE)
}
draw_person_site :: proc(g:^Game,e:^Entity){
 p:=person_for_room(g.room);x,y:=e.position.x,e.position.y
 if p==.LEAH && inventory_has(g,.HANDSET){
    rl.DrawRectangle(i32(x),i32(y+36),38,4,MINT);return
 }
 if p==.LEAH {
    draw_actor(g,int(p),int(g.world_time*1.5)%4,{x,y,37,49})
 }else{
    rl.DrawRectangle(i32(x-5),i32(y+14),56,30,{45,55,56,255})
    rl.DrawRectangle(i32(x-5),i32(y+39),56,5,{26,35,38,255})
    rl.DrawTexturePro(g.resources.actors,{0,f32(int(p)*44),32,44},{x+45,y+11,30,44},{},90,rl.WHITE)
    rl.DrawRectangle(i32(x+5),i32(y+20),15,15,{94,110,106,255})
 }
 rl.DrawRectangle(i32(x),i32(y-14),51,13,INK);rl.DrawText(PEOPLE[p].sign,i32(x+4),i32(y-12),10,AMBER)
}
draw_room_landmark :: proc(g:^Game){
 // Wall-mounted plates / bench fixtures; footprints come from the level data.
 if g.resources.architecture.id==0 && g.room!=.BATHROOM {
 pos:=[11][2]i32{{190,164},{675,253},{470,154},{350,175},{472,309},{158,163},{746,151},{812,149},{435,237},{431,290},{418,165}}
 at:=pos[int(g.room)]
 rl.DrawTexturePro(g.resources.fixtures,{0,f32(int(g.room)*32),44,32},{f32(at[0]),f32(at[1]),65,45},{},0,rl.WHITE)
 }
 if g.room==.ENTRANCE {
   for i in 0..<36 {y:=(i32(i*27)+i32(g.world_time*75))%390; x:=i32(728+i*39%306);rl.DrawLine(x,142+y,x-2,147+y,{142,174,178,68})}
 }
 if g.case_transmitted {
   if g.room==.ENTRANCE {draw_actor(g,3,int(g.world_time*2)%4,{192,227,32,44})}
   if next,_,ok:=next_passage(g,.ENTRANCE);ok {
      for i in 0..<g.entity_count {e:=&g.entities[i];if e.kind!=.DOOR_TRIGGER||e.target_room!=next{continue}
        r:=entity_rect(e);rl.DrawRectangleLinesEx(r,4,MINT)
        rl.DrawText("EXIT",clamp(i32(r.x),85,965),clamp(i32(r.y)-14,115,528),14,MINT)
      }
   }
   rl.DrawRectangle(72,103,13,4,AMBER);rl.DrawRectangle(1012,103,13,4,AMBER)
 }
}
draw_stalker_sprite :: proc(g:^Game){
 e:=&g.enemy
 if link_evasion(g) {draw_shell_actor(g);return}
 rate:f32=2
 #partial switch e.state {case .CHASE:rate=9;case .PATROL,.INVESTIGATE,.SEARCH:rate=4;case .ALERT,.SUSPICIOUS:rate=6;case:}
 x,y:=e.position.x,e.position.y
 rl.DrawEllipse(i32(x+19),i32(y+49),18,5,{10,18,21,145})
 draw_actor(g,5,int(g.world_time*rate)%4,{x-4,y-10,45,61},e.velocity.x<0)
 if e.state==.SUSPICIOUS||e.state==.ALERT{rl.DrawText("!",i32(x+19),i32(y-14),17,AMBER)}
}
render_dispatch_title :: proc(g:^Game){
 rl.ClearBackground(INK)
 draw_scene_art(g,3,g.world_time)
 rl.DrawRectangle(0,75,1100,400,{6,14,18,118})
 rl.DrawRectangle(63,202,5,113,AMBER)
 rl.DrawText("MARSHALL POLICE   /   MISSING PERSONS UNIT",85,197,15,AMBER)
 rl.DrawText("SIGNAL RUNNER",80,230,54,PAPER)
 rl.DrawText("BLACKOUT",84,289,28,MINT)
 rl.DrawText("02:14    ST. MERCY CEMETERY",65,34,16,SLATE)
 rl.DrawText("ENTER   Open case 04-17",66,495,25,PAPER)
 rl.DrawText(rl.TextFormat("LEFT / RIGHT    Difficulty: %s",field_difficulty(g.casework.difficulty)),66,551,17,AMBER)
 label:cstring="Full";if g.reduced_fx {label="Reduced"}
 rl.DrawText(rl.TextFormat("G    Route guidance: %s",GUIDANCE_NAME[g.dispatch.mode]),66,585,16,MINT)
 rl.DrawText(rl.TextFormat("J    Objective marker: %s",MARKER_NAMES[g.bearing.pref]),66,615,15,SLATE)
 rl.DrawText(rl.TextFormat("V    Horror effects: %s",label),528,585,15,SLATE)
 notes:=[Difficulty]cstring{.FIELD="Standard pursuit and search.",.STORY="Slower pursuit. All puzzles and encounters retained.",.NIGHT="Faster pursuit. Break sight early."}
 rl.DrawText(notes[g.casework.difficulty],528,554,16,SLATE)
}
draw_locker_view :: proc(g:^Game){
 rl.DrawRectangle(62,102,977,444,{13,21,24,158})
 for i in 0..<7{rl.DrawRectangle(72,i32(128+i*52),957,28,{12,19,23,225})}
 t:cstring="The corridor is quiet"
 if g.enemy.active||g.enemy.cross_room_pending{t="You hear movement outside"}
 rl.DrawRectangle(267,359,566,80,INK)
 rl.DrawText(t,291,373,20,PAPER);rl.DrawText("E  Leave locker",292,409,15,MINT)
}


draw_carrier_bench :: proc(g:^Game,e:^Entity){
    x,y:=i32(e.position.x),i32(e.position.y)
    rl.DrawRectangle(x,y,88,42,{38,56,61,255});rl.DrawRectangleLines(x,y,88,42,SLATE)
    rl.DrawText("CARRIER TEST",x+5,y-14,11,PAPER)
    for m in Scanner_Mode {
        col:=x+7+i32(int(m))*26
        c:=scanner_color(m);rl.DrawRectangle(col,y+7,17,17,INK)
        if g.reception_power && int(m)<=g.casework.induction {rl.DrawRectangleLines(col,y+7,17,17,c)}
        rl.DrawText(rl.TextFormat("%d",int(m)+1),col+5,y+10,10,PAPER)
        if int(m)<g.casework.induction {rl.DrawRectangle(col,y+30,17,4,MINT)}
    }
}

draw_room_materials :: proc(g:^Game) {
    // The material is inset to the inner wall. Every solid furnishing casts a
    // contact shadow from the same rectangle that collision uses.
    rl.DrawTexturePro(g.resources.materials,{0,f32(int(g.room)*240),500,240},{75,110,950,430},{},0,rl.WHITE)
    for i in 0..<g.entity_count {
        e:=&g.entities[i]
        if e.kind!=.BLOCKER {continue}
        r:=entity_rect(e)
        rl.DrawRectangleRec({r.x+4,r.y+5,r.width,r.height},{17,24,27,101})
        face:=rl.Color{60,71,73,255}
        if g.room==.ARCHIVE || g.room==.STORAGE {face={85,65,52,255}}
        if g.room==.LABORATORY {face={107,124,124,255}}
        rl.DrawRectangleRec(r,face)
        rl.DrawRectangleLinesEx(r,2,{38,46,48,255})
        rl.DrawRectangle(i32(r.x)+2,i32(r.y+r.height)-6,i32(r.width)-4,4,{43,53,56,230})
    }
}
