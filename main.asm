    processor 6502

; harware definition

    include "hardware/tia.inc"

; ROM entry point

    org $f000

; engine

    include "engine/video.asm"



reset:
    sei
    cld

    ldx #$ff
    txs

    jsr video_init

main_loop:
    jsr video_draw_frame
    jmp main_loop


    org $fffa
    dc.w reset
    dc.w reset
    dc.w reset
