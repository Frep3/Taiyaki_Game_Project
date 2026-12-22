; ============================================
; room 00 - rendering stress test
; ============================================

room_00_width  = 40
room_00_height = 28
room_00_stride = 5
room_00_index_limit = (video_vible_rows - 1) * room_00_stride

    align 256

room_00_data:

; ceiling

    dc.b $FF, $FF, $FF, $FF, $FF

; alternating bit patterns

    dc.b $AA, $55, $AA, $55, $AB
    dc.b $D5, $AA, $55, $AA, $55
    dc.b $F0, $0F, $F0, $0F, $F1
    dc.b $8F, $F0, $0F, $F0, $0F

; asymmetric patterns

    dc.b $81, $12, $34, $56, $79
    dc.b $89, $AB, $CD, $EF, $01
    dc.b $FE, $DC, $00, $98, $77
    dc.b $D4, $32, $00, $EF, $CD
    dc.b $80, $00, $00, $00, $01

; mixed nibble patterns

    dc.b $CC, $33, $CC, $33, $CD
    dc.b $B3, $CC, $00, $CC, $33
    dc.b $AA, $00, $00, $00, $AB
    dc.b $80, $00, $00, $00, $01
    dc.b $88, $44, $22, $11, $89
    dc.b $91, $22, $44, $88, $11

; alternating platforms

    dc.b $80, $FF, $00, $00, $01
    dc.b $80, $00, $00, $FF, $01
    dc.b $F0, $00, $0F, $00, $01
    dc.b $80, $00, $F0, $00, $0F

; dense and sparse patterns

    dc.b $FF, $00, $FF, $00, $FF
    dc.b $80, $FF, $00, $FF, $01
    dc.b $AA, $AA, $AA, $AA, $AB
    dc.b $D5, $55, $55, $55, $55

; playfield register boundary patterns

    dc.b $88, $81, $18, $81, $19
    dc.b $91, $18, $81, $18, $81
    dc.b $80, $00, $81, $00, $01

; floor

    dc.b $FF, $FF, $FF, $FF, $FF

; protection line

    dc.b $ff, $ff, $ff, $ff, $ff
