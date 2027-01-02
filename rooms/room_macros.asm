; Convert five packed map bytes at assembly time.
;
; room_format:
; 0 = collision bitmap
; 1 = left PF0
; 2 = left PF1
; 3 = shared PF2
; 4 = right PF0
; 5 = right PF1
; 6 = right PF2 (unused in reflected kernel)
;
; CTRLPF reflection must be enabled.

    mac room_row
    if room_format = 0
        dc.b {1},{2},{3},{4},{5}
    else
        if room_format = 1
            dc.b (({1}&$80)>>3)|(({1}&$40)>>1)|(({1}&$20)<<1)|(({1}&$10)<<3)
        else
            if room_format = 2
                dc.b (({1}&$0F)<<4)|(({2}&$F0)>>4)
            else
                if room_format = 3
                    dc.b (({2}&$08)>>3)|(({2}&$04)>>1)|(({2}&$02)<<1)|(({2}&$01)<<3)|(({3}&$80)>>3)|(({3}&$40)>>1)|(({3}&$20)<<1)|(({3}&$10)<<3)
                else
                    if room_format = 4
                        dc.b ({5}&$0F)<<4
                    else
                        if room_format = 5
                            dc.b (({4}&$08)>>3)|(({4}&$04)>>1)|(({4}&$02)<<1)|(({4}&$01)<<3)|(({5}&$80)>>3)|(({5}&$40)>>1)|(({5}&$20)<<1)|(({5}&$10)<<3)
                        else
                            dc.b (({3}&$0F)<<4)|(({4}&$F0)>>4)
                        endif
                    endif
                endif
            endif
        endif
    endif
    endm
