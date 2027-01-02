    processor 6502

; ========================================
; Isolated test RAM
; ========================================
; 
player_x    = $80
player_x_hi = $81
player_y    = $82
player_y_hi = $83

enemy_x     = $84
enemy_y     = $86

    org $F000

test_reset:

    sei
    cld
    ldx #$FF
    txs

    ldy #0

; ========================================
; Run collision test cases
; ========================================

test_next:

    ldx #0

test_load:

    lda test_cases,y
    sta player_x,x
    iny
    inx

    cpx #8
    bne test_load

    jsr enemy_player_overlap

; Convert carry to boolean

    lda #0
    adc #0

    cmp test_cases,y
    bne test_fail

    iny

    cpy #(test_cases_end-test_cases)
    bne test_next

test_pass:

    lda #$A5
    jmp test_pass

test_fail:

    lda #$FF
    jmp test_fail

; ========================================
; Test cases
; ========================================
; Player X, Player Y, Enemy X, Enemy Y
; Expected result: 1 = overlap, 0 = clear
; ========================================

test_cases:

; Same position
    dc.w 40, 80, 40, 80
    dc.b 1

; Horizontal overlap
    dc.w 40, 80, 47, 80
    dc.b 1

    dc.w 47, 80, 40, 80
    dc.b 1

; Horizontal contact without overlap
    dc.w 40, 80, 48, 80
    dc.b 0

    dc.w 48, 80, 40, 80
    dc.b 0

; Vertical overlap
    dc.w 40, 80, 40, 87
    dc.b 1

    dc.w 40, 87, 40, 80
    dc.b 1 

; Vertical contact without overlap
    dc.w 40, 80, 40, 88
    dc.b 0

    dc.w 40, 88, 40, 80
    dc.b 0

; Diagonal overlap
    dc.w 40, 80, 47, 87
    dc.b 1

; Horizontal overlap only
    dc.w 40, 80, 47, 100
    dc.b 0

; 16-bit coordinate boundary
    dc.w 255, 80, 256, 80
    dc.b 1

    dc.w 256, 80, 255, 80
    dc.b 1

    dc.w 40, 255, 40, 256
    dc.b 1

; Prevent false overlap from wraparound
    dc.w 0, 80, 65535, 80
    dc.b 0

    dc.w 65535, 80, 0, 80
    dc.b 0

test_cases_end:

; Actual collision implementation

    include "entities/enemy_collision.asm"

; Reset vectors

    org $FFFC
    dc.w test_reset
    dc.w test_reset
    