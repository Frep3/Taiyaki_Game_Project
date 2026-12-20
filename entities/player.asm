; ========================================
; player module
; ========================================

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

; horizontal syncronization
    sta wsync

    ldx #8

player_position_delay:

    dex
    bne player_position_delay

; set horintal pose
    sta resp0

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
