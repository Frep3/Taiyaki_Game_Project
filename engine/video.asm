; ========================================
; Video module (bank 7)
; ========================================

; Video attributes and next tile-row kernel pointer

video_bg_color           = $80
video_saved_sp           = $8c

enemy_event_queue = engine_scratch

; Frame timing constants (NTSC; 24 eight-line visible rows)

video_visible_rows   = 24
video_vblank_ticks   = 43
video_overscan_ticks = 33


    mac prepare_position_ptr

    lda enemy_horizontal+{1}
    and #$0f
    asl
    asl

    ldy enemy_phase+{1}
    beq .phase_zero

    cpy #1
    beq .phase_one

    cpy #2
    bne .store_pointer

    ora #$80
    jmp .store_pointer

.phase_zero:
    ora #$41
    jmp .store_pointer

.phase_one:
    ora #$c0

.store_pointer:
    sta {2}

    endm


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

    prepare_position_ptr 0,video_position_ptr

    lda enemy_position_events
    clc
    adc #10
    sec
    sbc enemy_phase
    sta enemy_tile_boundary

    lda enemy_position_events+1
    sta enemy_event_queue

    prepare_position_ptr 1,enemy_event_queue+1

    lda enemy_horizontal+1
    sta enemy_event_queue+2

    lda enemy_position_events+1
    clc
    adc #10
    sec
    sbc enemy_phase+1
    sta enemy_event_queue+3

    lda player_render_index
    clc
    adc #192
    sta enemy_event_queue+4

    lda #$fc
    sta enemy_event_queue+5

    lda #$00
    sta enemy_event_queue+6
    sta enemy_event_queue+7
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
