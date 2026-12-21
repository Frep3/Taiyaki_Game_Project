; TIATracker music player
; Copyright 2016 Andre "Kylearan" Wichmann
; Website: https://bitbucket.org/kylearan/tiatracker
; Email: andre.wichmann@gmx.de
;
; Licensed under the Apache License, Version 2.0 (the "License");
; you may not use this file except in compliance with the License.
; You may obtain a copy of the License at
;
;   http://www.apache.org/licenses/LICENSE-2.0
;
; Unless required by applicable law or agreed to in writing, software
; distributed under the License is distributed on an "AS IS" BASIS,
; WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
; See the License for the specific language governing permissions and
; limitations under the License.

; Song author: dweg0
; Song name: Home

; @com.wudsn.ide.asm.hardware=ATARI2600

; =====================================================================
; TIATracker Player
; =====================================================================
action_tt_PlayerStart:

; PLANNED PLAYER VARIANTS:
; - RAM, speed, player ROM: c0/c1 patterns have same length
; - RAM: Pack 2 values (out of cur_pat_index, cur_note_index, envelope_index)
;       into one and use lsr/asl to unpack them, allowing only ranges of
;       16/16 or 32/8 for them, depending on number of patterns, max
;       pattern size and max ADSR size
; - ROM: Check if action_tt_SequenceTable can hold ptrs directly without indexing
;       action_tt_PatternPtrLo/Hi. Can be smaller if not many patterns get repeated
;       (saves table and decode routine)
; - Speed: Inline action_tt_CalcInsIndex
; - Speed: Store ptr to current note in RAM instead of reconstructing it?
;       Might also save the need for cur_note_index


; ---------------------------------------------------------------------
; Helper macro: Retrieves current note. May advance pattern if needed.
; Becomes a subroutine if ACTION_TT_USE_OVERLAY is used.
; ---------------------------------------------------------------------
    MAC ACTION_TT_FETCH_CURRENT_NOTE
        ; construct ptr to pattern
.constructPatPtr:
        ldy action_tt_cur_pat_index_c0,x       ; get current pattern (index into action_tt_SequenceTable)
        lda action_tt_SequenceTable,y
    IF ACTION_TT_USE_GOTO = 1
        bpl .noPatternGoto
        and #%01111111                  ; mask out goto bit to get pattern number
        sta action_tt_cur_pat_index_c0,x       ; store goto'ed pattern index
        bpl .constructPatPtr            ; unconditional
.noPatternGoto:
    ENDIF
        tay
        lda action_tt_PatternPtrLo,y
        sta action_tt_ptr
        lda action_tt_PatternPtrHi,y
        sta action_tt_ptr+1
        ; get new note
    IF ACTION_TT_USE_OVERLAY = 0
        ldy action_tt_cur_note_index_c0,x
    ELSE
        ; If the V flag is set and if the new note is an instrument,
        ; it means it got pre-fetched by an overlay percussion, it has
        ; to remain in sustain.
        clv
        ; check if note had been pre-fetched by overlay perc already
        lda action_tt_cur_note_index_c0,x
        bpl .notPrefetched
        ; If so, remove flag
        and #%01111111
        sta action_tt_cur_note_index_c0,x
        ; Set V flag for later
        bit action_tt_Bit6Set
.notPrefetched:
        tay
    ENDIF
        lda (action_tt_ptr),y
        ; pre-process new note
        ; 7..5: instrument (1..7), 4..0 (0..31): frequency
        ; 0/0: End of pattern
        bne .noEndOfPattern
        ; End of pattern: Advance to next pattern
        sta action_tt_cur_note_index_c0,x      ; a is 0
        inc action_tt_cur_pat_index_c0,x
        bne .constructPatPtr            ; unconditional
.noEndOfPattern:
    ENDM


; ---------------------------------------------------------------------
; Music player entry. Call once per frame.
; ---------------------------------------------------------------------
action_tt_Player SUBROUTINE
        ; ==================== Sequencer ====================
        ; Decrease speed timer
        dec action_tt_timer
        bpl .noNewNote

        ; Timer ran out: Do sequencer
        ; Advance to next note
        ldx #1                          ; 2 channels
