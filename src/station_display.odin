// station_display.odin — Draws the station minigame interface, including controls and current station state. Simulation is handled by field_stations.odin.

package main

import rl "vendor:raylib"

draw_station :: proc(g:^Game) {
    if g.stations.open!=.VENT {draw_carrier_lock(g);return}
    s:=&g.stations
    rl.ClearBackground(INK)
    rl.DrawRectangle(24,22,1052,598,{24,38,43,255})
    panel_type(g,"SECURITY  /  TETHER CAMERA 02",54,40,17,MINT)
    title:cstring="01   Recover the security card";if s.cargo {title="02   Bring the card to the freight dock"}
    panel_type(g,title,52,68,30,PAPER)
    for row,y in VENT_MAP {
        for x in 0..<len(row) {
            ch:=row[x];px:=i32(56+x*33);py:=i32(125+y*33)
            bg:=rl.Color{49,68,72,255};if ch=='#' {bg={24,35,39,255}}
            rl.DrawRectangle(px,py,32,32,bg)
            if ch=='#' {rl.DrawLine(px+3,py+3,px+28,py+3,{48,61,64,255});continue}
            if rover_bay(ch) {rl.DrawCircleLines(px+16,py+16,13,MINT)}
            if ch=='@' {rl.DrawCircle(px+16,py+16,4,MINT)}
            if ch=='S' {rl.DrawText("S",px+12,py+10,14,PAPER)}
            if ch=='K' {if !s.cargo {rl.DrawRectangle(px+6,py+10,20,12,AMBER);rl.DrawRectangle(px+9,py+13,13,2,INK)}}
            if ch=='X' {rl.DrawRectangleLines(px+5,py+5,23,23,MINT);rl.DrawText("X",px+11,py+9,16,PAPER)}
            if ch=='O'||ch=='+' {
                locked:=ch=='O'&&s.cargo || ch=='+'&&!s.cargo
                if locked {for i in 0..<4 {rl.DrawRectangle(px+4+i32(i)*7,py+3,3,26,SLATE)}}
                else {rl.DrawRectangle(px+1,py+1,5,6,MINT);rl.DrawRectangle(px+25,py+25,5,6,MINT)}
            }
            if ch>='1' && ch<='3' {
                n:=int(ch-'0');col:=NOTE_LIGHT[Scanner_Mode(n-1)]
                if n!=s.vent_band {for j in 0..<3 {rl.DrawLine(px+3,py+6+i32(j*9),px+29,py+6+i32(j*9),col)}}
                else {rl.DrawRectangleLines(px+3,py+3,26,26,col)}
                rl.DrawRectangle(px+10,py+6,13,20,INK);rl.DrawText(rl.TextFormat("%d",i32(n)),px+12,py+9,15,col)
            }
        }
    }
    x:=i32(56+s.vent.x*33);y:=i32(125+s.vent.y*33)
    rl.DrawRectangle(x+3,y+5,5,23,INK);rl.DrawRectangle(x+24,y+5,5,23,INK)
    rl.DrawRectangle(x+7,y+8,18,16,PAPER);rl.DrawRectangle(x+12,y+10,8,6,NOTE_LIGHT[.BLUE])
    if s.cargo {rl.DrawRectangle(x+9,y+21,13,4,AMBER)}
    panel_type(g,"TETHER TELEMETRY",720,129,18,AMBER)
    for m in Scanner_Mode {i:=int(m);y0:=i32(169+43*i);col:=NOTE_LIGHT[m]
        rl.DrawRectangle(719,y0,301,33,INK);note_mark(742,y0+22,m,col)
        panel_type(g,rl.TextFormat("%d   %s",i32(i+1),PITCHES[m]),768,y0+4,18,col)
        if s.vent_band==i+1 {rl.DrawRectangle(1008,y0+3,5,26,MINT)}
    }
    draw_text_wrapped("Ring = tuning pad. Stripes = live beam. Change band on a ring. The card and dock also tune.",720,317,298,18,24,PAPER,5,g.resources.body)
    panel_type(g,"Gold card   /   X extraction dock",720,445,16,MINT)
    if s.status!=nil {draw_text_wrapped(s.status,57,497,960,17,22,AMBER,2,g.resources.body)}
    panel_type(g,"Arrows / WASD   Drive       1  2  3   Tune       E   Pick up / dock       B   Route tip",56,558,18,PAPER)
    panel_type(g,"Esc   Leave with progress       R   Rewind this leg",57,592,15,SLATE)
    if s.rover_phase!=.DRIVE {
        rl.DrawRectangle(108,212,883,221,INK);rl.DrawRectangleLines(108,212,883,221,MINT)
        docking:=s.rover_phase==.EXTRACT
        label:cstring="DEPLOYMENT   /   CAMERA LIVE";words:cstring="The scanner couples to a police inspection rover. Its tether fits through the vents. The officer stays here."
        if docking {label="EXTRACTION   /   TETHER IN";words="Cargo seal verified. The service hatch opens and the officer takes the security keycard."}
        panel_type(g,label,164,240,23,MINT);draw_text_wrapped(words,164,284,758,22,29,PAPER,3,g.resources.body)
        progress:=min(1,s.rover_time/1.4)
        rl.DrawRectangle(164,368,750,4,SLATE);rl.DrawRectangle(164,368,i32(progress*750),4,AMBER)
        if docking {progress=1-progress}
        dx:=i32(progress*724)+164
        rl.DrawRectangle(dx,351,27,16,PAPER);rl.DrawRectangle(dx+4,355,8,8,ROUTE_BLUE)
        if docking {rl.DrawRectangle(dx+14,349,13,7,AMBER)}
        panel_type(g,"Enter   Continue",164,389,16,PAPER)
    }
}

