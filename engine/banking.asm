; F4 mapper - eight 4 KiB banks

BANK_AUDIO      = $FFF4 ; bank 0
BANK_ENGINE     = $FFFB ; bank 7
BANK_ROOM       = $FFF6 ; bank 2

; fixed entry points

music_init         = $FF00
music_select       = music_init
music_play         = $FF0A
bank_reset         = $FFE0
room_draw_visible  = $FF14
room_read_byte     = $FF28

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
        ds 3, $EA ; Preserve the gateway layout in non-audio banks.
    endif

    bit BANK_ENGINE
    rts

    endm

; ========================================
; room gateway
; {1}: bank number
; {2}: target subroutine
; ========================================

    mac room_gateway

    bit BANK_ROOM

    if {1} = 2
        jsr {2}
    else
        ds 3, $EA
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

; Fixed-address audio gateways

    audio_gateway {1},music_init_impl
    audio_gateway {1},music_play_impl

; room gateways

    room_gateway {1},video_draw_visible
    ds 10, $EA ; Reserved gateway slot ($FF1E-$FF27).

; read room collision byte

    bit BANK_ROOM
    lda (room_collision_ptr),y
    bit BANK_ENGINE
    rts

; common reset entry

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
