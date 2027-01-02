    processor 6502

PLAYER_WIDTH  = 8
PLAYER_HEIGHT = 8
ENEMY_WIDTH   = 8
ENEMY_HEIGHT  = 8

; Isolated test RAM

player_x             = $80
player_x_hi          = $81
player_y             = $82
player_y_hi          = $83

enemy_x              = $84
enemy_y              = $86

projectile_x         = $88
projectile_y         = $8A
projectile_direction = $8C
projectile_lifetime  = $8D

test_case            = $8E

; ========================================
; Test assertion macros
; ========================================

    mac expect_byte

        lda {1}
        cmp #{2}
        beq *+5
        jmp test_fail
    endm

    mac expect_set
        bcs *+5
        jmp test_fail
    endm

    mac expect_clear
        bcc *+5
        jmp test_fail
    endm

    mac set_player
        lda #<{1}
        sta player_x

        lda #>{1}
        sta player_x_hi

        lda #<{2}
        sta player_y

        lda #>{2}
        sta player_y_hi
    endm

    org $F000

test_reset:

    sei
    cld
    ldx #$FF
    txs

; Load actual room bitmap

    lda #<room_00_data
    ldx #>room_00_data
    jsr room_collision_set_bitmap

    lda #<test_geometry
    ldx #>test_geometry
    jsr room_query_set_geometry

; ========================================
; Case 1: spawn and right movement
; ========================================

    lda #1
    sta test_case

    jsr projectile_init

    expect_byte projectile_lifetime,0

    jsr projectile_update
    expect_clear

    set_player 40,80

    lda #PROJECTILE_RIGHT
    jsr projectile_spawn
    expect_set

    expect_byte projectile_x,48
    expect_byte projectile_y,76
    expect_byte projectile_x+1,0
    expect_byte projectile_y+1,0
    expect_byte projectile_lifetime,60

; Reject second projectile

    lda #PROJECTILE_LEFT
    jsr projectile_spawn
    expect_clear

    expect_byte projectile_direction,1

; Move right

    jsr projectile_update
    expect_set

    expect_byte projectile_x,49
    expect_byte projectile_lifetime,59

; ========================================
; Case 2: enemy collision
; ========================================

    lda #2
    sta test_case

    lda #0
    sta enemy_x+1
    sta enemy_y+1

; Horizontal miss

    lda #41
    sta enemy_x

    lda #80
    sta enemy_y

    jsr projectile_enemy_contact
    expect_clear

    expect_byte projectile_lifetime,59

; Vertical miss

    lda #49
    sta enemy_x

    lda #84
    sta enemy_y

    jsr projectile_enemy_contact
    expect_clear

; Successful hit at hitbox corner

    lda #42
    sta enemy_x

    lda #83
    sta enemy_y

    jsr projectile_enemy_contact
    expect_set

    expect_byte projectile_lifetime,0

; Inactive projectile cannot hit

    jsr projectile_enemy_contact
    expect_clear

; ========================================
; Case 3: left movement and expiration
; ========================================

    lda #3
    sta test_case

    set_player 40,80

    lda #PROJECTILE_LEFT
    jsr projectile_spawn
    expect_set

    expect_byte projectile_x,39

    jsr projectile_update
    expect_set

    expect_byte projectile_x,38

; Test last two lifetime updates

    lda #2
    sta projectile_lifetime

    jsr projectile_update
    expect_set

    expect_byte projectile_x, 37
    expect_byte projectile_lifetime,1

    jsr projectile_update
    expect_clear

    expect_byte projectile_x,36
    expect_byte projectile_lifetime,0

; Inactive projectile must not move

    jsr projectile_update
    expect_clear

    expect_byte projectile_x,36

; ========================================
; Case 4: wall collision
; ========================================

    lda #4
    sta test_case

; Reject spawn inside left wall

    set_player 4,80

    lda #PROJECTILE_LEFT
    jsr projectile_spawn
    expect_clear

    expect_byte projectile_lifetime,0

; Spawn next to left wall

    set_player 5,80

    lda #PROJECTILE_LEFT
    jsr projectile_spawn
    expect_set

    expect_byte projectile_x,4

; Projectile hits wall at X = 3

    jsr projectile_update
    expect_clear

    expect_byte projectile_lifetime,0
    expect_byte projectile_x,4

; Reject spawn outside room

    set_player 152,80

    lda #PROJECTILE_RIGHT
    jsr projectile_spawn
    expect_clear

; ========================================
; Case 5: 16-bit movement
; ========================================

    lda #5
    sta test_case

    lda #<wide_bitmap
    ldx #>wide_bitmap
    jsr room_collision_set_bitmap

    lda #<wide_geometry
    ldx #>wide_geometry
    jsr room_query_set_geometry

; Test 255 -> 256

    set_player 247,12

    lda #PROJECTILE_RIGHT
    jsr projectile_spawn
    expect_set

    expect_byte projectile_x,255

    jsr projectile_update
    expect_set

    expect_byte projectile_x,0
    expect_byte projectile_x+1,1

    jsr projectile_despawn

; Test 256 -> 255

    set_player 257,12

    lda #PROJECTILE_LEFT
    jsr projectile_spawn
    expect_set

    jsr projectile_update
    expect_set

    expect_byte projectile_x,255
    expect_byte projectile_x+1,0

    jsr projectile_despawn

; ========================================
; Test result
; ========================================

test_pass:

    lda #$A5
    jmp test_pass

test_fail:

    ldx test_case
    lda #$FF
    jmp test_fail

; Direct ROM read for isolated 4K test

room_read_byte:

    lda (room_collision_ptr),y
    rts

; Actual room geometry

test_geometry:

    dc.w 160,192
    dc.b 5,8

wide_geometry:

    dc.w 320,16
    dc.b 10,8

wide_bitmap:

    ds 20,$00

; Actual game implementations

    include "entities/projectile.asm"
    include "engine/room_collision.asm"
    include "rooms/room_00.asm"

; Reset vectors

    org $FFFC
    dc.w test_reset
    dc.w test_reset
