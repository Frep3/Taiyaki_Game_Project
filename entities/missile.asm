
m0_x = $87
m0_y = $88
m1_x = $89
m1_y = $8a
bl_x = $8b
bl_y = $8d
missile_init:

    lda #$00
    sta resmp0

    lda #$10
    sta nusiz0
    sta nusiz1

    lda #$00
    sta enam0
    sta enam1
    sta enabl

    lda #40
    sta m0_x

    lda #50
    sta m1_x

    lda #60
    sta bl_x

    lda #100
    sta m0_y
    sta m1_y
    sta bl_y

    rts

missile0_set_position:

    lda m0_x
    clc
    adc #1
    sec
    sta wsync

; coarse positioning

missile0_coarse_positioning:

    sbc #15
    bcs missile0_coarse_positioning

; fine positioning

    eor #7

    asl
    asl
    asl
    asl

    sta hmm0

    bit m0_x

    sta resm0

    rts

missile1_set_position:

    lda m1_x
    clc
    adc #1
    sec
    sta wsync

; coarse positioning

missile1_coarse_positioning:

    sbc #15
    bcs missile1_coarse_positioning

; fine positioning

    eor #7

    asl
    asl
    asl
    asl

    sta hmm1

    bit m1_x

    sta resm1

    rts

ball_set_position:

    lda bl_x
    clc
    adc #1
    sec
    sta wsync

; coarse positioning

ball_coarse_positioning:

    sbc #15
    bcs ball_coarse_positioning

; fine positioning

    eor #7

    asl
    asl
    asl
    asl

    sta hmbl

    bit bl_x

    sta resbl

    rts
