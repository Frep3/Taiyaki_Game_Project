; ========================================
; Video module (bank 7)
; ========================================

; Video attributes and next tile-row kernel pointer

video_bg_color           = $80
video_last_row           = $92

; Frame timing constants (NTSC; 24 eight-line visible rows)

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

; Vertical synchronization (three scanlines)

    lda #$02
    sta vsync

    sta wsync
    sta wsync
    sta wsync

    lda #$00
    sta vsync

; Vertical blank: start the RIOT timer before frame preparation.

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
; Rebuild P1 graphics and both scheduling queues before entering bank 2.
    jsr playfield_begin_frame
    jsr player_begin_frame
    jsr enemy_begin_frame

    ldx #0
    ldy playfield_room
    jsr enemy_prepare_render_rows
    jsr enemy_prepare_horizontal
    lda enemy_horizontal
    and #$0f
    asl
    asl
    sta video_position_ptr

    ldx enemy_phase
    lda video_enemy_return_lo,x
    sta video_enemy_return_ptr
    lda video_enemy_return_hi,x
    sta video_enemy_return_ptr_hi

    lda enemy_position_events
    clc
    adc #10
    sec
    sbc enemy_phase
    sta enemy_tile_boundary
; Conventional HMOVE has completed. Set all object motion registers to
; the neutral value for Late HMOVE ($80, not $00) in the visible kernel.

    lda #$80
    sta hmp0
    sta hmp1
    sta hmm0
    sta hmm1
    sta hmbl

; Poll INTIM at a fixed scanline phase. WSYNC must be a write here.
; This keeps frame timing independent of the number of active enemies.
; Pass the room's first render-table row in Y to the bank 2 gateway.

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
; Start the overscan timer before audio and gameplay updates.

    lda #video_overscan_ticks
    sta TIM64T

; automatically switches to bank 0
; and returns to bank 7

    jsr music_play

; Gameplay update during overscan; shared scratch RAM is available here.

    jsr input_update
    jsr player_move_horizontal
    jsr player_jump_update
    jsr physics_update

; Overscan synchronization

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

video_enemy_return_lo:
    dc.b <video_normal_resume_line2

    dc.b <video_normal_resume_line3

    dc.b <video_normal_resume_line4

    dc.b <video_normal_resume_line5

    dc.b <video_normal_resume_line6

    dc.b <video_normal_resume_line7

    dc.b <video_normal_resume_line8

    dc.b <video_draw_row_normal

video_enemy_return_hi:
    dc.b >video_normal_resume_line2

    dc.b >video_normal_resume_line3

    dc.b >video_normal_resume_line4

    dc.b >video_normal_resume_line5

    dc.b >video_normal_resume_line6

    dc.b >video_normal_resume_line7

    dc.b >video_normal_resume_line8

    dc.b >video_draw_row_normal
