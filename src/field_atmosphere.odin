// field_atmosphere.odin — Positional audio, environmental echoes, incident traces and noise distractions. Ringing a fixture can influence the Stalker; audio gain depends on distance and position.

package main

import rl "vendor:raylib"

Accent :: enum { DRIP, VENT, CONTACTOR }
Room_Acoustics :: struct {lure_cooldown:f32,memory_time:f32,count:int, accent_active:bool, echo_time:f32, echo_position:rl.Vector2}
Sound_Anchor :: struct {type:Accent, position:rl.Vector2, volume:f32}
// No fixture accent in the exterior, Archive, Storage or quiet evidence room.
ROOM_SOUND := [Room_ID]Sound_Anchor{
    .RECEPTION={.CONTACTOR,{905,482},0.38}, .SECURITY={.VENT,{870,155},0.38},
    .LABORATORY={.VENT,{226,335},0.31}, .DETENTION={.DRIP,{887,197},0.37},
    .MAINTENANCE={.CONTACTOR,{841,209},0.53}, .PROCESSING={.VENT,{244,191},0.47},
    .CONTAINMENT={.CONTACTOR,{545,309},0.41}, .BATHROOM={.DRIP,{869,209},0.23},
    .ENTRANCE={},.ARCHIVE={},.FINAL_AREA={},.STORAGE={},
}

