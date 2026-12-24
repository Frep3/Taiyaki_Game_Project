; ================================================
; bank 2 field (image)
; ================================================
    seg bank2
    bank_begin 2


    include "rooms/room_00.asm"
    include "rooms/bank_2_render_tables.asm"
    include "engine/video_kernel.asm"
    include "engine/playfield_kernel.asm"
    include "entities/player_render_table.asm"

    bank_end 2
