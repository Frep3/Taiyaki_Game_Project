; ========================================
; playfield module
; ========================================

; playfield attributes

playfield_room = $81

; ========================================
; playfield initialization
; ========================================

playfield_init:

; initialize current room

    lda #$00
    sta playfield_room

; configure playfield color

    lda #$0e
    sta colupf

; disable playfield reflection

    lda #$00
    sta ctrlpf


    rts

; ========================================
; Clear playfield registers before visible rendering
; ========================================

playfield_begin_frame:

    lda #$00
    sta pf0
    sta pf1
    sta pf2

    rts

; ========================================
; room selection
; ========================================

playfield_set_room:

    sta playfield_room

    rts
