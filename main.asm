    processor 6502

; harware definition

    include "hardware/tia.inc"
    include "music/vcs.h"
    include "engine/banking.asm"
    include "engine/memory.asm"
    include "rooms/room_macros.asm"

; shared audio RAM

    include "music/music_ram.asm"

; bank 0 - audio
    include "banks/bank_0.asm"

; reserved banks

    seg bank1
    bank_begin 1
    bank_end 1

    include "banks/bank_2.asm"

    seg bank3
    bank_begin 3
    bank_end 3

    seg bank4
    bank_begin 4
    bank_end 4

    seg bank5
    bank_begin 5
    bank_end 5

    seg bank6
    bank_begin 6
    bank_end 6

; bank 7 - engine

    include "banks/bank_7.asm"
