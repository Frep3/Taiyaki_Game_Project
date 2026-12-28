; ================================================
; Bank 2 - room data and visible rendering
; ================================================
    seg bank2
    bank_begin 2


    include "rooms/room_00.asm"
    include "rooms/bank_2_render_tables.asm"
    include "engine/video_kernel.asm"
    include "entities/player_render_table.asm"

    align 32
enemy_kernel_sprite_window:
    dc.b 7, $00
enemy_kernel_sprite_table:
    dc.b $3c,$7e,$db,$ff,$ff,$bd,$a5,$66
    dc.b 8, $00

    bank_end 2
