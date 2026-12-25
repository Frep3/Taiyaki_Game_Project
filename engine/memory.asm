; ========================================
; shared scratch RAM ($94-$A3)
; ========================================

; VBLANK/visible: P1 graphics buffer.
; Overscan: available for temporary work after rendering; no persistent state.
; Buffer must be rebuilt before the next visible area.

engine_scratch      = $94
engine_scratch_size = 16
