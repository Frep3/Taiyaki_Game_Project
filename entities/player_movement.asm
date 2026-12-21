; ========================================
; horizontal player movement
; ========================================

PLAYER_MOVE_SPEED = 2
PLAYER_X_MIN      = 0
PLAYER_X_MAX      = 152 ; the sprite have 8 pixels, 160-8 = 152 pixels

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

    sta player_x
    rts
