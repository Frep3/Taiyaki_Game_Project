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
; TIATracker melodic and percussion instruments, patterns and sequencer
; data.
; =====================================================================
action_tt_TrackDataStart:

; =====================================================================
; Melodic instrument definitions (up to 7). action_tt_envelope_index_c0/1 hold
; the index values into these tables for the current instruments played
; in channel 0 and 1.
; 
; Each instrument is defined by:
; - action_tt_InsCtrlTable: the AUDC value
; - action_tt_InsADIndexes: the index of the start of the ADSR envelope as
;       defined in action_tt_InsFreqVolTable
; - action_tt_InsSustainIndexes: the index of the start of the Sustain phase
;       of the envelope
; - action_tt_InsReleaseIndexes: the index of the start of the Release phase
; - action_tt_InsFreqVolTable: The AUDF frequency and AUDV volume values of
;       the envelope
; =====================================================================

; Instrument master CTRL values
action_tt_InsCtrlTable:
        dc.b $04, $0c, $01


; Instrument Attack/Decay start indexes into ADSR tables.
action_tt_InsADIndexes:
        dc.b $00, $00, $0d


; Instrument Sustain start indexes into ADSR tables
action_tt_InsSustainIndexes:
        dc.b $09, $09, $10


; Instrument Release start indexes into ADSR tables
; Caution: Values are stored with an implicit -1 modifier! To get the
; real index, add 1.
action_tt_InsReleaseIndexes:
        dc.b $0a, $0a, $11


; AUDVx and AUDFx ADSR envelope values.
; Each byte encodes the frequency and volume:
; - Bits 7..4: Freqency modifier for the current note ([-8..7]),
;       8 means no change. Bit 7 is the sign bit.
; - Bits 3..0: Volume
; Between sustain and release is one byte that is not used and
; can be any value.
; The end of the release phase is encoded by a 0.
action_tt_InsFreqVolTable:
; 0+1: ---
        dc.b $86, $86, $86, $86, $86, $86, $86, $86
        dc.b $86, $86, $00, $86, $00
; 2: bas1
        dc.b $86, $86, $86, $84, $00, $84, $00



; =====================================================================
; Percussion instrument definitions (up to 15)
;
; Each percussion instrument is defined by:
; - action_tt_PercIndexes: The index of the first percussion frame as defined
;       in action_tt_PercFreqTable and action_tt_PercCtrlVolTable
; - action_tt_PercFreqTable: The AUDF frequency value
; - action_tt_PercCtrlVolTable: The AUDV volume and AUDC values
; =====================================================================

; Indexes into percussion definitions signifying the first frame for
; each percussion in action_tt_PercFreqTable.
; Caution: Values are stored with an implicit +1 modifier! To get the
; real index, subtract 1.
action_tt_PercIndexes:
        dc.b $01


; The AUDF frequency values for the percussion instruments.
; If the second to last value is negative (>=128), it means it's an
; "overlay" percussion, i.e. the player fetches the next instrument note
; immediately and starts it in the sustain phase next frame. (Needs
; ACTION_TT_USE_OVERLAY)
action_tt_PercFreqTable:
; 0: kick_a
        dc.b $05, $0b, $93, $00


; The AUDCx and AUDVx volume values for the percussion instruments.
; - Bits 7..4: AUDC value
; - Bits 3..0: AUDV value
; 0 means end of percussion data.
action_tt_PercCtrlVolTable:
; 0: kick_a
        dc.b $6a, $6a, $6a, $00


        
; =====================================================================
; Track definition
; The track is defined by:
; - action_tt_PatternX (X=0, 1, ...): Pattern definitions
; - action_tt_PatternPtrLo/Hi: Pointers to the action_tt_PatternX tables, serving
;       as index values
; - action_tt_SequenceTable: The order in which the patterns should be played,
;       i.e. indexes into action_tt_PatternPtrLo/Hi. Contains the sequences
;       for all channels and sub-tracks. The variables
;       action_tt_cur_pat_index_c0/1 hold an index into action_tt_SequenceTable for
;       each channel.
;
; So action_tt_SequenceTable holds indexes into action_tt_PatternPtrLo/Hi, which
; in turn point to pattern definitions (action_tt_PatternX) in which the notes
; to play are specified.
; =====================================================================

