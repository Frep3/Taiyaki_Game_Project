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
video_vblank_ticks   = 43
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

; Position P0 and P1, then apply shared horizontal motion.

    jsr player_set_position
    jsr enemy_set_position

    sta wsync
    sta hmove

; Prepare playfield, player and enemy graphics during VBLANK.
; P0's render index must be initialized before the legacy P1 event state.
    jsr playfield_begin_frame
    jsr player_begin_frame
    jsr enemy_begin_frame
    jsr enemy_prepare_graphics

    ldx #0
    ldy playfield_room
    jsr enemy_prepare_render_rows
    jsr enemy_prepare_horizontal

    lda #$80
    sta hmp0
    sta hmp1
    sta hmm0
    sta hmm1
    sta hmbl


; Wait for the VBLANK timer, then pass the room's first row in Y.

video_vblank_loop:
    sta wsync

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

; Legacy WSYNC loop (not called by the timer-based frame path).

video_overscan_loop:

    sta wsync

    dex
    bne video_overscan_loop

    rts
