; TIATracker song glue: call music_init once and music_play once a frame.

music_init_impl subroutine
    lda #0
    sta sfx_pos

    ldx #(tt_ptr - tt_timer - 1)

.clear:
    sta tt_timer,x
    dex
    bpl .clear

    include "music/title_init.asm"

    rts

music_play_impl subroutine
    include "music/title_player.asm"

    jsr sfx_update
    rts

    include "music/title_trackdata.asm"
    include "music/sfx.asm"
