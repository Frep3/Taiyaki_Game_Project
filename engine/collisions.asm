; ========================================
; player collision solver
; ========================================

collision_target          = $B8
collision_candidate       = $B9
collision_edge_x          = $BA
collision_edge_y          = $BB
collision_world_target    = collision_target
collision_world_candidate = collision_edge_x

; ========================================
; horizontal collision
; A = desired horizontal position
; Carry = blocked
; ========================================

collision_move_x:

    sta collision_world_target
    stx collision_world_target+1

collision_x_loop:

; compare current position with target

    lda player_x_hi
    cmp collision_world_target+1

    bcc collision_x_right
    bne collision_x_left

    lda player_x
    cmp collision_world_target

    bcc collision_x_right
    bne collision_x_left

    clc
    rts

; ========================================
; move left
; ========================================

collision_x_left:

    lda player_x
    sec
    sbc #1
    sta collision_world_candidate

    lda player_x_hi
    sbc #0
    sta collision_world_candidate+1

; check tile boundary

    lda collision_world_candidate
    and #3
    cmp #3

    bne collision_x_commit

; leading left edge

    lda collision_world_candidate
    ldx collision_world_candidate+1

    jmp collision_x_check

; ========================================
; move right
; ========================================

collision_x_right:

    lda player_x
    clc
    adc #1
    sta collision_world_candidate

    lda player_x_hi
    adc #0
    sta collision_world_candidate+1

; check tile boundary

    lda collision_world_candidate
    and #3
    cmp #1

    bne collision_x_commit

; leading right edge

    lda collision_world_candidate
    clc
    adc #(PLAYER_WIDTH-1)
    tay

    lda collision_world_candidate+1
    adc #0
    tax

    tya

collision_x_check:

    jsr collision_world_check_edge
    bcs collision_x_blocked

collision_x_commit:

    lda collision_world_candidate
    sta player_x

    lda collision_world_candidate+1
    sta player_x_hi

    jmp collision_x_loop

collision_x_blocked:

    sec
    rts


; ========================================
; check vertical hitbox edge
;
; A = edge X low
; X = edge X high
; ========================================

collision_world_check_edge:

    sta room_query_x
    stx room_query_x+1

; select fast path

    lda room_query_width+1
    ora room_query_height+1
    bne collision_world_edge_generic

    lda room_query_width
    cmp #ROOM_PIXEL_WIDTH
    bne collision_world_edge_generic

    lda room_query_height
    cmp #ROOM_PIXEL_HEIGHT
    bne collision_world_edge_generic

    lda room_query_stride
    cmp #5
    bne collision_world_edge_generic

    lda room_query_tile_height
    cmp #8
    bne collision_world_edge_generic

; validate coordinates

    lda room_query_x+1
    ora player_y_hi
    bne collision_world_edge_fast_blocked

    lda player_y
    cmp #ROOM_PIXEL_HEIGHT
    bcs collision_world_edge_fast_blocked

    cmp #(PLAYER_HEIGHT-1)
    bcc collision_world_edge_fast_blocked

; top sample

    lda #(ROOM_PIXEL_HEIGHT-1)
    sec
    sbc player_y
    sta room_query_y

    tay
    ldx room_query_x

    jsr room_is_solid
    bcs collision_world_edge_fast_blocked

; skip redundant sample when aligned

    lda room_query_y
    and #7
    beq collision_world_edge_fast_empty

; bottom sample

    lda room_query_y
    clc
    adc #(PLAYER_HEIGHT-1)
    tay

    ldx room_query_x
    jmp room_is_solid

collision_world_edge_fast_empty:

    clc
    rts

collision_world_edge_fast_blocked:

    sec
    rts

collision_world_edge_generic:

    lda room_query_x
    ldx room_query_x+1

; preserve edge coordinates

    pha
    txa
    pha

; top sample

    lda player_y
    sta room_query_y

    lda player_y_hi
    sta room_query_y+1

    jsr room_is_solid_world

; restore edge coordinates

    pla
    sta room_query_x+1

    pla
    sta room_query_x

    bcs collision_world_edge_blocked

; bottom sample

    lda player_y
    sec
    sbc #(PLAYER_HEIGHT-1)
    sta room_query_y

    lda player_y_hi
    sbc #0
    sta room_query_y+1

    jmp room_is_solid_world

collision_world_edge_blocked:

    sec
    rts

; ========================================
; vertical collision
; A = desired vertical position
; Carry = blocked
; ========================================

collision_move_y:

    sta collision_world_target
    stx collision_world_target+1

collision_y_loop:

; compare current position with target

    lda player_y_hi
    cmp collision_world_target+1

    bcc collision_y_up
    bne collision_y_down

    lda player_y
    cmp collision_world_target

    bcc collision_y_up
    bne collision_y_down

    clc
    rts

; ========================================
; move down
; ========================================

collision_y_down:

    lda player_y
    sec
    sbc #1
    sta collision_world_candidate

    lda player_y_hi
    sbc #0
    sta collision_world_candidate+1

; calculate leading bottom edge

    lda collision_world_candidate
    sec
    sbc #(PLAYER_HEIGHT-1)
    sta room_query_y

    lda collision_world_candidate+1
    sbc #0
    sta room_query_y+1

    bcc collision_blocked

; check tile boundary

    jsr collision_world_y_phase

    clc
    adc #1
    cmp room_query_tile_height
    bne collision_y_commit

    jmp collision_y_check

; ========================================
; move up
; ========================================

collision_y_up:

    lda player_y
    clc
    adc #1
    sta collision_world_candidate

    lda player_y_hi
    adc #0
    sta collision_world_candidate+1

