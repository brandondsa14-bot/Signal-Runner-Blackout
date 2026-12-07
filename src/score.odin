// score.odin — Dynamic soundtrack: selects cues from gameplay state, adjusts music/effect levels and plays accent sounds to support tension and transitions.

package main

import rl "vendor:raylib"

Cue :: enum {QUIET,CALL,HUNT,MIRROR,LIFT,FLIGHT,DAWN,CREDITS,RESIDUE}
Cue_Files := [Cue]cstring{
    .QUIET="",.CALL="assets/lastcall_dispatch.wav",.HUNT="assets/lastcall_hunt.wav",
    .MIRROR="assets/lastcall_mirror.wav",.LIFT="assets/lastcall_lift.wav",
    .FLIGHT="assets/lastcall_flight.wav",.DAWN="assets/lastcall_dawn.wav",
    .CREDITS="assets/lastcall_credits.wav",.RESIDUE="assets/lastcall_residue.wav",
}
Accent_Hit :: enum { IMPACT, SHUTTER, BELL, ARC, TICK, RUPTURE }
Hit_Files := [Accent_Hit]cstring{
    .IMPACT="assets/lastcall_impact.wav",.SHUTTER="assets/lastcall_shutter.wav",
    .BELL="assets/lastcall_bell.wav",.ARC="assets/lastcall_arc.wav",
    .TICK="assets/lastcall_tick.wav",.RUPTURE="assets/lastcall_rupture.wav",
}
Score :: struct {cue:Cue,level,bed,explore:f32,music,fx,starts:int,paused:bool}
mix_fx :: proc(g:^Game) {
    k:=f32(g.score.fx)/10;r:=g.resources
    for m in Scanner_Mode {
        rl.SetSoundVolume(r.keys[m],0.62*k);rl.SetSoundVolume(r.desk_notes[m],0.59*k)
        rl.SetSoundVolume(r.motor_notes[m],0.59*k);rl.SetSoundVolume(r.carrier[m],0.48*k)
    }
    for a in r.accents {rl.SetSoundVolume(a,k*0.4)}
    for a in r.hits {rl.SetSoundVolume(a,k*0.45)}
    rl.SetSoundVolume(r.hits[.TICK],k*0.19)
    for a in ([]rl.Sound{r.report,r.two_taps,r.dispatch_chime,r.checkpoint_chime,r.growl,r.beacon,
        r.accepted,r.mismatch,r.boot,r.radio_tick,r.locker_beat,r.door_sound,r.heavy_step,r.coda,
        r.pickup_sound,r.scanner_success,r.scanner_fail,r.jumpscare_sound,r.field_metal,
        r.distant_metal,r.power_restore_sound,r.plumbing_sound,r.monitor_flicker_sound}) {
        rl.SetSoundVolume(a,0.47*k)
    }
    rl.SetSoundVolume(r.two_taps,0.38*k)
    if g.reduced_fx {rl.SetSoundVolume(r.report,0.23*k)}
}
accent_hit :: proc(g:^Game,id:Accent_Hit) {
    sound:=g.resources.hits[id]
    level:=f32(0.45)
    if id==.TICK {level=0.19}
    if g.reduced_fx && id!=.TICK {level*=0.58}
    rl.SetSoundVolume(sound,level*f32(g.score.fx)/10);rl.PlaySound(sound)
}
// Select a soundtrack cue based on the current game and encounter state.
score_for :: proc(g:^Game)->(Cue,f32) {
    switch g.state {
    case .TITLE:return .CALL,0.28
    case .STORY:
        if g.casework.scene==.DISPATCH {return .CALL,0.32}
        return .RESIDUE,0.27
    case .ENDING:
        if g.casework.scene==.AFTER {return .RESIDUE,0.32}
        if g.casework.scene==.CREDITS {return .CREDITS,0.36}
        return .DAWN,0.34
    case .JUMPSCARE,.GAME_OVER:return .QUIET,0
    case .PLAYING:
        if g.exit_run.live {return .FLIGHT,0.43}
        if g.scene.kind==.PROOF || g.scene.kind==.RETURN {return .LIFT,0.35}
        if g.link.phase!=.IDLE {
            if g.link.phase==.REPLY || g.link.phase==.LISTEN || g.link.phase==.TRANSFORM {return .MIRROR,0}
            return .MIRROR,0.30+0.038*f32(g.link.broken)
        }
        if g.casework.page==.PERSON && g.casework.speaking==.LEAH {return .LIFT,0.18}
        if g.enemy.cross_room_pending || (g.enemy.active && (g.enemy.state==.CHASE||g.enemy.state==.ALERT)) {return .HUNT,clamp(g.tuning.chase_volume*0.63,0,0.65)}
        if g.enemy.active && g.score.cue==.HUNT && (g.enemy.state==.SEARCH||g.enemy.state==.INVESTIGATE||g.enemy.state==.SUSPICIOUS) {return .HUNT,0.115}
    }
    return .QUIET,0
}
// Only this mixer owns the foreground stream. A new event supersedes the
// outgoing phrase. Losing contact instead lets its last notes die away.
// Apply the selected cue and volume changes over time.
update_sound_mix :: proc(g:^Game,dt:f32=1.0/60) {
    s:=&g.score;r:=g.resources
    next,amount:=score_for(g)
    pause:=g.casework.page==.PAUSE && g.state==.PLAYING
    listen:=g.hatch.open || g.stations.open==.INDUCTION || g.stations.open==.RELAY || g.link.phase==.LISTEN || g.link.phase==.REPLY
    k:=f32(s.music)/10
    if g.casework.page==.PERSON || g.objectives_open || g.search_open {amount*=0.55}
    if g.scene.kind==.SITE {amount=0}
    if listen {amount=0}
    if s.cue!=next && (next!=.QUIET || s.level<0.004) {
        if s.cue!=.QUIET {rl.StopMusicStream(r.tracks[s.cue])}
        s.cue=next;s.level=0;s.paused=false
        if next!=.QUIET {
            rl.SetMusicVolume(r.tracks[next],0);rl.PlayMusicStream(r.tracks[next]);s.starts+=1
        }
    }
    if s.cue!=.QUIET {
        track:=r.tracks[s.cue]
        if pause!=s.paused {
            if pause {rl.PauseMusicStream(track)} else {rl.ResumeMusicStream(track)}
            s.paused=pause
        }
        s.level+=(amount-s.level)*min(1,dt*7)
        if listen {s.level=0}
        rl.SetMusicVolume(track,s.level*k)
        if !pause {rl.UpdateMusicStream(track)}
    }
    // Keep the playhead running between rooms, even under special cues.
    target:=f32(0)
    if g.state==.PLAYING && next==.QUIET && !pause && !listen && g.scene.kind!=.SITE {
        target=0.17
        if modal_active(g) {target=0.045}
    }
    fade:=f32(1.6)
    if target<s.explore {fade=9}
    s.explore+=(target-s.explore)*min(1,dt*fade)
    rl.SetMusicVolume(r.exploration,s.explore*k)
    rl.UpdateMusicStream(r.exploration)
    bed:=f32(1)
    if s.cue!=.QUIET {bed=0.35}
    if modal_active(g) {bed*=0.42}
    if pause || listen {bed=0}
    s.bed+=(bed-s.bed)*min(1,dt*6)
    rl.SetMusicVolume(r.ambience_music,g.tuning.ambient_volume*s.bed*k)
    undertone:=f32(0.15)
    if g.reduced_fx {undertone=0.065}
    rl.SetMusicVolume(r.undertone,undertone*s.bed*k)
    rl.UpdateMusicStream(r.ambience_music);rl.UpdateMusicStream(r.undertone)
    if g.state==.TITLE || g.room==.ENTRANCE || g.state==.ENDING {
        if !rl.IsMusicStreamPlaying(r.weather) {rl.PlayMusicStream(r.weather)}
        rl.SetMusicVolume(r.weather,s.bed*0.32*k);rl.UpdateMusicStream(r.weather)
    } else if rl.IsMusicStreamPlaying(r.weather) {rl.StopMusicStream(r.weather)}
}
