// autotest.asm — alleen met -define AUTOTEST: een "speler" die zelf de joystick bedient.
// Is er een vijand in beeld: vizier erheen en vuur vasthouden. Een doelwit dichtbij: vizier erop en vuren.
// Anders: om de 128 beelden een stuk lopen, naar de opdracht (A, B, een doelwit) of naar het volgende punt waar
// vijanden vandaan komen.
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
        jsr autoGoal
        bcc !cyc+
        lda autoMode
        beq !cyc+
        jsr steerTo                 // doelwit dichtbij: vizier erop en vuur vasthouden
        lda joy
        ora #$10
        sta joy
        rts
!cyc:   inc autoT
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
!steer: jsr autoGoal                // eerst de opdracht
        bcc !+
        jmp steerTo
!:      ldy mission                 // de punten waar vijanden vandaan komen, om de beurt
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

// C=1: autoA/autoB = waar de speler heen moet; autoMode 1 = daar staat een doelwit binnen schootsafstand
autoGoal:
        lda #0
        sta autoMode
        ldx mission
        lda objType, x
        cmp #OBJ_BEVRIJD
        beq !ab+
        cmp #OBJ_VLAG
        beq !ab+
        cmp #OBJ_HOUD
        beq !a+
        cmp #OBJ_VERNIETIG
        beq !tgt+
        cmp #OBJ_VEROVER
        bne !no+
        lda objStage
        bne !a+
!no:    clc
        rts
!ab:    lda objStage
        beq !a+
        lda autoViaX, x             // terug over een brug? eerst opzij naar de brug, dan eroverheen naar het zuiden
        beq !b+
        lda leadY
        cmp autoViaS, x
        bcs !b+                     // al ten zuiden van de brug
        lda autoViaX, x
        sta autoA
        sec
        sbc leadX
        bcs !+
        eor #$ff
        adc #1
!:      cmp #6
        bcs !opzij+
        lda autoViaS, x             // recht boven de brug: oversteken (vizier iets voorbij de grens, anders blijft
        clc                         // de leider er net voor staan)
        adc #8
        sta autoB
        sec
        rts
!opzij: lda leadY                   // eerst horizontaal naar de brug
        sta autoB
        sec
        rts
!b:     lda objBX, x
        sta autoA
        lda objBY, x
        sta autoB
        sec
        rts
!a:     lda objAX, x
        sta autoA
        lda objAY, x
        sta autoB
        sec
        rts
!tgt:   lda tgtCount, x
        sta autoN
        ldy tgtBase, x
        ldx #0
!t:     lda tgtHp, x
        bne !f+
        iny
        inx
        cpx autoN
        bne !t-
        clc
        rts
!f:     lda tgtX0, y                // midden van het doelwit
        clc
        adc tgtX1, y
        ror
        sta autoA
        lda tgtY0, y
        clc
        adc tgtY1, y
        ror
        sta autoB
        lda leadX
        sec
        sbc autoA
        bcs !+
        eor #$ff
        adc #1
!:      cmp #44
        bcs !far+
        lda leadY
        sec
        sbc autoB
        bcs !+
        eor #$ff
        adc #1
!:      cmp #44
        bcs !far+
        inc autoMode
        sec
        rts
!far:   lda autoB                   // erheen: naar een plek eronder (vrij schootsveld)
        clc
        adc #20
        sta autoB
        sec
        rts

// Per missie een brug voor de terugweg (BEVRIJD/VLAG): x van het midden en een y net ten zuiden ervan (eenheden,
// 4 per teken). 0 = recht naar B. Missie 5: m.bridge(46, 22, 31) in tools/maps.py -> x 47*4+2, y (31+3)*4.
autoViaX: .byte 0, 0, 0, 0, 190, 0, 0, 0
autoViaS: .byte 0, 0, 0, 0, 136, 0, 0, 0
.errorif autoViaS - autoViaX != MISSION_COUNT, "autoViaX: een getal per missie"

autoT:  .byte 0
autoMode: .byte 0
autoN:  .byte 0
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
