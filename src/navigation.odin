// navigation.odin — Obstacle-aware navigation: builds a walkable grid, checks line segments and collision clearance, finds valid spawn positions and routes the Stalker around obstacles.

package main

import rl "vendor:raylib"

NAV_CELL :: 16
NAV_W :: 69
NAV_H :: 40
NAV_N :: NAV_W * NAV_H

Nav_Grid :: struct {
    ready, bridge, laser, gate, barrier: bool,
    room: Room_ID,
    walkable: [NAV_N]bool,
    waypoint: [NAV_N]int,
    corners:[MAX_ENTITIES*4+2]rl.Vector2,
    count,remaining:int,
    goal, aim: rl.Vector2,
    retry: f32,
}

nav_pos :: proc(index: int) -> rl.Vector2 {
    return {f32((index % NAV_W)*NAV_CELL), f32((index / NAV_W)*NAV_CELL)}
}

// Build or refresh the navigation grid for the current room geometry.
ensure_nav :: proc(game: ^Game) {
    grid := &game.enemy.nav
    if grid.ready && grid.room == game.room &&
       grid.bridge == game.processing_bridge_extended && grid.laser == game.security_unlocked &&
       grid.gate == game.cemetery_door_open && grid.barrier == game.red_signal_on {
        return
    }
    grid.ready = true
    grid.room = game.room
    grid.bridge = game.processing_bridge_extended
    grid.laser = game.security_unlocked
    grid.gate = game.cemetery_door_open
    grid.barrier = game.red_signal_on
    grid.remaining = 0
    grid.retry = 0
    // The spawn grid may miss a legal lane, such as the five units
    // left above Cell 04. Use the corners of expanded obstacles for pursuit.
    grid.count=2
    body:=enemy_world_rect_at({})
    for i in 0..<game.entity_count {
        e:=&game.entities[i]
        if !e.active || !entity_solid_for_enemy(game,e) {continue}
        b:=entity_rect(e)
        for x in ([2]f32{b.x-body.x-body.width,b.x+b.width-body.x}) {
            for y in ([2]f32{b.y-body.y-body.height,b.y+b.height-body.y}) {
                p:=rl.Vector2{x,y}
                if !enemy_world_collides_at(game,p) {grid.corners[grid.count]=p;grid.count+=1}
            }
        }
    }
    for index in 0..<NAV_N {
        grid.walkable[index] = !enemy_world_collides_at(game, nav_pos(index))
    }
}

// Intersect the segment with both axis slabs. A segment tangent to a solid
// edge is legal, just like a touching (zero-area) rectangle collision.
line_hits_box :: proc(start, end: rl.Vector2, rect: rl.Rectangle) -> bool {
    enter, leave: f32 = 0, 1
    for axis in 0..<2 {
        low, size := rect.x, rect.width
        if axis == 1 { low, size = rect.y, rect.height }
        delta := end[axis] - start[axis]
        if abs(delta) < 0.000001 {
            if start[axis] <= low || start[axis] >= low+size { return false }
            continue
        }
        t0, t1 := (low-start[axis])/delta, (low+size-start[axis])/delta
        enter = max(enter, min(t0, t1))
        leave = min(leave, max(t0, t1))
        if leave <= enter { return false }
    }
    return true
}

// Test a segment against blockers, optionally accounting for the actor footprint.
clear_route :: proc(game: ^Game, start, end: rl.Vector2, footprint: bool) -> bool {
    body := enemy_world_rect_at({})
    for index in 0..<game.entity_count {
        entity := &game.entities[index]
        if !entity.active || !entity_solid_for_enemy(game, entity) { continue }
        rect := entity_rect(entity)
        if footprint {
            rect.x -= body.x + body.width
            rect.y -= body.y + body.height
            rect.width += body.width
            rect.height += body.height
        }
        if line_hits_box(start, end, rect) { return false }
    }
    return true
}

// Search for a legal spawn position rather than placing the enemy inside geometry.
snap_spawn :: proc(game: ^Game, desired: rl.Vector2, minimum: f32) -> (rl.Vector2, bool) {
    ensure_nav(game)
    player := game.entities[game.player_index].position
    if !enemy_world_collides_at(game, desired) && distance_sq(desired, player) >= minimum*minimum {
        return desired, true
    }
    best_distance := f32(1e12)
    best := desired
    for walkable, index in game.enemy.nav.walkable {
        if !walkable { continue }
        point := nav_pos(index)
        distance := distance_sq(point, desired)
        if distance < best_distance && distance_sq(point, player) >= minimum*minimum {
            best_distance = distance
            best = point
        }
    }
    return best, best_distance < 1e12
}

// Compute a route through the navigation grid to the requested target.
build_route :: proc(game:^Game,target:rl.Vector2) {
    grid:=&game.enemy.nav
    grid.remaining=0;grid.goal=target;grid.retry=0.35
    end:=target
    if enemy_world_collides_at(game,end) {
        closest,ok:=snap_spawn(game,end,0)
        if !ok {return}
        end=closest
    }
    // Dijkstra on visible corners. Each edge sweeps the entire foot box.
    grid.corners[0]=game.enemy.position;grid.corners[1]=end
    cost:[MAX_ENTITIES*4+2]f32
    prev:[MAX_ENTITIES*4+2]int
    done:[MAX_ENTITIES*4+2]bool
    for i in 1..<grid.count {cost[i]=1e12}
    for _ in 0..<grid.count {
        best:=-1;low:=f32(1e12)
        for i in 0..<grid.count {
            if !done[i] && cost[i]<low {best=i;low=cost[i]}
        }
        if best<0 {return}
        if best==1 {break}
        done[best]=true
        from:=grid.corners[best]
        for j in 1..<grid.count {
            if done[j] {continue}
            point:=grid.corners[j]
            d:=low+rl.Vector2Distance(from,point)
            if d<cost[j] && clear_route(game,from,point,true) {cost[j]=d;prev[j]=best}
        }
    }
    for at:=1;at!=0;at=prev[at] {grid.waypoint[grid.remaining]=at;grid.remaining+=1}
}

// Prefer direct movement when clear; otherwise follow the computed route.
enemy_velocity_to_target :: proc(game: ^Game, target: rl.Vector2, speed: f32) -> rl.Vector2 {
    origin := game.enemy.position
    grid := &game.enemy.nav
    if !enemy_world_collides_at(game,target) && clear_route(game, origin, target, true) {
        grid.remaining = 0
        grid.aim = target
        return seek_velocity(origin, target, speed)
    }
    ensure_nav(game)
    if (grid.remaining == 0 && grid.retry <= 0) || distance_sq(grid.goal, target) > 40*40 {
        build_route(game, target)
    }
    for grid.remaining > 0 {
        point := grid.corners[grid.waypoint[grid.remaining-1]]
        if distance_sq(origin, point) < 0.000001 { // A wider tolerance cuts diagonally into shelf corners.
            grid.remaining -= 1
            continue
        }
        if grid.remaining >= 2 && clear_route(game, origin, grid.corners[grid.waypoint[grid.remaining-2]], true) {
            grid.remaining -= 1
            continue
        }
        if !clear_route(game, origin, point, true) {
            grid.remaining = 0
            grid.retry = 0
            return {}
        }
        grid.aim = point
        return seek_velocity(origin, point, speed)
    }
    return {}
}
