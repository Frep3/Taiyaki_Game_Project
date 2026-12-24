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
; physics intialization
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

    jsr physics_vertical_target
    bcc physics_move_up

    jsr collision_move_y
    jmp physics_stop_vertical

physics_move_up:

    jsr collision_move_y
    bcc physics_sync_bottom

    jmp physics_stop_vertical

; fall

physics_fall:

    jsr physics_vertical_target
    bcc physics_move_down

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

; ========================================
; calculate 16-bit vertical target
;
; A = low byte
; X = high bute
; Carry set = clamped
; Carry clear = valid target
; ========================================

physics_vertical_target:

    lda player_vy
    bmi physics_target_down

; positive velocity

    clc
    adc player_y
    tay

    lda player_y_hi
    adc #0
    tax

    bcs physics_target_ceiling

; validate upper bound

    cpx room_query_height+1
    bcc physics_target_ready
    bne physics_target_ceiling

    cpy room_query_height
    bcc physics_target_ready

physics_target_ceiling:

    lda room_query_height
    sec
    sbc #1
    tay

    lda room_query_height+1
    sbc #1
    tay

    lda room_query_height+1
    sbc #0
    tax

    tya
    sec
    rts

; negative velocity

physics_target_down:

    clc
    adc player_y
    tay

    lda player_y_hi
    adc #$FF

    bcc physics_target_floor

    tax
    bne physics_target_ready

    cpy #PLAYER_Y_MIN
    bcs physics_target_ready

physics_target_floor:

    lda #PLAYER_Y_MIN
    ldx #0

    sec
    rts

physics_target_ready:

    tya
    clc
    rts
