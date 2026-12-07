// main.odin — Program entry point: initializes raylib, audio, render target and resources, loads the active JSON profile and runs the frame update/render loop.

package main

import rl "vendor:raylib"

SCREEN_WIDTH     :: 1100
SCREEN_HEIGHT    :: 640
HUD_BAND_HEIGHT :: 96
WINDOW_WIDTH     :: SCREEN_WIDTH
// Room geometry begins around y=80. Reuse that margin for the header.
WORLD_OFFSET_Y   :: HUD_BAND_HEIGHT - 80
WINDOW_HEIGHT    :: SCREEN_HEIGHT + WORLD_OFFSET_Y

presentation_rect :: proc() -> rl.Rectangle {
    w := f32(rl.GetScreenWidth())
    h := f32(rl.GetScreenHeight())
    scale := min(w / WINDOW_WIDTH, h / WINDOW_HEIGHT)
    return { (w-WINDOW_WIDTH*scale)/2, (h-WINDOW_HEIGHT*scale)/2, WINDOW_WIDTH*scale, WINDOW_HEIGHT*scale }
}

// Initialize resources once, load the active tuning profile, then update and render each frame.
main :: proc() {
    rl.SetConfigFlags({.WINDOW_RESIZABLE})
    rl.InitWindow(WINDOW_WIDTH, WINDOW_HEIGHT, "Signal Runner: Blackout")
    defer rl.CloseWindow()
    rl.SetExitKey(rl.KeyboardKey(0))

    monitor := rl.GetCurrentMonitor()
    fit := min(f32(1), f32(rl.GetMonitorWidth(monitor)-48)/WINDOW_WIDTH,
               f32(rl.GetMonitorHeight(monitor)-110)/WINDOW_HEIGHT)
    if fit > 0 && fit < 1 {
        w, h := i32(WINDOW_WIDTH*fit), i32(WINDOW_HEIGHT*fit)
        rl.SetWindowSize(w, h)
        origin := rl.GetMonitorPosition(monitor)
        rl.SetWindowPosition(i32(origin.x)+(rl.GetMonitorWidth(monitor)-w)/2,
                             i32(origin.y)+(rl.GetMonitorHeight(monitor)-h)/2)
    }
    frame := rl.LoadRenderTexture(WINDOW_WIDTH, WINDOW_HEIGHT)
    defer rl.UnloadRenderTexture(frame)
    rl.SetTextureFilter(frame.texture, .BILINEAR)
    rl.InitAudioDevice()
    defer rl.CloseAudioDevice()

    rl.SetTargetFPS(60)

    // CP3 resource-pipeline requirement remains intact: load once, share everywhere.
    resources := load_resources()
    defer unload_resources(&resources)

    tuning := load_tuning("data/tuning_active.json")
    rl.SetMusicVolume(resources.ambience_music, tuning.ambient_volume)


    game := new_game(&resources, tuning)

    for !rl.WindowShouldClose() {
        dt := min(rl.GetFrameTime(), 1.0/20.0)


        // Pass 1: gameplay, puzzles, room transitions, survival and enemy AI.
        update_game(&game, dt)
        update_sound_mix(&game,dt)

        // Pass 2: render the resulting state.
        rl.BeginTextureMode(frame)
        render_game(&game)
        rl.EndTextureMode()
        rl.BeginDrawing()
        rl.ClearBackground(rl.BLACK)
        rl.DrawTexturePro(frame.texture, {0,0,WINDOW_WIDTH,-WINDOW_HEIGHT}, presentation_rect(), {0,0}, 0, rl.WHITE)
        rl.EndDrawing()
    }
}
