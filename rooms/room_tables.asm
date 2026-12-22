; ========================================
; room metadata tables
; ========================================

room_width_table:

    dc.b room_00_width

room_height_table:

    dc.b room_00_height

room_stride_table:

    dc.b room_00_stride

room_row_index_limit_table:

    dc.b room_00_row_index_limit

; ========================================
; room data address tables
; ========================================

room_data_lo_table:

    dc.b <room_00_data

room_data_hi_table:

    dc.b >room_00_data
