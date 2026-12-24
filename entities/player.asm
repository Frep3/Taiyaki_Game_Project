; ========================================
; player module
; ========================================

; player attributes


player_x_hi = $95
player_y_hi = $96
player_x            = $82
player_y            = $83
player_bottom       = $84
player_graphics     = $85

player_render_index = $93

; player constants

PLAYER_HEIGHT = 8

; ========================================
; player initialization
; ========================================

player_init:

; initialize graphics

    lda #$00
    sta player_graphics

; initialize position

    lda #80
    sta player_x

    lda #128
    sta player_y

    sec
    sbc #PLAYER_HEIGHT
    sta player_bottom

; initialize high bytes

    lda #0
    sta player_x_hi
    sta player_y_hi

; configure color

    lda #$9e
    sta colup0

; configure sprite registers

    lda #$00
    sta nusiz0
    sta refp0
    sta vdelp0
    sta grp0

    rts

; ========================================
; vertical rendering preparation
; ========================================

player_begin_frame:

    lda #$00
    sta grp0

    lda player_y
    sec
    sbc #$3F
    sta player_render_index

    rts

; ========================================
; horizontal positioning
; ========================================

    align 256

player_set_position:

    lda player_x
    sec
    sta wsync

; coarse positioning

player_coarse_positioning:

    sbc #15
    bcs player_coarse_positioning

; fine positioning

    eor #7

    asl
    asl
    asl
    asl

    sta hmp0

    bit player_x

    sta resp0

; apply horizontal motion

    sta wsync
    sta hmove

    rts
