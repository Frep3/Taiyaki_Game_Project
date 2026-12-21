; =========================================
; camera control
; =========================================

camera_x = $c0
camera_y = $c1
camera_max_x = (room_00_width*4)-160
camera_max_y = (room_00_height*8)-192
camera_min_x = 0
camera_min_y = 0

camera_init:
    lda #$00
    sta camera_x
    sta camera_y
    rts

; position relative camera

camera_transform_player:
    lda player_x
    sec
    sbc camera_x
    sta player_x_screen
    lda player_y
    sec
    sbc camera_y
    sta player_y_screen
    rts

; set camera pose

camera_set_position:
; update x
    cpx #(camera_max_x + 1)
    bcc camera_set_x
    ldx #camera_max_x
camera_set_x:
    stx camera_x
; update y
    cpy #(camera_max_y + 1)
    bcc camera_set_y
    ldy #camera_max_y
camera_set_y:
    sty camera_y
; end update
    rts
