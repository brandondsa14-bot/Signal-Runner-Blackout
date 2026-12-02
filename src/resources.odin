package main

import rl "vendor:raylib"

Resources :: struct {
    body:rl.Font,
    accents:[Accent]rl.Sound,
    dispatch_chime,checkpoint_chime:rl.Sound,
    architecture, reader_art, officer_walk: rl.Texture2D,
    keys: [Scanner_Mode]rl.Sound,
    accepted, mismatch: rl.Sound,
    actors,film,fixtures,materials:rl.Texture2D,
    weather:rl.Music,
    carrier:[Scanner_Mode]rl.Sound,
    boot,radio_tick,locker_beat,door_sound,heavy_step,coda:rl.Sound,
    player_texture:   rl.Texture2D,
    player_portrait:  rl.Texture2D,
    monster_jumpscare_texture: rl.Texture2D,
    ambience_music:   rl.Music,
    pickup_sound:     rl.Sound,
    chase_music:      rl.Music,
    scanner_success:  rl.Sound,
    scanner_fail:     rl.Sound,
    jumpscare_sound:  rl.Sound,
    field_metal: rl.Sound,
    distant_metal:    rl.Sound,
    power_restore_sound: rl.Sound,
    plumbing_sound:      rl.Sound,
    monitor_flicker_sound: rl.Sound,
}

load_resources :: proc() -> Resources {
    resources := Resources{}
    files := [Accent]cstring{.DRIP="assets/field_drip.wav",.VENT="assets/field_vent.wav",.CONTACTOR="assets/field_contactor.wav"}
    for kind in Accent {resources.accents[kind]=rl.LoadSound(files[kind])}
    resources.dispatch_chime=rl.LoadSound("assets/dispatch_filed.wav")
    rl.SetSoundVolume(resources.dispatch_chime,0.38)
    resources.checkpoint_chime=rl.LoadSound("assets/dispatch_checkpoint.wav")
    rl.SetSoundVolume(resources.checkpoint_chime,0.38)

    // CP3 pipeline preserved: resources are loaded once at game boot and shared.
    glyphs:[102]rune
    for i in 0..<95 {glyphs[i]=rune(32+i)}
    for ch,i in ([7]rune{'—','–','’','“','”','→','←'}) {glyphs[95+i]=ch}
    resources.body=rl.LoadFontEx("assets/DejaVuSans.ttf",32,raw_data(glyphs[:]),len(glyphs))
    rl.SetTextureFilter(resources.body.texture,.BILINEAR)
    resources.actors=rl.LoadTexture("assets/case_cast.png")
    resources.film=rl.LoadTexture("assets/case_reel.png")
    resources.materials=rl.LoadTexture("assets/annex_materials.png")
    resources.fixtures=rl.LoadTexture("assets/annex_fixtures.png")
    resources.architecture = rl.LoadTexture("assets/annex_rooms.png")
    resources.officer_walk = rl.LoadTexture("assets/officer_walk.png")
    resources.reader_art = rl.LoadTexture("assets/relay_operator.png")
    key_files := [Scanner_Mode]cstring{.RED="assets/relay_note_a.wav", .BLUE="assets/relay_note_b.wav", .YELLOW="assets/relay_note_c.wav"}
    for mode in Scanner_Mode {
        resources.keys[mode] = rl.LoadSound(key_files[mode])
        rl.SetSoundVolume(resources.keys[mode],0.62)
    }
    resources.accepted = rl.LoadSound("assets/relay_accept.wav")
    resources.mismatch = rl.LoadSound("assets/relay_mismatch.wav")
    resources.weather=rl.LoadMusicStream("assets/rain_line.wav")
    resources.door_sound=rl.LoadSound("assets/relay_door.wav")
    resources.heavy_step=rl.LoadSound("assets/heavy_step.wav")
    resources.coda=rl.LoadSound("assets/case_coda.wav")
    rl.SetSoundVolume(resources.door_sound,0.52)
    rl.SetSoundVolume(resources.coda,0.5)
    resources.boot=rl.LoadSound("assets/boot.wav")
    resources.radio_tick=rl.LoadSound("assets/radio_tick.wav")
    resources.locker_beat=rl.LoadSound("assets/locker_beat.wav")
    names:=[3]cstring{"assets/carrier_red.wav","assets/carrier_blue.wav","assets/carrier_yellow.wav"}
    for mode in Scanner_Mode {resources.carrier[mode]=rl.LoadSound(names[int(mode)]);rl.SetSoundVolume(resources.carrier[mode],0.48)}
    rl.SetSoundVolume(resources.boot,0.36)
    rl.SetSoundVolume(resources.radio_tick,0.45)
    rl.SetSoundVolume(resources.locker_beat,0.40)
    resources.weather.looping=true
    resources.player_texture  = rl.LoadTexture("assets/player_police.png")
    resources.player_portrait = rl.LoadTexture("assets/player_portrait.png")
    resources.monster_jumpscare_texture = rl.LoadTexture("assets/monster_jumpscare.png")
    resources.ambience_music  = rl.LoadMusicStream("assets/annex_tone.wav")
    resources.pickup_sound    = rl.LoadSound("assets/evidence_click.wav")
    resources.chase_music     = rl.LoadMusicStream("assets/monster_chase.wav")
    resources.scanner_success = rl.LoadSound("assets/scanner_success.wav")
    resources.scanner_fail    = rl.LoadSound("assets/scanner_fail.wav")
    resources.jumpscare_sound = rl.LoadSound("assets/monster_jumpscare.wav")
    resources.distant_metal   = rl.LoadSound("assets/distant_metal.wav")
    resources.field_metal = rl.LoadSoundAlias(resources.distant_metal)
    resources.power_restore_sound = rl.LoadSound("assets/power_restore.wav")
    resources.plumbing_sound = rl.LoadSound("assets/plumbing.wav")
    resources.monitor_flicker_sound = rl.LoadSound("assets/monitor_flicker.wav")

    resources.ambience_music.looping = true
    resources.chase_music.looping = true
    rl.PlayMusicStream(resources.ambience_music)

    return resources
}