; ---------------------------------------------------------------------
; Pattern definitions, one table per pattern. action_tt_cur_note_index_c0/1
; hold the index values into these tables for the current pattern
; played in channel 0 and 1.
;
; A pattern is a sequence of notes (one byte per note) ending with a 0.
; A note can be either:
; - Pause: Put melodic instrument into release. Must only follow a
;       melodic instrument.
; - Hold: Continue to play last note (or silence). Default "empty" note.
; - Slide (needs ACTION_TT_USE_SLIDE): Adjust frequency of last melodic note
;       by -7..+7 and keep playing it
; - Play new note with melodic instrument
; - Play new note with percussion instrument
; - End of pattern
;
; A note is defined by:
; - Bits 7..5: 1-7 means play melodic instrument 1-7 with a new note
;       and frequency in bits 4..0. If bits 7..5 are 0, bits 4..0 are
;       defined as:
;       - 0: End of pattern
;       - [1..15]: Slide -7..+7 (needs ACTION_TT_USE_SLIDE)
;       - 8: Hold
;       - 16: Pause
;       - [17..31]: Play percussion instrument 1..15
;
; The tracker must ensure that a pause only follows a melodic
; instrument or a hold/slide.
; ---------------------------------------------------------------------
ACTION_TT_FREQ_MASK    = %00011111
ACTION_TT_INS_HOLD     = 8
ACTION_TT_INS_PAUSE    = 16
ACTION_TT_FIRST_PERC   = 17

; New pattern
action_tt_pattern0:
        dc.b $51, $08, $4e, $08, $4b, $08, $4e, $08
        dc.b $51, $08, $4e, $08, $4b, $4e, $51, $08
        dc.b $51, $08, $4c, $08, $4a, $08, $4c, $08
        dc.b $51, $08, $4c, $08, $4a, $4c, $51, $08
        dc.b $52, $08, $4f, $08, $4c, $08, $4f, $08
        dc.b $52, $08, $4f, $08, $4c, $4f, $52, $08
        dc.b $51, $08, $4e, $08, $4b, $08, $3a, $08
        dc.b $4b, $08, $4e, $08, $4f, $08, $51, $08
        dc.b $00

; New pattern
action_tt_pattern1:
        dc.b $11, $08, $6d, $08, $10, $08, $72, $08
        dc.b $11, $08, $6d, $08, $10, $08, $72, $08
        dc.b $11, $08, $6d, $08, $10, $08, $08, $08
        dc.b $11, $08, $6d, $08, $10, $08, $08, $08
        dc.b $11, $08, $6d, $08, $10, $08, $72, $08
        dc.b $11, $08, $72, $08, $10, $08, $72, $08
        dc.b $11, $08, $6d, $08, $10, $08, $72, $10
        dc.b $11, $08, $6d, $08, $10, $08, $72, $08
        dc.b $00




; Individual pattern speeds (needs ACTION_TT_GLOBAL_SPEED = 0).
; Each byte encodes the speed of one pattern in the order
; of the action_tt_PatternPtr tables below.
; If ACTION_TT_USE_FUNKTEMPO is 1, then the low nibble encodes
; the even speed and the high nibble the odd speed.
    IF ACTION_TT_GLOBAL_SPEED = 0
action_tt_PatternSpeeds:
%%PATTERNSPEEDS%%
    ENDIF


; ---------------------------------------------------------------------
; Pattern pointers look-up table.
; ---------------------------------------------------------------------
action_tt_PatternPtrLo:
        dc.b <action_tt_pattern0, <action_tt_pattern1
action_tt_PatternPtrHi:
        dc.b >action_tt_pattern0, >action_tt_pattern1        


; ---------------------------------------------------------------------
; Pattern sequence table. Each byte is an index into the
; action_tt_PatternPtrLo/Hi tables where the pointers to the pattern
; definitions can be found. When a pattern has been played completely,
; the next byte from this table is used to get the address of the next
; pattern to play. action_tt_cur_pat_index_c0/1 hold the current index values
; into this table for channels 0 and 1.
; If ACTION_TT_USE_GOTO is used, a value >=128 denotes a goto to the pattern
; number encoded in bits 6..0 (i.e. value AND %01111111).
; ---------------------------------------------------------------------
action_tt_SequenceTable:
        ; ---------- Channel 0 ----------
        dc.b $00, $80

        
        ; ---------- Channel 1 ----------
        dc.b $01, $82


        echo "Track size: ", *-action_tt_TrackDataStart
