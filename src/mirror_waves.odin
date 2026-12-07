// mirror_waves.odin — Final encounter area-of-effect attacks: places timed hazard circles and occasional sweep strips, increases density across phases and tries to reserve a reachable safe pocket.

package main

import rl "vendor:raylib"

Wave :: struct {
    sites:[20]rl.Vector2,
    radii:[20]f32,
    count,beat:int,
    refuge:rl.Vector2,
    sweep:bool,
    duration:f32,
}
wave_contains :: proc(w:^Wave,p:rl.Vector2,pad:f32)->bool {
    if w.sweep && abs(p.y-w.sites[0].y)<15+pad {return true}
    for i in 0..<w.count {
        r:=w.radii[i]+pad
        if distance_sq(p,w.sites[i])<r*r {return true}
    }
    return false
}
DENSITY := [5]int{8,11,14,17,20}
PULSES := [5]int{1,2,2,3,4}

// Reserve a real straight run before populating the rest of the floor.
// The centre of the pocket must clear every rim, even without cover.
wave_exit :: proc(g:^Game)->bool {
    w:=&g.link.wave
    p:=&g.entities[g.player_index]
    offset:=w.refuge-player_interaction_point(g)
    end:=p.position+offset
    return rl.Vector2Length(offset)<=(w.duration-0.36)*movement_speed(g)+0.01 &&
        !player_collides_world_at(g,p,end) && player_segment_clear(g,p,p.position,end) &&
        !wave_contains(w,w.refuge,16)
}
place_mark :: proc(g:^Game,q:rl.Vector2,r:f32) {
    w:=&g.link.wave
    if w.count>=DENSITY[g.link.broken] || distance_sq(q,w.refuge)<(r+18)*(r+18) {return}
    p:=&g.entities[g.player_index]
    if player_collides_world_at(g,p,q-p.size*0.5) {return}
    for i in 0..<w.count {
        if distance_sq(w.sites[i],q)<81*81 {return}
    }
    w.sites[w.count]=q;w.radii[w.count]=r;w.count+=1
}
// Build a new telegraph from the current player position, phase and volley. Try a reachable refuge before filling the arena.
arm_wave :: proc(g:^Game,beat:int,silent:=false) {
    b:=&g.link;w:=&b.wave
    last:=w.sites[0]
    phase:=b.broken
    seed:=phase*7+beat*11+b.volley*3
    if beat==0 {b.volley+=1}
    w^={beat=beat,duration=LINK_WARNING[g.casework.difficulty]+0.20-0.035*f32(phase)-0.02*f32(beat),
        sweep=(phase==2 && beat==0)||(phase==4 && beat==2)}
    b.phase=.WARN;b.time=w.duration;g.enemy.velocity={}
    centre:=player_interaction_point(g)
    b.marked=centre
    w.sites[0]=centre;w.count=1
    radius:=link_radius(g)+24+f32(phase*2)
    w.radii[0]=radius
    dirs:=[4]rl.Vector2{{1,0},{0,1},{-1,0},{0,-1}}
    // Try alternate lanes before relaxing the strip or shortening the radius.
    found:=false
    for pass in 0..<3 {
        if pass==1 {w.sweep=false}
        if pass==2 {w.radii[0]=42}
        for j in 0..<4 {
            d:=dirs[(seed+j)%4]
            w.refuge=centre+d*(w.radii[0]+21)
            if wave_exit(g) {found=true;break}
        }
        if found {break}
    }
    if !found {w.count=0;w.refuge=centre}
    // The last impact seeds adjacent echoes. A fresh target always locks
    // before its timer starts, never following the player during the warning.
    if beat>0 {
        place_mark(g,last,radius)
        for j in 0..<4 {place_mark(g,last+dirs[(seed+j)%4]*103,radius-6)}
    }
    for j in 0..<4 {
        d:=dirs[(seed+j)%4]
        if phase%2==0 {d={d.x-d.y,d.x+d.y}}
        place_mark(g,centre+d*92,radius-4)
    }
    // Coprime stride traverses every tile. Alternate ranks between pulses.
    for j in 0..<65 {
        if w.count==DENSITY[phase] {break}
        k:=(seed*17+j*23)%65
        q:=rl.Vector2{96+f32(k%13)*75,135+f32(k/13)*96}
        place_mark(g,q,radius+f32(k%13)-5)
    }
    if silent {return}
    rl.PlaySound(g.resources.radio_tick)
    if beat>0 && !g.reduced_fx {rl.PlaySound(g.resources.two_taps)}
}
// Draw warning circles and progress feedback for the current attack; reduced effects change visuals, not the hazard test.
paint_wave :: proc(g:^Game) {
    b:=&g.link;w:=&b.wave
    progress:=clamp(1-b.time/w.duration,0,1)
    if w.sweep {
        y:=i32(w.sites[0].y)
        rl.DrawRectangle(76,y-15,949,30,{204,90,74,58})
        for shift in ([2]i32{-15,15}) {rl.DrawLine(76,y+shift,1025,y+shift,AMBER)}
    }
    for i in 0..<w.count {
        p:=w.sites[i];r:=w.radii[i]
        fill:=r
        if !g.reduced_fx {fill=r*(0.32+0.68*progress)}
        rl.DrawCircleV(p,r,{169,45,38,35})
        rl.DrawCircleV(p,fill,{190,57,49,53})
        rl.DrawCircleLinesV(p,r,AMBER)
        if !g.reduced_fx {rl.DrawCircleLinesV(p,r*progress,{255,201,157,188})}
        route_diamond(p,6,PAPER)
    }
    rl.DrawRectangle(25,557,1050,4,INK)
    rl.DrawRectangle(25,557,i32(1050*progress),4,AMBER)
}
