    processor 6502

; ========================================
; Isolated test RAM
; ========================================
;
player_x               = $80
player_x_hi            = $81
player_y               = $82
player_y_hi            = $83
enemy_x                = $84
enemy_y                = $86
player_health          = $88
player_invulnerability = $89

    org $F000

test_reset:

    sei
    cld
    ldx #$FF
    txs

; Test initial health

    jsr player_health_init

    lda player_health
    cmp #3
    bne test_fail

    lda player_invulnerability
    bne test_fail

; Initialize entity positions

    lda #40
    sta player_x

    lda #64
    sta enemy_x

    lda #80
    sta player_y
    sta enemy_y

    lda #0
    sta player_x_hi
    sta player_y_hi
    sta enemy_x+1
    sta enemy_y+1

; Test contact without overlap

    jsr player_enemy_contact
    bcs test_fail

    lda player_health
    cmp #3
    bne test_fail

; Move enemy onto player

    lda #40
    sta enemy_x

; Test first damage

    jsr player_enemy_contact
    bcc test_fail

    lda player_health
    cmp #2
    bne test_fail

    lda player_invulnerability
    cmp #60
    bne test_fail

    jmp test_invulnerability

test_fail:

    lda #$FF
    jmp test_fail

; ========================================
; Invulnerability tests
; ========================================

test_invulnerability:

; Immediate repeated damage must be ignored

    jsr player_enemy_contact
    bcs test_fail

    lda player_health
    cmp #2
    bne test_fail

; Simulate 59 frames

    ldx #59

test_wait_59:

    jsr player_health_update
    dex
    bne test_wait_59

    lda player_invulnerability
    cmp #1
    bne test_fail

; Player is still protected

    jsr player_enemy_contact
    bcs test_fail

; Complete the 60th frame

    jsr player_health_update

    lda player_invulnerability
    bne test_fail

; Player can receive damage again

    jsr player_enemy_contact
    bcc test_fail

    lda player_health
    cmp #1
    bne test_fail

; ========================================
; Death and underflow tests
; ========================================

    jsr test_wait_60

    jsr player_enemy_contact
    bcc test_fail

    lda player_health
    bne test_fail

    jsr test_wait_60

; Health must not underflow from 0 to 255

    jsr player_take_damage
    bcs test_fail

    lda player_health
    bne test_fail

; Invulnerability must not underflow

    jsr player_health_update

    lda player_invulnerability
    bne test_fail

test_pass:

    lda #$A5
    jmp test_pass

; Wait for protection to expire

test_wait_60:

    ldx #60

test_wait_60_loop:

    jsr player_health_update
    dex
    bne test_wait_60_loop

    rts

; Actual game implementations

    include "entities/enemy_collision.asm"
    include "entities/player_health.asm"

; Reset vectors

    org $FFFC
    dc.w test_reset
    dc.w test_reset
