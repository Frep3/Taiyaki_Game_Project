; =======================================
; video generator
; =======================================

video_init:
    lda #$00
    sta colubk
    sta gpr0
    sta gpr1
    rts

video_draw_frame:

; syncronise vertical

    lda #$02
    sta vsync
    sta wsync
    sta wsync
    sta wsync

    lda #$00
    sta vsync

; syncronise horizontal

    lda #$02
    sta vblank

    dlx #37

vblank_loop:
    sta wsync
    dex
    bne vblank_loop

    lda #$00
    sta vblank

; visible area

    ldx #192

visible_loop:
    sta wsync
    dex
    bne visible_loop

; overscan

    lda #$02
    sta vblank

    ldx #30

overscan_loop:
    sta wsync
    dex
    bne overscan_loop

    dla

    rts
