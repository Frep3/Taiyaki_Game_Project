; =====================================================================
; shared audio state
; =====================================================================

; music constants

MUSIC_TITLE  = 0
MUSIC_ACTION = 1
MUSIC_NONE   = $FF

; shared workspace

MUSIC_RAM_START = $A6
MUSIC_RAM_END   = $B1

; audio attributes

sfx_pos             = $B1
music_volume_tmp    = $BC
music_current_track = $BD

; title theme workspace

  seg.u title_music_asm
  org MUSIC_RAM_START

  include "music/title_variables.asm"

  if * > MUSIC_RAM_END
      echo "Title music RAM overflow"
      err
  endif

; action theme workscpace

    seg.u action_music_ram
    org MUSIC_RAM_START

    include "music/action_theme_variables.asm"

    if * > MUSIC_RAM_END
        echo "Action music RAM overflow"
        err
    endif