field_mix :: proc(listener,source:rl.Vector2,capacity,volume:f32)->(gain,pan:f32) {
    gain=volume*clamp(1-rl.Vector2Distance(listener,source)/capacity,0,1)
    // The bundled raylib uses -1 left, 0 centre and +1 right for Sound.
    pan=clamp((source.x-listener.x)/350,-0.85,0.85)
    return
}
positional_sound :: proc(g:^Game,sound:rl.Sound,source:rl.Vector2,reach,volume:f32) {
    if g.player_index<0 {return}
    listener:=player_interaction_point(g)
    gain,pan:=field_mix(listener,source,reach,volume)
    if gain<0.012 {return}
    // Body-free line of sight uses the same solid geometry as the Stalker.
    if !clear_route(g,listener,source,false) {gain*=0.68}
    rl.SetSoundVolume(sound,gain*f32(g.score.fx)/10);rl.SetSoundPan(sound,pan);rl.PlaySound(sound)
}
stop_room_accents :: proc(g:^Game) {
    if g.acoustics.accent_active {
        for sound in g.resources.accents {rl.StopSound(sound)}
        rl.StopSound(g.resources.field_metal)
        g.acoustics.accent_active=false
    }
}
room_accent :: proc(g:^Game) {
    emitter:=ROOM_SOUND[g.room]
    if g.case_transmitted && g.room!=.ENTRANCE && emitter.volume==0 {emitter={.CONTACTOR,{550,110},0.45}}
    if emitter.volume<=0 {return}
    g.acoustics.count+=1
    volume:=emitter.volume
    if g.reduced_fx {volume*=0.55}
    if g.case_transmitted {volume*=1.12}
    sound:=g.resources.accents[emitter.type]
    if !g.reduced_fx && g.acoustics.count%3==0 && (g.room==.MAINTENANCE || g.room==.CONTAINMENT) {
        positional_sound(g,g.resources.field_metal,emitter.position,700,volume*0.55)
    } else {positional_sound(g,sound,emitter.position,720,volume)}
    g.acoustics.accent_active=true
}
receiver_contact :: proc(g:^Game)->(index:int,strength:int) {
    if g.room==.ENTRANCE || g.player_index<0 || (!g.reception_power && g.room!=.RECEPTION) {return -1,0}
    origin:=player_interaction_point(g)
    index=-1; best:=f32(282*282)
    if g.scanner_mode==.BLUE && g.reception_power {best=495*495}
    if g.room==.RECEPTION && !g.reception_power {best=425*425}
    for i in 0..<g.entity_count {
        e:=&g.entities[i]
        if !e.active {continue}
        carrier:=Scanner_Mode.BLUE
        #partial switch e.kind {
        case .POWER_PANEL: if g.reception_power {continue};carrier=.RED
        case .ARCHIVE_HIDDEN_CLUE: if g.archive_code_known {continue}
        case .PERSON_SITE:
            person:=person_for_room(g.room)
            if inventory_has(g,PEOPLE[person].reward) {continue}
        case .MAINT_PANEL: if g.maintenance_online {continue};carrier=.RED
        case .DETENTION_CONSOLE: if g.detention_locks_bypassed {continue};carrier=.YELLOW
        case .FINAL_TERMINAL: if g.final_decrypted {continue}
        case:continue
        }
        if g.scanner_mode!=carrier {continue}
        point:=closest_point_on_rect(origin,entity_rect(e))
        dist:=distance_sq(origin,point)
        if dist<best {index=i;best=dist}
    }
    if index<0 {return -1,0}
    strength=1
    if best<205*205 {strength=2}
    if best<135*135 {strength=3}
    if best<72*72 {strength=4}
    return
}
record_field_echo :: proc(g:^Game)->bool {
    i,strength:=receiver_contact(g)
    if strength==0 {return false}
    g.acoustics.echo_position=rect_center(entity_rect(&g.entities[i]))
    g.acoustics.echo_time=1.0
    return true
}
draw_receiver_echo :: proc(g:^Game) {
    if g.player_index<0 || modal_active(g) || g.player_hidden {return}
    if guidance_threat(g) {
        rl.DrawRectangle(16,568,294,41,INK)
        rl.DrawText("PURSUIT  /  BREAK SIGHT",26,574,13,AMBER)
        side:cstring="nearby"
        if g.enemy.position.x<g.entities[g.player_index].position.x-30 {side="to your left"}
        else if g.enemy.position.x>g.entities[g.player_index].position.x+30 {side="to your right"}
        rl.DrawText(rl.TextFormat("Footsteps %s",side),26,592,11,PAPER)
        return
    }
    if g.dispatch.time>0 || g.dispatch.settings_time>0 {return}
    i,strength:=receiver_contact(g)
    if i<0 {return}
    rl.DrawRectangle(16,568,294,41,INK)
    rl.DrawText("RECEIVER RETURN",26,573,12,MINT)
    for bar in 0..<4 {
        colour:=rl.Color{64,77,77,255}
        if bar<strength {colour=MINT}
        rl.DrawRectangle(i32(26+bar*9),591-i32(bar),6,6+i32(bar),colour)
    }
    text:cstring="Faint carrier";if strength>=3 {text="Strong carrier"}
    if g.acoustics.echo_time>0 {text="Pulse returned"}
    origin:=player_interaction_point(g)
    bearing:=closest_point_on_rect(origin,entity_rect(&g.entities[i]))-origin
    direction:cstring="here"
    if abs(bearing.x)>12 || abs(bearing.y)>12 {
        if abs(bearing.x)>abs(bearing.y) {
            if bearing.x<0 {direction="west"} else {direction="east"}
        } else if bearing.y<0 {direction="north"} else {direction="south"}
    }
    rl.DrawText(rl.TextFormat("%s  /  %s",text,direction),74,587,13,PAPER)
}

