; ==================================================
; Enemy module (P1)
; ==================================================

; Current buffered row and next vertical scheduling event ($8C-$8D).
enemy_buffer_first_row    = $8c
enemy_buffer_previous_row = $8d

; Enemy constants

enemy_height    = 8
enemy_width     = 8
enemy_max_count = 5

; Persistent enemy state: five entries per array, indexed top to bottom.
; The current renderer expects 1-5 enemies, already in descending Y order.

enemy_count = $86

enemy_x          = $BE
enemy_y          = enemy_x+enemy_max_count
enemy_type       = enemy_y+enemy_max_count

; Frame-local queues, rebuilt in VBLANK and shifted together in lower mode.
; The horizontal head contains the descriptor for the next enemy to draw.
; The vertical head/remaining entries use $FF to mark the end of the queue.

enemy_horizontal    = enemy_type+enemy_max_count
enemy_previous_rows = $87

; Shared scratch RAM: two eight-line P1 graphics buffers

enemy_graphics_buffer       = engine_scratch
enemy_graphics_buffer_upper = enemy_graphics_buffer
enemy_graphics_buffer_lower = enemy_graphics_buffer+8

; ========================================
; Enemy initialization
; ========================================

enemy_init:

; Initialize five test enemies to the same sprite type.

    lda #$00
    sta enemy_type
    sta enemy_type+1
    sta enemy_type+2
    sta enemy_type+3
    sta enemy_type+4

    lda #5
    sta enemy_count

; Enable P1 vertical delay (GRP0 writes latch P1 graphics).
    lda #$01
    sta vdelp1

; Test positions: distinct X coordinates, ordered Y coordinates.
; The shared graphics buffer currently requires the same vertical phase.

    lda #$70
    sta enemy_x
    lda #$a0
    sta enemy_y

    lda #$20
    sta enemy_x+1
    lda #$80
    sta enemy_y+1

    lda #$50
    sta enemy_x+2
    lda #$60
    sta enemy_y+2

    lda #$78
    sta enemy_x+3
    lda #$40
    sta enemy_y+3

    lda #$90
    sta enemy_x+4
    lda #$20
    sta enemy_y+4

; P1 color
    lda #$4E
    sta colup1

; Clear P1 graphics and configure single-copy mode.
    lda #0
    sta grp1
    sta nusiz1

    rts

; ========================================
; Initial P1 positioning (VBLANK; conventional HMOVE)
; ========================================

enemy_set_position:
    lda enemy_x
    sec
    sta wsync

enemy_coarse_positioning:

    sbc #15
    bcs enemy_coarse_positioning

; Convert the remainder to the signed high-nibble motion value.

    eor #7

    asl
    asl
    asl
    asl

    sta hmp1

    bit enemy_x

    sta resp1

; Synchronize before returning; the frame routine applies shared HMOVE.

    sta wsync

    rts

; ========================================
; Frame initialization (VBLANK)
; ========================================

enemy_begin_frame:
    lda #0
    sta grp1
    sta grp0

    rts

; ========================================
; Shared graphics buffer preparation (VBLANK)
; ========================================

; Clear both eight-line graphics halves before overlaying the sprite.

enemy_clear_buffer:
    ldx #$0f
    lda #$00
enemy_clear_buffer_loop:
    sta enemy_graphics_buffer,x

    dex
    bpl enemy_clear_buffer_loop

    rts

; Prepare the first enemy's sprite and vertical phase. Later enemies reuse
; this buffer, so independent types/phases and edge clipping are pending.

enemy_prepare_graphics:
    jsr enemy_clear_buffer

; Convert enemy Y to the preceding visible scanline for VDELP1.
; Top-edge clipping is not handled by this routine yet.

    lda #190
    sec
    sbc enemy_y
    tay
    lsr
    lsr
    lsr
    sta enemy_buffer_first_row
    tya
    and #%00000111
    tax

; Select an eight-byte sprite by type. X is the destination phase.

    lda enemy_type
    asl
    asl
    asl
    tay
    lda enemy_sprite_table,y
    sta enemy_graphics_buffer,x
    lda enemy_sprite_table+1,y
    sta enemy_graphics_buffer+1,x
    lda enemy_sprite_table+2,y
    sta enemy_graphics_buffer+2,x
    lda enemy_sprite_table+3,y
    sta enemy_graphics_buffer+3,x
    lda enemy_sprite_table+4,y
    sta enemy_graphics_buffer+4,x
    lda enemy_sprite_table+5,y
    sta enemy_graphics_buffer+5,x
    lda enemy_sprite_table+6,y
    sta enemy_graphics_buffer+6,x
    lda enemy_sprite_table+7,y
    sta enemy_graphics_buffer+7,x

; Convert relative tile row to the room's render-table index.

    ldx playfield_room
    lda room_render_base_table,x
    clc
    adc enemy_buffer_first_row
    sta enemy_buffer_first_row

; Schedule the upper kernel one tile row before its graphics.

    sec
    sbc #1
    sta enemy_buffer_previous_row

    rts

; ========================================
; Vertical scheduling queue (VBLANK)
; ========================================
; Input: X = 0, Y = room index; enemy_count = 1..5.
; Each event is room base + floor((190 - enemy_y)/8) - 1.
; Lower mode consumes this queue during the visible area.

enemy_prepare_render_rows:

    ; Fill unused entries with the end-of-queue sentinel.
    lda #$ff
    sta enemy_previous_rows
    sta enemy_previous_rows+1
    sta enemy_previous_rows+2
    sta enemy_previous_rows+3
    sta enemy_previous_rows+4

enemy_prepare_render_rows_loop:

    lda #190
    sec
    sbc enemy_y,x

    lsr
    lsr
    lsr

    clc
    adc room_render_base_table,y

    sec
    sbc #1

    sta enemy_previous_rows,x

    inx
    cpx enemy_count
    bcc enemy_prepare_render_rows_loop

    rts

; ========================================
; Horizontal positioning descriptors (VBLANK)
; ========================================
; Input: enemy_x[0..count-1] in 0..159; enemy_count = 1..5.
; Divide X+5 by 15: quotient q selects RESP1 at cycle 24+5*q.
; The high nibble encodes fine motion for Late HMOVE; the low nibble is q.
; Lower mode shifts the resulting queue without changing enemy_x.

enemy_prepare_horizontal:
    ldx #$00
enemy_prepare_horizontal_loop:
    lda enemy_x,x
    clc
    adc #5
    ldy #$ff
    sec
enemy_horizontal_divide:
    iny
    sbc #15
    bcs enemy_horizontal_divide

    ; The final subtraction leaves a negative remainder (r-15).
    ; EOR/ASL produce the motion nibble; ORA packs the quotient.
    eor #7

    asl
    asl
    asl
    asl

    sta enemy_horizontal,x
    tya
    ora enemy_horizontal,x
    sta enemy_horizontal,x

    inx
    cpx enemy_count
    bcc enemy_prepare_horizontal_loop

    rts
