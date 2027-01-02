; ============================================================
; Visible scanline kernel (bank 2)
; ============================================================

; Indirect dispatch pointer for the RESP1 variant. The high byte is fixed
; for the frame because the dispatch table is page-aligned.

video_position_ptr    = $90
video_position_ptr_hi = $91

    mac set_object_enable
    lda #{2}
    sta {1}
    endm

    mac update_object_enables

    lda {1}
    sta enam0
    lsr
    sta enam1
    lsr
    sta enabl
    endm

; ========================================
; Enemy rendering macro
; ========================================

    mac check_enemy_position_event
    cpx render_enemy_event
    bne .video_ignore_enemy_update
    jmp (video_position_ptr)
.video_ignore_enemy_update:
    endm

    mac advance_tile_if_needed
    txa
    eor player_render_index
    and #7
    bne .ignore_advance_tile
    iny
.ignore_advance_tile:
    jmp video_draw_row_normal
    endm

    mac advance_enemy_tile_if_needed
    cpx render_enemy_tile_boundary
    bne .ignore_advance_tile
    iny
.ignore_advance_tile
    endm


    mac draw_enemy_rom_line
    draw_left
    inx
    draw_right
    lda enemy_kernel_sprite_table+{1}
    sta grp1
    endm

    mac draw_enemy_rom_line_pull

    draw_left
    inx

    pla
    sta {2}

    draw_right_pf

    lda enemy_kernel_sprite_table+{1}
    sta grp1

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

    mac draw_right_pf

    lda room_pf1_right_table,y
    sta pf1

    lda room_pf0_right_table,y
    sta pf0

    endm

    mac draw_right

    lda enemy_x
    lda room_pf2_left_table,y

    draw_right_pf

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
        lda enemy_x
    endif

    if {3} = 1
        repeat 5
            nop
        repend

        lda enemy_x

        bcs .keep_row_late
        iny
        jmp .position_ready

.keep_row_late:
        nop
        nop

.position_ready:
    else
        repeat {1}
            nop
        repend
    endif

    sta resp1

    if {3} = 1
        nop
    else
        bcs .keep_row
        iny
.keep_row:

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
        lda enemy_x
        nop
        sta resp1
    endif

    lda room_pf2_left_table,y
    sta pf2

    if {1} = 2
        lda enemy_x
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
    bcs .keep_row
    iny
.keep_row

    sta wsync

    jmp video_position_fine

    endm

; ========================================
; Tile-row rendering macro
; ========================================

    mac draw_row

    draw_left
    inx
    draw_right

    cpx render_enemy_event
    bne .no_event

    jmp (video_position_ptr)

.no_event:
    txa
    eor player_render_index
    and #7
    bne video_draw_row_normal

    iny
    jmp video_draw_row_normal

    endm

; Advance the room row and dispatch before the next WSYNC.
; The destination entry is responsible for WSYNC.

    mac finish_draw_row
    cpy video_last_row
    bne .continue_row
    jmp video_kernel_end

.continue_row:
    iny
    jmp video_draw_row_normal
    endm

; ========================================
; Visible area
; ========================================

; Entry: Y = first render-table row for the selected room.
; Prepare the first normal row before unblanking the display.
; The initial normal body skips its entry WSYNC (already synchronized).
video_enemy_clear:

    sta wsync

    draw_left
    inx
    draw_right

    lda #$00
    sta grp1

    bvc video_enemy_clear_keep_tile
    iny

video_enemy_clear_keep_tile:

    lda render_enemy_horizontal
    and #$0f
    adc render_enemy_event
    sta render_enemy_tile_boundary

    clv

video_draw_row_normal:
    sta wsync
video_draw_row_normal_body:
    draw_row

video_object_event:

    bit objects_enable_state
    bpl video_object_keep_tile
    bvs video_objects_to_enemy
    iny

video_object_keep_tile:

    sta wsync

; apply object states

    draw_left
    inx
    draw_right

    lda objects_enable_state
    sta enam0
    lsr
    sta enam1
    ror
    sta enabl

    bpl video_object_keep_next_tile
    iny

video_object_keep_next_tile:

    sta wsync

; load next event position

    draw_left
    inx
    draw_right

    pla
    sta render_enemy_event

    pla
    sta objects_enable_state

    bvc video_object_keep_reload_tile
    iny

video_object_keep_reload_tile:

    jmp video_draw_row_normal

video_objects_to_enemy:

    sta wsync

    bit render_object_bridge
    bvc video_kernel_end_after_sync

    draw_left
    inx
    draw_right

    pla
    sta render_enemy_event

    clv
    sta wsync

    draw_left
    inx
    draw_right

    pla
    sta video_position_ptr

    advance_tile_if_needed

video_kernel_end:

    sta wsync

video_kernel_end_after_sync:
    lda #$02
    sta vblank
    ldx video_saved_sp
    txs
    rts

video_draw_visible:
    clv
    tsx
    stx video_saved_sp
    ldx #(enemy_event_queue-1)
    txs

    ldx player_render_index

    lda #>video_position_dispatch
    sta video_position_ptr_hi

    lda #$00
    sta wsync
    sta vblank
    jmp video_draw_row_normal_body



; Blank the display before returning through the room gateway.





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

    lda objects_enable_state
    sta enam0
    lsr
    sta enam1
    lsr
    sta enabl

    sta hmove
    jmp video_draw_enemy

