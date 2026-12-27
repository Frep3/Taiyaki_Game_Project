; ============================================================
; Visible scanline kernel (bank 2)
; ============================================================

; Indirect dispatch pointer for the RESP1 variant. The high byte is fixed
; for the frame because the dispatch table is page-aligned.

video_position_ptr    = $90
video_position_ptr_hi = $91

; ========================================
; Enemy rendering macro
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
; Asymmetric playfield and P0 rendering macros
; ========================================

; X indexes P0 graphics; Y indexes the room's preconverted tile row.
; All seven indexed reads must take four cycles (no page crossings).
; Left half including GRP0: 28 cycles. Right half: 21 cycles.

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
; Coarse P1 positioning: variants 6-10
; ========================================

; {1}: number of two-cycle NOPs after rendering
; {2}: 1 = insert a three-cycle zero-page BIT before the NOPs
; {3}: 1 = finish with a NOP instead of WSYNC (variant 10)
; Entry precedes WSYNC. RESP1 is written at cycle 24 + 5*q.
; Variant 10 writes at cycle 74: its final NOP completes cycle 76.
; The JMP to video_position_fine runs in the following scanline.
    mac position_coarse_late
    sta wsync
    draw_left
    inx
    draw_right
    if {2} = 1
        bit enemy_x
    endif
    repeat {1}
        nop
    repend
    sta resp1
    if {3} = 1
        nop
    else
        sta wsync
    endif
    jmp video_position_fine
    endm

; ========================================
; Coarse P1 positioning: variants 0-5
; ========================================

; {1}: coarse quotient (0-5); RESP1 is written at cycle 24 + 5*q.
; Interleave the strobe with PF writes; STA RESP1 preserves A.
; Do not reorder the TIA writes or change the delay instructions.

    mac position_coarse_early

    sta wsync

    lda player_render_table,x
    sta grp0

    lda room_pf0_left_table,y
    sta pf0

    lda room_pf1_left_table,y
    sta pf1

    if {1} = 0
        sta resp1
    endif

    if {1} = 1
        bit enemy_x
        nop
        sta resp1
    endif

    lda room_pf2_left_table,y
    sta pf2

    if {1} = 2
        bit enemy_x
        sta resp1
    endif

    inx

    lda room_pf0_right_table,y
    if {1} = 3
        nop
        sta resp1
    endif
    sta pf0

    lda room_pf1_right_table,y
    if {1} = 4
        sta resp1
    endif
    sta pf1

    if {1} = 5
        nop
        sta resp1
    endif

    lda room_pf2_right_table,y
    sta pf2

    sta wsync

    jmp video_position_fine

    endm

; ========================================
; Tile-row rendering macro
; ========================================

; {1}: render mode (0 = normal, 1 = upper, 2 = lower)
; Y: current room render-table row index (constant for all eight lines)
; X: P0 graphics index (advanced once per scanline)
; Entry follows WSYNC. Each row renders eight scanlines.
; Normal mode prepares horizontal dispatch on line 1, schedules upper on
; line 2, and dispatches positioning on line 3. Upper/lower schedule their
; next row on line 3. Lower also advances both enemy queues.

    mac draw_row

; Scanline 1 - prepare the coarse dispatch pointer (normal mode)

    draw_left

    inx                         ; Advance P0 between left and right writes.

    draw_right

    draw_enemy_buffer {1},0

    if {1} = 0
        cpy enemy_buffer_previous_row
        bne .keep_position_pointer
        lda enemy_horizontal       ; Queue head, not the P0 X index.
        and #$0f
        asl
        asl
        sta video_position_ptr
.keep_position_pointer:
    endif

; Scanline 2 - schedule upper or advance the queue head

    sta wsync

    draw_left

    inx

    draw_right

    draw_enemy_buffer {1},1

    if {1} = 2
        lda enemy_previous_rows+1
        sta enemy_buffer_previous_row
        lda enemy_horizontal+1
        sta enemy_horizontal
    endif

    if {1} = 0
        cpy enemy_buffer_previous_row
        bne .keep_next_kernel
        lda #<video_draw_row_upper
        sta video_next_kernel_ptr

        lda #>video_draw_row_upper
        sta video_next_kernel_ptr_hi
.keep_next_kernel:
    endif

; Scanline 3 - dispatch positioning or schedule the next kernel

    sta wsync

    draw_left

    inx

    draw_right

    if {1} = 0
        cpy enemy_buffer_previous_row
        bne .skip_position_dispatch
        jmp (video_position_ptr)