dried_print :: proc(x,y:i32,right:bool) {
    side:i32=1;if right {side=-1}
    rl.DrawEllipse(x,y,4,2,{120,70,58,165})
    rl.DrawRectangle(x+side*3-1,y+4,4,3,{97,57,49,180})
    rl.DrawRectangle(x-side*2,y-2,3,2,{151,95,72,142})
}
draw_incident_traces :: proc(g:^Game) {
    // Floor-only evidence. All positions are between the original solid footprints.
    #partial switch g.room {
    case .RECEPTION:
        if g.reception_power_transition>0.65 {
            // Four intake tracks converge at the grille. Only one comes back toward the phone.
            for pt,i in ([6][2]i32{{420,332},{435,324},{513,331},{527,322},{588,338},{604,327}}) {
                dried_print(pt.x,pt.y,i%2==0)
            }
            for i in 0..<3 {rl.DrawLine(571+i32(i*4),327,603+i32(i*4),309,{111,64,52,170})}
        }
    case .LABORATORY:
        for pt,i in ([4][2]i32{{344,401},{323,412},{292,399},{270,410}}) {dried_print(pt.x,pt.y,i%2==0)}
        rl.DrawEllipse(244,425,16,4,{91,54,48,152})
        rl.DrawEllipse(234,425,7,3,{122,69,58,140})
    case .DETENTION:
        for i:i32=0;i<3;i+=1 {rl.DrawLine(859+i*3,299,902+i*2,293+i,{109,65,54,160})}
        dried_print(917,300,true)
    case .MAINTENANCE:
        dried_print(901,340,false);dried_print(914,326,true);dried_print(929,313,false)
        rl.DrawEllipse(942,310,9,3,{112,66,48,151})
    case .CONTAINMENT:
        for i:i32=0;i<3;i+=1 {rl.DrawLine(695+i*3,398,717+i*6,414+i,{125,77,62,158})}
        rl.DrawRectangle(706,392,9,5,{99,61,50,167})
    }
}

draw_field_contact :: proc(g:^Game) {
    if !modal_active(g) && !g.player_hidden && can_ring_fixture(g) && g.enemy.active {
        a:=ROOM_SOUND[g.room].position
        if g.room==.MAINTENANCE || g.room==.CONTAINMENT {a.x+=119}
        if g.acoustics.lure_cooldown<=0 {world_tag(i32(a.x)-27,i32(a.y)-15,"L  LURE",AMBER)}
        else {world_tag(i32(a.x)-27,i32(a.y)-15,rl.TextFormat("L  %ds",i32(g.acoustics.lure_cooldown)+1),SLATE)}
    }
    if g.acoustics.echo_time>0 && !modal_active(g) && !g.player_hidden {
        p:=g.acoustics.echo_position
        radius:=9+int((1-g.acoustics.echo_time)*13)
        c:=MINT;c.a=u8(170*g.acoustics.echo_time)
        rl.DrawCircleLines(i32(p.x),i32(p.y),f32(radius),c)
        from:=player_interaction_point(g)
        for j in 1..<12 {rl.DrawCircleV(from+(p-from)*(f32(j)/12),2,c)}
    }
}

can_ring_fixture :: proc(g:^Game)->bool {
    return g.link.phase==.IDLE && !g.case_transmitted && g.security_intro_seen && ROOM_SOUND[g.room].volume>0 && (room_allows_monster(g.room)||g.room==.RECEPTION)
}
// Use a marked fixture as a noise distraction that can redirect the enemy.
ring_fixture :: proc(g:^Game) {
    e:=&g.enemy
    if !e.active || e.cross_room_pending || g.acoustics.lure_cooldown>0 {return}
    if enemy_can_see_player(g) {show_custom_message(g,"He can still see you.","Break sight first, then press L.");return}
    a:=ROOM_SOUND[g.room]
    positional_sound(g,g.resources.accents[a.type],a.position,1250,0.7)
    g.acoustics.lure_cooldown=9;g.acoustics.accent_active=true
    floor,ok:=snap_spawn(g,a.position,0)
    if ok && rl.Vector2Distance(e.position,a.position)<1.35*monster_hearing_range_for_room(g) {
        e.last_seen=floor;e.nav.remaining=0;e.nav.retry=0
        enemy_set_state(g,.INVESTIGATE);e.state_timer=monster_investigate_seconds_for_room(g)
        show_custom_message(g,"He turned toward the sound.","Move quietly. The relay needs nine seconds to recharge.")
    } else {show_custom_message(g,"No response.","That fixture is out of his hearing range.")}
}
