    processor 6502

; harware definition

    include "hardware/tia.inc"

; ROM entry point

    org $f000

; engine

    include "engine/video.asm"
    include "engine/playfield.asm"



reset:
    sei
    cld

    ldx #$ff
    txs

    jsr video_init
    jsr playfield_init
    lda #$46
    jsr video_set_background

main_loop:
    jsr video_draw_frame
    jmp main_loop


    org $fffa
    dc.w reset
    dc.w reset
    dc.w reset
