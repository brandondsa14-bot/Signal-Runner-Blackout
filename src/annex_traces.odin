// annex_traces.odin — Draws environmental traces and pools that visually communicate the facility incident. These details contribute atmosphere rather than collision geometry.

package main

import rl "vendor:raylib"

// Render-only marks on the masonry and floor. No entities, RNG or resources.
annex_traces :: proc(g:^Game) {
    ink:=rl.Color{100,29,24,179}
    faded:=rl.Color{86,32,29,116}
    hand := proc(x,y:i32,c:rl.Color) {
        rl.DrawEllipse(x,y,6,5,c)
        for i:i32=0;i<4;i+=1 {
            h:=i32(12)-abs(i-2)*2
            rl.DrawLineEx({f32(x-5+i*3),f32(y-2)},{f32(x-6+i*4),f32(y-h)},2,c)
        }
        rl.DrawLineEx({f32(x+3),f32(y)},{f32(x+10),f32(y-5)},3,c)
        rl.DrawRectangle(x-3,y+3,2,10,c);rl.DrawRectangle(x+2,y+4,1,6,c)
    }
    switch g.room {
    case .ENTRANCE:hand(676,250,faded)
    case .RECEPTION:hand(601,109,ink)
    case .SECURITY:hand(1010,261,ink)
    case .BATHROOM:
        hand(804,205,ink)
        rl.DrawEllipse(777,264,31,9,{65,98,101,94})
    case .STORAGE:
        for i:i32=0;i<4;i+=1 {rl.DrawLine(803+i*4,385,812+i*4,370,{187,151,111,121})}
    case .ARCHIVE:trace_pool(948,251)
    case .LABORATORY:trace_pool(273,468)
    case .MAINTENANCE:trace_pool(923,318)
    case .PROCESSING:
        for i:i32=0;i<6;i+=1 {rl.DrawRectangle(684+i*4,371,2,4+(i*7)%18,{115,68,39,153})}
    case .CONTAINMENT:
        hand(709,362,ink)
        for j:i32=0;j<3;j+=1 {rl.DrawLine(680,396+j*4,750+j*6,440+j*4,faded)}
    case .DETENTION:hand(894,257,ink)
    case .FINAL_AREA:hand(379,110,faded)
    }
    if g.room==.RECEPTION || g.room==.DETENTION {
        x:=i32(644);y:=i32(193)
        if g.room==.DETENTION {x=832;y=332}
        for i:i32=0;i<5;i+=1 {
            c:=faded;c.a=u8(155-i*23)
            px:=x-i*16;py:=y+i*10+(i%2)*8
            rl.DrawEllipse(px,py,3,5,c);rl.DrawCircle(px+1,py+7,2,c)
        }
    }
}
trace_pool :: proc(x,y:i32) {
    rl.DrawEllipse(x,y,17,6,{75,21,21,160})
    rl.DrawEllipse(x-12,y+3,10,4,{90,20,19,144})
    for i:i32=1;i<=6;i+=1 {
        rl.DrawCircle(x-i*6,y+(i*11)%15, f32(1+i%3),{102,30,25,142})
    }
}
