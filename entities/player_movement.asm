; ========================================
; Player movement and jump input
; ========================================

PLAYER_WIDTH      = 8
PLAYER_JUMP_SPEED = 10
PLAYER_MOVE_SPEED = 2
PLAYER_X_MIN      = 0
PLAYER_X_MAX      = ROOM_PIXEL_WIDTH-PLAYER_WIDTH

player_move_horizontal:

    lda input_state
    and #(INPUT_LEFT | INPUT_RIGHT)

    cmp #INPUT_LEFT
    beq player_move_left

    cmp #INPUT_RIGHT
    beq player_move_right

    rts

; move left
player_move_left:

    lda player_x
    sec
    sbc #PLAYER_MOVE_SPEED
    bcc player_move_min

    cmp #PLAYER_X_MIN
    bcs player_move_store

player_move_min:

    lda #PLAYER_X_MIN
    jmp player_move_store

; move right
player_move_right:

    lda player_x
    clc
    adc #PLAYER_MOVE_SPEED
    bcs player_move_max

    cmp #(PLAYER_X_MAX + 1)
    bcc player_move_store

player_move_max:

    lda #PLAYER_X_MAX

; commit horizontal position

player_move_store:

    jmp collision_move_x


; Jump handling (grounded player and newly pressed fire).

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
