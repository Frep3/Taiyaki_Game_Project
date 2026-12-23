; =========================================
; camera control
; =========================================

camera_x = $c0
camera_y = $c1
camera_x_hi = $97
camera_y_hi = $98
camera_max_x = (room_00_width*4)-160
camera_max_y = (room_00_height*10)-192
camera_min_x = 0
camera_min_y = 0

camera_init:
    lda #$00
    sta camera_x
    sta camera_y
    sta camera_x_hi
    sta camera_y_hi
    rts

; position relative camera

camera_transform_player:
    lda player_x
    sec
    sbc camera_x
    sta player_x_screen
    lda player_x_hi
    sbc camera_x_hi

    lda player_y
    sec
    sbc camera_y
    sta player_y_screen
    lda player_y_hi
    sbc camera_y_hi
    rts

; set camera pose

camera_set_position:
; update x
    cpx #(camera_max_x + 1)
    bcc camera_store_x_8bit
    ldx #camera_max_x
camera_store_x_8bit:
    stx camera_x
; update y
    cpy #(camera_max_y + 1)
    bcc camera_store_y_8bit
    ldy #camera_max_y
camera_store_y_8bit:
    sty camera_y
; end update
    rts

camera_set_x:
;verify high byte limit
    cpx #>camera_max_x
    bcc camera_x_store
    bne camera_x_limit
; verify low byte limit
    cmp #<camera_max_x
    bcc camera_x_store
; set limit position
camera_x_limit:
    ldx #(>camera_max_x)
    lda #(<camera_max_x)
; store position and return
camera_x_store:
    stx camera_x_hi
    sta camera_x
    rts

camera_set_y:
;verify high byte limit
    cpx #>camera_max_y
    bcc camera_y_store
    bne camera_y_limit
; verify low byte limit
    cmp #<camera_max_y
    bcc camera_y_store
; set limit position
camera_y_limit:
    ldx #(>camera_max_y)
    lda #(<camera_max_y)
; store position and return
camera_y_store:
    stx camera_y_hi
    sta camera_y
    rts
