; ========================================
; bank 7 field (engine)
; ========================================

    seg bank7
    bank_begin 7

    include "engine/video.asm"
    include "engine/playfield.asm"
    include "engine/input.asm"
    include "engine/room_collision.asm"
    include "engine/physics.asm"
    include "engine/player_jump.asm"

    include "rooms/rooms.asm"
    include "rooms/room_00.asm"

    include "entities/player.asm"
    include "entities/player_movement.asm"

; queue sound effect

play_sfx:

    sta sfx_pos
    rts

; initialization

reset:

    sei
    cld

    ldx #$FF
    txs

    jsr video_init
    jsr music_init
    jsr player_init
    jsr playfield_init
    jsr input_init

    lda #0
    jsr playfield_set_room

    lda #<room_00_data
    ldx #>room_00_data
    jsr room_collision_set_bipmap

    jsr physics_init

    lda #$46
    jsr video_set_background

; main loop

main_loop:

    jsr video_draw_frame
    jmp main_loop

    bank_end 7
