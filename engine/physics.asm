; ========================================
; vertical physics
; ========================================

PLAYER_GRAVITY  = 1
PLAYER_MAX_FALL = $FC

PLAYER_Y_MIN = PLAYER_HEIGHT-1
PLAYER_Y_MAX = 191

player_vy       = $B4
player_grounded = $B5

; ========================================
; physics initialization
; ========================================

physics_init:

    lda #0
    sta player_vy
    sta player_grounded

    rts

; ========================================
; physics update
; ========================================

physics_update:

    lda player_grounded
    pha

    lda #0
    sta player_grounded

; apply gravity

    lda player_vy
    sec
    sbc #PLAYER_GRAVITY
    bpl physics_velocity_ready

    cmp #PLAYER_MAX_FALL
    bcs physics_velocity_ready

    lda #PLAYER_MAX_FALL

physics_velocity_ready:

    sta player_vy
    cmp #0
    beq physics_sync_bottom
    bmi physics_fall

; rise

    clc
    adc player_y
    cmp #(PLAYER_Y_MAX+1)
    bcc physics_move_up

    lda #PLAYER_Y_MAX
    jsr collision_move_y

    jmp physics_stop_vertical

physics_move_up:

    jsr collision_move_y
    bcc physics_sync_bottom

    jmp physics_stop_vertical

; fall

physics_fall:

    clc
    adc player_y
    bcc physics_floor_limit

    cmp #PLAYER_Y_MIN
    bcs physics_move_down

physics_floor_limit:

    lda #PLAYER_Y_MIN
    jsr collision_move_y

    jmp physics_land

physics_move_down:

    jsr collision_move_y
    bcs physics_land

    jsr collision_grounded
    bcc physics_sync_bottom

; landing

physics_land:

    lda #1
    sta player_grounded

physics_stop_vertical:

    lda #0
    sta player_vy

physics_sync_bottom:

    lda player_y
    sec
    sbc #PLAYER_HEIGHT
    sta player_bottom

; detect landing event

    pla
    bne physics_done

    lda player_grounded
    beq physics_done

    lda #SFX_LANDING
    jsr play_sfx

physics_done:

    rts