unload_resources :: proc(resources: ^Resources) {
    rl.UnloadTexture(resources.architecture)
    rl.UnloadTexture(resources.reader_art)
    rl.UnloadTexture(resources.officer_walk)
    for mode in Scanner_Mode {rl.UnloadSound(resources.keys[mode])}
    rl.UnloadSound(resources.accepted)
    rl.UnloadSound(resources.mismatch)
    for sound in resources.accents {rl.UnloadSound(sound)}
    rl.UnloadSound(resources.dispatch_chime)
    rl.UnloadSound(resources.checkpoint_chime)
    rl.UnloadFont(resources.body)
    rl.UnloadTexture(resources.materials)
    rl.UnloadTexture(resources.actors);rl.UnloadTexture(resources.film);rl.UnloadTexture(resources.fixtures)
    rl.UnloadMusicStream(resources.weather)
    rl.UnloadSound(resources.door_sound);rl.UnloadSound(resources.heavy_step);rl.UnloadSound(resources.coda)
    rl.UnloadSound(resources.boot);rl.UnloadSound(resources.radio_tick);rl.UnloadSound(resources.locker_beat)
    for mode in Scanner_Mode {rl.UnloadSound(resources.carrier[mode])}
    rl.UnloadTexture(resources.player_texture)
    rl.UnloadTexture(resources.player_portrait)
    rl.UnloadTexture(resources.monster_jumpscare_texture)
    rl.UnloadMusicStream(resources.ambience_music)
    rl.UnloadSound(resources.pickup_sound)
    rl.UnloadMusicStream(resources.chase_music)
    rl.UnloadSound(resources.scanner_success)
    rl.UnloadSound(resources.scanner_fail)
    rl.UnloadSound(resources.jumpscare_sound)
    rl.UnloadSoundAlias(resources.field_metal)
    rl.UnloadSound(resources.distant_metal)
    rl.UnloadSound(resources.power_restore_sound)
    rl.UnloadSound(resources.plumbing_sound)
    rl.UnloadSound(resources.monitor_flicker_sound)
}

update_sound_mix :: proc(g:^Game){
    r:=g.resources
    rain:=g.room==.ENTRANCE || g.state==.TITLE || g.state==.ENDING
    if rain {
        if !rl.IsMusicStreamPlaying(r.weather){rl.PlayMusicStream(r.weather)}
        rl.UpdateMusicStream(r.weather);rl.SetMusicVolume(r.weather,g.tuning.ambient_volume*0.72)
    } else if rl.IsMusicStreamPlaying(r.weather){rl.StopMusicStream(r.weather)}
    vol:=g.tuning.ambient_volume
    if !g.case_transmitted && (g.room==.BATHROOM || g.room==.ARCHIVE || g.room==.FINAL_AREA) {vol*=0.44}
    if g.hatch.open {vol=0}
    if modal_active(g) || g.state!=.PLAYING || guidance_threat(g) {stop_room_accents(g)}
    if g.player_hidden || modal_active(g) {vol*=0.35}
    if g.enemy.state==.ALERT || g.enemy.state==.CHASE {vol*=0.4}
    rl.SetMusicVolume(r.ambience_music,vol)
    chase:=g.tuning.chase_volume
    if modal_active(g) || g.reduced_fx || g.player_hidden {chase*=0.28}
    if g.hatch.open {chase=0}
    rl.SetMusicVolume(r.chase_music,chase)
}
