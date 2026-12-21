; TIATracker song glue: call music_init once and music_play once a frame.

music_volume_tmp = $BC

; scale music volume to approximately 75%

music_write_volume:

    pha
    and #$0F

    lsr
    lsr
    sta music_volume_tmp

    pla
    pha
    and #$0F

    sec
    sbc music_volume_tmp
    sta AUDV0,x

    pla

    rts

music_init_impl subroutine
    lda #0
    sta sfx_pos

    ldx #(tt_ptr - tt_timer - 1)

.clear:
    sta tt_timer,x
    dex
    bpl .clear

    include "music/action_theme_init.asm"

    rts

music_play_impl subroutine
    include "music/action_theme_player.asm"

    jsr sfx_update
    rts

    include "music/action_theme_trackdata.asm"
    include "music/sfx.asm"
