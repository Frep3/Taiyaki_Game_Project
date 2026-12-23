; ============================================================
; kernel module
; ============================================================

; ========================================
; playfield rendering macros
; ========================================

; {1}: active playfield buffer

    mac draw_left

    lda player_render_table+{2},x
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
; Y: next map row offset
; X: temporary lookup table index

    mac draw_row

; scanline 1 - prepare left PF0

    ldx player_render_index
    lda #$00
    sta wsync
    sta vblank

    draw_left {1}, 0

    lda room_00_data,y
    tax
    lda playfield_left_pf0_table,x
    sta {2}

    draw_right {1}

; scanline 2 - prepare left PF1 high bits

    ldx player_render_index
    sta wsync

    draw_left {1}, 1

    lda room_00_data,y
    asl
    asl
    asl
    asl
    sta {2}+1

    draw_right {1}

    iny

    dec video_rows_remaining

; scanline 3 - prepare left PF1 low bits

    ldx player_render_index
    sta wsync

    draw_left {1}, 2

    lda room_00_data,y
    lsr
    lsr
    lsr
    lsr
    tax

    draw_right {1}

    txa
    ora {2}+1
    sta {2}+1

; scanline 4 - prepare left PF2 high bits

    ldx player_render_index
    sta wsync

    draw_left {1}, 3

    lda room_00_data,y
    asl
    asl
    asl
    asl
    tax

    draw_right {1}

    lda playfield_reverse_byte,x
    sta {2}+2

    iny

; scanline 5 - prepare and combine left PF2

    ldx player_render_index
    sta wsync

    draw_left {1}, 4

    lda room_00_data,y
    tax
    lda playfield_left_pf0_table,x
    tax

    draw_right {1}

    txa
    ora {2}+2
    sta {2}+2

; scanline 6 - prepare right PF0

    ldx player_render_index
    sta wsync

    draw_left {1}, 5

    lda room_00_data,y
    tax
    lda playfield_reverse_byte,x

    and #%11110000
    sta {2}+3

    draw_right {1}

    iny

; scanline 7 - prepare right PF1

    ldx player_render_index
    sta wsync

    draw_left {1}, 6

    lda room_00_data,y
    sta {2}+4

    iny
    nop

    draw_right {1}

; advance sprite render index

    lda player_render_index
    clc
    adc #8
    sta player_render_index

; scanline 8 - prepare right PF2

    ldx player_render_index
    dex
    sta wsync

    draw_left {1}, 0

    lda room_00_data,y
    tax
    lda playfield_reverse_byte,x
    sta {2}+5

    draw_right {1}

    iny

    endm

; ========================================
; visible area
; ========================================

video_draw_visible:

    lda #video_visible_rows
    sta video_rows_remaining

; start preparing the second map row

    ldy #room_00_stride

; render buffer A and prepare buffer B

video_draw_buffer_a:

    draw_row playfield_buffer_a,playfield_buffer_b

    cpy #(room_00_height*room_00_stride)
    bne video_draw_buffer_b

    ldy #0

video_draw_buffer_b:

    draw_row playfield_buffer_b,playfield_buffer_a

    lda video_rows_remaining
    beq video_kernel_end

    jmp video_draw_buffer_a

video_kernel_end:
    sta wsync
    lda #$02
    sta vblank
    rts
