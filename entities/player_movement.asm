; ========================================
; horizontal player movement
; ========================================

PLAYER_WIDTH      = 8
PLAYER_JUMP_SPEED = 10
PLAYER_MOVE_SPEED = 2
PLAYER_X_MIN      = 0
PLAYER_X_MAX      = ROOM_PIXEL_WIDTH-PLAYER_WIDTH

player_move_horizontal:

    lda player_x_hi
    bne player_move_done

    jsr player_horizontal_target
    bcc player_move_done

    cpx #0
    bne player_move_done

    jmp collision_move_x

player_move_done:

    rts

; ========================================
; calculate horizontal target
; A = low byte
; X = high byte
; Carry set = movement requested
; ========================================

player_horizontal_target:

    lda input_state
    and #(INPUT_LEFT | INPUT_RIGHT)

    cmp #INPUT_LEFT
    beq player_move_left

    cmp #INPUT_RIGHT
    beq player_move_right

    clc
    rts

; move left
player_move_left:

    lda player_x
    sec
    sbc #PLAYER_MOVE_SPEED
    tay

    lda player_x_hi
    sbc #0
    bcc player_target_zero

    tax
    jmp player_target_ready

; move right
player_move_right:

; calculate room width minus player width

    lda room_query_width
    sec
    sbc #PLAYER_WIDTH
    sta room_query_x

    lda room_query_width+1
    sbc #0
    sta room_query_x+1

    bcc player_target_zero

; calculate target

    lda player_x
    clc
    adc #PLAYER_MOVE_SPEED
    tay

    lda player_x_hi
    adc #0
    tax

    bcs player_target_max

; check horizontal boundaries

    cpx room_query_x+1
    bcc player_target_ready
    bne player_target_max

    cpy room_query_x
    bcc player_target_ready

player_target_max:

    lda room_query_x
    ldx room_query_x+1
    sec
    rts

player_target_zero:

    lda #0
    ldx #0
    sec
    rts

player_target_ready:

    tya
    sec
    rts

player_jump_update:

    lda input_pressed
    and #INPUT_FIRE
    beq player_jump_done

    jsr collision_grounded
    bcc player_jump_done

    lda #PLAYER_JUMP_SPEED
    sta player_vy

    lda #0
    sta player_grounded

    lda #SFX_JUMP
    jsr play_sfx

player_jump_done:

    rts