.advanceLoop:
    IF ACTION_TT_USE_OVERLAY = 1
        jsr action_tt_FetchNote
    ELSE
        ACTION_TT_FETCH_CURRENT_NOTE
    ENDIF
        ; Parse new note from pattern
        cmp #ACTION_TT_INS_PAUSE
    IF ACTION_TT_USE_SLIDE = 0
        bcc .finishedNewNote
        bne .newNote
    ELSE
        beq .pause
        bcs .newNote

        ; --- slide/hold ---
        ; Adjust frequency and hold note in sustain.
        ; composer/tracker has to make sure that no unwanted
        ; under/overflow happens.
        ; Note: f = f + (8-(16-x)) = x + f - 8
        adc action_tt_cur_ins_c0,x             ; carry is clear after cmp
        sec
        sbc #8
        sta action_tt_cur_ins_c0,x
        bcs .finishedNewNote            ; unconditional, since legally no underflow can happen (ins>0 or HOLD for ins=0)
    ENDIF

        ; --- pause ---
.pause:
        ; Get release index for current instrument. Since a pause can
        ; only follow an instrument, we don't need to handle percussion
        ; or commands.
        lda action_tt_cur_ins_c0,x
        jsr action_tt_CalcInsIndex
        lda action_tt_InsReleaseIndexes-1,y    ; -1 b/c instruments start at #1
        ; Put it into release. Skip junk byte so index no longer indicates
        ; sustain phase.
        clc
        adc #1
        bcc .storeADIndex               ; unconditional

; ---------------------------------------------------------------------
; Helper subroutine to minimize ROM footprint. Will be inlined if
; ACTION_TT_USE_OVERLAY is not used.
; Interleaved here so player can be inlined.
; ---------------------------------------------------------------------
    IF ACTION_TT_USE_OVERLAY = 1
action_tt_FetchNote:
        ACTION_TT_FETCH_CURRENT_NOTE
        rts
    ENDIF


        ; --- start instrument or percussion ---
.newNote:
        sta action_tt_cur_ins_c0,x             ; set new instrument
        ; Instrument or percussion?
        cmp #ACTION_TT_FREQ_MASK+1
        bcs .startInstrument

        ; --- start percussion ---
        ; Get index of envelope
        tay
        ; -ACTION_TT_FIRST_PERC because percussion start with ACTION_TT_FIRST_PERC
        lda action_tt_PercIndexes-ACTION_TT_FIRST_PERC,y
        bne .storeADIndex               ; unconditional, since index values are >0

        ; --- start instrument ---
.startInstrument:
    IF ACTION_TT_USE_OVERLAY = 1
        ; If V flag is set, this note had been pre-fetched. That means
        ; it should remain in sustain.
        bvs .finishedNewNote
    ENDIF
        ; Put note into attack/decay
        jsr action_tt_CalcInsIndex
        lda action_tt_InsADIndexes-1,y         ; -1 because instruments start at #1
.storeADIndex:
        sta action_tt_envelope_index_c0,x

        ; --- Finished parsing new note ---
.finishedNewNote:
        ; increase note index into pattern
        inc action_tt_cur_note_index_c0,x
        ; loop over channels
.sequencerNextChannel:
        dex
        bpl .advanceLoop

        ; Reset timer value
    IF ACTION_TT_GLOBAL_SPEED = 0
        ; Get timer value for current pattern in channel 0
        ldx action_tt_cur_pat_index_c0         ; get current pattern (index into action_tt_SequenceTable)
        ldy action_tt_SequenceTable,x          ; Current pattern index now in y
      IF ACTION_TT_USE_FUNKTEMPO = 0
        lda action_tt_PatternSpeeds,y
        sta action_tt_timer
      ELSE
        ; Test for odd/even frame
        lda action_tt_cur_note_index_c0
        lsr
        lda action_tt_PatternSpeeds,y          ; does not affect carry flag
        bcc .evenFrame
        and #$0f                        ; does not affect carry flag
        bcs .storeFunkTempo
.evenFrame:
        lsr
        lsr
        lsr
        lsr
.storeFunkTempo:
        sta action_tt_timer
      ENDIF   ; ACTION_TT_USE_FUNKTEMPO = 0

    ELSE
        ; Global tempo
        ldx #ACTION_TT_SPEED-1
      IF ACTION_TT_USE_FUNKTEMPO = 1
        lda action_tt_cur_note_index_c0
        lsr
        bcc .noOddFrame
        ldx #ACTION_TT_ODD_SPEED-1
