; ========================================
; video module
; ========================================

; video attributes

video_bg_color           = $80
video_last_row           = $92
video_next_kernel_ptr    = $8e
video_next_kernel_ptr_hi = $8f

; video constants

video_visible_rows   = 24
video_vblank_ticks   = 44
video_overscan_ticks = 33


; ========================================
; video initialization
; ========================================

video_init:

    lda #$00
    sta video_bg_color
    sta colubk
    sta grp0
    sta grp1

    rts

video_set_background:

    sta video_bg_color

    rts

; ========================================
; frame rendering
; ========================================

video_draw_frame:

; vertical synchronization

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

    lda #video_vblank_ticks
    sta TIM64T

    lda video_bg_color
    sta colubk

; sprite positionig

    jsr player_set_position
    jsr enemy_set_position

    sta wsync
    sta hmove

; begin frames
    jsr playfield_begin_frame
    jsr player_begin_frame
    jsr enemy_begin_frame
    jsr enemy_prepare_graphics


video_vblank_loop:

    bit INTIM
    bpl video_vblank_loop

    ldx playfield_room
    ldy room_render_base_table,x

    jsr room_draw_visible

; ========================================
; overscan
; ========================================
; start overscan timer

    lda #video_overscan_ticks
    sta TIM64T

; automatically switches to bank 0
; and returns to bank 7

    jsr music_play

; gameplay update during overscan

    jsr input_update
    jsr player_move_horizontal
    jsr player_jump_update
    jsr physics_update

; overscan synchronization

video_overscan_wait:

    bit INTIM
    bpl video_overscan_wait

    sta wsync

    rts

video_overscan_loop:

    sta wsync

    dex
    bne video_overscan_loop

    rts
