; Room metadata indexed by playfield_room (bank 7).
; Bank ID, render-table row base and packed collision bitmap address.

room_bank_table:

    dc.b 2

room_render_base_table:

    dc.b 0

room_data_lo_table:

    dc.b <room_00_data

room_data_hi_table:

    dc.b >room_00_data