.noOddFrame:
      ENDIF   ; ACTION_TT_USE_FUNKTEMPO = 1
        stx action_tt_timer
    ENDIF   ; ACTION_TT_GLOBAL_SPEED = 0

        ; No new note to process
.noNewNote:

        ; ==================== Update registers ====================
        ldx #1                          ; 2 channels
.updateLoop:
        ; Percussion or melodic instrument?
        lda action_tt_cur_ins_c0,x
    IF ACTION_TT_STARTS_WITH_NOTES = 0
        ; This branch can be removed if track starts with a note in each channel
        beq .afterAudioUpdate
    ENDIF
        cmp #ACTION_TT_FREQ_MASK+1
        bcs .instrument                 ; Melodic instrument

        ; --- Percussion: Get envelope index ---
        ldy action_tt_envelope_index_c0,x
        ; Set AUDC and AUDV value from envelope
        lda action_tt_PercCtrlVolTable-1,y     ; -1 because values are stored +1
        beq .endOfPercussion            ; 0 means end of percussion data
        inc action_tt_envelope_index_c0,x      ; if end not reached: advance index
.endOfPercussion:
        jsr music_write_volume
        lsr
        lsr
        lsr
        lsr
        sta AUDC0,x
        ; Set AUDF
        lda action_tt_PercFreqTable-1,y        ; -1 because values are stored +1
        ; Bit 7 (overlay) might be set, but is unused in AUDF
        sta AUDF0,x
    IF ACTION_TT_USE_OVERLAY = 1
        bpl .afterAudioUpdate
        ; Overlay percussion: Fetch next note out of order
        jsr action_tt_FetchNote
        ; Only do something if it's a melodic instrument
        cmp #ACTION_TT_FREQ_MASK+1
        bcc .afterAudioUpdate
        ; Instrument: Put into sustain
        sta action_tt_cur_ins_c0,x             ; set new instrument
        jsr action_tt_CalcInsIndex
        lda action_tt_InsSustainIndexes-1,y    ; -1 because instruments start at #1
        sta action_tt_envelope_index_c0,x
        ; Set prefetch flag. asl-sec-ror is smaller than lda-ora #128-sta
        asl action_tt_cur_note_index_c0,x
        sec
        ror action_tt_cur_note_index_c0,x
        bmi .afterAudioUpdate           ; unconditional
    ELSE
        jmp .afterAudioUpdate
    ENDIF


; ---------------------------------------------------------------------
; Helper subroutine to minimize ROM footprint.
; Interleaved here so player routine can be inlined.
; ---------------------------------------------------------------------
action_tt_CalcInsIndex:
        ; move upper 3 bits to lower 3
        lsr
        lsr
        lsr
        lsr
        lsr
        tay
action_tt_Bit6Set:     ; This opcode has bit #6 set, for use with bit instruction
        rts


.instrument:
        ; --- Melodic instrument ---
        ; Compute index into ADSR indexes and master Ctrl tables
        jsr action_tt_CalcInsIndex
        ; Set AUDC with master value for this instrument, while we are at it
        lda action_tt_InsCtrlTable-1,y ; -1 because instruments start with #1
        sta AUDC0,x
        ; advance ADSR counter and compare to end of Sustain
        lda action_tt_envelope_index_c0,x
        cmp action_tt_InsReleaseIndexes-1,y    ; -1 because instruments start with #1
        bne .noEndOfSustain
        ; End of sustain: Go back to start of sustain
        lda action_tt_InsSustainIndexes-1,y    ; -1 because instruments start with #1
.noEndOfSustain:
        tay
        ; Set volume from envelope
        lda action_tt_InsFreqVolTable,y
        beq .endOfEnvelope              ; 0 means end of release has been reached:
        iny                             ; advance index otherwise
.endOfEnvelope:
        sty action_tt_envelope_index_c0,x
        jsr music_write_volume
        ; Now adjust frequency with ADSR value from envelope
        lsr
        lsr
        lsr
        lsr
        clc
        adc action_tt_cur_ins_c0,x
        sec
        sbc #8
        sta AUDF0,x

.afterAudioUpdate:
        ; loop over channels
        dex
        bpl .updateLoop

        echo "Music player size: ", *-action_tt_PlayerStart
