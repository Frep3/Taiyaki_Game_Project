; F4 mapper - eight 4 KiB banks

BANK_AUDIO      = $FFF4 ; bank 0
BANK_ENGINE     = $FFFB ; bank 7

; fixed entry points

music_init      = $FF00
music_select    = music_init
music_play      = $FF0A
bank_reset      = $FFE0

; ========================================
; bank initialization
; {1}: bank number
; ========================================

    mac bank_begin

    org {1}*$1000
    rorg $F000

    endm

; ========================================
; audio gateway
; {1}: bank number
; {2}: target subroutine
; ========================================

    mac audio_gateway

    bit BANK_AUDIO

    if {1} = 0
      jsr {2}
    else
      ds 3, $EA ; ea sports, it's in the game
    endif

    bit BANK_ENGINE
    rts

    endm


; ========================================
; bank finalization
; {1}: bank number
; ========================================

    mac bank_end

    if * > music_init
      echo "Bank overflow: ", {1}
      err
    endif

    ds music_init-*, $FF

; common reset entry

; audio gateways

    audio_gateway {1},music_init_impl
    audio_gateway {1},music_play_impl

    ds bank_reset-*, $FF

    bit BANK_ENGINE
    jmp reset

; mapper hotspots

    ds $FFF4-*, $FF
    ds 8, $FF

; vectors

    dc.w bank_reset
    dc.w bank_reset

    rend

    endm
