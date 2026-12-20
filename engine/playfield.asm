; ======================================
; playfield module
; ======================================

playfield_init:

    lda #$0e
    sta colupf

    lda #%00000001
    sta ctrlpf

; walls

playfield_begin_frame:

    ldy #0

    lda #%00010000
    sta pf0

    lda #%00000000
    sta pf1
    sta pf2

    rts


playfield_prepare_line:

    txa
    cmp playfield_events_y,y
    bne playfield_no_change

    lda playfield_events_pf0,y

    sec
    rts

playfield_no_change:

    clc
    rts

playfield_apply_line:

    sta pf0

    lda playfield_events_pf1,y
    sta pf1

    lda playfield_events_pf2,y
    sta pf2

    iny
    rts


playfield_draw_end:
    rts

; =================================
; room data
; =================================

playfield_events_y:
    dc.b 104, 96, 8, 0

playfield_events_pf0:

; room 0
    dc.b $10, $10, $f0, $00

; room 1
    dc.b $10, $10, $10, $10, $f0, $00

playfield_events_pf1:
    dc.b %00000000
    dc.b %00000000
    dc.b %11111111

playfield_events_pf2:
    dc.b %11110000
    dc.b %00000000
    dc.b %11111111
