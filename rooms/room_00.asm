; ============================================
; Room 00 packed collision bitmap
; ============================================

room_00_width = 40
room_00_height = 24
room_00_stride = 5
; Emit five packed source bytes per tile row.
room_format SET 0

    align 256

room_00_data:

    include "rooms/room_00_tiles.asm"
