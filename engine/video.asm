; =======================================
; video module
; =======================================

; video attributes
video_bg_color = $80

video_init:
    lda #$00
    sta video_bg_color
    sta colubk

    lda #$00
    sta grp0
    sta grp1
    rts

video_set_background:
    sta video_bg_color
    rts

video_draw_frame:

; vertical syncronisation

    lda #$02
    sta vsync
    sta wsync
    sta wsync
    sta wsync

    lda #$00
    sta vsync

; vertical blank

    lda #$02
    sta vblank

    lda video_bg_color
    sta colubk

    jsr player_set_position
    jsr playfield_begin_frame
    jsr player_begin_frame

    ldx #35

vblank_loop:
    sta wsync
    dex
    bne vblank_loop

    lda #$00
    sta vblank

; visible area

    ldx #192

visible_loop:

    dex

; verify line is last
    beq visible_last_line

; verify line needs change
    jsr playfield_prepare_line
    bcc visible_no_change

; horizontal syncronization
    sta wsync

    jsr playfield_apply_line

    jmp visible_loop

visible_no_change:

    sta wsync

    jsr player_draw_line

    jmp visible_loop

visible_last_line:

    sta wsync

; overscan

    lda #$02
    sta vblank

    ldx #30

overscan_loop:
    sta wsync
    dex
    bne overscan_loop

    rts
