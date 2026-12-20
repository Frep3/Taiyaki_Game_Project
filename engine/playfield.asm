; ======================================
; playfield module
; ======================================

; playfield attributes

playfield_room = $81

playfield_init:

; init curren room

    lda #$00
    sta playfield_room

    lda #$0e
    sta colupf

    lda #%00000001
    sta ctrlpf

; walls

playfield_begin_frame:

; load current room starting index
    ldx playfield_room
    ldy room_offsets,x

; first line set

    lda #%00010000
    sta pf0

    lda #%00000000
    sta pf1
    sta pf2

    rts


playfield_prepare_line:

; set line information

    txa
    cmp playfield_events_y,y
    bne playfield_no_change

    lda playfield_events_pf0,y

    sec
    rts

playfield_no_change:

; repeat previous line

    clc
    rts

playfield_apply_line:

; draw line

    sta pf0

    lda playfield_events_pf1,y
    sta pf1

    lda playfield_events_pf2,y
    sta pf2

    iny
    rts


; =================================
; room data
; =================================

playfield_events_y:
; room 0
    dc.b 104, 96, 8, 0
; room 1
    dc.b 152, 144, 72, 64, 8, 0

playfield_events_pf0:

; room 0
    dc.b $10, $10, $f0, $00

; room 1
    dc.b $10, $10, $10, $10, $f0, $00

playfield_events_pf1:

; room 0
    dc.b $00, $00, $ff, $00

; room 1
    dc.b $3c, $00, $00, $00, $ff, $00

playfield_events_pf2:

; room 0
    dc.b $f0, $00, $ff, $00

; room 1
    dc.b $00, $00, $f0, $00, $ff, $00

playfield_set_room:

    sta playfield_room
    rts
