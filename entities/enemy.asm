; ==================================================
; enemy module (P1)
; ==================================================

; Render-table indices used by the buffered kernel.
enemy_buffer_first_row    = $8c
enemy_buffer_previous_row = $8d

; enemy constants

enemy_height = 8
enemy_width  = 8
enemy_max_count = 5

; enemy attributes

enemy_count = $86

enemy_x    = $BE
enemy_y    = enemy_x+enemy_max_count
enemy_type = enemy_y+enemy_max_count
enemy_horizontal = enemy_type+enemy_max_count
enemy_previous_rows = $87

; Shared scratch RAM: two eight-line P1 graphics buffers

enemy_graphics_buffer       = engine_scratch
enemy_graphics_buffer_upper = enemy_graphics_buffer
enemy_graphics_buffer_lower = enemy_graphics_buffer+8

; ========================================
; Enemy initialization
; ========================================

enemy_init:

; Set type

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

; set start position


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

; set color
    lda #$4E
    sta colup1

; clear graphics and set attributes
    lda #0
    sta grp1
    sta nusiz1


    rts

; ========================================
; Horizontal positioning (VBLANK)
; ========================================

enemy_set_position:
    lda enemy_x
    sec
    sta wsync

enemy_coarse_positioning:

    sbc #15
    bcs enemy_coarse_positioning

; fine positioning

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
; Shared buffer preparation (VBLANK)
; ========================================

enemy_clear_buffer:
    ldx #$0f
    lda #$00
enemy_clear_buffer_loop:
    sta enemy_graphics_buffer,x

    dex
    bpl enemy_clear_buffer_loop

    rts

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
;

enemy_prepare_render_rows:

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

enemy_prepare_horizontal:
    ldx #$00
enemy_prepare_loop:
    lda enemy_x,x
    clc
    adc #5
    ldy #$ff
    sec
enemy_horizontal_divide:
    iny
    sbc #15
    bcs enemy_horizontal_divide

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
    bcc enemy_prepare_loop

    rts