; calculate leading top edge

    lda collision_world_candidate
    sta room_query_y

    lda collision_world_candidate+1
    sta room_query_y+1

; check tile boundary

    jsr collision_world_y_phase
    cmp #0
    bne collision_y_commit

collision_y_check:

    jsr collision_world_check_horizontal_edge
    bcs collision_blocked

collision_y_commit:

    lda collision_world_candidate
    sta player_y

    lda collision_world_candidate+1
    sta player_y_hi

    jmp collision_y_loop

collision_blocked:

    sec
    rts

collision_clear:

    clc
    rts

; ========================================
; vertical edge checks
; ========================================

collision_vertical_edge:

    lda #191
    sec
    sbc player_y
    sta collision_edge_y

    tay
    ldx collision_edge_x
    jsr room_is_solid
    bcs collision_blocked

    lda collision_edge_y
    clc
    adc #(PLAYER_HEIGHT-1)
    tay

    ldx collision_edge_x
    jmp room_is_solid

; ========================================
; horizontal edge checks
; ========================================

collision_horizontal_edge:

    ldx player_x

collision_horizontal_edge_at:

    stx collision_edge_x
    ldy collision_edge_y

    jsr room_is_solid
    bcs collision_blocked

; middle sample

    lda collision_edge_x
    clc
    adc #4
    tax

    ldy collision_edge_y

    jsr room_is_solid
    bcs collision_blocked

; skip redundant sample when tile-aligned

    lda collision_edge_x
    and #3
    beq collision_clear

; right edge

    lda collision_edge_x
    clc
    adc #(PLAYER_WIDTH-1)
    tax

    ldy collision_edge_y
    jmp room_is_solid

; ========================================
; ground detection
; ========================================

collision_grounded:

; calculate point below player

    lda player_y
    sec
    sbc #PLAYER_HEIGHT
    sta room_query_y

    lda player_y_hi
    sbc #0
    sta room_query_y+1

; below room limits is solid

    bcs collision_grounded_inside

    sec
    rts

collision_grounded_inside:

; fast boundary check for 8-pixel tiles

    lda room_query_tile_height
    cmp #8
    bne collision_grounded_query

    lda room_query_y
    and #7
    cmp #7
    beq collision_grounded_query

    clc
    rts

collision_grounded_query:

    jmp collision_world_check_horizontal_edge


; ========================================
; temporary standard room edge adapter
; ========================================

collision_world_check_horizontal_edge:

; select fast path

    lda room_query_width+1
    ora room_query_height+1
    bne collision_world_horizontal_generic

    lda room_query_width
    cmp #ROOM_PIXEL_WIDTH
    bne collision_world_horizontal_generic

    lda room_query_height
    cmp #ROOM_PIXEL_HEIGHT
    bne collision_world_horizontal_generic

    lda room_query_stride
    cmp #5
    bne collision_world_horizontal_generic

    lda room_query_tile_height
    cmp #8
    bne collision_world_horizontal_generic

    lda room_query_y+1
    ora player_x_hi
    bne collision_world_horizontal_blocked

    lda room_query_y
    cmp #ROOM_PIXEL_HEIGHT
    bcs collision_world_horizontal_blocked

; preserve candidate before legacy query

    lda collision_world_candidate
    pha

    lda collision_world_candidate+1
    pha

    lda #(ROOM_PIXEL_HEIGHT-1)
    sec
    sbc room_query_y
    sta collision_edge_y

    jsr collision_horizontal_edge

; restore candidate

    pla
    sta collision_world_candidate+1

    pla
    sta collision_world_candidate

    rts


; ========================================
; generic horizontal edge query
; ========================================

collision_world_horizontal_generic:

; left sample

    lda #0
    jsr collision_world_horizontal_sample
    bcs collision_world_horizontal_blocked

; middle sample

    lda #4
    jsr collision_world_horizontal_sample
    bcs collision_world_horizontal_blocked

; skip redundant sample when aligned (3 time that i said this (i think))

    lda player_x
    and #3
    beq collision_world_horizontal_empty

; right sample

    lda #(PLAYER_WIDTH-1)
    jmp collision_world_horizontal_sample

collision_world_horizontal_blocked:

    sec
    rts

collision_world_horizontal_empty:

    clc
    rts

; ========================================
; sample horizontal edge
;
; A = horizontal offset
; ========================================

collision_world_horizontal_sample:

    clc
    adc player_x
    sta room_query_x

    lda player_x_hi
    adc #0
    sta room_query_x+1

    bcs collision_world_horizontal_blocked

; preserve world Y

    lda room_query_y
    pha

    lda room_query_y+1
    pha

    jsr room_is_solid_world

; restore world Y

    pla
    sta room_query_y+1

    pla
    sta room_query_y

    rts

; ========================================
; calculate vertical tile phase
;
; A = world Y % tile height
; ========================================

collision_world_y_phase:

; fast path for 8-pixel tiles

    lda room_query_tile_height
    cmp #8
    bne collision_y_phase_generic

    lda room_query_y
    and #7
    rts

collision_y_phase_generic:

; copy Y into scratch

    lda room_query_y
    sta room_query_x

    lda room_query_y+1
    sta room_query_x+1

    lda #0
    ldx #16

collision_y_phase_loop:

    asl room_query_x
    rol room_query_x+1
    rol

    bcs collision_y_phase_subtract

    cmp room_query_tile_height
    bcc collision_y_phase_next

collision_y_phase_subtract:

    sbc room_query_tile_height

collision_y_phase_next:

    dex
    bne collision_y_phase_loop

    cmp #0
    rts
