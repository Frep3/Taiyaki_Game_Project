; ============================================================
; kernel module
; ============================================================

; ========================================
; playfield rendering macros
; ========================================


    mac draw_left

    lda player_render_table,x
    sta grp0

    lda room_pf0_left_table,y
    sta pf0

    lda room_pf1_left_table,y
    sta pf1

    lda room_pf2_left_table,y
    sta pf2

    endm

    mac draw_right

    lda room_pf0_right_table,y
    sta pf0

    lda room_pf1_right_table,y
    sta pf1

    lda room_pf2_right_table,y
    sta pf2

    endm

; ========================================
; row rendering macro
; ========================================

; Y: next map row offset
; X: temporary lookup table index

    mac draw_row

; scanline 1 - prepare left PF0

    lda #$00
    sta wsync
    sta vblank

    draw_left

    nop
    nop

    draw_right

    inx

; scanline 2 - prepare left PF1 high bits

    sta wsync

    draw_left

    nop
    nop

    draw_right

    inx

; scanline 3 - prepare left PF1 low bits

    sta wsync

    draw_left

    nop
    nop

    draw_right

    inx

; scanline 4 - prepare left PF2 high bits

    sta wsync

    draw_left

    nop
    nop

    draw_right

    inx

; scanline 5 - prepare and combine left PF2

    sta wsync

    draw_left

    nop
    nop

    draw_right

    inx
; scanline 6 - prepare right PF0

    sta wsync

    draw_left

    nop
    nop

    draw_right

    inx

; scanline 7 - prepare right PF1

    sta wsync

    draw_left

    nop
    nop

    draw_right

    inx

; scanline 8 - prepare right PF2

    sta wsync

    draw_left

    nop
    nop

    draw_right

    inx

    endm

; ========================================
; visible area
; ========================================

video_draw_visible:

    lda #video_visible_rows
    ldx player_render_index
    sta video_rows_remaining

video_draw_rows:
    draw_row

    iny
    dec video_rows_remaining
    beq video_kernel_end
    jmp video_draw_rows


video_kernel_end:
    sta wsync
    lda #$02
    sta vblank
    rts
