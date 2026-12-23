; ========================================
; playfield module
; ========================================

; horizontal scrow offsets

playfield_collumn_offset = $93
playfield_scrow_phase_x = $94

; playfield attributes

playfield_room = $81

; playfield buffers

playfield_buffer_a = $86
playfield_buffer_b = playfield_buffer_a+6

; buffer A register offsets

playfield_first_row_offset = $c4
playfield_first_row_offset_hi = $99
playfield_row_ptr = $9c
playfield_row_ptr_hi = $9d
playfield_scrow_phase_y    = $c5
playfield_room_stride   = $c6
playfield_left_pf0  = playfield_buffer_a
playfield_left_pf1  = playfield_buffer_a+1
playfield_left_pf2  = playfield_buffer_a+2

playfield_right_pf0 = playfield_buffer_a+3
playfield_right_pf1 = playfield_buffer_a+4
playfield_right_pf2 = playfield_buffer_a+5

; constants

playfield_tile_height = 10

; ========================================
; playfield initialization
; ========================================

playfield_init:

; initialize current room

    lda #$00
    jsr playfield_set_room

; configure playfield color

    lda #$0e
    sta colupf

; disable playfield reflection

    lda #$00
    sta ctrlpf

; prepare the first map row

    jsr playfield_prepare_view
    jsr playfield_prepare_row_ptr
    jsr playfield_prepare_row

    rts

; align image
playfield_prepare_view:
; calculate vertical viewport offset
    lda #<camera_max_y
    sec
    sbc camera_y
    sta playfield_first_row_offset

    lda #>camera_max_y
    sbc camera_y_hi
    sta playfield_first_row_offset_hi
    lda #0
    ldx #16

playfield_divide_tile_height:
    asl playfield_first_row_offset
    rol playfield_first_row_offset_hi
    rol

    cmp #playfield_tile_height

    bcc playfield_divide_next_bit

    sbc #playfield_tile_height

    inc playfield_first_row_offset


playfield_divide_next_bit:
    dex
    bne playfield_divide_tile_height
    sta playfield_scrow_phase_y

playfield_multiply_stride:

    clc
    adc playfield_first_row_offset
    tay

    lda playfield_row_ptr_hi
    adc playfield_first_row_offset_hi
    sta playfield_row_ptr_hi

    tya

    dex

    bne playfield_multiply_stride

    sta playfield_first_row_offset
    lda playfield_row_ptr_hi
    sta playfield_first_row_offset_hi


    lda camera_x
    and #%11100000
    lsr
    lsr
    lsr
    lsr
    lsr
    sta playfield_collumn_offset

    lda camera_x
    and #%00011100
    lsr
    lsr
    sta playfield_scrow_phase_x

    rts

; Input:
; playfield_row_ptr: 16-bit map row address

playfield_prepare_row_ptr:

    ldx playfield_room
    lda room_data_lo_table,x
    clc
    adc playfield_first_row_offset

    sta playfield_row_ptr
    lda room_data_hi_table,x
    adc playfield_first_row_offset_hi
    sta playfield_row_ptr_hi

    lda playfield_row_ptr
    clc
    adc playfield_collumn_offset
    sta playfield_row_ptr
    lda playfield_row_ptr_hi
    adc #0
    sta playfield_row_ptr_hi


    rts

playfield_increment_row_ptr:

    lda playfield_row_ptr
    clc
    adc playfield_room_stride
    sta playfield_row_ptr

    lda playfield_row_ptr_hi
    adc #0
    sta playfield_row_ptr_hi

    rts

; buffer to support vertical scrolling

playfield_prepare_buffers:

; calculate second visible row offset

    jsr playfield_prepare_row_ptr
    jsr playfield_increment_row_ptr
    jsr playfield_prepare_row

    ldx #5

playfield_copy_buffer:

    lda playfield_buffer_a,x
    sta playfield_buffer_b,x

    dex
    bpl playfield_copy_buffer

; prepare first visible row in buffer A

    jsr playfield_prepare_row_ptr
    jsr playfield_prepare_row

    rts
; ========================================
; frame initialization
; ========================================

playfield_begin_frame:

    lda #$00
    sta pf0
    sta pf1
    sta pf2

    rts

; ========================================
; room selection
; ========================================

playfield_set_room:

    sta playfield_room
    tax
    lda room_stride_table,x
    sta playfield_room_stride

    rts

; ========================================
; row preparation
; ========================================

; Input:
; Y: map row byte offset
;
; Output:
; Buffer A contains six TIA playfield bytes.
;
; Clobbers:
; A, X, Y and processor flags.
;
; Run outside the visible kernel.


playfield_prepare_row:

; prepare left pf0

    ldy #0

    lda (playfield_row_ptr),y

    lsr
    lsr
    lsr
    lsr

    tax
    lda playfield_reverse_byte,x
    sta playfield_left_pf0

; prepare left pf1

    lda (playfield_row_ptr),y

    asl
    asl
    asl
    asl

    sta playfield_left_pf1

    iny
    lda (playfield_row_ptr),y

    lsr
    lsr
    lsr
    lsr

    ora playfield_left_pf1
    sta playfield_left_pf1

; prepare left pf2

    lda (playfield_row_ptr),y

    asl
    asl
    asl
    asl

    sta playfield_left_pf2

    iny
    lda (playfield_row_ptr),y

    lsr
    lsr
    lsr
    lsr

    ora playfield_left_pf2

    tax
    lda playfield_reverse_byte,x
    sta playfield_left_pf2

; prepare right pf0

    lda (playfield_row_ptr),y
    tax
    lda playfield_reverse_byte,x

    and #%11110000
    sta playfield_right_pf0

; prepare right pf1

    iny
    lda (playfield_row_ptr),y
    sta playfield_right_pf1

; prepare right pf2

    iny
    lda (playfield_row_ptr),y
    tax
    lda playfield_reverse_byte,x
    sta playfield_right_pf2

    rts


; ========================================
; left PF0 lookup table
; reverses the high nibble
; ========================================

    align 256

playfield_left_pf0_table:

    ds.b 16, $00
    ds.b 16, $80
    ds.b 16, $40
    ds.b 16, $C0
    ds.b 16, $20
    ds.b 16, $A0
    ds.b 16, $60
    ds.b 16, $E0
    ds.b 16, $10
    ds.b 16, $90
    ds.b 16, $50
    ds.b 16, $D0
    ds.b 16, $30
    ds.b 16, $B0
    ds.b 16, $70
    ds.b 16, $F0

; ========================================
; byte reversal lookup table
; ========================================

    align 256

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
