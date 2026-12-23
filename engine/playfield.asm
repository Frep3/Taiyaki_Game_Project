; ========================================
; playfield module
; ========================================

; playfield attributes

playfield_room = $81

; playfield buffers

playfield_buffer_a = $86
playfield_buffer_b = playfield_buffer_a+6

; buffer A register offsets

playfield_left_pf0  = playfield_buffer_a
playfield_left_pf1  = playfield_buffer_a+1
playfield_left_pf2  = playfield_buffer_a+2

playfield_right_pf0 = playfield_buffer_a+3
playfield_right_pf1 = playfield_buffer_a+4
playfield_right_pf2 = playfield_buffer_a+5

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

; prepare the first map row

    ldy #0
    jsr room_prepare_first

    rts

; ========================================
; frame initialization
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

; ========================================
; row preparation
; ========================================

; Input:
; Y: map row byte offset
;
; Output:
; Buffer A contains six TIA playfield bytes.
;
; Clobbers:
; A, X, Y and processor flags.
;
; Run outside the visible kernel.
