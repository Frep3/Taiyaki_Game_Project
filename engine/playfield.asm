; ======================================
; playfield module
; ======================================

; playfield attributes

playfield_room = $81
playfield_left_pf0 = $86
playfield_left_pf1 = $87
playfield_left_pf2 = $88
playfield_right_pf0 = $89
playfield_right_pf1 = $8a
playfield_right_pf2 = $8b

playfield_prepare_row:

    ldy #5

; prepare left pf0

    lda room_00_data,y

    lsr
    lsr
    lsr
    lsr

    tax
    lda playfield_reverse_byte,x
    sta playfield_left_pf0

; prepare left pf1

    lda room_00_data,y

    asl
    asl
    asl
    asl

    sta playfield_left_pf1

    iny
    lda room_00_data,y

    lsr
    lsr
    lsr
    lsr

    ora playfield_left_pf1
    sta playfield_left_pf1

; prepare left pf2

    lda room_00_data,y

    asl
    asl
    asl
    asl

    sta playfield_left_pf2

    iny
    lda room_00_data,y

    lsr
    lsr
    lsr
    lsr

    ora playfield_left_pf2

    tax
    lda playfield_reverse_byte,x
    sta playfield_left_pf2

; prepare right pf0

    lda room_00_data,y
    tax
    lda playfield_reverse_byte,x

    and #%11110000
    sta playfield_right_pf0

; prepare right pf1

    iny
    lda room_00_data,y
    sta playfield_right_pf1

; prepare right pf2

    iny
    lda room_00_data,y
    tax
    lda playfield_reverse_byte,x
    sta playfield_right_pf2

    rts



playfield_init:

; initialize current room

    lda #$00
    sta playfield_room

; playfield color
    lda #$0e
    sta colupf

; disable reflection

    lda #%00000000
    sta ctrlpf

; prepare first row

    jsr playfield_prepare_row

    rts

playfield_begin_frame:

; clear playfield registers

    lda #$00
    sta pf0
    sta pf1
    sta pf2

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

    ; ========================================
    ; byte reversal lookup table
    ; ========================================

playfield_reverse_byte:

    dc.b $00, $80, $40, $C0, $20, $A0, $60, $E0, $10, $90, $50, $D0, $30, $B0, $70, $F0
    dc.b $08, $88, $48, $C8, $28, $A8, $68, $E8, $18, $98, $58, $D8, $38, $B8, $78, $F8
    dc.b $04, $84, $44, $C4, $24, $A4, $64, $E4, $14, $94, $54, $D4, $34, $B4, $74, $F4
    dc.b $0C, $8C, $4C, $CC, $2C, $AC, $6C, $EC, $1C, $9C, $5C, $DC, $3C, $BC, $7C, $FC
    dc.b $02, $82, $42, $C2, $22, $A2, $62, $E2, $12, $92, $52, $D2, $32, $B2, $72, $F2
    dc.b $0A, $8A, $4A, $CA, $2A, $AA, $6A, $EA, $1A, $9A, $5A, $DA, $3A, $BA, $7A, $FA
    dc.b $06, $86, $46, $C6, $26, $A6, $66, $E6, $16, $96, $56, $D6, $36, $B6, $76, $F6
    dc.b $0E, $8E, $4E, $CE, $2E, $AE, $6E, $EE, $1E, $9E, $5E, $DE, $3E, $BE, $7E, $FE

    dc.b $01, $81, $41, $C1, $21, $A1, $61, $E1, $11, $91, $51, $D1, $31, $B1, $71, $F1
    dc.b $09, $89, $49, $C9, $29, $A9, $69, $E9, $19, $99, $59, $D9, $39, $B9, $79, $F9
    dc.b $05, $85, $45, $C5, $25, $A5, $65, $E5, $15, $95, $55, $D5, $35, $B5, $75, $F5
    dc.b $0D, $8D, $4D, $CD, $2D, $AD, $6D, $ED, $1D, $9D, $5D, $DD, $3D, $BD, $7D, $FD
    dc.b $03, $83, $43, $C3, $23, $A3, $63, $E3, $13, $93, $53, $D3, $33, $B3, $73, $F3
    dc.b $0B, $8B, $4B, $CB, $2B, $AB, $6B, $EB, $1B, $9B, $5B, $DB, $3B, $BB, $7B, $FB
    dc.b $07, $87, $47, $C7, $27, $A7, $67, $E7, $17, $97, $57, $D7, $37, $B7, $77, $F7
    dc.b $0F, $8F, $4F, $CF, $2F, $AF, $6F, $EF, $1F, $9F, $5F, $DF, $3F, $BF, $7F, $FF
