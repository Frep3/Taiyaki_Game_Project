; TIATracker song glue: call music_init once and music_play once a frame.
; do not believe in this, WE CHANGED EVERYTHING :))))

music_volume_tmp = $BC


music_init_impl:

    cmp #(MUSIC_ACTION+1)
    bcs music_select_done

    cmp music_current_track
    beq music_select_done

    sta music_current_track

; silence previous music

    lda #0
    sta AUDV0
    sta AUDV1

; clear shared workspace

    ldx #(MUSIC_RAM_END-MUSIC_RAM_START-1)



music_clear_state:
    sta MUSIC_RAM_START,x
    dex
    bpl music_clear_state

; initialize selected track

    lda music_current_track
    beq music_select_title

    jsr music_action_init
    rts

music_select_title:

    jsr music_title_init

music_select_done:

    rts

; =====================================================================
; music update
; =====================================================================

music_play_impl:

    lda music_current_track

    cmp #MUSIC_TITLE
    beq music_play_title

    cmp #MUSIC_ACTION
    bne music_play_effects

    jsr music_action_tick
    jmp music_play_effects

music_play_title:

    jsr music_title_tick

music_play_effects:

    jmp sfx_update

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


; =====================================================================
; title theme
; =====================================================================

music_title_init:

    include "music/title_init.asm"
    rts

music_title_tick:

    include "music/title_player.asm"
    rts

    include "music/title_trackdata.asm"

; =====================================================================
; action theme
; =====================================================================

music_action_init:

    include "music/action_theme_init.asm"
    rts

music_action_tick:

    include "music/action_theme_player.asm"
    rts

    include "music/action_theme_trackdata.asm"

; =====================================================================
; sound effects
; =====================================================================

    include "music/sfx.asm"
