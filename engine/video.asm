; ========================================
; Video module (bank 7)
; ========================================

; Video attributes and next tile-row kernel pointer

video_bg_color           = $80
video_saved_sp           = $8c

enemy_event_queue = engine_scratch

render_enemy_horizontal    = $cd
render_enemy_tile_boundary = $ce
render_enemy_event         = $cf

objects_enable_state       = $d0
objects_event_queue        = $d1
objects_event_queue_size   = 12

objects_sprite_state       = $d1
objects_sprite3_masks      = $d2
objects_sprite7_masks      = $d7

objects_event_lines        = objects_event_queue
objects_event_masks        = objects_event_queue+6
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
    jsr missile0_set_position
    jsr missile1_set_position
    jsr ball_set_position
    jsr enemy_set_position

    sta wsync
    sta hmove

; Prepare playfield, player and enemy graphics during VBLANK.
; Rebuild P1 graphics and both scheduling queues before entering bank 2.
    jsr playfield_begin_frame
    jsr player_begin_frame
    jsr enemy_begin_frame
    lda enemy_count
    beq video_no_enemies

    ldx #0
    ldy playfield_room
    jsr enemy_prepare_render_rows
    jsr enemy_prepare_horizontal

    ldx #0
    jsr enemy_prepare_position_ptr
    sta video_position_ptr

    lda enemy_position_events
    clc
    adc #10
    sec
    sbc enemy_phase
    sta enemy_tile_boundary

    jsr enemy_build_event_queue
    jmp video_prepare_motion
video_no_enemies:
    lda player_render_index
    clc
    adc #192
    sta enemy_position_events

    lda #$fc
    sta video_position_ptr

video_prepare_motion:
; Conventional HMOVE has completed. Set all object motion registers to
; the neutral value for Late HMOVE ($80, not $00) in the visible kernel.

    lda #$80
    sta hmp0
    sta hmp1
    sta hmm0
    sta hmm1
    sta hmbl

    lda enemy_count
    beq .skip_first_motion

    lda enemy_horizontal
    sta hmp1

.skip_first_motion

    lda #$06
    sta objects_enable_state


; Poll INTIM at a fixed scanline phase. WSYNC must be a write here.
; This keeps frame timing independent of the number of active enemies.
; Pass the room's first render-table row in Y to the bank 2 gateway.

    lda enemy_position_events
    sta render_enemy_event

    lda enemy_count
    beq .skip_render_boundary

    lda enemy_tile_boundary
    sta render_enemy_tile_boundary

.skip_render_boundary:

    ldx #0

    lda #$00
    sta enam0
    sta enam1
    sta enabl
    sta objects_enable_state

    lda #$00
    ldx #10

objects_clear_masks:
    sta objects_sprite3_masks,x
    dex
    bpl objects_clear_masks

    lda #$06
    sta objects_sprite3_masks

    lda #$08
    sta objects_sprite3_masks+1

    lda #$0e
    sta objects_sprite7_masks


    lda #$00
    sta objects_enable_state
    sta enam0
    sta enam1
    sta enabl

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
