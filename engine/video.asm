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

; prepare player
player_start:
    cpx player_y
    bne player_end

; player graphics on
    lda #%11111111
    sta player_graphics

    jmp playfield_prepare

player_end:
    cpx player_bottom
    bne playfield_prepare

; player graphics off
    lda #%00000000
    sta player_graphics

playfield_prepare:
    txa
    cmp playfield_events_y,y

    bne default_update
; horizontal syncronization
    sta wsync
; update player drawing
    lda player_graphics
    sta grp0

; update playfield drawing
    lda playfield_events_pf0,y
    sta pf0

    lda playfield_events_pf1,y
    sta pf1

    lda playfield_events_pf2,y
    sta pf2

    iny
    jmp visible_loop
default_update:
; horizontal syncronization
    sta wsync
; update player drawing
    lda player_graphics
    sta grp0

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
