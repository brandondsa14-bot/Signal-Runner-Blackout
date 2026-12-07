// c17_link.odin — Final Mirror encounter: state machine for hunting, telegraphed attacks, shooting the exposed shell, the five-second interaction window and musical replies. mirror_waves.odin builds the hazards.

package main

import rl "vendor:raylib"

// Demo note: these encounter timings are source constants, not F5-reloaded JSON values.
LINK_DOWN_SECONDS :: 5.0
LINK_RADIUS := [Difficulty]f32{.STORY=34,.FIELD=41,.NIGHT=47}
LINK_WARNING := [Difficulty]f32{.STORY=1.65,.FIELD=1.35,.NIGHT=1.15}
LINK_WINDOW := [Difficulty]f32{.STORY=7,.FIELD=6,.NIGHT=5}
LINK_CALLS := [5][]Scanner_Mode{{.RED,.YELLOW,.RED},{.BLUE,.BLUE,.YELLOW,.RED},{.YELLOW,.RED,.BLUE,.YELLOW,.BLUE},{.RED,.BLUE,.YELLOW,.YELLOW,.BLUE,.RED},{.YELLOW,.RED,.YELLOW,.BLUE,.BLUE,.RED,.YELLOW}}
LINK_HITS := [5]int{2,3,3,3,3}
// Encounter phases separate real-time movement/combat from modal listening and reply sequences.
Link_Phase :: enum {IDLE, ARM, TRANSFORM, HUNT, WARN, EXPOSED, STAGGER, DOWN, LISTEN, REPLY, RECOVER, RELEASED}
Mirror_Link :: struct {
    phase:Link_Phase,
    wave:Wave,
    volley:int,
    impact:f32,
    kick:rl.Vector2,
    broken,hits,ammo,sounded,entered:int,
    found_rounds,refused:bool,
    time,lamp,cooldown,load_time,tracer,notice:f32,
    marked,second,shot_from,shot_to:rl.Vector2,
    last:Scanner_Mode,
    feedback:cstring,
}
link_evasion :: proc(g:^Game)->bool {return g.link.phase==.STAGGER || g.link.phase==.DOWN || g.link.phase==.HUNT || g.link.phase==.WARN || g.link.phase==.EXPOSED}
link_modal :: proc(g:^Game)->bool {return g.link.phase!=.IDLE && !link_evasion(g)}
link_radius :: proc(g:^Game)->f32 {return LINK_RADIUS[g.casework.difficulty]+f32(g.link.broken)*2}
link_eye :: proc(g:^Game)->rl.Vector2 {return g.enemy.position+rl.Vector2{20,28}}
begin_link_hunt :: proc(g:^Game) {
    b:=&g.link;b.phase=.HUNT;b.time=2.7-0.23*f32(b.broken)
    g.enemy.state=.CHASE;g.enemy.nav.ready=false

}
// Start the encounter only after final decryption, with a valid enemy spawn.
open_mirror_link :: proc(g:^Game) {
    b:=&g.link
    if b.broken>=len(LINK_CALLS) || !g.final_decrypted || g.room!=.FINAL_AREA {return}
    spawn,ok:=snap_spawn(g,{547,465},170);if !ok {return}
    g.enemy.active=true;g.enemy.cross_room_pending=false;g.enemy.position=spawn
    g.enemy.room=g.room;g.enemy.velocity={};g.enemy.last_seen=g.entities[g.player_index].position
    g.respawn_protection=max(g.respawn_protection,1.5);g.message_timer=0
    b.phase=.ARM;b.time=0;b.impact=0;b.refused=false;b.hits=0;b.load_time=0;b.tracer=0;b.notice=0
    b.ammo=6;if b.found_rounds {b.ammo=9}
    set_checkpoint(g,.FINAL_AREA);stop_room_accents(g)
}
end_link :: proc(g:^Game) {
    g.link.phase=.IDLE;g.enemy.active=false;g.enemy.state=.DORMANT;g.enemy.cross_room_pending=false
    g.enemy.velocity={};stop_enemy_audio(g);g.respawn_protection=max(g.respawn_protection,1.5)
}
listen_link :: proc(g:^Game) {
    b:=&g.link;b.phase=.LISTEN;b.time=0;b.sounded=0;b.entered=0;b.lamp=0;b.refused=false
    g.player_moving=false;g.enemy.velocity={};stop_enemy_audio(g)
}
link_danger :: proc(g:^Game,at:rl.Vector2)->bool {
    return wave_contains(&g.link.wave,at,0) && clear_route(g,link_eye(g),at,false)
}
link_notice :: proc(b:^Mirror_Link,words:cstring) {b.feedback=words;b.notice=1.25}
// Validate ammunition, aim and exposure before registering a shot against the shell.
fire_carrier_sidearm :: proc(g:^Game,aim:rl.Vector2) {
    b:=&g.link
    if b.load_time>0 || b.cooldown>0 {return}
    if b.ammo<=0 {link_notice(b,"Empty. R draws another emergency strip.");return}
    from:=player_interaction_point(g);v:=aim-from;len_v:=rl.Vector2Length(v);if len_v<1 {return}
    direction:=v/len_v;eye:=link_eye(g);along:=rl.Vector2DotProduct(eye-from,direction)
    along=clamp(along,0,1200)
    aligned:=distance_sq(eye,from+direction*along)<=20*20
    impact:=from+direction*1200
    if aligned {impact=from+direction*along}
    visible:=clear_route(g,from,impact,false)
    if !visible {
        // The same solid ray limits the tracer and the physical hit.
        lo,hi:=f32(0),f32(1)
        for _ in 0..<11 {mid:=(lo+hi)*0.5;if clear_route(g,from,from+(impact-from)*mid,false){lo=mid}else{hi=mid}}
        impact=from+(impact-from)*lo
    }
    b.ammo-=1;b.cooldown=0.23;b.tracer=0.13;b.shot_from=from;b.shot_to=impact
    rl.PlaySound(g.resources.report)
    if !visible {link_notice(b,"Cover stopped the shot. Move until the sight is clear.");return}
    if !aligned {link_notice(b,"Shot missed.");return}
    if b.phase!=.EXPOSED {link_notice(b,"Armour closed. Move until the discharge passes.");return}
    b.hits+=1;b.impact=0.20;b.kick=direction;link_notice(b,"Contact. The outer plate cracked.");accent_hit(g,.IMPACT)
    if b.hits>=LINK_HITS[b.broken] {
        b.phase=.STAGGER;b.time=0.92;g.enemy.velocity={};g.player_moving=false;stop_enemy_audio(g)
        rl.PlaySound(g.resources.two_taps)
    }
}
// Real-time boss loop: hunt, warn, expose, stagger and allow E interaction while down. A timeout restarts the hunt.
update_link_world :: proc(g:^Game,dt:f32) {
    b:=&g.link;p:=&g.entities[g.player_index];b.time-=dt;g.enemy.nav.retry-=dt
    b.cooldown=max(0,b.cooldown-dt);b.tracer=max(0,b.tracer-dt);b.notice=max(0,b.notice-dt)
    if b.load_time>0 {b.load_time=max(0,b.load_time-dt);if b.load_time==0 {b.ammo=6;link_notice(b,"Emergency strip ready.")}}
    if rl.IsKeyPressed(.R) && b.load_time==0 && b.ammo<6 {b.load_time=0.8;link_notice(b,"Loading emergency strip...")}
    b.impact=max(0,b.impact-dt)
    if b.phase==.STAGGER {
        if b.time<=0 {b.phase=.DOWN;b.time=LINK_DOWN_SECONDS;b.notice=0;rl.PlaySound(g.resources.radio_tick)}
        return
    }
    if b.phase==.DOWN {
        // Give a full five seconds after the fall animation. A modal reply owns its own clock.
        if b.time<=0.0001 { // absorb accumulated f32 error at high frame rates
            b.hits=0
            begin_link_hunt(g)
            link_notice(b,"Recovered. Dodge the next wave to open the shell again.")
            accent_hit(g,.RUPTURE)
        } else if rl.IsKeyPressed(.E) && near_shell(g) {
            listen_link(g)
        } else if b.time<=1.5 && b.time+dt>1.5 {
            accent_hit(g,.BELL)
        }
        return
    }
    if rl.IsKeyPressed(.SPACE) {fire_carrier_sidearm(g,link_eye(g))}
    else if rl.IsMouseButtonPressed(.LEFT) {a:=playing_mouse_position();if a.x>=0 && a.y>=0 {fire_carrier_sidearm(g,a)}}
    if b.phase==.STAGGER {return}
    switch b.phase {
    case .HUNT:
        if clear_route(g,link_eye(g),player_interaction_point(g),false) {g.enemy.last_seen=p.position}
        speed:=monster_patrol_speed_for_room(g)*(1.0+0.17*f32(b.broken))
        vel:=rl.Vector2{}
        if distance_sq(link_eye(g),player_interaction_point(g))>76*76 || !clear_route(g,link_eye(g),player_interaction_point(g),false) {
            vel=enemy_velocity_to_target(g,g.enemy.last_seen,speed)
        }
        g.enemy.velocity=vel;enemy_move_with_collision(g,vel,dt)
        if b.time<=0 {
            arm_wave(g,0)
        }
    case .WARN:
        if b.time<=0 {
            if g.respawn_protection<=0 && link_danger(g,player_interaction_point(g)) {
                end_link(g);g.respawn_protection=0;begin_jumpscare(g);return
            }
            if b.wave.beat+1<PULSES[b.broken] {arm_wave(g,b.wave.beat+1);return}
            b.phase=.EXPOSED;b.time=LINK_WINDOW[g.casework.difficulty];rl.PlaySound(g.resources.scanner_success)
        }
    case .EXPOSED:
        if b.time<=0 {begin_link_hunt(g)}
    case .IDLE,.ARM,.TRANSFORM,.STAGGER,.DOWN,.LISTEN,.REPLY,.RECOVER,.RELEASED:
    }
}
// Pause the arena for the musical reply. Correct sequences break a plate; wrong replies recover without erasing earlier plates.
advance_link_modal :: proc(g:^Game,dt:f32) {
    b:=&g.link;b.time+=dt;b.lamp=max(0,b.lamp-dt)
    confirm:=rl.IsKeyPressed(.ENTER)||rl.IsKeyPressed(.E)
    if rl.IsKeyPressed(.ESCAPE) {end_link(g);return}
    switch b.phase {
    case .ARM:
        if confirm {
            b.phase=.TRANSFORM;accent_hit(g,.RUPTURE);b.time=0;b.sounded=0;b.lamp=0
            rl.PlaySound(g.resources.two_taps)
        }
    case .TRANSFORM:
        if b.sounded<3 && b.time>=0.35+f32(b.sounded)*0.65 {
            b.last=Scanner_Mode(b.sounded);b.sounded+=1;b.lamp=0.40;rl.PlaySound(g.resources.keys[b.last])
        }
        if b.time>=2.35 && (confirm || b.time>=4.5) {begin_link_hunt(g)}
    case .STAGGER,.DOWN:
    case .RECOVER:
        hold:=f32(1.05)
        if b.refused {hold=1.9}
        if b.time>=hold {
            b.hits=0;b.refused=false;begin_link_hunt(g)
            g.respawn_protection=max(g.respawn_protection,1.4)
        }
    case .RELEASED:if confirm {end_link(g)}
    case .LISTEN,.REPLY:
        if rl.IsKeyPressed(.R) {listen_link(g);return}
        tones:=LINK_CALLS[b.broken]
        if b.phase==.LISTEN {
            if b.sounded<len(tones) && b.time>=0.50+f32(b.sounded)*0.64 {
                b.last=tones[b.sounded];b.sounded+=1;b.lamp=0.41;rl.PlaySound(g.resources.keys[b.last])
            }
            if b.sounded==len(tones) && b.time>=0.57+f32(len(tones))*0.64 {b.phase=.REPLY;b.lamp=0}
            return
        }
        n:=station_band();if n==0 {return}
        m:=Scanner_Mode(n-1);b.last=m;b.lamp=0.32;rl.PlaySound(g.resources.keys[m])
        if m!=tones[b.entered] {telemetry_record_wrong_submission(g);b.entered=0;b.refused=true;b.phase=.RECOVER;b.time=0;b.hits=0;rl.PlaySound(g.resources.mismatch);return}
        b.entered+=1;b.refused=false
        if b.entered==len(tones) {
            b.broken+=1;b.time=0;rl.PlaySound(g.resources.accepted)
            if b.broken==len(LINK_CALLS) {b.phase=.RELEASED;g.enemy.active=false;g.enemy.state=.DORMANT;rl.PlaySound(g.resources.two_taps)}
            else {b.phase=.RECOVER}
        }
    case .IDLE,.HUNT,.WARN,.EXPOSED:
    }
}
draw_shell :: proc(g:^Game,pose,frame:int,box:rl.Rectangle) {
    rl.DrawTexturePro(g.resources.shell,{f32(frame%4*64),f32(pose*72),64,72},box,{},0,rl.WHITE)
}
draw_link_world :: proc(g:^Game) {
    if !link_evasion(g) {return}
    b:=&g.link
    if !g.reduced_fx && b.broken==2 {
        // The repeater corrupts the rack edges, keeping the floor and warnings legible.
        offset:=i32(g.world_time*80)%220
        for x in ([2]i32{159,769}) {rl.DrawRectangle(x,181+offset,168,2,{118,181,174,118})}
    }
    if b.phase==.WARN {
        paint_wave(g)
    }
    eye:=link_eye(g);visible:=clear_route(g,player_interaction_point(g),eye,false)
    if b.phase==.EXPOSED && visible {rl.DrawCircleLinesV(eye,24,MINT);rl.DrawLineV(eye-rl.Vector2{6,0},eye+rl.Vector2{6,0},MINT)}
    if b.tracer>0 {rl.DrawLineEx(b.shot_from,b.shot_to,2,AMBER)}
}
draw_link_hud :: proc(g:^Game) {
    b:=&g.link;rl.DrawRectangle(0,567,1100,89,INK)
    if b.phase==.STAGGER || b.phase==.DOWN {
        ready:=b.phase==.DOWN && near_shell(g)
        radio_key(g,"E",35,596,46,ready)
        words:cstring="STUNNED   /   Get close, then press E before it rises."
        if b.phase==.STAGGER {words="The plates are folding. Move closer."}
        if ready {words="LINK NOW   /   Press E to hear the call."}
        panel_type(g,words,105,598,21,MINT)
        if b.phase==.DOWN {
            ink:=MINT
            if b.time<=1.5 {ink=AMBER}
            rl.DrawRectangle(35,577,1025,6,SLATE)
            rl.DrawRectangle(35,577,i32(1025*b.time/LINK_DOWN_SECONDS),6,ink)
            panel_type(g,rl.TextFormat("Rises in %.1f s",f64(b.time)),870,598,19,ink)
        }
        return
    }
    hint:cstring="Dodge the marks. When the mint ring appears, press SPACE to shoot."
    if b.phase==.WARN {
        pattern:=[5]cstring{"Cluster","Cross","Sweep + discs","Pursuit","Lockdown"}
        hint=rl.TextFormat("%s   /   Leave all marks or take solid cover.",pattern[b.broken])
        if b.broken>=1 {hint=rl.TextFormat("%s   %d/%d   /   Move beyond amber rims or use solid cover.",pattern[b.broken],i32(b.wave.beat+1),i32(PULSES[b.broken]))}
    }
    if b.phase==.EXPOSED {hint=rl.TextFormat("SPACE   /   Shoot the bug now. Hits left: %d",i32(LINK_HITS[b.broken]-b.hits))}
    if b.phase==.EXPOSED && !clear_route(g,player_interaction_point(g),link_eye(g),false) {hint="Shell open. Move around cover until the mint sight appears."}
    if b.notice>0 && b.phase!=.WARN {hint=b.feedback}
    if b.ammo==0 && b.phase==.EXPOSED && b.load_time==0 {hint="Empty. Press R to refill from the emergency feed."}
    panel_type(g,hint,28,576,19,MINT)
    panel_type(g,rl.TextFormat("Rounds   %d",i32(b.ammo)),925,577,18,AMBER)
    radio_key(g,"SPACE",28,608,79,b.phase==.EXPOSED)
    panel_type(g,"Auto-aim + fire",121,611,17,PAPER)
    radio_key(g,"R",288,608,38,b.ammo==0)
    panel_type(g,"Reload",342,611,17,PAPER)
    radio_key(g,"WASD",454,608,78,b.phase==.WARN)
    panel_type(g,"Move",548,611,17,PAPER)
    panel_type(g,"Click   Manual aim       Esc   Pause",717,611,17,SLATE)
}
near_shell :: proc(g:^Game)->bool {
    p:=player_interaction_point(g)
    return distance_sq(p,link_eye(g))<=92*92 && clear_route(g,p,link_eye(g),false)
}
draw_shell_actor :: proc(g:^Game) {
    b:=&g.link;eye:=link_eye(g);pose:=1;frame:=int(g.world_time*4)%4
    if b.phase==.EXPOSED {pose=2}
    drop,tilt:=f32(0),f32(0);tint:=rl.WHITE
    if b.phase==.STAGGER || b.phase==.DOWN {
        pose=2;drop=clamp(1-b.time/0.92,0,1);if b.phase==.DOWN {drop=1;if b.time<=1.5 {tint=AMBER}};frame=int(drop*3)
        if !g.reduced_fx {tilt=9*drop-22*drop*(1-drop)*4}
    }
    if b.impact>0 {
        tint={255,131,110,255}
        if !g.reduced_fx {eye+=b.kick*(b.impact*48)}
        rl.DrawCircleLinesV(link_eye(g),25+(0.20-b.impact)*80,AMBER)
    }
    height:=82-21*drop
    rl.DrawTexturePro(g.resources.shell,{f32(frame*64),f32(pose*72),64,72},{eye.x,eye.y+17,74,height},{37,height},tilt,tint)
    if b.phase==.DOWN {
        rl.DrawCircleLinesV(eye,35,MINT)
        if near_shell(g) {world_tag(i32(eye.x)-32,i32(eye.y)-68,"E  LINK",MINT)}
    }
}
draw_encounter_header :: proc(g:^Game) {
    b:=&g.link
    rl.DrawRectangle(0,0,1100,96,INK)
    panel_type(g,"FINAL ENCOUNTER",23,13,17,AMBER)
    for i in 0..<len(LINK_CALLS) {
        c:=NOTE_LIGHT[.RED];if i<b.broken {c=SLATE}
        x:=i32(36+i*39)
        rl.DrawCircle(x-6,55,8,c);rl.DrawCircle(x+6,55,8,c)
        rl.DrawTriangle({f32(x-14),55},{f32(x),73},{f32(x+14),55},c)
        if i<b.broken {rl.DrawLine(x-12,71,x+12,46,INK)}
    }
    panel_type(g,rl.TextFormat("Plate %d / 5    +    Hits %d / %d",i32(b.broken+1),i32(b.hits),i32(LINK_HITS[b.broken])),241,12,21,PAPER)
    for i in 0..<LINK_HITS[b.broken] {
        c:=SLATE;if i<b.hits {c=MINT}
        rl.DrawRectangle(i32(244+i*94),55,84,9,c)
    }
    name:cstring="TRACKING    /    Keep moving"
    if b.phase==.WARN {name="DANGER    /    Leave the marks"}
    if b.phase==.EXPOSED {name="OPEN    /    SPACE to shoot the bug"}
    if b.phase==.STAGGER {name="STAGGERED / Move closer"}
    if b.phase==.DOWN {name="DOWN / Approach + E"}
    colour:=MINT;if b.phase==.WARN {colour=AMBER}
    rl.DrawRectangle(578,5,511,85,{9,16,19,255});rl.DrawRectangle(578,5,4,85,colour)
    objective_line(g,name,591,13,488,22,colour)
    detail:cstring="Stay moving until the shell opens."
    if b.phase==.WARN {detail="Leave the marked floor; use clear space."}
    if b.phase==.EXPOSED {detail="SPACE fires; R reloads; avoid solid cover."}
    if b.phase==.STAGGER {detail="Get close while the plates fold."}
    if b.phase==.DOWN {detail="Press E in range before recovery."}
    objective_line(g,detail,591,48,488,17,PAPER)
}
draw_link_keys :: proc(g:^Game,x,y:i32) {
    b:=&g.link
    for m in Scanner_Mode {i:=int(m);px:=x+i32(i*203);c:=NOTE_LIGHT[m]
        rl.DrawRectangle(px,y,190,54,INK);rl.DrawRectangleLines(px,y,190,54,c)
        if b.lamp>0 && b.last==m {rl.DrawRectangle(px,y,190,7,c)}
        note_mark(px+20,y+33,m,c);panel_type(g,rl.TextFormat("%d   %s",i32(i+1),PITCHES[m]),px+39,y+17,16,c)
    }
}
draw_link_modal :: proc(g:^Game) {
    b:=&g.link;rl.ClearBackground(INK)
    rl.DrawRectangle(44,36,1012,571,{27,39,43,255})
    panel_type(g,"EVIDENCE MIRROR    /    GUARD CHANNEL C-17",72,60,17,AMBER)
    title,words,footer:=cstring(""),cstring(""),cstring("")
    pose:=1;frame:=int(b.time*4)%4
    switch b.phase {
    case .ARM:
        title="The guard's emergency locker"
        words="Dodge the marks. Shoot the bug with SPACE when the mint ring appears. Once it falls, get close and press E within 5 seconds. Echo the call to break a heart."
        footer="E / Enter   Take sidearm and open the line      Esc   Step away"
    case .TRANSFORM:
        title="Something answers from inside the wall";pose=0
        words="Officer: That's his reflection. It's climbing out of the glass. Five plates, five voices. If I can get it down, I can reach it with the scanner."
        footer="Watch the three keys light in order. Movement resumes after the register."
    case .STAGGER,.DOWN:title="The carrier shell folds";pose=2;words="The shots broke its stance. The armoured ribs part. Listen for the person under the signal."
    case .RECOVER:title="One shield goes quiet";pose=0;words="The remaining plates lock together. Move when the carrier rebuilds."
        if b.refused {
            title="Wrong note. The shell recovered."
            words="Dodge the next mark and reopen this plate. Every heart you already broke stays broken."
        }
    case .RELEASED:
        title="The copy lets go";pose=3;frame=min(3,int(b.time*3))
        words="Two taps from behind the glass. The reflection folds into silence. The evidence mirror is free. Leah is still waiting at the surface."
        footer="E / Enter   Return to the mirror and transmit"
    case .LISTEN,.REPLY:
        pose=2;title="Listen to Voss"
        words="Watch or hear the whole call. Then repeat the same notes, from first to last."
        footer="1 / 2 / 3   Echo       R   Replay this call       Esc   Withdraw with broken shields retained"
        if b.phase==.REPLY {title="Your turn";words="Play the call in the order you heard it. There is no time limit."}
        
    case .IDLE,.HUNT,.WARN,.EXPOSED:
    }
    panel_type(g,title,71,98,34,PAPER)
    rl.DrawRectangle(74,170,259,326,{17,28,33,255})
    if b.phase==.ARM {draw_actor(g,4,0,{133,205,120,176});panel_type(g,"VOSS   /   GUARD ISSUE",91,459,15,AMBER)}
    else if b.phase==.TRANSFORM {
        if b.time<0.62 {draw_actor(g,5,frame,{134,223,119,168})}
        else {
            progress:=clamp((b.time-0.62)/1.4,0,1)
            if g.reduced_fx {progress=1}
            size:=160+85*progress
            draw_shell(g,0,int(progress*3),{202-size/2,319-size*0.55,size,size*1.12})
            if !g.reduced_fx && b.time<2.4 {for n in 0..<5 {
                y:=i32(190+n*49)+i32(b.time*130)%25;rl.DrawLine(77,y,330,y,{112,196,184,111})
            }}
        }
    }
    else {draw_shell(g,pose,frame,{80,190,245,274})}
    draw_text_wrapped(words,362,179,624,23,31,PAPER,5,g.resources.body)
    if b.phase==.ARM {
        ammunition:cstring="Locker issue   /   6 rounds. Refill free with R."
        if b.found_rounds {ammunition="Locker + Reception strip   /   9 rounds. Refill with R."}
        panel_type(g,ammunition,362,483,17,AMBER)
        draw_text_wrapped("Arrows / WASD move. Space aims at Voss and fires. A click aims manually. R reloads anywhere. Cover stops both shots and his discharge. Fire on mint. Approach the fallen shell and press E.",362,333,618,18,25,MINT,6,g.resources.body)
    } else if b.phase==.TRANSFORM || b.phase==.LISTEN || b.phase==.REPLY {
        draw_link_keys(g,361,346)
        if b.phase!=.TRANSFORM {
            tones:=LINK_CALLS[b.broken]
            for _,i in tones {
                x:=i32(363+i*74);rl.DrawRectangle(x,434,59,35,INK)
                if b.phase==.LISTEN && i==b.sounded-1 && b.lamp>0 {panel_type(g,rl.TextFormat("%d",i32(b.last)+1),x+22,438,22,NOTE_LIGHT[b.last])}
                if b.phase==.REPLY && i<b.entered {rl.DrawRectangle(x+10,449,39,4,MINT)}
            }
            panel_type(g,rl.TextFormat("%d slots   /   %d accepted",i32(len(tones)),i32(b.entered)),362,481,17,SLATE)
        }
    }
    panel_type(g,footer,73,551,17,AMBER)
}

