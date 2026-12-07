// states.odin — Shared enums for overall game state, room identity, facing direction, scanner mode and enemy state. These are used across the update and rendering systems.

package main

Game_State :: enum {
    TITLE,
    STORY,
    PLAYING,
    JUMPSCARE,
    GAME_OVER,
    ENDING,
}

ROOM_COUNT :: 12

Room_ID :: enum {
    ENTRANCE,
    RECEPTION,
    SECURITY,
    ARCHIVE,
    LABORATORY,
    DETENTION,
    MAINTENANCE,
    PROCESSING,
    CONTAINMENT,
    FINAL_AREA,
    STORAGE,
    BATHROOM,
}

Facing_Direction :: enum {
    DOWN,
    LEFT,
    RIGHT,
    UP,
}

Scanner_Mode :: enum {
    RED,
    BLUE,
    YELLOW,
}

Enemy_State :: enum {
    DORMANT,
    PATROL,
    SUSPICIOUS,
    INVESTIGATE,
    ALERT,
    CHASE,
    SEARCH,
    DISENGAGE,
}
