; ============================================
; room 00 - horizontal scrolling stress test
; ============================================

room_00_width  = 80
room_00_height = 28
room_00_stride = 10

    align 256

room_00_data:

; ceiling

    dc.b $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF

; alternating bit patterns

    dc.b $AA, $55, $AA, $55, $AB, $55, $AA, $55, $AA, $55
    dc.b $D5, $AA, $55, $AA, $55, $AA, $55, $AA, $55, $AB
    dc.b $F0, $0F, $F0, $0F, $F1, $0F, $F0, $0F, $F0, $0F
    dc.b $8F, $F0, $0F, $F0, $0F, $F0, $0F, $F0, $0F, $F1

; asymmetric patterns

    dc.b $81, $12, $34, $56, $79, $87, $65, $43, $21, $01
    dc.b $89, $AB, $CD, $EF, $01, $12, $34, $56, $78, $91
    dc.b $FE, $DC, $00, $98, $77, $89, $00, $CD, $EF, $01
    dc.b $D4, $32, $00, $EF, $CD, $AB, $00, $65, $43, $21
    dc.b $80, $00, $00, $00, $01, $00, $00, $00, $00, $01

; mixed nibble patterns

    dc.b $CC, $33, $CC, $33, $CD, $33, $CC, $33, $CC, $33
    dc.b $B3, $CC, $00, $CC, $33, $CC, $00, $33, $CC, $01
    dc.b $AA, $00, $00, $00, $AB, $55, $00, $00, $00, $55
    dc.b $80, $00, $00, $00, $01, $00, $00, $00, $00, $01
    dc.b $88, $44, $22, $11, $89, $11, $22, $44, $88, $01
    dc.b $91, $22, $44, $88, $11, $88, $44, $22, $11, $89

; alternating platforms

    dc.b $80, $FF, $00, $00, $01, $00, $00, $FF, $00, $01
    dc.b $80, $00, $00, $FF, $01, $00, $FF, $00, $00, $01
    dc.b $F0, $00, $0F, $00, $01, $0F, $00, $F0, $00, $01
    dc.b $80, $00, $F0, $00, $0F, $00, $0F, $00, $F0, $01

; dense and sparse patterns

    dc.b $FF, $00, $FF, $00, $FF, $00, $FF, $00, $FF, $01
    dc.b $80, $FF, $00, $FF, $01, $FF, $00, $FF, $00, $01
    dc.b $AA, $AA, $AA, $AA, $AB, $55, $55, $55, $55, $55
    dc.b $D5, $55, $55, $55, $55, $AA, $AA, $AA, $AA, $AB

; playfield register boundary patterns

    dc.b $88, $81, $18, $81, $19, $18, $81, $18, $81, $89
    dc.b $91, $18, $81, $18, $81, $18, $81, $18, $81, $19
    dc.b $80, $00, $81, $00, $01, $00, $18, $00, $00, $01

; floor

    dc.b $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF

; protection row

    dc.b $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
