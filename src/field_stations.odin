// field_stations.odin — Station minigames: rover movement, scanner-band input and station progression. Keeps station-specific state separate from normal player movement.

package main

import rl "vendor:raylib"

Station :: enum { NONE, VENT, INDUCTION, RELAY }
Rover_Phase :: enum { DEPLOY, DRIVE, EXTRACT }
Case_Stations :: struct {
    open: Station,
    vent, safe: [2]int,
    vent_band: int,
    repeat_in, rover_time: f32,
    cargo, deployed: bool,
    rover_phase: Rover_Phase,
    bench, relay: Carrier_Lock,
    board_opened, reconstructed: bool,
    witness_topic: int,
    witness_choice, witness_reply: bool,
    status: cstring,
}
VENT_MAP := [?]string{
    "###################",
    "#S...1O.#..@3....K#",
    "#.#.###.###.#.###.#",
    "#..@.1O@..2.#.#...#",
    "#.##.##.#.###.###.#",
    "#....#....###@....#",
    "###############+###",
    "##.....1....###2###",
    "##.##.###.#####.###",
    "#.X...##.@......@.#",
    "###################",
}
start_station :: proc(g:^Game, kind:Station) {
    s:=&g.stations
    s.open=kind; s.status=""; s.repeat_in=0
    if kind==.VENT && !s.deployed {
        s.deployed=true; s.vent={1,1}; s.safe=s.vent; s.rover_phase=.DEPLOY
    }
    if kind==.INDUCTION || kind==.RELAY {
        if kind==.RELAY {s.board_opened=true}
        begin_carrier_call(active_receiver(g))
    }
    g.message_timer=0; g.player_moving=false
    stop_room_accents(g)
}
leave_station :: proc(g:^Game) {
    g.stations.open=.NONE
    g.respawn_protection=max(g.respawn_protection,1.1)
}
station_direction :: proc()->[2]int {
    if rl.IsKeyPressed(.LEFT)||rl.IsKeyPressed(.A) {return {-1,0}}
    if rl.IsKeyPressed(.RIGHT)||rl.IsKeyPressed(.D) {return {1,0}}
    if rl.IsKeyPressed(.UP)||rl.IsKeyPressed(.W) {return {0,-1}}
    if rl.IsKeyPressed(.DOWN)||rl.IsKeyPressed(.S) {return {0,1}}
    return {}
}
station_band :: proc()->int {
    if rl.IsKeyPressed(.ONE){return 1}
    if rl.IsKeyPressed(.TWO){return 2}
    if rl.IsKeyPressed(.THREE){return 3}
    return 0
}
rover_bay :: proc(ch:u8)->bool {return ch=='@'||ch=='S'||ch=='K'||ch=='X'}
// Apply rover movement and station-specific collision or interaction rules.
drive_rover :: proc(g:^Game,dt:f32) {
    s:=&g.stations
    tile:=VENT_MAP[s.vent.y][s.vent.x]
    band:=station_band()
    if band>0 {
        if rover_bay(tile) {
            s.vent_band=band;s.status="Band switched. Every other beam is live."
            rl.PlaySound(g.resources.keys[Scanner_Mode(band-1)])
        } else {s.status="Change band at a ringed tuning pad, launch, card or dock.";rl.PlaySound(g.resources.radio_tick)}
    }
    move:=station_direction()
    s.repeat_in-=dt
    if move=={} && s.repeat_in<=0 {
        if rl.IsKeyDown(.LEFT)||rl.IsKeyDown(.A){move={-1,0}}
        else if rl.IsKeyDown(.RIGHT)||rl.IsKeyDown(.D){move={1,0}}
        else if rl.IsKeyDown(.UP)||rl.IsKeyDown(.W){move={0,-1}}
        else if rl.IsKeyDown(.DOWN)||rl.IsKeyDown(.S){move={0,1}}
    }
    if move!={} {
        s.repeat_in=0.14
        dest:=s.vent+move
        next:=VENT_MAP[dest.y][dest.x]
        if next=='#' {return}
        if next=='+'&&!s.cargo || next=='O'&&s.cargo {s.status="Shutter locked. Check the freight line on the map.";return}
        if next>='1' && next<='3' && int(next-'0')!=s.vent_band {
            s.vent=s.safe;s.status="Beam contact. Tether returned to clear floor. Tune at a ringed pad."
            rl.PlaySound(g.resources.mismatch);return
        }
        s.vent=dest
        if next<'1'||next>'3' {s.safe=dest}
        s.status=""
    }
    if !rl.IsKeyPressed(.ENTER)&&!rl.IsKeyPressed(.E) {return}
    ch:=VENT_MAP[s.vent.y][s.vent.x]
    if ch=='K' && !s.cargo {
        s.cargo=true;s.status="CARD SECURED. Outbound shutters closed. Take the south freight line to DOCK."
        rl.PlaySound(g.resources.accepted)
    } else if ch=='X' && s.cargo {s.rover_phase=.EXTRACT;s.rover_time=0;rl.PlaySound(g.resources.door_sound)}
    else if ch=='X' {s.status="Dock empty. Recover the card first."}
}
// Process station input independently of normal gameplay.
update_station :: proc(g:^Game,dt:f32) {
    s:=&g.stations
    if s.open!=.VENT {update_carrier_lock(g,dt);return}
    s.rover_time+=dt
    confirm:=rl.IsKeyPressed(.ENTER)||rl.IsKeyPressed(.E)
    if s.rover_phase==.EXTRACT {
        if s.rover_time>=1.4 || confirm || rl.IsKeyPressed(.ESCAPE) {
            g.security_unlocked=true;g.security_keycard=true;g.security_laser_shutdown=1.25
            add_item_with_progress(g,.SECURITY_KEYCARD);leave_station(g);show_message(g,26);rl.PlaySound(g.resources.accepted)
        }
        return
    }
    if rl.IsKeyPressed(.ESCAPE) {leave_station(g);return}
    if s.rover_phase==.DEPLOY {
        if s.rover_time>2.4 || confirm {s.rover_phase=.DRIVE}
        return
    }
    if rl.IsKeyPressed(.R) {
        if s.cargo {s.vent={17,1}} else {s.vent={1,1}}
        s.safe=s.vent;s.vent_band=0;s.status="Rewound to the start of this leg. Cargo status retained.";return
    }
    if rl.IsKeyPressed(.B) {
        if s.cargo {s.status="Tune BLUE at CARD. Take the freight shutter south, then tune RED in the lower aisle."}
        else {s.status="Tune RED at launch. Middle pad BLUE. North pad YELLOW. The card is northeast."}
    }
    drive_rover(g,dt)
}

