; ========================================
; player collision solver
; ========================================

collision_target    = $B8
collision_candidate = $B9
collision_edge_x    = $BA
collision_edge_y    = $BB

; ========================================
; horizontal collision
; A = desired horizontal position
; Carry = blocked
; ========================================

collision_move_x:

    sta collision_target

collision_x_loop:

    lda player_x
    cmp collision_target
    beq collision_clear
    bcc collision_x_right

; move left

    sec
    sbc #1
    sta collision_candidate

    and #3
    cmp #3
    bne collision_x_commit

    lda collision_candidate
    sta collision_edge_x

    jmp collision_x_check

; move_right

collision_x_right:

    clc
    adc #1
    sta collision_candidate

    and #3
    cmp #1
    bne collision_x_commit

    lda collision_candidate
    clc
    adc #(PLAYER_WIDTH-1)
    sta collision_edge_x

collision_x_check:

    jsr collision_vertical_edge
    bcs collision_blocked

collision_x_commit:

    lda collision_candidate
    sta player_x

    jmp collision_x_loop

; ========================================
; vertical collision
; A = desired vertical position
; Carry = blocked
; ========================================

collision_move_y:

    sta collision_target

collision_y_loop:

    lda player_y
    cmp collision_target
    beq collision_clear
    bcc collision_y_up

; move down

    sec
    sbc #1
    sta collision_candidate

    lda #(191+PLAYER_HEIGHT-1)
    sec
    sbc collision_candidate
    sta collision_edge_y

    and #7
    bne collision_y_commit

    jmp collision_y_check


; move up

collision_y_up:

    clc
    adc #1
    sta collision_candidate

    lda #191
    sec
    sbc collision_candidate
    sta collision_edge_y

    and #7
    cmp #7
    bne collision_y_commit

collision_y_check:

    jsr collision_horizontal_edge
    bcs collision_blocked

collision_y_commit:

    lda collision_candidate
    sta player_y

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

    lda #(191+PLAYER_HEIGHT)
    sec
    sbc player_y
    cmp #ROOM_PIXEL_HEIGHT
    bcs collision_blocked

    sta collision_edge_y
    and #7
    bne collision_clear

    jmp collision_horizontal_edge
