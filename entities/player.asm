; ========================================
; player module
; ========================================


player_x = $83

player_init:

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

player_set_position:
; horizontal sycronization
; large positioning
    sta wsync

    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop

    sta resp0
; fine positionig

    lda #$f0
    sta hmp0

; apply motion

    sta wsync
    sta hmove

    rts
