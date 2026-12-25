; ==================================================
; player module
; ==================================================]

; enemy attributes

enemy_x                   = $86
enemy_y                   = $87
enemy_type                = $88
enemy_render_next         = $89
enemy_render_end          = $8a
enemy_event_graphics      = $8b
enemy_buffer_first_row    = $8c
enemy_buffer_previous_row = $8d

; enemy constants

enemy_height = 8
enemy_width  = 8

; buffer references

enemy_graphics_buffer       = engine_scratch
enemy_graphics_buffer_upper = enemy_graphics_buffer
enemy_graphics_buffer_lower = enemy_graphics_buffer+8

enemy_init:
; set type

    lda #$00
    sta enemy_type

; set mirrorring
    lda #$01
    sta vdelp1

; set start position

    lda #$70
    sta enemy_x
    lda #$60
    sta enemy_y

; set color
    lda #$4E
    sta colup1

; clear graphics and set attributes
    lda #0
    sta grp1
    sta nusiz1


    rts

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

; apply horizontal motion

    sta wsync

    rts

enemy_begin_frame:
    lda #$ff
    sta enemy_event_graphics
    lda #0
    sta grp1
    sta grp0
    lda #191
    sec
    sbc enemy_y
    clc
    adc player_render_index
    sta enemy_render_next
    clc
    adc #enemy_height
    sta enemy_render_end

    rts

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

    ldx playfield_room
    lda room_render_base_table,x
    clc
    adc enemy_buffer_first_row
    sta enemy_buffer_first_row

    sec
    sbc #1
    sta enemy_buffer_previous_row

    rts
