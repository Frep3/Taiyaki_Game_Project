; Convert five packed map bytes at assembly time.
; room_format: 0 = collision bitmap; 1-3 = left PF0/PF1/PF2;
;              4-6 = right PF0/PF1/PF2.
; Input is MSB-first; output follows the TIA register bit order.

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
                        dc.b (({3}&$08)<<1)|(({3}&$04)<<3)|(({3}&$02)<<5)|(({3}&$01)<<7)
                    else
                        if room_format = 5
                            dc.b {4}
                        else
                            dc.b (({5}&$80)>>7)|(({5}&$40)>>5)|(({5}&$20)>>3)|(({5}&$10)>>1)|(({5}&$08)<<1)|(({5}&$04)<<3)|(({5}&$02)<<5)|(({5}&$01)<<7)
                        endif
                    endif
                endif
            endif
        endif
    endif
    endm
