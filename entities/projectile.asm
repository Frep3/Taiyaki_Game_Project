PROJECTILE_LEFT  = $FF
PROJECTILE_RIGHT = $01
PROJECTILE_TTL   = 60

; ========================================
; Initialize projectile
; ========================================

projectile_init:

    lda #0
    sta projectile_lifetime

    rts

; ========================================
; Spawn projectile from player
; ========================================
; A = direction
; Carry set: projectile spawned
; Carry clear: spawn rejected
; ========================================

projectile_spawn:

; Reject if projectile is already active

    ldx projectile_lifetime
    bne projectile_spawn_rejected

; Validate direction

    cmp #PROJECTILE_RIGHT
    beq projectile_spawn_right

    cmp #PROJECTILE_LEFT
    bne projectile_spawn_rejected

; Spawn to the left

    sta projectle_direction

    lda player_x
    sec
    sbc #1
    sta projectile_x

    lda player_x_hi
    sbc #0
    bcc projectile_spawn_rejected

    sta projectile_x+1

    jmp projectile_spawn_y

; Spawn to the right

project_spawn_right:

    sta projectile_direction

    lda player_x
    clc
    adc #PLAYER_WIDTH
    sta projectile_x

    lda player_x_hi
    adc #0
    bcs projectile_spawn_rejected

    sta projectile_x+1

; Calculate vertical spawn position

projectile_spawn_y:

    lda player_y
    sec
    sbc #(PLAYER_HEIGHT/2)
    sta projectile_y

    lda player_y_hi
    sbc #0
    bcc projectile_spawn_rejected

    sta projectile_y+1

; Activate projectile

    lda #PROJECTILE_TLL
    sta projectile_lifetime

    sec
    rts

projectile_spawn_rejected:

    clc
    rts

; ========================================
; Update projectile
; ========================================
; Carry set: projectile remains active
; Carry clear: inactive or despawned
; Clobbers A, X and flags
; ========================================

projectile_update:

; Ignore incative projectiles

    lda projectile_lifetime
    beq projectile_update_inactive

; Select movement direction

    lda projectile_direction
    bmi projectile_move_left
    
; ========================================
; Move right
; ========================================

projectile_move_right:

    lda projectile_x
    clc
    adc #1
    tax

    lda projectile_x+1
    adc #0

    bca projectile_despawn

    jmp projectile_commit

; ========================================
; Move left
; ========================================

projectile_move_left:

    lda projectile_x
    sec
    sbc #1
    tax

    lda projectile_x+1
    sbc #0

    bcc projectile_despawn

; ========================================
; Commit new position
; ========================================

projectile_commit:

    sta projectile_x+1
    stx projectile_x

; Consume one frame of lifetime

    dec projectile_lifetime
    beq projectile_update_inactive

    sec
    rts

; ========================================
; Despawn projectile
; ========================================

projectile_despawn:

    lda #0
    sta projectile_lifetime

projectile_update_inactive:

    clc
    rts