PLAYER_MAX_HEALTH             = 3
PLAYER_INVULNERABILITY_FRAMES = 60

; ========================================
; Initialize player health
; ========================================

player_health_init:

    lda #PLAYER_MAX_HEALTH
    sta player_health

    lda #0
    sta player_invulnerability
    rts

; ========================================
; Update invulnerability once per frame
; ========================================

player_health_update:

    lda player_invulnerability
    beq player_health_update_end

    dec player_invulnerability

player_health_update_end:

    rts

; ========================================
; Apply one point of damage
; ========================================
; Carry set: damage applied
; Carry clear: damage ignored
; ========================================

player_take_damage:

    lda player_health
    beq player_damage_ignored

    lda player_invulnerability
    bne player_damage_ignored

    dec player_health

    lda #PLAYER_INVULNERABILITY_FRAMES
    sta player_invulnerability

    sec
    rts

player_damage_ignored:

    clc
    rts

; ========================================
; Apply damage on enemy contact
; ========================================

player_enemy_contact:

    jsr enemy_player_overlap
    bcc player_damage_ignored

    jmp player_take_damage
