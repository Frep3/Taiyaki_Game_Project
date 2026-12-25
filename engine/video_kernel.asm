; ============================================================
; visible scanline kernel (bank 2)
; ============================================================

; ========================================
; enemy rendering macro
; ========================================
; {1}: 0 = playfield/P0 only, 1 = upper P1 buffer, 2 = lower P1 buffer
; {2}: scanline index within the tile row (0-7)
; VDELP1 latches this byte on the next GRP0 write.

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

; {1}: render mode (0 = normal, 1 = upper, 2 = lower)
; Y: current room render-table row index (constant for all eight lines)
; X: P0 graphics index (advanced once per scanline)
; Entry follows WSYNC. Schedule the next kernel on scanline 3.

    mac draw_row

; Scanline 1

    draw_left

    inx                         ; Advance P0 between left and right writes.

    draw_right

    draw_enemy_buffer {1},0

; Scanline 2

    sta wsync

    draw_left

    inx

    draw_right

    draw_enemy_buffer {1},1

    if {1} = 2
        lda enemy_previous_rows+1
        sta enemy_buffer_previous_row
    endif

; Scanline 3

    sta wsync

    draw_left

    inx

    draw_right

    draw_enemy_buffer {1},2

; Prepare the next tile-row entry while there is time left in this scanline.

    if {1} = 0
        cpy enemy_buffer_previous_row
        bne .keep_next_kernel
        lda #<video_draw_row_upper
        sta video_next_kernel_ptr

        lda #>video_draw_row_upper
        sta video_next_kernel_ptr_hi
.keep_next_kernel:
    else
        if {1} = 1
            lda #<video_draw_row_lower
            sta video_next_kernel_ptr

            lda #>video_draw_row_lower
            sta video_next_kernel_ptr_hi
        else
            lda #<video_draw_row_normal
            sta video_next_kernel_ptr

            lda #>video_draw_row_normal
            sta video_next_kernel_ptr_hi
        endif
    endif

; Scanline 4

    sta wsync

    draw_left

    inx

    draw_right

    draw_enemy_buffer {1},3
    if {1} = 2
        lda enemy_previous_rows+2
        sta enemy_previous_rows+1
    endif

; Scanline 5

    sta wsync

    draw_left

    inx

    draw_right

    draw_enemy_buffer {1},4

    if {1} = 2
        lda enemy_previous_rows+3
        sta enemy_previous_rows+2
    endif

; Scanline 6

    sta wsync

    draw_left

    inx

    draw_right

    draw_enemy_buffer {1},5

    if {1} = 2
        lda enemy_previous_rows+4
        sta enemy_previous_rows+3
    endif

; Scanline 7

    sta wsync

    draw_left

    inx

    draw_right

    draw_enemy_buffer {1},6

    if {1} = 2
        lda #$ff
        sta enemy_previous_rows+4
    endif


; Scanline 8

    sta wsync

    draw_left

    inx

    draw_right

    draw_enemy_buffer {1},7

    endm

; Advance the room row and dispatch before the next WSYNC.
; The destination entry is responsible for WSYNC.

    mac finish_draw_row
    cpy video_last_row
    bne .continue_row
    jmp video_kernel_end

.continue_row:
    iny
    jmp (video_next_kernel_ptr)
    endm

; ========================================
; visible area
; ========================================

; Entry: Y = first render-table row for the selected room.
; Prepare the first normal row before unblanking the display.
; The initial normal body skips its entry WSYNC (already synchronized).

video_draw_visible:

    tya
    clc
    adc #(video_visible_rows - 1)
    sta video_last_row

    ldx player_render_index

    lda #<video_draw_row_normal
    sta video_next_kernel_ptr
    lda #>video_draw_row_normal
    sta video_next_kernel_ptr_hi
    lda #$00
    sta wsync
    sta vblank

video_draw_row_normal_body:
    draw_row 0
    finish_draw_row

; Subsequent normal rows enter here, before WSYNC.

video_draw_row_normal:
    sta wsync
    jmp video_draw_row_normal_body

; Active P1 buffer halves, each with its own specialized row body.

video_draw_row_upper:
    sta wsync
    draw_row 1
    finish_draw_row

video_draw_row_lower:
    sta wsync
    draw_row 2
    finish_draw_row

; Blank the display before returning through the room gateway.

video_kernel_end:

    sta wsync
    lda #$02
    sta vblank
    rts
