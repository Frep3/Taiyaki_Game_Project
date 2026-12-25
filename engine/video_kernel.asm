; ============================================================
; kernel module
; ============================================================



; ========================================
; enemy rendering macro
; ========================================
; {1}: render mode
; {2}: scanline index

    mac draw_enemy_buffer
    if {1} = 1
    lda enemy_graphics_buffer_upper+{2}
    sta grp1
    else
    if {1} = 2
    lda enemy_graphics_buffer_lower+{2}
    sta grp1
    endif
    endif
    endm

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

    draw_left

    inx

    draw_right

    draw_enemy_buffer {1},0

; scanline 2 - prepare left PF1 high bits

    sta wsync

    draw_left

    inx

    draw_right

    draw_enemy_buffer {1},1

; scanline 3 - prepare left PF1 low bits

    sta wsync

    draw_left

    inx

    draw_right

    draw_enemy_buffer {1},2

    if {1} = 0
    cpy enemy_buffer_previous_row
    bne .no_update
    lda #<video_draw_rows_upper
    sta video_next_kernel_ptr

    lda #>video_draw_rows_upper
    sta video_next_kernel_ptr_hi
.no_update:
    else
    if {1} = 1
    lda #<video_draw_rows_lower
    sta video_next_kernel_ptr

    lda #>video_draw_rows_lower
    sta video_next_kernel_ptr_hi
    else
    lda #<video_draw_rows_normal
    sta video_next_kernel_ptr

    lda #>video_draw_rows_normal
    sta video_next_kernel_ptr_hi
    endif
    endif

; scanline 4 - prepare left PF2 high bits

    sta wsync

    draw_left

    inx

    draw_right

    draw_enemy_buffer {1},3

; scanline 5 - prepare and combine left PF2

    sta wsync

    draw_left

    inx

    draw_right

    draw_enemy_buffer {1},4

; scanline 6 - prepare right PF0

    sta wsync

    draw_left

    inx

    draw_right

    draw_enemy_buffer {1},5

; scanline 7 - prepare right PF1

    sta wsync

    draw_left

    inx

    draw_right

    draw_enemy_buffer {1},6


; scanline 8 - prepare right PF2

    sta wsync

    draw_left

    inx

    draw_right

    draw_enemy_buffer {1},7

    endm

    mac draw_enemy

    cpx enemy_render_next
    bne .no_event

    lda enemy_event_graphics
    sta grp1

    inc enemy_event_graphics
    if {1} = 1
    jmp .enemy_render_done
    endif

.no_event:
    if {1} = 1
    lda enemy_event_graphics
    bne .enemy_render_done
    lda enemy_render_end
    sta enemy_render_next
    endif

.enemy_render_done:

    endm

    mac finish_draw_row
    cpy video_last_row
    bne .next_row
    jmp video_kernel_end

.next_row:
    iny
    jmp (video_next_kernel_ptr)
    endm
; ========================================
; visible area
; ========================================

video_draw_visible:

    tya
    clc
    adc #(video_visible_rows - 1)
    sta video_last_row

    ldx player_render_index

    lda #<video_draw_rows_normal
    sta video_next_kernel_ptr
    lda #>video_draw_rows_normal
    sta video_next_kernel_ptr_hi
    lda #$00
    sta wsync
    sta vblank
video_draw_rows_normal_body:
    draw_row 0
    finish_draw_row
video_draw_rows_normal:
    sta wsync
    jmp video_draw_rows_normal_body
video_draw_rows_upper:
    sta wsync
    draw_row 1
    finish_draw_row
video_draw_rows_lower:
    sta wsync
    draw_row 2
    finish_draw_row
video_kernel_end:

    sta wsync
    lda #$02
    sta vblank
    rts
