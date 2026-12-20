; =======================================
; video module
; =======================================

video_init:
    lda #$00
    sta colubk

    lda #$0e
    sta colupf

    lda #$f0
    sta pf0

    lda #$00
    sta pf1
    sta pf2

    lda #$00
    sta ctrlpf

    lda #$00
    sta grp0
    sta grp1
    rts

video_draw_frame:

; vertical syncronisation

    lda #$02
    sta vsync
    sta wsync
    sta wsync
    sta wsync

    lda #$00
    sta vsync

; vertical blank

    lda #$02
    sta vblank

    ldx #37

vblank_loop:
    sta wsync
    dex
    bne vblank_loop

    lda #$00
    sta vblank

; visible area

    ldx #192

visible_loop:
    lda #$00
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

    rts
