; Sound effects, played over channel 1 of the music.
; To start one:  lda #SFX_JUMP
;                jsr play_sfx
; Call it once when the event happens, not on every frame.

sfx_pos = tt_ptr+2           ; 1 byte of RAM, 0 = silent

SFX_JUMP       = 1
SFX_LANDING    = 10
SFX_MAGIC_CAST = 18
SFX_MAGIC_HIT  = 31
SFX_ROOM_ENTER = 42
SFX_ROOM_EXIT  = 58

play_sfx subroutine     ; A = one of the SFX_ constants
    sta sfx_pos
    rts

sfx_update subroutine   ; once a frame, after the music player
    ldx sfx_pos
    beq .done
    lda sfx_volume,x
    bmi .finished
    sta AUDV1
    lda sfx_frequency,x
    sta AUDF1
    lda sfx_waveform,x
    sta AUDC1
    inc sfx_pos
.done:
    rts
.finished:
    lda #0
    sta sfx_pos
    rts

sfx_volume:
    dc.b $ff,$07,$0a,$0a,$09,$07,$05,$03,$00,$ff,$0b,$09
    dc.b $07,$05,$02,$01,$00,$ff,$06,$08,$0b,$0c,$0c,$0a
    dc.b $09,$07,$05,$04,$01,$00,$ff,$0f,$0e,$0c,$0a,$08
    dc.b $07,$05,$03,$01,$00,$ff,$08,$08,$06,$04,$01,$09
    dc.b $09,$07,$05,$01,$0a,$08,$05,$02,$00,$ff,$0a,$08
    dc.b $06,$04,$01,$08,$07,$05,$03,$01,$06,$05,$03,$01
    dc.b $00,$ff
sfx_frequency:
    dc.b $00,$1e,$1b,$17,$13,$0f,$0c,$0a,$08,$00,$13,$0f
    dc.b $16,$1b,$1f,$1f,$1f,$00,$10,$0a,$1c,$17,$13,$0f
    dc.b $0c,$09,$07,$09,$0c,$10,$00,$03,$05,$08,$0c,$11
    dc.b $0f,$14,$19,$1f,$1f,$00,$1d,$1d,$1d,$1d,$1d,$17
    dc.b $17,$17,$17,$17,$13,$13,$13,$13,$13,$00,$13,$13
    dc.b $13,$13,$13,$17,$17,$17,$17,$17,$1d,$1d,$1d,$1d
    dc.b $1d,$00
sfx_waveform:
    dc.b $00,$04,$04,$04,$04,$04,$04,$04,$04,$00,$0c,$08
    dc.b $08,$0c,$0c,$0c,$0c,$00,$0c,$0c,$04,$04,$04,$04
    dc.b $04,$04,$04,$04,$04,$04,$00,$08,$08,$08,$01,$01
    dc.b $0c,$0c,$0c,$0c,$0c,$00,$04,$04,$04,$04,$04,$04
    dc.b $04,$04,$04,$04,$04,$04,$04,$04,$04,$00,$04,$04
    dc.b $04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04
    dc.b $04,$00
