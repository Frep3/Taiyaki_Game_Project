    processor 6502

; Hardware definitions and shared assembly macros

    include "hardware/tia.inc"
    include "music/vcs.h"
    include "engine/banking.asm"
    include "engine/memory.asm"
    include "rooms/room_macros.asm"

; shared audio RAM

    include "music/music_ram.asm"

; bank 0 - audio
    include "banks/bank_0.asm"

; Bank 1 reserved

    seg bank1
    bank_begin 1
    bank_end 1

; Bank 2 - room data and visible rendering

    include "banks/bank_2.asm"

; Banks 3-6 reserved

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
