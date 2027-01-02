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
objects_event_lines        = $a4
objects_event_masks        = $aa
objects_event_count        = 6

object_on_ptr = objects_event_masks+2
object_off_ptr = objects_event_masks+4

render_object_bridge = enemy_horizontal+4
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

    jmp video_vblank_loop

    ldx #0

    lda #$00
    sta enam0
    sta enam1
    sta enabl
    sta objects_enable_state

    jsr video_prepare_object_events

    lda #$00
    sta render_object_bridge

    lda enemy_count
    beq video_prepare_objects_only

    cmp #1
    bne video_vblank_loop

; compare relative scanline positions

    lda render_enemy_event
    sec
    sbc player_render_index
    sta render_object_bridge

    lda objects_event_lines
    sec
    sbc player_render_index
    cmp render_object_bridge
    bcc video_objects_first

; enemy before objects

    lda #$00
    sta render_object_bridge
    jsr video_prepare_enemy_objects_stack
    jmp video_vblank_loop

video_objects_first:

    lda #$40
    sta render_object_bridge
    jsr video_prepare_objects_to_enemy_stack
    jmp video_vblank_loop

video_prepare_objects_only:

    jsr video_prepare_objects_stack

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

video_prepare_object_events:

    ldx #0

video_objects_copy:
    lda objects_test_lines,x
    sta objects_event_lines,x

    lda objects_test_masks,x
    sta objects_event_masks,x

    inx
    cpx #objects_event_count
    bcc video_objects_copy

    ; Sort events

    ldy #1

video_objects_sort_next:
    tya
    tax

video_objects_sort_compare:
    lda objects_event_lines-1,x
    cmp objects_event_lines,x

    bcc video_objects_sort_done
    beq video_objects_sort_done

    ; Swap scanlines

    pha
    lda objects_event_lines,x
    sta objects_event_lines-1,x
    pla
    sta objects_event_lines,x

    ; Swap corresponding masks

    lda objects_event_masks-1,x
    pha
    lda objects_event_masks,x
    sta objects_event_masks-1,x
    pla
    sta objects_event_masks,x

    dex
    bne video_objects_sort_compare

video_objects_sort_done:
    iny
    cpy #objects_event_count
    bcc video_objects_sort_next

    ; Merge simultaneous events

    ldx #0
    ldy #0

    lda #$00
    sta objects_enable_state

video_objects_next_group:
    lda objects_event_lines,x
    sta objects_event_lines,y

video_objects_merge:
    lda objects_enable_state
    eor objects_event_masks,x
    sta objects_enable_state

    inx
    cpx #objects_event_count
    beq video_objects_last_group

    lda objects_event_lines,x
    cmp objects_event_lines,y
    beq video_objects_merge

    lda objects_enable_state
    sta objects_event_masks,y

    iny
    jmp video_objects_next_group

video_objects_last_group:
    lda objects_enable_state
    sta objects_event_masks,y
    iny

    ; Fill unused entries

video_objects_fill_unused:
    cpy #objects_event_count
    bcs video_object_events_finished

    lda #192
    sta objects_event_lines,y

    lda #$00
    sta objects_event_masks,y

    iny
    jmp video_objects_fill_unused

video_object_events_finished:
    lda #$00
    sta objects_enable_state

    ldx #0

video_objects_convert_lines:

    lda objects_event_lines,x
    cmp #192
    beq video_objects_mark_end

    and #7
    beq video_objects_mark_phase0

    cmp #6
    beq video_objects_mark_phase6

    cmp #7
    beq video_objects_mark_phase7

    jmp video_objects_convert_index

video_objects_mark_end:
    lda #$c0
    sta objects_event_masks,x
    jmp video_objects_convert_index

video_objects_mark_phase0:
    lda objects_event_masks,x
    ora #$80
    sta objects_event_masks,x
    jmp video_objects_convert_index

video_objects_mark_phase6:
    lda objects_event_masks,x
    ora #$40
    sta objects_event_masks,x
    jmp video_objects_convert_index

video_objects_mark_phase7:
    lda objects_event_masks,x
    ora #$01
    sta objects_event_masks,x

video_objects_convert_index:
    lda objects_event_lines,x
    clc
    adc player_render_index
    sta objects_event_lines,x

    inx
    cpx #objects_event_count
    bcc video_objects_convert_lines

    rts

video_prepare_objects_stack:

    lda objects_event_lines
    sta render_enemy_event

    lda objects_event_masks
    sta objects_enable_state

    lda #$f0
    sta video_position_ptr

    ldx #1
    ldy #0

video_objects_stack_loop:

    lda objects_event_lines,x
    sta enemy_event_queue,y
    iny

    lda objects_event_masks,x
    sta enemy_event_queue,y
    iny

    inx
    cpx #objects_event_count
    bcc video_objects_stack_loop

; end screen event

    lda player_render_index
    clc
    adc #192
    sta enemy_event_queue,y
    iny

    lda #$c0
    sta enemy_event_queue,y

    rts

video_prepare_enemy_objects_stack:

    ldx #0

    lda #$00
    sta objects_enable_state

; calculate the first scanline after fine
    lda render_enemy_event
    clc
    adc #2

; check if the first event belongs to fine

    cmp objects_event_lines,x
    bne video_enemy_objects_build_stack

; prepare the enable mask for fine

    lda objects_event_masks,x
    and #$0e
    sta objects_enable_state

; skip the event already handled by fine

    inx

video_enemy_objects_build_stack:

    ldy #0

    lda objects_event_lines,x
    sta enemy_event_queue,y
    iny

    lda #$f0
    sta enemy_event_queue,y
    iny

    lda objects_event_masks,x
    sta enemy_event_queue,y
    iny

    inx

    jmp video_objects_stack_loop

video_prepare_objects_to_enemy_stack:

    ldx #1
    ldy #0

video_objects_to_enemy_loop:

    lda objects_event_lines,x
    sta enemy_event_queue,y
    iny

    lda objects_event_masks,x
    sta enemy_event_queue,y
    iny

    inx
    cpx #objects_event_count
    bcc video_objects_to_enemy_loop

; transition event

    lda player_render_index
    clc
    adc #65
    sta enemy_event_queue,y
    iny

    lda #$c0
    sta enemy_event_queue,y
    iny

; first enemy event

    lda render_enemy_event
    sta enemy_event_queue,y
    iny

    lda video_position_ptr
    sta enemy_event_queue,y
    iny

; end screen record

    lda player_render_index
    clc
    adc #192
    sta enemy_event_queue,y
    iny

    lda #$fc
    sta enemy_event_queue,y
    iny

; initialize first object event before ovewriting $a4

    lda objects_event_lines
    sta render_enemy_event

    lda objects_event_masks
    sta objects_enable_state

    lda #$f0
    sta video_position_ptr

; last byte of the stack

    lda #$80
    sta enemy_event_queue,y

    rts

objects_test_lines:
    dc.b 24,49,24,52,24,55
objects_test_masks:
    dc.b $02,$02,$04,$04,$08,$08
