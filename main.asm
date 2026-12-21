    processor 6502

; harware definition

    include "hardware/tia.inc"

; ROM entry point

    org $f000

; engine

    include "engine/video.asm"
    include "engine/playfield.asm"

; rooms

    include "rooms/rooms.asm"
    include "rooms/room_00.asm"

; entities

    include "entities/player.asm"
    include "music/music.asm"



reset:
    sei
    cld

    ldx #$ff
    txs

    jsr video_init
    jsr music_init
    jsr player_init
    jsr playfield_init
    lda #0
    jsr playfield_set_room
    lda #$46
    jsr video_set_background

main_loop:

; make image
    jsr video_draw_frame
    jmp main_loop

    org $fffa
    dc.w reset
    dc.w reset
    dc.w reset
