; ========================================
; Bank 7 - engine and game logic
; ========================================

    seg bank7
    bank_begin 7

    include "engine/video.asm"
    include "engine/playfield.asm"
    include "engine/input.asm"
    include "engine/room_collision.asm"
    include "engine/collisions.asm"
    include "engine/physics.asm"

    include "rooms/room_tables.asm"

    include "entities/player.asm"
    include "entities/enemy.asm"
    include "entities/enemy_graphics.asm"
    include "entities/player_movement.asm"
    include "entities/missile.asm"

; queue sound effect

play_sfx:

    sta sfx_pos
    rts

; Legacy pre-reset soundtrack selection (not part of the reset entry).

    lda #MUSIC_ACTION
    jsr music_select

reset:

    sei
    cld

    ldx #$FF
    txs

    jsr video_init

; initialize audio state

    lda #0
    sta sfx_pos

    lda #MUSIC_NONE
    sta music_current_track

; select gameplay soundtrack

    lda #MUSIC_ACTION
    jsr music_select

    jsr player_init
    jsr enemy_init
    jsr playfield_init
    jsr missile_init
    jsr input_init

    lda #0
    jsr playfield_set_room

    lda #<room_00_data
    ldx #>room_00_data
    jsr room_collision_set_bitmap

    jsr physics_init

    lda #$46
    jsr video_set_background

; main loop

main_loop:

    jsr video_draw_frame
    jmp main_loop

    bank_end 7
