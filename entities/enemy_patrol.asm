ENEMY_IDLE   = 0
ENEMY_PATROL = 1

ENEMY_LEFT   = $FF
ENEMY_RIGHT  = $01

ENEMY_WIDTH  = 8
ENEMY_HEIGHT = 8

; ========================================
; enemy patrol update
; ========================================
; X/Y positions are 16-bit
; direction is signed
; one pixel per update
;
; carry set: direction changed
; carry clear: moved or idle
; ========================================

enemy_update:

    lda enemy_state
    cmp #ENEMY_PATROL
    beq enemy_patrol_begin

    clc
    rts

enemy_patrol_begin:

    lda enemy_direction
    bmi enemy_move_left

; calculate right candidate

enemy_move_right:

    lda enemy_x
    clc
    adc #1
    sta enemy_candidate

    lda enemy_x+1
    adc #0
    sta enemy_candidate+1

    bcs enemy_turn

; calculate leading edge

    lda enemy_candidate
    clc
    adc #(ENEMY_WIDTH-1)
    sta enemy_query_x

    lda enemy_candidate+1
    adc #0
    sta enemy_query_x+1

    bcs enemy_turn

    jmp enemy_check_wall

; calculate left candidate

enemy_move_left:

    lda enemy_x
    sec
    sbc #1
    sta enemy_candidate
    sta enemy_query_x

    lda enemy_x+1
    sbc #0
    sta enemy_candidate+1
    sta enemy_query_x+1

    bcc enemy_turn

; check leading vertical edge

enemy_check_wall:

    lda enemy_y
    sta enemy_query_y

    lda enemy_y+1
    sta enemy_query_y+1

    ldx #ENEMY_HEIGHT

enemy_wall_loop:

    jsr enemy_query_solid
    bcs enemy_turn

    lda enemy_query_y
    sec
    sbc #1
    sta enemy_query_y

    lda enemy_query_y+1
    sbc #0
    sta enemy_query_y+1

    bcc enemy_turn

    dex
    bne enemy_wall_loop

; check ground ahead

enemy_check_ground:

    jsr enemy_query_solid
    bcc enemy_turn

; commit resolved position

enemy_commit:

    lda enemy_candidate
    sta enemy_x

    lda enemy_candidate+1
    sta enemy_x+1

    clc
    rts

enemy_turn:

    lda enemy_direction
    eor #$FE
    sta enemy_direction

    sec
    rts
