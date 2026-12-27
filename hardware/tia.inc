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

; player graphics

grp0    = $1b
grp1    = $1c

; horizontal motion

hmp0    = $20
hmp1    = $21
hmm0    = $22
hmm1    = $23
hmbl    = $24
hmove   = $2a
hmclr   = $2b
