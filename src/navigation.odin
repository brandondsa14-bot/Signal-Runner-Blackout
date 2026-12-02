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
    remaining: int,
    goal, aim: rl.Vector2,
    retry: f32,
}

nav_pos :: proc(index: int) -> rl.Vector2 {
    return {f32((index % NAV_W)*NAV_CELL), f32((index / NAV_W)*NAV_CELL)}
}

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
        if abs(delta) < 0.0001 {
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

build_route :: proc(game: ^Game, target: rl.Vector2) {
    grid := &game.enemy.nav
    origin := game.enemy.position
    grid.remaining = 0
    grid.goal = target
    grid.retry = 0.35

    // Connect the actual position to a reachable grid node. Nearest by
    // distance alone can pick the wrong side of a desk.
    start := -1
    nearest := f32(1e12)
    ox, oy := int(origin.x)/NAV_CELL, int(origin.y)/NAV_CELL
    for y in max(0, oy-2)..=min(NAV_H-1, oy+2) {
        for x in max(0, ox-2)..=min(NAV_W-1, ox+2) {
            index := y*NAV_W+x
            point := nav_pos(index)
            distance := distance_sq(point, origin)
            if grid.walkable[index] && distance < nearest && clear_route(game, origin, point, true) {
                start, nearest = index, distance
            }
        }
    }
    if start < 0 { return }

    previous, queue: [NAV_N]int
    visited: [NAV_N]bool
    head, count := 0, 1
    queue[0] = start
    visited[start] = true
    best := start
    best_distance := distance_sq(nav_pos(start), target)
    directions := [4]int{-1, 1, -NAV_W, NAV_W}
    for head < count {
        index := queue[head]
        head += 1
        distance := distance_sq(nav_pos(index), target)
        if distance < best_distance { best, best_distance = index, distance }
        if distance < 64 { break }
        for delta in directions {
            neighbor := index+delta
            if neighbor < 0 || neighbor >= NAV_N || visited[neighbor] ||
               !grid.walkable[neighbor] || abs(neighbor%NAV_W-index%NAV_W) > 1 { continue }
            previous[neighbor] = index
            visited[neighbor] = true
            queue[count] = neighbor
            count += 1
        }
    }
    // A sound source can be inside a solid prop. Stop at its closest reachable tile.
    for at := best; at != start; at = previous[at] {
        grid.waypoint[grid.remaining] = at
        grid.remaining += 1
    }
    if distance_sq(origin, nav_pos(start)) > 0.0001 {
        grid.waypoint[grid.remaining] = start
        grid.remaining += 1
    }
}

enemy_velocity_to_target :: proc(game: ^Game, target: rl.Vector2, speed: f32) -> rl.Vector2 {
    origin := game.enemy.position
    grid := &game.enemy.nav
    if clear_route(game, origin, target, true) {
        grid.remaining = 0
        grid.aim = target
        return seek_velocity(origin, target, speed)
    }
    ensure_nav(game)
    if (grid.remaining == 0 && grid.retry <= 0) || distance_sq(grid.goal, target) > 40*40 {
        build_route(game, target)
    }
    for grid.remaining > 0 {
        point := nav_pos(grid.waypoint[grid.remaining-1])
        if distance_sq(origin, point) < 0.0001 {
            grid.remaining -= 1
            continue
        }
        if grid.remaining >= 2 && clear_route(game, origin, nav_pos(grid.waypoint[grid.remaining-2]), true) {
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
