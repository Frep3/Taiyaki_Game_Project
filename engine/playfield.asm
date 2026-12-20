; ======================================
; playfield module
; ======================================

playfield_init:

    lda #$0e
    sta colupf

    lda #%00000001
    sta ctrlpf

playfield_begin_frame:

    lda #%00010000
    sta pf0

    lda #%00000000
    sta pf1
    sta pf2

    rts

playfield_draw_line

    cpx #8
    bne playfield_draw_end

    lda #%11110000
    sta pf0

    lda #%11111111
    sta pf1
    sta pf2
playfield_draw_end:
    rts
