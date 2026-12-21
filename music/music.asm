; TIATracker song glue: call music_init once and music_play once a frame.
    include "music/vcs.h"

    seg.u music_ram
    org $A6
    include "music/title_variables.asm"

    seg code

music_init subroutine
    lda #0
    sta sfx_pos
    ldx #(tt_ptr - tt_timer - 1)
.clear:
    sta tt_timer,x
    dex
    bpl .clear
    include "music/title_init.asm"
    rts

; runs the player inside a fixed time slot, so the frame keeps 262 lines
music_play subroutine
    lda #36
    sta TIM64T
    include "music/title_player.asm"
    jsr sfx_update
.wait:
    lda INTIM
    bne .wait
    sta WSYNC
    rts

    include "music/title_trackdata.asm"

    include "music/sfx.asm"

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
