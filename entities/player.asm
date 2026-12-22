; ========================================
; player module
; ========================================

; player attributes

player_x_hi         = $95
player_y_hi         = $96
player_x            = $82
player_y            = $83
player_bottom       = $84
player_graphics     = $85
player_x_screen     = $c2
player_y_screen     = $c3
player_render_index = $c7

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

    lda #0
    sta player_x_hi
    sta player_y_hi

    sec
    sbc #PLAYER_HEIGHT
    sta player_bottom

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
; horizontal positioning
; ========================================

player_set_position:

    lda player_x_screen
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


player_prepare_render_index:

; calculate sprite visibility table index

    lda player_y_screen
    sec
    sbc #$3f

    sta player_render_index

    rts

; visibility lookup table
; must remain page aligned

    align 256

player_render_table:
    ds.b 128, $00
    ds.b 8, $ff
    ds.b 127, $00
