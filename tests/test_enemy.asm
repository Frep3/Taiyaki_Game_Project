    processor 6502

; ========================================
; isolated test RAM
; ========================================

enemy_x         = $80
enemy_y         = $82
enemy_direction = $84
enemy_state     = $85
enemy_candidate = $86
enemy_query_x   = $88
enemy_query_y   = $8A
test_mode       = $8C

    org $F000

test_reset:

    sei
    cld
    ldx #$FF
    txs

; initialize enemy

    lda #20
    sta enemy_x

    lda #17
    sta enemy_y

    lda #0
    sta enemy_x+1
    sta enemy_y+1
    sta test_mode

    lda #ENEMY_PATROL
    sta enemy_state

    lda #ENEMY_RIGHT
    sta enemy_direction

; test right movement

    jsr enemy_update

    lda enemy_x
    cmp #21
    bne test_fail

; test left movement

    lda #ENEMY_LEFT
    sta enemy_direction

    jsr enemy_update

    lda enemy_x
    cmp #20
    bne test_fail

; test crossing 255 -> 256

    lda #$FF
    sta enemy_x

    lda #0
    sta enemy_x+1

    lda #ENEMY_RIGHT
    sta enemy_direction

    jsr enemy_update

    lda enemy_x
    cmp #0
    bne test_fail

    lda enemy_x+1
    cmp #1
    bne test_fail

; test crossing 256 -> 255

    lda #ENEMY_LEFT
    sta enemy_direction

    jsr enemy_update

    lda enemy_x
    cmp #$FF
    bne test_fail

    lda enemy_x+1
    cmp #0
    bne test_fail

    jmp test_obstacles

test_pass:

    lda #$A5
    jmp test_pass

test_fail:

    lda #$FF
    jmp test_fail

; ========================================
; obstacles tests
; ========================================

test_obstacles:

; test wall collision

    lda #1
    sta test_mode

    lda #32
    sta enemy_x

    lda #0
    sta enemy_x+1

    lda #ENEMY_RIGHT
    sta enemy_direction

    jsr enemy_update

    bcc test_fail

    lda enemy_x
    cmp #32
    bne test_fail

    lda enemy_direction
    cmp #ENEMY_LEFT
    bne test_fail

; test ledge detection

    lda #2
    sta test_mode

    lda #ENEMY_RIGHT
    sta enemy_direction

    jsr enemy_update

    bcc test_fail

    lda enemy_x
    cmp #32
    bne test_fail

    lda enemy_direction
    cmp #ENEMY_LEFT
    bne test_fail

    jmp test_pass


; ========================================
; temporary floor query
; ========================================

enemy_query_solid:

    lda enemy_query_y+1
    bne query_empty

    lda enemy_query_y
    cmp #10
    bcc query_floor

; check wall

    cmp #13
    bne query_empty

    lda test_mode
    cmp #1
    bne query_empty

    lda enemy_query_x+1
    bne query_empty

    lda enemy_query_x
    cmp #40
    beq query_solid

    jmp query_empty

; check floor

query_floor:

    lda test_mode
    cmp #2
    bne query_solid

    lda enemy_query_x+1
    bne query_empty

    lda enemy_query_x
    cmp #16
    bcc query_empty

    cmp #40
    bcc query_solid

query_empty:

    clc
    rts

query_solid:

    sec
    rts

; actual enemy implementation

    include "entities/enemy_patrol.asm"

; reset vectors

    org $FFFC

    dc.w test_reset
    dc.w test_reset
