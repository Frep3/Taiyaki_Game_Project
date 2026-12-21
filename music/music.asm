; TIATracker song glue: call music_init once and music_play once a frame.
    include "music/vcs.h"

    seg.u music_ram
    org $90
    include "music/home_song_variables.asm"

    seg code

music_init subroutine
    lda #0
    ldx #(tt_ptr - tt_timer - 1)
.clear:
    sta tt_timer,x
    dex
    bpl .clear
    include "music/home_song_init.asm"
    rts

; runs the player inside a fixed time slot, so the frame keeps 262 lines
music_play subroutine
    lda #36
    sta TIM64T
    include "music/home_song_player.asm"
.wait:
    lda INTIM
    bne .wait
    sta WSYNC
    rts

    include "music/home_song_trackdata.asm"
