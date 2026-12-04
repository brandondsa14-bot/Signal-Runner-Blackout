package main

import rl "vendor:raylib"

Wave :: struct {
    sites:[8]rl.Vector2,
    radii:[8]f32,
    count,beat:int,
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
// Reserve reaction time and a braking margin. Certify a straight, walkable
// escape from this actual position, even without the benefit of cover.
wave_exit :: proc(g:^Game)->bool {
    w:=&g.link.wave
    p:=&g.entities[g.player_index]
    origin:=player_interaction_point(g)
    if !wave_contains(w,origin,10) {return true}
    for d in ([8]rl.Vector2{{1,0},{-1,0},{0,1},{0,-1},{0.707,0.707},{-0.707,0.707},{0.707,-0.707},{-0.707,-0.707}}) {
        for dist:=f32(16);dist<=(w.duration-0.32)*movement_speed(g);dist+=8 {
            end:=p.position+d*dist
            if player_collides_world_at(g,p,end) || !player_segment_clear(g,p,p.position,end) {break}
            if !wave_contains(w,origin+d*dist,10) {return true}
        }
    }
    return false
}
arm_wave :: proc(g:^Game,beat:int) {
    b:=&g.link;w:=&b.wave
    w^={beat=beat,duration=LINK_WARNING[g.casework.difficulty],sweep=b.broken==2 || (b.broken==4 && beat==1)}
    b.phase=.WARN;g.enemy.velocity={}
    if beat==1 {w.duration-=0.08}
    b.time=w.duration
    centre:=player_interaction_point(g)
    b.marked=centre
    counts:=[5]int{3,4,5,6,8}
    w.count=counts[b.broken]
    layout:=[8]rl.Vector2{{0,0},{97,16},{-64,-80},{-148,46},{30,148},{195,-98},{-237,-123},{244,98}}
    if b.broken==1 || beat==1 {layout={{0,0},{0,-110},{0,110},{-158,0},{158,0},{134,136},{-134,-136},{212,-100}}}
    if b.broken==2 {layout[1]={130,-91};layout[2]={-130,91}}
    for i in 0..<w.count {
        v:=layout[i]
        if centre.x>550 {v.x= -v.x}
        if centre.y>325 {v.y= -v.y}
        q:=centre+v
        if q.x<99 || q.x>1001 {q.x=centre.x-v.x}
        if q.y<132 || q.y>517 {q.y=centre.y-v.y}
        w.sites[i]=q
        w.radii[i]=link_radius(g)+9+f32((i*7)%17)
    }
    if b.broken>=2 {w.radii[0]+=13}
    // Peel secondary marks before compromising the primary warning.
    for !wave_exit(g) {
        if w.count>1 {w.count-=1}
        else if w.sweep {w.sweep=false}
        else if w.radii[0]>32 {w.radii[0]-=8}
        else {w.count=0;break}
    }
    rl.PlaySound(g.resources.radio_tick)
    if b.broken>=2 && !g.reduced_fx {rl.PlaySound(g.resources.two_taps)}
}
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
        rl.DrawCircleV(p,r,{190,57,49,72})
        rl.DrawCircleLinesV(p,r,AMBER)
        if !g.reduced_fx {rl.DrawCircleLinesV(p,r*progress,{255,201,157,188})}
        route_diamond(p,6,PAPER)
    }
    rl.DrawRectangle(25,557,1050,4,INK)
    rl.DrawRectangle(25,557,i32(1050*progress),4,AMBER)
}
