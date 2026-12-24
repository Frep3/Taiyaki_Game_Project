    align 256

player_render_table:

    ds.b 128, $00
    ds.b 8, $FF
    ds.b 120, $00

; page crossing protection

    ds.b 7, $00
p