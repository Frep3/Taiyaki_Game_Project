; ==================================================
; player module
; ==================================================]

; enemy attributes

enemy_x              = $86
enemy_y              = $87
enemy_type           = $88
enemy_render_next    = $89
enemy_render_end     = $8a
enemy_event_graphics = $8b

; enemy constants

enemy_height = 8
enemy_width  = 8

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