.skip_position_dispatch:
    endif

    if {1} = 1
        lda #<video_draw_row_lower
        sta video_next_kernel_ptr

        lda #>video_draw_row_lower
        sta video_next_kernel_ptr_hi
    endif

    if {1} = 2

        lda #<video_draw_row_normal
        sta video_next_kernel_ptr

        lda #>video_draw_row_normal
        sta video_next_kernel_ptr_hi
    endif

    draw_enemy_buffer {1},2

; Scanline 4 - render or execute the selected RESP1 variant

    sta wsync

    draw_left

    inx

    draw_right

    draw_enemy_buffer {1},3
    if {1} = 2
        lda enemy_previous_rows+2
        sta enemy_previous_rows+1
        lda enemy_horizontal+2
        sta enemy_horizontal+1
    endif

; Scanline 5 - render or apply Late HMOVE in the positioning path

    sta wsync

    draw_left

    inx

    draw_right

    draw_enemy_buffer {1},4

    if {1} = 2
        lda enemy_previous_rows+3
        sta enemy_previous_rows+2
        lda enemy_horizontal+3
        sta enemy_horizontal+2
    endif

; Scanline 6 - resume the normal kernel after Late HMOVE

    sta wsync

    if {1} = 0
video_normal_resume_line6:
    endif

    draw_left

    inx

    draw_right

    draw_enemy_buffer {1},5

    if {1} = 2
        lda enemy_previous_rows+4
        sta enemy_previous_rows+3
        lda enemy_horizontal+4
        sta enemy_horizontal+3
    endif

; Scanline 7 - pad the vertical queue with its end marker

    sta wsync

    draw_left

    inx

    draw_right

    draw_enemy_buffer {1},6

    if {1} = 2
        lda #$ff
        sta enemy_previous_rows+4
    endif

; Scanline 8 - finish the tile row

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
; Visible area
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

    lda #>video_position_dispatch
    sta video_position_ptr_hi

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

; ========================================
; Coarse positioning entry points
; ========================================
; q = 0..10; RESP1 writes occur at cycles 24, 29, ... 74.
; Each entry renders one scanline and then enters the shared fine routine.

video_position_coarse_0:
    position_coarse_early 0

video_position_coarse_1:
    position_coarse_early 1

video_position_coarse_2:
    position_coarse_early 2

video_position_coarse_3:
    position_coarse_early 3

video_position_coarse_4:
    position_coarse_early 4

video_position_coarse_5:
    position_coarse_early 5

video_position_coarse_6:
    position_coarse_late 0,0,0

video_position_coarse_7:
    position_coarse_late 1,1,0

video_position_coarse_8:
    position_coarse_late 5,0,0

video_position_coarse_9:
    position_coarse_late 6,1,0

video_position_coarse_10:
    position_coarse_late 10,0,1

; ========================================
; Shared fine positioning (Late HMOVE)
; ========================================
; Entry is three cycles into scanline 5, following the variant's JMP.
; 3 entry + 51 rendering + 6 fine load/store + 10 delay = 70 cycles.
; HMOVE takes 3 cycles; the final JMP takes 3, ending at cycle 76.
; No WSYNC here: resume line 6 at cycle 0 to keep PF writes aligned.
; HMP0/HMM0/HMM1/HMBL must already be $80 (neutral for Late HMOVE).

video_position_fine:
    draw_left
    inx
    draw_right
    lda enemy_horizontal
    sta hmp1
    nop
    nop
    nop
    nop
    nop
    sta hmove
    jmp video_normal_resume_line6
    nop                         ; Unreachable layout padding.
    nop

; ========================================
; Coarse positioning dispatch table
; ========================================
; Eleven four-byte entries: absolute JMP + unreachable one-byte NOP.
; The low byte of video_position_ptr is q*4; the high byte is fixed.
; Keep this table page-aligned and every entry exactly four bytes.

    align 256

video_position_dispatch:

    jmp video_position_coarse_0
    nop

    jmp video_position_coarse_1
    nop

    jmp video_position_coarse_2
    nop

    jmp video_position_coarse_3
    nop

    jmp video_position_coarse_4
    nop

    jmp video_position_coarse_5
    nop

    jmp video_position_coarse_6
    nop

    jmp video_position_coarse_7
    nop

    jmp video_position_coarse_8
    nop

    jmp video_position_coarse_9
    nop

    jmp video_position_coarse_10
    nop
