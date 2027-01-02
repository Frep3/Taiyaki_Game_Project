
; ========================================
; Player-enemy AABB collision.asm
; ========================================
; 16-bit world coordinates
; Both hitboxes are 8x8 pixels
;
; Carry set: overlap
; Carry clear: no overlap
; Clobbers A, X and flags
; ========================================

enemy_player_overlap:

; horizontal overlap

    sec
    lda player_x
    sbc enemy_x
    tax

    lda player_x_hi
    sbc enemy_x+1

    jsr enemy_overlap_axis
    bcc enemy_overlap_none

; vertical overlap

    sec
    lda player_y
    sbc enemy_y
    tax

    lda player_y_hi
    sbc enemy_y+1

    jmp enemy_overlap_axis


; ========================================
; Check signed coordinate difference
; ========================================

enemy_overlap_axis:

    bcc enemy_overlap_negative

    cmp #0
    bne enemy_overlap_none

    cpx #8
    bcs enemy_overlap_none

    sec
    rts

enemy_overlap_negative:

    cmp #$FF
    bne enemy_overlap_none

    cpx #$F9
    rts

enemy_overlap_none:

    clc
    rts
