// autotest.asm — alleen met -define AUTOTEST: een "speler" die zelf de joystick bedient.
// Is er een vijand in beeld: vizier erheen en vuur vasthouden. Een doelwit dichtbij: vizier erop en vuren.
// Anders: om de 128 beelden een stuk lopen, naar de opdracht (A, B, een doelwit) of naar het volgende punt waar
// vijanden vandaan komen.
// een doelwit beschieten als de leider er in x en y binnen 7 tekens van staat (verder weg: eerst erheen,
// naar een plek eronder; door het oerwoud heen schieten raakt alleen bomen)
.const AUTO_NEAR = 28

autoJoy:
        lda #0
        sta joy
        lda autoIgn                 // even geen vijanden: na lang vuren zonder treffer (achter een hek, ...)
        beq !+
        dec autoIgn
        jmp !nx2+
!:      ldx #MAX_EN - 1
!:      lda enState, x
        cmp #1
        bne !nx+
        lda enVis, x
        beq !nx+
        jmp !aim+
!nx:    dex
        bpl !-
!nx2:   jsr autoGoal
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
!tap:   cmp #100
        bne !+
        jsr autoStuck
!:      lda #$10                    // kort vuur: lopen
        sta joy
!done:  rts
!steer: lda autoStk                 // vastgelopen (krat, hek, ...): eerst een stap opzij, dan weer naar het doel
        beq !go+
        lda leadX
        cmp autoGX
        bcc !lt+
        adc #11                     // doel ligt links (of recht boven/onder): 12 naar rechts
        bcc !+
        lda #255
        bne !+
!lt:    sbc #11                     // doel rechts: 12 naar links (C=0: -12)
        bcs !+
        lda #0
!:      sta autoA
        lda autoDir
        and #1
        bne !dn+
        lda leadY
        sec
        sbc #24
        bcs !+
        lda #0
!:      sta autoB
        jmp steerTo
!dn:    lda leadY
        clc
        adc #24
        cmp #188
        bcc !+
        lda #188
!:      sta autoB
        jmp steerTo
!go:    jsr autoGoal                // eerst de opdracht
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
!aim:   lda killed              // ~5 s vuren zonder treffer: ~4 s de vijanden negeren en doorlopen
        cmp autoKill
        beq !+
        sta autoKill
        lda #0
        sta autoAimT
!:      inc autoAimT
        bne !+
        lda #200
        sta autoIgn
!:      lda enX, x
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

// bij het begin van een stap: staat de leider nog op dezelfde plek als bij de vorige stap, en ver van het vizier,
// dan is hij vastgelopen: de volgende ronde een stap opzij (om en om naar het zuiden en het noorden)
autoStuck:
        lda autoStk
        beq !+
        dec autoStk                 // dit is de stap opzij zelf: niet opnieuw beoordelen
        jmp !mv+
!:      lda leadX
        cmp autoLX
        bne !mv+
        lda leadY
        cmp autoLY
        bne !mv+
        lda leadX
        sec
        sbc curX
        bcs !+
        eor #$ff
        adc #1
!:      cmp #8
        bcs !stk+
        lda leadY
        sec
        sbc curY
        bcs !+
        eor #$ff
        adc #1
!:      cmp #8
        bcc !mv+
!stk:   lda #1
        sta autoStk
        inc autoDir
        lda curX                    // waar hij heen wilde: de stap opzij gaat er ook horizontaal vandaan
        sta autoGX
!mv:    lda leadX
        sta autoLX
        lda leadY
        sta autoLY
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
        jsr allDown                 // missie 11-16: eerst alle vijanden, dan de opdracht
        bcs !+
        clc
        rts
!:      ldx mission
        lda objType, x
        cmp #OBJ_BEVRIJD
        beq !ab+
        cmp #OBJ_VLAG
        beq !ab+
        cmp #OBJ_HOUD
        bne !nh+
        jmp !a+
!nh:    cmp #OBJ_VERNIETIG
        bne !nv+
        jmp !tgt+
!nv:    cmp #OBJ_VEROVER
        bne !no+
        lda objStage
        beq !no+
        jmp !a+
!no:    clc
        rts
!ab:    lda objStage
        bne !back+
        lda autoViaX, x             // heen: eerst recht voor de doorgang, dan erdoor naar het noorden
        beq !a+
        lda autoViaS, x
        sec
        sbc #10
        cmp leadY
        bcs !a+                     // al voorbij de doorgang
        lda autoViaX, x
        sta autoA
        sec
        sbc leadX
        bcs !+
        eor #$ff
        adc #1