video_draw_enemy:
    ; sprite byte 0
    ; handle phase 0 before rendering

    bvc .keep_tile
    iny

.keep_tile:

    draw_enemy_rom_line 0

    clv

    cpx render_enemy_tile_boundary
    bne .skip_first_boundary

    iny
    bit video_position_ptr_hi

.skip_first_boundary:
    sta wsync

    ; sprite byte 1 - activate m0

    draw_enemy_rom_line_pull 1,render_enemy_event

    advance_enemy_tile_if_needed

    sta wsync

    ; sprite vyte 2 -activate m1

    draw_enemy_rom_line_pull 2,video_position_ptr

    advance_enemy_tile_if_needed
    sta wsync

    ; sprite byte 3 - activate ball

    draw_enemy_rom_line_pull 3,render_enemy_horizontal

    advance_enemy_tile_if_needed
    sta wsync

    ; sprite byte 4 - disable m0

    draw_enemy_rom_line 4

    lda render_enemy_horizontal
    sta hmp1
    advance_enemy_tile_if_needed
    sta wsync

    ; sprite byte 5 - disable m1

    draw_enemy_rom_line 5

    lda render_enemy_horizontal
    sta objects_enable_state

    advance_enemy_tile_if_needed
    sta wsync

    ; sprite byte 6 - disable ball

    draw_enemy_rom_line 6

    advance_enemy_tile_if_needed
    sta wsync

    ; sprite 7 - prepare next horizontal motion

    draw_enemy_rom_line 7

    advance_enemy_tile_if_needed

    clc
    jmp video_enemy_clear

    ; clear p1 and load the next tile boundary

    draw_left
    inx
    draw_right

    lda #$00
    sta grp1

    pla
    sta render_enemy_tile_boundary

    bvc .skip_last_boundary
    iny
    clv

.skip_last_boundary:
    jmp video_draw_row_normal

; ========================================
; Coarse positioning dispatch table
; ========================================
; Eleven four-byte entries: absolute JMP + unreachable one-byte NOP.
; The low byte of video_position_ptr is q*4; the high byte is fixed.
; Keep this table page-aligned and every entry exactly four bytes.
video_position_coarse_0_phase0:
    bit video_position_ptr_hi
    jmp video_position_coarse_0

video_position_coarse_1_phase0:
    bit video_position_ptr_hi
    jmp video_position_coarse_1

video_position_coarse_2_phase0:
    bit video_position_ptr_hi
    jmp video_position_coarse_2

video_position_coarse_3_phase0:
    bit video_position_ptr_hi
    jmp video_position_coarse_3

video_position_coarse_4_phase0:
    bit video_position_ptr_hi
    jmp video_position_coarse_4

video_position_coarse_5_phase0:
    bit video_position_ptr_hi
    jmp video_position_coarse_5

video_position_coarse_6_phase0:
    bit video_position_ptr_hi
    jmp video_position_coarse_6

video_position_coarse_7_phase0:
    bit video_position_ptr_hi
    jmp video_position_coarse_7

video_position_coarse_8_phase0:
    bit video_position_ptr_hi
    jmp video_position_coarse_8

video_position_coarse_9_phase0:
    bit video_position_ptr_hi
    jmp video_position_coarse_9

video_position_coarse_10_phase0:
    bit video_position_ptr_hi
    jmp video_position_coarse_10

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

    ds $41-(*-video_position_dispatch), $6b

    jmp video_position_coarse_0_phase0
    nop

    jmp video_position_coarse_1_phase0
    nop

    jmp video_position_coarse_2_phase0
    nop

    jmp video_position_coarse_3_phase0
    nop

    jmp video_position_coarse_4_phase0
    nop

    jmp video_position_coarse_5_phase0
    nop

    jmp video_position_coarse_6_phase0
    nop

    jmp video_position_coarse_7_phase0
    nop

    jmp video_position_coarse_8_phase0
    nop

    jmp video_position_coarse_9_phase0
    nop

    jmp video_position_coarse_10_phase0
    nop

    ds $80-(*-video_position_dispatch), $ab

    iny
    jmp video_position_coarse_0

    iny
    jmp video_position_coarse_1

    iny
    jmp video_position_coarse_2

    iny
    jmp video_position_coarse_3

    iny
    jmp video_position_coarse_4

    iny
    jmp video_position_coarse_5

    iny
    jmp video_position_coarse_6

    iny
    jmp video_position_coarse_7

    iny
    jmp video_position_coarse_8

    iny
    jmp video_position_coarse_9

    iny
    jmp video_position_coarse_10

    ds $c0-(*-video_position_dispatch), $eb

    clc
    jmp video_position_coarse_0

    clc
    jmp video_position_coarse_1

    clc
    jmp video_position_coarse_2

    clc
    jmp video_position_coarse_3

    clc
    jmp video_position_coarse_4

    clc
    jmp video_position_coarse_5

    clc
    jmp video_position_coarse_6

    clc
    jmp video_position_coarse_7

    clc
    jmp video_position_coarse_8

    clc
    jmp video_position_coarse_9

    clc
    jmp video_position_coarse_10

    ds $f0-(*-video_position_dispatch), $ea

    jmp video_object_event

    ds $fc-(*-video_position_dispatch), $fe

    jmp video_kernel_end
