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

; TEST 16-bit COLLISION

    ifconst ROOM_QUERY_SELFTEST
        jsr room_query_selftest
    endif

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

; row offset

    tya
    lsr
    lsr
    lsr
    tay

; byte index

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

room_query_set_geometry:

    sta room_query_x
    stx room_query_x+1

    ldy #5

room_query_copy_geometry:

    lda (room_query_x),y
    sta room_query_width,y

    dey
    bpl room_query_copy_geometry

    rts


room_row_offsets:

    dc.b 0,5,10,15,20,25,30,35
    dc.b 40,45,50,55,60,65,70,75
    dc.b 80,85,90,95,100,105,110,115

room_bit_masks:

    dc.b $80,$40,$20,$10,$08,$04,$02,$01

; ========================================
; 16-bit room collision query
; ========================================

ROOM_QUERY_RAM = $C9

room_query_x = ROOM_QUERY_RAM
room_query_y = ROOM_QUERY_RAM+2
room_query_width = ROOM_QUERY_RAM+4
room_query_height = ROOM_QUERY_RAM+6
room_query_stride = ROOM_QUERY_RAM+8
room_query_tile_height = ROOM_QUERY_RAM+9

; ========================================
; world collision query
;
; X/Y coordinates stored in workspace
; World Y increases upward
; Carry set   = solid
; Carry clear = empty
;
; Clobbers A, X, Y, flags
; and query X/Y workspace
;
; Requires valid room metadata and bitmap pointer
; For more informations, read docs/world-coordinates
; ========================================

room_query_invalid:

    sec
    rts

room_is_solid_world:

; validate horizontal bounds

    lda room_query_x+1
    cmp room_query_width+1
    bcc room_query_x_valid
    bne room_query_invalid

    lda room_query_x
    cmp room_query_width
    bcs room_query_invalid

room_query_x_valid:

; validate vertical bounds

    lda room_query_y+1
    cmp room_query_height+1
    bcc room_query_y_valid
    bne room_query_invalid

    lda room_query_y
    cmp room_query_height
    bcs room_query_invalid

room_query_y_valid:

    lda room_query_width+1
    ora room_query_height+1
    bne room_query_generic

    lda room_query_width
    cmp #ROOM_PIXEL_WIDTH
    bne room_query_generic

    lda room_query_height
    cmp #ROOM_PIXEL_HEIGHT
    bne room_query_generic

    lda room_query_stride
    cmp #5
    bne room_query_generic

    lda room_query_tile_height
    cmp #8
    bne room_query_generic

; convert world Y to bitmap Y

    lda #(ROOM_PIXEL_HEIGHT-1)
    sec
    sbc room_query_y
    tay

    ldx room_query_x

    jmp room_is_solid

room_query_generic:

; validate tile geometry

    lda room_query_tile_height
    beq room_query_invalid

    lda room_query_stride
    beq room_query_invalid

; convert world Y to bitmap Y
; bitmap_y = height - world_y - 1

    lda room_query_height
    clc
    sbc room_query_y
    sta room_query_y

    lda room_query_height+1
    sbc room_query_y+1
    sta room_query_y+1


; calculate bit index
; X = (pixel_x / 4) & 7

    lda room_query_x
    lsr
    lsr
    and #7
    tax

; calculate byte index
; pixel_x / 32

    lsr room_query_x+1
    ror room_query_x

    lsr room_query_x+1
    ror room_query_x

    lsr room_query_x+1
    ror room_query_x

    lsr room_query_x+1
    ror room_query_x

    lsr room_query_x+1
    ror room_query_x

; accumulate vertical byte offset
; offset += row * stride

room_query_row_loop:

    lda room_query_y+1
    bne room_query_next_row

    lda room_query_y
    cmp room_query_tile_height
    bcc room_query_read

room_query_next_row:

    lda room_query_y
    sec
    sbc room_query_tile_height
    sta room_query_y

    lda room_query_y+1
    sbc #0
    sta room_query_y+1

    lda room_query_x
    clc
    adc room_query_stride
    sta room_query_x

    bcc room_query_row_loop

    inc room_query_x+1

    jmp room_query_row_loop

; ========================================
; read banked room bitmap
; ========================================

room_query_read:

; preserve original bitmap pointer

    lda room_collision_ptr+1
    pha

; apply high byte of bitmap offset

    clc
    adc room_query_x+1
    sta room_collision_ptr+1

; read byte using existing bank gateway

    ldy room_query_x
    jsr room_read_byte

; preserve bitmap byte

    tay

; restore original bitmap pointer

    pla
    sta room_collision_ptr+1

; test bit

    tya
    ifconst ROOM_QUERY_SELFTEST
        sta room_query_x+1
        stx room_query_y+1
    endif
    and room_bit_masks,x
    beq room_query_empty

    sec
    rts

room_query_empty:

    clc
    rts

    ifconst ROOM_QUERY_SELFTEST

; {1}: world x
; {2} world y
; {3} expected collision

    mac test_collision

    lda #<{1}
    sta room_query_x

    lda #>{1}
    sta room_query_x+1

    lda #<{2}
    sta room_query_y

    lda #>{2}
    sta room_query_y+1

    jsr room_is_solid_world
    ldx #{4}

    if {3} = 1
        bcs *+5
    else
        bcc *+5
    endif

    jmp room_query_test_fail

    endm

room_query_selftest:

; preserve original bitmap pointer

    lda room_collision_ptr
    pha

    lda room_collision_ptr+1
    pha

    lda #160
    sta room_query_width

    lda #192
    sta room_query_height

    lda #0
    sta room_query_width+1
    sta room_query_height+1

    lda #5
    sta room_query_stride

    lda #8
    sta room_query_tile_height

    test_collision 0,128,1,1
    test_collision 80,128,0,2
    test_collision 64,95,1,3
    test_collision 64,96,0,4

; use existing ROM tables as a test bitmap

    lda #<playfield_reverse_byte
    sta room_collision_ptr

    lda #>playfield_reverse_byte
    sta room_collision_ptr+1

; simulated room: 320x280

    lda #<320
    sta room_query_width

    lda #>320
    sta room_query_width+1

    lda #<280
    sta room_query_height

    lda #>280
    sta room_query_height+1

    lda #10
    sta room_query_stride
    sta room_query_tile_height

; test 16-bit coordinates and offsets

    test_collision 64,9,1,5
    test_collision 68,9,0,6
    test_collision 255,9,0,7
    test_collision 256,9,1,8
    test_collision 8,255,1,9
    test_collision 8,256,1,10
    test_collision 8,259,1,11
    test_collision 8,260,0,12

; test room boundaries

    test_collision 320,100,1,13
    test_collision 100,280,1,14
    test_collision $FFFF,100,1,15

room_query_test_pass:

    ldx #$A5
    jmp room_query_test_end

room_query_test_fail:

    stx room_query_y
    ldx #$FF

room_query_test_end:

    pla
    sta room_collision_ptr+1

    pla
    sta room_collision_ptr

    stx room_query_x

    rts

    endif