!:      cmp #6
        bcs !opzij+
        lda autoViaS, x
        sec
        sbc #24
        sta autoB
        sec
        rts
!back:  lda autoViaX, x             // terug over een brug? eerst opzij naar de brug, dan eroverheen naar het zuiden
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
!f:     stx autoTi                  // welk doelwit (voor tgtHp)
        lda #44                     // missie 1-10: binnen 11 tekens, vanaf missie 11 binnen 7
        ldx mission
        cpx #10
        bcc !+
        lda #AUTO_NEAR
!:      sta autoLim
        lda tgtX0, y                // midden van het doelwit
        clc
        adc tgtX1, y
        ror
        sta autoA
        lda tgtY0, y
        clc
        adc tgtY1, y
        ror
        sta autoB
        lda autoForce               // lang niets geraakt: eerst naar de plek eronder
        beq !+
        dec autoForce
        jmp !far+
!:      lda leadX
        sec
        sbc autoA
        bcs !+
        eor #$ff
        adc #1
!:      cmp autoLim
        bcs !far+
        lda leadY
        sec
        sbc autoB
        bcs !+
        eor #$ff
        adc #1
!:      cmp autoLim
        bcs !far+
        ldx autoTi                  // raakt het vuur? ~5 s geen treffer: 4 s naar de plek eronder lopen
        lda tgtHp, x
        cmp autoHpL
        beq !same+
        sta autoHpL
        lda #0
        sta autoNoHit
        beq !ok+
!same:  lda tgtSnipe, y             // sluipschutters: pas als er nog 1-2 nesten over zijn (eronder lopen is gevaarlijk)
        beq !+
        lda tgtLeft
        cmp #3
        bcs !ok+
!:      inc autoNoHit
        bne !ok+
        lda #200
        sta autoForce
!ok:    inc autoMode
        sec
        rts
!far:   ldx mission                 // erheen: eerst door een doorgang (hek), dan naar een plek eronder
        jsr autoVia
        bcc !+
        rts
!:      lda autoB
        clc
        adc #20
        sta autoB
        sec
        rts

// x = missie. Staat de leider ten zuiden van de doorgang (autoViaX/S): C=1 en autoA/B = eerst opzij ervoor, dan
// erdoor naar het noorden. Anders C=0.
autoVia:
        lda autoViaX, x
        beq !no+
        lda autoViaS, x
        sec
        sbc #10
        cmp leadY
        bcs !no+                    // al voorbij de doorgang
        lda autoViaX, x
        sta autoA
        sec
        sbc leadX
        bcs !+
        eor #$ff
        adc #1
!:      cmp #6
        bcs !side+
        lda autoViaS, x
        sec
        sbc #24
        sta autoB
        sec
        rts
!side:  lda leadY
        sta autoB
        sec
        rts
!no:    clc
        rts

// Per missie een doorgang voor de heen- en terugweg (BEVRIJD/VLAG): x van het midden en een y net ten zuiden ervan
// (eenheden, 4 per teken). 0 = recht naar B. Zie tools/maps.py:
//   missie 4: het hek om het kamp, opening x 30..33 op rij 19 -> x 32*4, y (19+2)*4
//   missie 5: m.bridge(46, 22, 31) -> x 47*4+2, y (31+3)*4
//   missie 9: de poort in het hek om de radarpost, x 31..34 op rij 14 -> x 32*4+2, y (14+2)*4 (doelwitten)
//   missie 13: de poort van het fort, x 29..35 op rij 13 -> x 32*4, y (13+2)*4
//   missie 15: de cel, opening op (21, 20) -> x 21*4+2, y (20+2)*4
autoViaX: .byte 0, 0, 0, 128, 190, 0, 0, 0, 130, 0, 0, 0, 128, 0, 86, 0, 0
autoViaS: .byte 0, 0, 0, 84, 136, 0, 0, 0, 64, 0, 0, 0, 60, 0, 88, 0, 0
.errorif autoViaS - autoViaX != MISSION_COUNT, "autoViaX: een getal per missie"

autoT:  .byte 0
autoIgn: .byte 0
autoKill: .byte 0
autoAimT: .byte 0
autoStk: .byte 0
autoDir: .byte 0
autoLX: .byte 0
autoLY: .byte 0
autoGX: .byte 0
autoMode: .byte 0
autoN:  .byte 0
autoWp: .byte 0
autoA:  .byte 0
autoB:  .byte 0
autoLim: .byte 0
autoTi: .byte 0
autoHpL: .byte 0
autoNoHit: .byte 0
autoForce: .byte 0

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
