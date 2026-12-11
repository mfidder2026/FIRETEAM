// autotest.asm — alleen met -define AUTOTEST: een "speler" die zelf de joystick bedient.
// Is er een vijand in beeld: vizier erheen en vuur vasthouden. Anders: om de 128 beelden een stuk lopen, richting het
// volgende punt waar vijanden vandaan komen.
autoJoy:
        lda #0
        sta joy
        ldx #MAX_EN - 1
!:      lda enState, x
        cmp #1
        bne !nx+
        lda enVis, x
        bne !aim+
!nx:    dex
        bpl !-
        inc autoT
        lda autoT
        and #$7f
        cmp #100
        bcc !steer+
        cmp #103
        bcc !tap+
        bne !done+
        inc autoWp                  // precies 103: volgend punt
        rts
!tap:   lda #$10                    // kort vuur: lopen
        sta joy
!done:  rts
!steer: ldy mission                 // de punten waar vijanden vandaan komen, om de beurt
        lda autoWp
!:      cmp spawnCount, y
        bcc !+
        sbc spawnCount, y
        jmp !-
!:      clc
        adc spawnBase, y
        tax
        lda spawnX, x
        sta autoA
        lda spawnY, x
        sta autoB
        jmp steerTo
!aim:   lda enX, x
        sta autoA
        lda enY, x
        sec
        sbc #4
        sta autoB
        jsr steerTo
        lda joy
        ora #$10
        sta joy
        rts

// zet de joystickbits die het vizier naar (autoA, autoB) brengen
steerTo:
        lda curX
        cmp autoA
        beq !+
        bcs !l+
        lda #$08
        ora joy
        sta joy
        jmp !+
!l:     lda #$04
        ora joy
        sta joy
!:      lda curY
        cmp autoB
        beq !done+
        bcs !up+
        clc
        adc #1
        cmp autoB
        beq !done+
        lda #$02
        ora joy
        sta joy
        rts
!up:    sec
        sbc #1
        cmp autoB
        beq !done+
        lda #$01
        ora joy
        sta joy
!done:  rts

autoT:  .byte 0
autoWp: .byte 0
autoA:  .byte 0
autoB:  .byte 0

// BRK-val: zet het adres van de BRK (PC-2) en de stapelwijzer linksboven op het scherm, en stop
brkTrap:
        tsx
        stx autoA
        lda $0106, x                // PC hoog
        jsr hexOut
        ldx autoA
        lda $0105, x                // PC laag
        jsr hexOut
        lda #32
        jsr chOut
        lda autoA
        jsr hexOut
        lda #32
        jsr chOut
        lda mission
        jsr hexOut
        lda #2
        sta $d020
        jmp *
hexOut: pha
        lsr
        lsr
        lsr
        lsr
        jsr nibOut
        pla
        and #15
nibOut: cmp #10
        bcc !+
        sbc #9                      // A-F = schermcode 1-6
        jmp chOut
!:      adc #48
chOut:  ldy hexPos
        sta SCREEN, y
        lda #1
        sta COLRAM, y
        inc hexPos
        rts
hexPos: .byte 0
