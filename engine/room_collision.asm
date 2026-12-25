; ========================================
; packed room collision bitmap
; ========================================

ROOM_PIXEL_WIDTH    = 160
ROOM_PIXEL_HEIGHT   = 192

room_collision_ptr = $B6

; A = bitmap address low
; X = bitmap address high

room_collision_set_bitmap:
    sta room_collision_ptr
    stx room_collision_ptr+1
    rts
; X = pixel x
; Y = pixel y (top-down)
; Carry = solid
; Clobbers A, X, Y and flags

room_is_solid:

    cpx #ROOM_PIXEL_WIDTH
    bcs room_solid

    cpy #ROOM_PIXEL_HEIGHT
    bcs room_solid

; Tile row index (eight scanlines per row)

    tya
    lsr
    lsr
    lsr
    tay

; Packed bitmap byte offset (eight four-pixel columns per byte)

    txa
    lsr
    lsr
    lsr
    lsr
    lsr
    clc
    adc room_row_offsets,y
    tay

; bit index

    txa
    lsr
    lsr
    and #7
    tax

    jsr room_read_byte
    and room_bit_masks,x
    beq room_empty

room_solid:

    sec
    rts

room_empty:

    clc
    rts

room_row_offsets:

    dc.b 0,5,10,15,20,25,30,35
    dc.b 40,45,50,55,60,65,70,75
    dc.b 80,85,90,95,100,105,110,115

room_bit_masks:

    dc.b $80,$40,$20,$10,$08,$04,$02,$01
