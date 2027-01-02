; ==================================================
; Enemy module (P1)
; ==================================================

; Enemy constants

enemy_height    = 8
enemy_width     = 8
enemy_max_count = 5

engine_scrach

; Persistent enemy state: five entries per array, indexed top to bottom.
; The current renderer expects 1-5 enemies, already in descending Y order.

enemy_count = $86

enemy_tile_boundary = $aa

enemy_x          = $BE
enemy_y          = enemy_x+enemy_max_count
enemy_type       = enemy_y+enemy_max_count

; Frame-local queues, rebuilt in VBLANK and shifted together in lower mode.
; The horizontal head contains the descriptor for the next enemy to draw.
; The vertical head/remaining entries use $FF to mark the end of the queue.

enemy_horizontal    = enemy_type+enemy_max_count
enemy_phase         = $a5
enemy_position_events = $ab

; ========================================
; Enemy initialization
; ========================================

enemy_init:

; Initialize five test enemies to the same sprite type.

    lda #$00
    sta enemy_type
    sta enemy_type+1
    sta enemy_type+2
    sta enemy_type+3
    sta enemy_type+4

    lda #$00
    sta enemy_phase
    sta enemy_phase+1
    sta enemy_phase+2
    sta enemy_phase+3
    sta enemy_phase+4

    lda #1
    sta enemy_count

; Enable P1 vertical delay (GRP0 writes latch P1 graphics).
    lda #$01
    sta vdelp1

; Test positions: distinct X coordinates, ordered Y coordinates.
; The shared graphics buffer currently requires the same vertical phase.

    lda #$20
    sta enemy_x
    lda #$a6
    sta enemy_y

    lda #$50
    sta enemy_x+1
    lda #$58
    sta enemy_y+1

    lda #$78
    sta enemy_x+2
    lda #$46
    sta enemy_y+2

    lda #$96
    sta enemy_x+3
    lda #$37
    sta enemy_y+3

    lda #$70
    sta enemy_x+4
    lda #$20
    sta enemy_y+4

; P1 color
    lda #$4E
    sta colup1

; Clear P1 graphics and configure single-copy mode.
    lda #0
    sta grp1
    sta nusiz1

    rts

; ========================================
; Initial P1 positioning (VBLANK; conventional HMOVE)
; ========================================

enemy_set_position:
    lda enemy_x
    sec
    sta wsync

enemy_coarse_positioning:

    sbc #15
    bcs enemy_coarse_positioning

; Convert the remainder to the signed high-nibble motion value.

    eor #7

    asl
    asl
    asl
    asl

    sta hmp1

    bit enemy_x

    sta resp1

; Synchronize before returning; the frame routine applies shared HMOVE.

    sta wsync

    rts

; ========================================
; Frame initialization (VBLANK)
; ========================================

enemy_begin_frame:
    lda #0
    sta grp1
    sta grp0

    rts
; ========================================
; Vertical scheduling queue (VBLANK)
; ========================================
; Input: X = 0, Y = room index; enemy_count = 1..5.
; Each event is room base + floor((190 - enemy_y)/8) - 1.
; Lower mode consumes this queue during the visible area.

enemy_prepare_render_rows:

    ; Fill unused entries with the end-of-queue sentinel.

enemy_prepare_render_rows_loop:

    lda #190
    sec
    sbc enemy_y,x

    and #7

    sta enemy_phase,x

enemy_ignore_decrement:

    lda #188
    sec
    sbc enemy_y,x
    clc
    adc player_render_index
    sta enemy_position_events,x

    inx
    cpx enemy_count
    bcc enemy_prepare_render_rows_loop

    rts

; ========================================
; Horizontal positioning descriptors (VBLANK)
; ========================================
; Input: enemy_x[0..count-1] in 0..159; enemy_count = 1..5.
; Divide X+5 by 15: quotient q selects RESP1 at cycle 24+5*q.
; The high nibble encodes fine motion for Late HMOVE; the low nibble is q.
; Lower mode shifts the resulting queue without changing enemy_x.

enemy_prepare_horizontal:
    ldx #$00
enemy_prepare_horizontal_loop:
    lda enemy_x,x
    clc
    adc #5
    ldy #$ff
    sec
enemy_horizontal_divide:
    iny
    sbc #15
    bcs enemy_horizontal_divide

    ; The final subtraction leaves a negative remainder (r-15).
    ; EOR/ASL produce the motion nibble; ORA packs the quotient.
    eor #7

    asl
    asl
    asl
    asl

    sta enemy_horizontal,x
    tya
    ora enemy_horizontal,x
    sta enemy_horizontal,x

    inx
    cpx enemy_count
    bcc enemy_prepare_horizontal_loop

    rts

enemy_prepare_position_ptr:
    lda enemy_horizontal,x
    and #$0f
    asl
    asl
    pha

    lda enemy_phase,x
    beq .phase_zero

    cmp #1
    beq .phase_one

    cmp #2
    beq .phase_two

    pla
    rts

.phase_zero:
    pla
    ora #$41
    rts

.phase_one:
    pla
    ora #$c0
    rts

.phase_two:
    pla
    ora #$80
    rts
enemy_build_event_queue:
    ldx #1
    ldy #0
enemy_build_event_queue_loop:
    cpx enemy_count
    bcs enemy_build_event_queue_end

    lda enemy_position_events,x
    sta enemy_event_queue,y
    iny

    jsr enemy_prepare_position_ptr
    sta enemy_event_queue,y
    iny

; store horizontal motion in the upper nibble

    lda enemy_horizontal,x
    and #$f0
    sta enemy_event_queue,y
    iny

; store boundary distance in the lower nibble

    lda enemy_position_events,x
    clc
    adc #10
    sec
    sbc enemy_phase,x
    sta enemy_event_queue,y
    iny

    inx
    jmp enemy_build_event_queue_loop
enemy_build_event_queue_end:
    lda player_render_index
    clc
    adc #192
    sta enemy_event_queue,y
    iny

    lda #$fc
    sta enemy_event_queue,y
    iny

    lda #$80
    sta enemy_event_queue,y

    iny

    lda #$00
    sta enemy_event_queue,y

    rts

enemy_boundary_delta_table:
    dc.b 6,6,5,4,3,2,1,0
