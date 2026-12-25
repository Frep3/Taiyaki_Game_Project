; P0 graphics lookup: one byte per scanline index, page-aligned.
; Indices 128-135 are the eight visible lines of the test sprite.

    align 256

player_render_table:

    ds.b 128, $00
    ds.b 8, $FF
    ds.b 120, $00

; page crossing protection

    ds.b 7, $00
