;====================================
; TIA WRITE REGISTERS
;====================================

; vertical sync and blank

vsync   = $00
vblank  = $01
wsync   = $02

; color

colup0  = $06
colup1  = $07
colupf  = $08
colubk  = $09

; playfield

pf0     = $0d
pf1     = $0e
pf2     = $0f

ctrlpf  = $0a

; player size
nusiz0  = $04
nusiz1  = $05

; player mirror
refp0   = $0b

; vertical delay
vdelp0  = $25
vdelp1  = $26

; player position reset strobes

resp0   = $10
resp1   = $11
resm0   = $12
resm1   = $13
resbl   = $14

; player graphics

grp0    = $1b
grp1    = $1c
enam0   = $1d
enam1   = $1e
enabl   = $1f

; Horizontal motion (P0, P1, M0, M1, ball)
; The high nibble selects motion; HMOVE applies it to all five objects.
; Neutral is $00 for conventional HMOVE, $80 for the Late HMOVE kernel.

hmp0    = $20
hmp1    = $21
hmm0    = $22
hmm1    = $23
hmbl    = $24
resmp0  = $28
hmove   = $2a
hmclr   = $2b
