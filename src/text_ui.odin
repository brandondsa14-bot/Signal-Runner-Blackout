// text_ui.odin — Reusable text and input-coordinate utilities: wraps text in panels and converts mouse coordinates into the game render space.

package main

import rl "vendor:raylib"

// Shared UI text wrapper. It measures words with their display font,
// breaks on whitespace when possible, and guarantees that text never extends
// past max_width. max_lines <= 0 means unlimited lines.
draw_text_wrapped :: proc(
    text: cstring,
    x, y, max_width, font_size, line_height: i32,
    color: rl.Color,
    max_lines: int = 0,
    font: rl.Font = {},
) -> int {
    face:=font
    if face.texture.id==0 {face=rl.GetFontDefault()}
    text_string := string(text)
    length := len(text_string)
    if length <= 0 || max_width <= 0 { return 0 }

    line_start := 0
    last_space := -1
    lines := 0
    i := 0

    for i < length {
        byte := text_string[i]
        if byte == 32 || byte == 9 { // space or tab
            last_space = i
        }

        if byte == 10 { // explicit newline
            line := rl.TextSubtext(text, i32(line_start), i32(i - line_start))
            rl.DrawTextEx(face,line,{f32(x),f32(y+i32(lines)*line_height)},f32(font_size),0.6,color)
            lines += 1
            if max_lines > 0 && lines >= max_lines { return lines }
            line_start = i + 1
            last_space = -1
            i = line_start
            continue
        }

        candidate := rl.TextSubtext(text, i32(line_start), i32(i - line_start + 1))
        if rl.MeasureTextEx(face,candidate,f32(font_size),0.6).x > f32(max_width) {
            line_end := i
            next_start := i
            if last_space >= line_start {
                line_end = last_space
                next_start = last_space + 1
            } else if line_end <= line_start {
                line_end = i + 1
                next_start = i + 1
            }

            line := rl.TextSubtext(text, i32(line_start), i32(line_end - line_start))
            rl.DrawTextEx(face,line,{f32(x),f32(y+i32(lines)*line_height)},f32(font_size),0.6,color)
            lines += 1
            if max_lines > 0 && lines >= max_lines { return lines }

            for next_start < length && (text_string[next_start] == 32 || text_string[next_start] == 9) {
                next_start += 1
            }
            line_start = next_start
            last_space = -1
            i = line_start
            continue
        }

        i += 1
    }

    if line_start < length && (max_lines <= 0 || lines < max_lines) {
        line := rl.TextSubtext(text, i32(line_start), i32(length - line_start))
        rl.DrawTextEx(face,line,{f32(x),f32(y+i32(lines)*line_height)},f32(font_size),0.6,color)
        lines += 1
    }

    return lines
}

// PLAYING is rendered below the dedicated top HUD band. Mouse-driven modal UI
// still uses the original 1100x640 coordinate system, so convert screen-space
// mouse coordinates back into gameplay/UI coordinates before hit-testing.
playing_mouse_position :: proc() -> rl.Vector2 {
    view := presentation_rect()
    if view.width <= 0 { return {-10000, -10000} }
    mouse := (rl.GetMousePosition() - rl.Vector2{view.x, view.y}) / (view.width / WINDOW_WIDTH)
    mouse[1] -= f32(WORLD_OFFSET_Y)
    if mouse[1] < 0 {
        mouse[0] = -10000
        mouse[1] = -10000
    }
    return mouse
}
