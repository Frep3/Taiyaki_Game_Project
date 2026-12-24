; ========================================
; bank 7 field (engine)
; ========================================

    seg bank7
    bank_begin 7

    include "engine/video.asm"
    include "engine/playfield.asm"
    include "engine/input.asm"
    include "engine/room_collision.asm"
    include "engine/collisions.asm"
    include "engine/physics.asm"

    include "entities/player.asm"
    include "entities/player_movement.asm"

; queue sound effect

play_sfx:

    sta sfx_pos
    rts

; initialization

; select gameplay soundtrack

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
    jsr playfield_init
    jsr input_init

    lda #0
    jsr playfield_set_room

    lda #<room_00_data
    ldx #>room_00_data
    jsr room_collision_set_bitmap

    lda #<room_00_collision_geometry
    ldx #>room_00_collision_geometry
    jsr room_query_set_geometry

    jsr physics_init

    lda #$46
    jsr video_set_background

; main loop

main_loop:

    jsr video_draw_frame
    jmp main_loop

; room collision geometry

room_00_collision_geometry:

    dc.w room_00_width*4
    dc.w room_00_height*8
    dc.b room_00_stride
    dc.b 8

    bank_end 7
