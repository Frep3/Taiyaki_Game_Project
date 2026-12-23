; ========================================
; video module
; ========================================

; video attributes

video_bg_color              = $80
video_rows_remaining        = $92
video_last_partial_line     = $c8
video_next_row_index        = $9e

; video constants

video_visible_lines  = 192
video_visible_rows   = video_visible_lines / playfield_tile_height
video_remainig_lines = video_visible_lines - (video_visible_rows * playfield_tile_height)
video_vblank_ticks   = 43
video_overscan_ticks = 38

; ========================================
; playfield rendering macros
; ========================================

; {1}: active playfield buffer

    mac draw_left


    if {2} = 7

    lda player_render_table,x

    else

    lda player_render_table+{2},x

    endif

    sta grp0

    lda {1}
    sta pf0

    lda {1}+1
    sta pf1

    lda {1}+2
    sta pf2

    endm

    mac draw_right

    lda {1}+3
    sta pf0

    lda {1}+4
    sta pf1

    lda {1}+5
    sta pf2

    endm

; ========================================
; row rendering macro
; ========================================

; {1}: active buffer
; {2}: inactive buffer
; Y: next line row offset
; X: temporary lookup table index

    mac draw_row

; scanline 1 - prepare left pf0

    lda #$00
    ldx player_render_index
    sta wsync
    sta vblank

    draw_left {1}, 0

    lda (playfield_row_ptr),y
    tax
    lda playfield_left_pf0_table,x
    sta {2}

    draw_right {1}

    tya
    clc
    adc playfield_room_stride
    sta video_next_row_index

; scanline 2 - prepare left pf1 high bits

    ldx player_render_index
    sta wsync

    draw_left {1}, 1

    lda (playfield_row_ptr),y
    asl
    asl
    asl
    asl
    sta {2}+1

    draw_right {1}

    iny

    dec video_rows_remaining

; scanline 3 - prepare left pf1 low bits

    ldx player_render_index
    sta wsync

    draw_left {1}, 2

    lda (playfield_row_ptr),y
    lsr
    lsr
    lsr
    lsr
    tax

    draw_right {1}

    txa
    ora {2}+1
    sta {2}+1

; scanline 4 - prepare left pf2 high bits

    ldx player_render_index
    sta wsync

    draw_left {1}, 3

    lda (playfield_row_ptr),y
    asl
    asl
    asl
    asl
    tax

    draw_right {1}

    lda playfield_reverse_byte,x

    sta {2}+2

    iny

; scanline 5 - combine and reverse left pf2

    ldx player_render_index
    sta wsync

    draw_left {1}, 4

    lda (playfield_row_ptr),y
    tax

    lda playfield_left_pf0_table,x
    tax

    draw_right {1}

    txa
    ora {2}+2

    sta {2}+2

; scanline 6 - prepare right pf0

    ldx player_render_index
    sta wsync

    draw_left {1}, 5

    lda (playfield_row_ptr),y
    tax
    lda playfield_reverse_byte,x

    and #%11110000
    sta {2}+3

    draw_right {1}

    iny

; scanline 7 - prepare right pf1

    ldx player_render_index
    sta wsync

    draw_left {1}, 6

    lda (playfield_row_ptr),y
    sta {2}+4

    iny
    nop

    draw_right {1}

; advance sprite render index for the next row

    lda player_render_index
    clc
    adc #8
    sta player_render_index

; scanline 8 - prepare right pf2

    ldx player_render_index
    dex
    sta wsync

    draw_left {1}, 7

    lda (playfield_row_ptr),y
    tax
    lda playfield_reverse_byte,x
    sta {2}+5

    draw_right {1}

    ldy video_next_row_index

; scanline 9

    sta wsync

    stx player_render_index

    draw_partial_scanline {1},0,1
; scanline 10

    sta wsync

    stx player_render_index

    draw_partial_scanline {1},0,1

    endm

; ========================================
; partial scanline rendering macro
; ========================================

; {1}: active playfield buffer
; {2}: sprite scanline offset
; {3}: timing compensation mode

    mac draw_partial_scanline

    draw_left {1},{2}
    inx
    stx player_render_index

    if {3} = 1

    bit video_bg_color

    else

    nop
    nop
    nop

    endif


    draw_right {1}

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

; vertical synchronization

    lda #$02
    sta vsync

    lda #video_vblank_ticks
    sta TIM64T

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

    jsr camera_transform_player
    jsr player_prepare_render_index
    jsr player_set_position
    jsr playfield_begin_frame
    jsr playfield_prepare_view
    jsr playfield_prepare_buffers

; ========================================
; visible area
; ========================================

    lda #video_visible_rows
    sta video_rows_remaining

    lda playfield_scrow_phase_y
    bne video_update_scrow_phase_y
    lda #video_remainig_lines
    sta video_last_partial_line

    jmp video_prepare_second_row

video_update_scrow_phase_y:

    clc
    adc #video_remainig_lines
    cmp #playfield_tile_height
    bcs video_wrap_last_partial

    dec video_rows_remaining

    jmp video_store_last_partial

video_wrap_last_partial:
    sbc #playfield_tile_height

video_store_last_partial:
    sta video_last_partial_line

video_prepare_second_row:
; start preparing the second map row

    jsr playfield_increment_row_ptr

    ldy #0
    lda playfield_scrow_phase_y
    beq video_vblank_wait

video_draw_first_partial_row:
; calculate remainig scanlines

    lda #playfield_tile_height
    sec
    sbc playfield_scrow_phase_y
    tay

; calculate next map row offset

    jsr playfield_increment_row_ptr

    ldx player_render_index

video_vblank_wait:
     bit INTIM
     bpl video_vblank_wait

     lda playfield_scrow_phase_y
     beq video_draw_buffer_a

video_partial_scanline_loop:

    lda #$00
    sta wsync
    sta vblank

    draw_partial_scanline playfield_buffer_a, 0, 0

    dey

    bne video_partial_scanline_loop

    ldy #0

    jmp video_draw_buffer_b


; render buffer A and prepare buffer B

video_draw_buffer_a:

    draw_row playfield_buffer_a,playfield_buffer_b
    lda video_rows_remaining
    bne video_draw_buffer_b
    jmp video_finish_after_a

; render buffer B and prepare buffer A

video_draw_buffer_b:

    draw_row playfield_buffer_b,playfield_buffer_a

; check remaining row pairs

    lda video_rows_remaining

    beq video_finish_after_b
    jmp video_draw_buffer_a

video_finish_after_b:
    ldy video_last_partial_line
    beq video_visible_end
video_draw_last_partial_a:
    sta wsync
    ldx player_render_index
    draw_partial_scanline playfield_buffer_a, 0, 1
    dey
    bne video_draw_last_partial_a
    jmp video_visible_end

video_finish_after_a:
    ldy video_last_partial_line
    beq video_visible_end
video_draw_last_partial_b:
    sta wsync
    ldx player_render_index
    draw_partial_scanline playfield_buffer_b,0,1
    dey
    bne video_draw_last_partial_b
    jmp video_draw_last_partial_b

; check for a remaining partial row

video_finish_full_rows:

    ldy playfield_scrow_phase_y
    beq video_visible_end


; ========================================
; overscan
; ========================================

video_visible_end:

    sta wsync

    lda #$02
    sta vblank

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
