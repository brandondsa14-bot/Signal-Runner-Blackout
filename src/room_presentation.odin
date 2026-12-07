// room_presentation.odin — Room-specific visual instruments, architectural doors and active lighting. Draws progress-dependent cues on top of the level art.

package main

import rl "vendor:raylib"
import "core:math"

// Fixed architecture is painted in the same coordinate system as the level JSON.
// Moving parts, statuses, collectibles and all E-targets remain live.
room_plate :: proc(g:^Game,index:int,alpha:u8=255) {
    source:=rl.Rectangle{f32(index%3*550),f32(index/3*320),550,320}
    rl.DrawTexturePro(g.resources.architecture,source,{0,0,1100,640},{},0,{255,255,255,alpha})
}
world_tag :: proc(x,y:i32,text:cstring,colour:rl.Color) {
    width:=rl.MeasureText(text,11)+10
    rl.DrawRectangle(x,y,width,16,{25,35,37,242})
    rl.DrawRectangle(x,y,2,16,colour)
    rl.DrawText(text,x+5,y+3,11,colour)
}
service_lights :: proc(x,y,completed,total:i32){
    for i:i32=0;i<total;i+=1{
        c:=rl.Color{77,87,83,255};if i<completed {c=MINT}
        rl.DrawRectangle(x+i*13,y,8,5,c)
    }
}
reed_panel :: proc(x,y,w,h:i32){
    rl.DrawRectangle(x,y,w,h,{37,49,50,255})
    rl.DrawRectangleLines(x,y,w,h,{112,122,109,255})
    rl.DrawRectangle(x+4,y+3,w-8,3,{133,140,123,255})
    for j:i32=0;j<4;j+=1{rl.DrawRectangle(x+6+j*5,y+h-7,3,2,{117,121,100,255})}
}
room_instruments :: proc(g:^Game) {
    switch g.room {
    case .ENTRANCE:
        if g.hidden_stair_found {
            rl.DrawRectangle(956,230,49,59,{20,29,31,255})
            for i:i32=0;i<6;i+=1 {
                rl.DrawRectangle(963,235+7*i,34,4,{78,87,83,255})
            }
        }
        if g.red_signal_on {world_tag(328,390,"PASS",MINT)}
    case .RECEPTION:
        if g.reception_power {
            world_tag(878,515,"POWER ON",MINT)
        }else{world_tag(875,515,"20A FUSE",NOTE_LIGHT[.RED])}
    case .SECURITY:
        world_tag(474,291,"FREQUENCY ROUTER",MINT)
        service_lights(512,340,i32(g.security_sequence_step),4)
    case .ARCHIVE:
        if g.archive_code_known {world_tag(897,176,"7 - 3 - 1",NOTE_LIGHT[.BLUE])}
        else{rl.DrawLine(907,187,953,183,{149,162,149,255});rl.DrawLine(919,190,947,188,{108,125,117,255})}
        world_tag(483,335,"INTAKE INDEX",AMBER)
    case .LABORATORY:
        letters:=[3]cstring{"A","B","C"}
        solved:=[3]bool{g.lab_receiver_a,g.lab_receiver_b,g.lab_receiver_c}
        modes:=[3]Scanner_Mode{.BLUE,.RED,.YELLOW}
        for i in 0..<3{
            x:=i32(300+i*225)
            draw_receiver_status(x,165,solved[i],modes[i])
            if solved[i] {world_tag(x-2,145,"LINKED",MINT)}
            else if g.lab_audio_log {
                labels:=[3]cstring{"A  2 BLUE > E","B  1 RED > E","C  3 YELLOW > E"}
                world_tag(x-19,145,labels[i],NOTE_LIGHT[modes[i]])
            } else {world_tag(x+11,145,letters[i],PAPER)}
        }
    case .DETENTION:
        reed_panel(175,430,125,65)
        label:cstring="CELL LOCK BUS";ink:=AMBER
        if g.detention_locks_bypassed {label="BUS RELEASED";ink=MINT}
        else if g.archive_code_known && g.security_keycard {label="3 YELLOW > F";ink=NOTE_LIGHT[.YELLOW]}
        world_tag(183,448,label,ink)
    case .MAINTENANCE:
        reed_panel(789,168,99,62)
        label:cstring="R3 / SEALED";ink:=AMBER
        if g.maintenance_panel_open {label="R3  1 RED > F";ink=NOTE_LIGHT[.RED]}
        if g.maintenance_online {label="R3 / ONLINE";ink=MINT}
        world_tag(796,187,label,ink)
        rl.DrawRectangle(545,436,25,53,{88,102,97,255});rl.DrawCircle(558,448,13,{118,101,77,255})
        rl.DrawCircleLines(558,448,11,AMBER);world_tag(532,499,"STEAM",SLATE)
    case .PROCESSING:
        rl.DrawRectangle(430,270,240,100,{37,68,60,255})
        if g.processing_bridge_extended {
            rl.DrawRectangle(430,270,240,100,{83,92,86,255})
            for x:i32=436; x<665; x+=15 {
                rl.DrawLine(x,273,x,366,{47,61,62,255})
                rl.DrawLine(x+2,273,x+2,366,{112,117,102,255})
            }
            for y in ([2]i32{270,363}){rl.DrawRectangle(430,y,240,5,{169,146,86,255})}
        }else {
            for y:i32=280;y<368;y+=13{rl.DrawLine(444,y,651,y-2,{65,96,79,255})}
            world_tag(501,309,"RETRACTED",NOTE_LIGHT[.RED])
        }
        reed_panel(780,255,110,70)
        if g.processing_bridge_extended {world_tag(788,264,"EXTENDED",MINT)}
        else if note_known(g,.BRIDGE) {
            if g.processing_console_step==0 {world_tag(788,264,"2 BLUE > E",NOTE_LIGHT[.BLUE])}
            else {world_tag(788,264,"3 YELLOW > E",NOTE_LIGHT[.YELLOW])}
        } else {world_tag(788,264,"BRIDGE DRIVE",SLATE)}
        service_lights(795,293,i32(g.processing_console_step),2)
    case .CONTAINMENT:
        draw_containment_node(180,320,g.containment_node_a,.YELLOW,"A")
        draw_containment_node(520,430,g.containment_node_b,.BLUE,"B")
        draw_containment_node(860,320,g.containment_node_c,.RED,"C")
        world_tag(522,368,"C-17",AMBER)
        if !g.containment_solved {
            world_tag(388,133,rl.TextFormat("LINK 3 NODES  /  %d/3  /  ANY ORDER",node_count(g)),MINT)
        } else if !g.has_experiment_log {
            world_tag(388,133,"NODES LINKED / READ C-17 ARCHIVE",MINT)
        } else if passage_open(g,.CONTAINMENT,.FINAL_AREA) {
            world_tag(388,133,"ARCHIVE FILED / SOUTH EXIT READY",MINT)
        } else {world_tag(388,133,"ARCHIVE FILED / CHECK CASE REQUIREMENTS",MINT)}
        focus:=pulse_node_index(g)
        for i in 0..<g.entity_count {
            e:=&g.entities[i]
            mode,done,id,key:=node_info(g,e.kind)
            if id=="" || !e.active {continue}
            x,y:=i32(e.position.x),i32(e.position.y)
            if done {world_tag(x+2,y+59,"LINKED",MINT)}
            else if i==focus && !g.exit_run.live {
                if note_known(g,.NODES) || g.dispatch.mode==.ASSISTED {
                    world_tag(x-10,y+59,rl.TextFormat("%s > F",key),scanner_color(mode))
                } else {world_tag(x,y+59,"F  LINK",PAPER)}
            }
        }
    case .FINAL_AREA:
        s:cstring="ENCRYPTED";c:=NOTE_LIGHT[.BLUE]
        if g.final_decrypted {s,c="CHANNEL OPEN",MINT}
        world_tag(499,304,s,c)
    case .STORAGE:world_tag(682,251,"PERSONAL EFFECTS",AMBER)
    case .BATHROOM:
        if !inventory_has(g,.RELAY_BADGE) {
            // Brass lanyard showing in the mirror door.
            rl.DrawLine(895,185,900,197,AMBER);rl.DrawLine(906,184,900,197,AMBER)
            rl.DrawRectangle(895,197,11,7,AMBER);rl.DrawRectangle(897,199,5,2,INK)
        }
    }
}
architectural_door :: proc(g:^Game,e:^Entity) {
    r:=entity_rect(e);x,y,w,h:=i32(r.x),i32(r.y),i32(r.width),i32(r.height)
    ink:=NOTE_LIGHT[.RED];if can_enter_room(g,e.target_room){ink=MINT}
    if w>h {
        rl.DrawRectangle(x+w-26,y+7,16,16,INK)
        rl.DrawRectangle(x+w-23,y+10,10,4,ink)
        if is_archive_reader(g,e) {
            if hatch_unlocked(g) {
                // The split panels retract into their jambs. Keep the frame and sill visible.
                gap:=w/3
                left:=x+(w-gap)/2
                rl.DrawRectangle(left,y+5,gap,h-9,{19,31,33,255})
                rl.DrawRectangle(left-3,y+6,3,h-11,{99,115,107,255})
                rl.DrawRectangle(left+gap,y+6,3,h-11,{99,115,107,255})
                rl.DrawRectangle(left+3,y+h-8,gap-6,2,{111,137,124,255})
            }
            world_tag(x+6,y+6,"M-04",AMBER)
            service_lights(x+57,y+14,i32(g.hatch.completed),3)
        } else if g.room==.ARCHIVE && e.target_room==.BATHROOM {world_tag(x+12,y+7,"STAFF BATHROOM",SLATE)}
    } else {
        rl.DrawRectangle(x+7,y+h-24,16,16,INK)
        rl.DrawRectangle(x+10,y+h-21,10,4,ink)
    }
    if g.room==.RECEPTION{
        name:=room_name(e.target_room);tw:=rl.MeasureText(name,11)+10
        tx:=clamp(x+w/2-tw/2,80,1020-tw)
        world_tag(tx,y+h/2-7,name,PAPER)
    }
}
draw_active_lighting :: proc(g:^Game) {
    // Subtle additive light at mounted fixtures. Peaks are bounded and reduced FX is steady.
    lights := [Room_ID][2]i32{.ENTRANCE={224,622},.RECEPTION={254,835},.SECURITY={222,870},
        .ARCHIVE={230,867},.LABORATORY={298,838},.DETENTION={198,897},.MAINTENANCE={240,855},
        .PROCESSING={225,874},.CONTAINMENT={240,835},.FINAL_AREA={219,864},.STORAGE={222,849},.BATHROOM={274,877}}
    if g.room==.ENTRANCE {return}
    c:=rl.Color{242,200,143,255}
    if g.room==.LABORATORY || g.room==.BATHROOM || g.room==.SECURITY || g.room==.FINAL_AREA {c={153,224,213,255}}
    if g.case_transmitted || g.room==.DETENTION || g.room==.CONTAINMENT || g.room==.RECEPTION && !g.reception_power {c={240,99,70,255}}
    if g.exit_run.live && g.exit_run.left>20 {c=AMBER}
    for lx,i in lights[g.room] {
        a:f32=38 // Reduced: steady, brighter landmarks without pulsing.
        if !g.reduced_fx {
            a=27
            a+=5*math.sin(g.world_time*2.2+f32(i))
            if g.case_transmitted {a+=12*(1+math.sin(g.world_time*2.8));if g.exit_run.live && g.exit_run.left<=10 {a+=24}}
            if g.room==.RECEPTION && g.reception_power_flicker>0 {a+=12*math.sin(g.world_time*16)}
        }
        warm:=c;warm.a=u8(a);edge:=c;edge.a=0
        rl.BeginScissorMode(50,85+i32(WORLD_OFFSET_Y),1000,480)
        rl.DrawCircleGradient({f32(lx),106},77,warm,edge)
        rl.EndScissorMode()
    }
}
