; ========================================
; player module
; ========================================

; player attributes
player_x = $82

player_init:

; start pose
    lda #$50
    sta player_x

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
    sta grp0

    rts

player_draw_line:

; verify player start
    cpx #48
    bne player_check_end

; start drawing
    lda #%11111111
    sta grp0
    rts

player_check_end:

; verify player end
    cpx #40
    bne player_draw_end

; stop drawing
    lda #$00
    sta grp0

player_draw_end:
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
