; ==================================================
; Bank 2 preconverted playfield render tables
; ==================================================

; Six register planes; each room contributes 24 rows to every plane.
; Keep indexed reads within pages when adding rooms.

    align 256

room_pf0_left_table:

room_format SET 1

    include "rooms/room_00_tiles.asm"

room_pf1_left_table:
room_format SET 2

    include "rooms/room_00_tiles.asm"

room_pf2_left_table:
room_format SET 3

    include "rooms/room_00_tiles.asm"

room_pf0_right_table:
room_format SET 4

    include "rooms/room_00_tiles.asm"

room_pf1_right_table:
room_format SET 5

    include "rooms/room_00_tiles.asm"

room_pf2_right_table:
room_format SET 6

    include "rooms/room_00_tiles.asm"

room_format SET 0
