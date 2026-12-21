; ========================================
; joystick input module
; ========================================


; input constants

INPUT_RIGHT = $80
INPUT_LEFT = $40
INPUT_DOWN = $20
INPUT_UP = $10
INPUT_FIRE = $01

; input attributes

input_state     = $B2
input_pressed   = $B3

; ========================================
; input initialization
; ========================================

input_init:

    lda #0
    sta SWACNT
    sta input_state
    sta input_pressed

    rts

; ========================================
; input update
; ========================================

; Clobbers A, X and processor flags
; Preserves Y

input_update:

; preserve previous input state

    ldx input_state

; read joystick directions

    lda SWCHA
    eor #$F0
    and #$F0

; read fire button

    bit INPT4
    bmi input_store

    ora #INPUT_FIRE

input_store:

    sta input_state

; detect newly pressed buttons

    txa
    eor #$FF
    and input_state
    sta input_pressed

    rts
