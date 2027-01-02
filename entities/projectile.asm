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

    sta projectile_direction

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

projectile_spawn_right:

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

; Reject spawn inside walls or outside room

    lda projectile_x
    sta room_query_x

    lda projectile_x+1
    sta room_query_x+1

    jsr projectile_query_solid
    bcs projectile_spawn_rejected


; Activate projectile

    lda #PROJECTILE_TTL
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

    bcs projectile_despawn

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

; Prepare candidate coordinates

    sta room_query_x+1
    stx room_query_x

; Preserve candidate on stack

    pha
    txa
    pha

; Check map collision

    jsr projectile_query_solid

; Restore candidate wothout charging carry

    pla
    tax
    pla

; Despawn if candidate is solid

    bcs projectile_despawn

; Commit valid coordinates

    sta projectile_x+1
    stx projectile_x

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

; ========================================
; Query projectil collision with room
; ========================================
; Candidate X already stored in room_query_x
; Carry set: solid
; Carry clear: empty
; ========================================

projectile_query_solid:

    lda projectile_y
    sta room_query_y

    lda projectile_y+1
    sta room_query_y+1

    jmp room_is_solid_world

; ========================================
; Projectile-enemy collision
; ========================================
; Point against 8x8 enemy hitbox
;
; Carry set: enemy hit
; Carry clear: no hit
; Clobbers A, X and flags
; ========================================

projectile_enemy_contact:

; Ignore incative projectiles

    lda projectile_lifetime
    beq projectile_enemy_miss

; ========================================
; Horizontal collision
; ========================================
; dx = projectile_x - enemy_x

    lda projectile_x
    sec
    sbc enemy_x
    tax

    lda projectile_x+1
    sbc enemy_x+1

; Projectile is left of enemy

    bcc projectile_enemy_miss

; Horizontal distance >= 256

    bne projectile_enemy_miss

; Projectile is right of enemy

    cpx #ENEMY_WIDTH
    bcs projectile_enemy_miss

; ========================================
; Vertical collision
; ========================================
; dy = enemy_y - projectile_y

    lda enemy_y
    sec
    sbc projectile_y
    tax

    lda enemy_y+1
    sbc projectile_y+1

; Projectile is above enemy

    bcc projectile_enemy_miss

; Vertical distance >= 256

    bne projectile_enemy_miss

; Projectile is below enemy

    cpx #ENEMY_HEIGHT
    bcs projectile_enemy_miss

; ========================================
; Enemy hit
; ========================================

projectile_enemy_hit:

    lda #0
    sta projectile_lifetime

    sec
    rts

projectile_enemy_miss

    clc
    rts
