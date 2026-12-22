; ========================================
; player module
; ========================================

; player attributes

player_x            = $82
player_y            = $83
player_bottom       = $84
player_graphics     = $85
player_x_screen     = $c2
player_y_screen     = $c3
player_render_index = $c7

; player rendering pointers
; two bytes per pointer

player_line_ptr_0 = $93
player_line_ptr_1 = $95
player_line_ptr_2 = $97
player_line_ptr_3 = $99
player_line_ptr_4 = $9b
player_line_ptr_5 = $9d
player_line_ptr_6 = $9f
player_line_ptr_7 = $a1

; vertical rendering state

player_top_base    = $a3
player_bottom_base = $a4
player_render_phase = $a5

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

    sta wsync

; convert vertical counter to screen position

    lda #191
    sec
    sbc player_y_screen
    bcc player_prepare_hidden

; calculate sprite phase

    pha

    and #%00000111
    sta player_render_phase

    pla

; calculate sprite row

    lsr
    lsr
    lsr

    tax

; prepare visibility table bases

    lda player_group_base,x
    sta player_top_base

    inx

    lda player_group_base,x
    sta player_bottom_base

    jmp player_prepare_pointers

player_prepare_hidden:

    lda #4
    sta player_top_base
    sta player_bottom_base

    lda #$00
    sta player_render_phase

; prepare eight scanline pointers

player_prepare_pointers:

    ldx #0
    ldy #0

player_pointer_loop:

    sta wsync

    cpx player_render_phase
    bcc player_pointer_bottom

    lda player_top_base
    jmp player_pointer_store

player_pointer_bottom:

    lda player_bottom_base

player_pointer_store:

    sec
    sbc player_phase_offsets,x

    sta player_line_ptr_0,y

    iny

    lda #>player_visibility_table
    sta player_line_ptr_0,y

    iny
    inx

    cpx #8
    bne player_pointer_loop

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

; ========================================
; vertical rendering lookup tables
; ========================================

player_group_base:

    dc.b 123, 118, 113, 108, 103, 98
    dc.b 93, 88, 83, 78, 73, 68
    dc.b 63, 58, 53, 48, 43, 38
    dc.b 33, 28, 23, 18, 13, 128

; hidden group

    dc.b 4

; map offset changes between scanlines

player_phase_offsets:

    dc.b 0, 0, 1, 1, 2, 2, 3, 4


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



player_visibility_table:

    ds.b 160, $00
    dc.b $ff
    ds.b 95, $00

player_render_table:
    ds.b 128, $00
    ds.b 8, $ff
    ds.b 127, $00
