; ========================================
; player module
; ========================================

; player attributes
player_x        = $82
player_y        = $83
player_bottom   = $84
player_graphics = $85
PLAYER_HEIGHT = 8

player_init:

; start pose
    lda #$00
    sta player_graphics
    lda #$20
    sta player_x
    lda #$70
    sta player_y

    sec
    sbc #PLAYER_HEIGHT
    sta player_bottom
; color

    lda #$9e
    sta colup0

; sprite config

    lda #$00
    sta nusiz0
    sta refp0
    sta vdelp0
    sta grp0

    rts

player_begin_frame:

; clear graphics
    lda #$00
    sta player_graphics
    sta grp0

    rts

player_prepare_line:

; set line information

    txa
    cpx player_y
    bne player_check_end

; prepare graphics
    lda #%11111111
    sta player_graphics


    rts

player_check_end:
; verify playe ends
    cpx player_bottom
    bne player_prepare_end

    lda #%00000000
    sta player_graphics

player_prepare_end:
    rts



; horizontal sycronization


player_set_position:
; large positioning

    lda player_x
    sec
    sta wsync

player_large_positioning_loop:

    sbc #15
    bcs player_large_positioning_loop

player_fine_positioning:
; fine positionig

    eor #7
    asl
    asl
    asl
    asl
    sta hmp0

    bit player_x

    sta resp0

; apply motion

    sta wsync
    sta hmove

    rts
