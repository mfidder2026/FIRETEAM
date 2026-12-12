// schermen.asm — titel, briefing, uitslag, overwinning en game over.
// Staat in het geheugen achter de data (zie main.asm): zo blijft er onder $2800 plaats voor sprites.
// Alle menu's gebruiken de menutekenset (MENU_CHARSET): eigen letters, logo, hoge letters, kader en iconen.

// ---------------------------------------------------------------- menustand
menuMode:                           // hires tekst op zwart, menutekenset, geen sprites, geen scroll
        jsr menuVars
        lda #toD018(SCREEN, MENU_CHARSET)
        sta $d018
        lda #0
        sta $d015
        sta $d021
        sta $d017
        sta $d01d
        sta $d010
        lda #$08
        sta $d016
        lda #<noHook
        sta callHook + 1
        lda #>noHook
        sta callHook + 2
        lda #0
        jsr clearScreen
        rts

// IRQ-waarden voor een gewoon tekstscherm: boven en onder de wissel hetzelfde
menuVars:
        lda #0
        sta sprReady
        sta fieldBg
        sta hudBg
        lda #$1b
        sta d011Pre
        sta d011Field
        sta d011PreBand             // geen zwarte strook
        sta d011FieldBand
        lda #$08
        sta d016Field
        sta hudD016
        rts

// X = rij -> ptr2 = schermrij, cptr = kleurrij (X blijft)
rowPtr:
        lda rowLo, x
        sta ptr2
        sta cptr
        lda rowHi, x
        sta ptr2 + 1
        clc
        adc #[[COLRAM - SCREEN] >> 8]
        sta cptr + 1
        rts

// ptr2 = plek: A = teken, X keer (0 mag), kleur t0
fillChars:
        sta t2
        lda ptr2
        sta cptr
        lda ptr2 + 1
        clc
        adc #[[COLRAM - SCREEN] >> 8]
        sta cptr + 1
        txa
        tay
        beq !done+
        dey
!:      lda t2
        sta (ptr2), y
        lda t0
        sta (cptr), y
        dey
        bpl !-
!done:  rts

// kader om het hele scherm met scheidingslijnen op rij 3 en 20, kleur A (bewaard in frameCol)
menuFrame:
        jsr drawBorder
        ldx #3
        jsr drawDivider
        ldx #20
        jsr drawDivider
        lda #<menuHook              // de onderste regel ("DRUK OP VUUR") knippert
        sta callHook + 1
        lda #>menuHook
        sta callHook + 2
        rts

// alleen de rand om het scherm, kleur A (bewaard in frameCol)
drawBorder:
        sta frameCol
        sta t0
        ldx #37
!:      lda #CH_KADER_H
        sta SCREEN + 1, x
        sta SCREEN + 24 * 40 + 1, x
        lda t0
        sta COLRAM + 1, x
        sta COLRAM + 24 * 40 + 1, x
        dex
        bpl !-
        lda #CH_KADER_LB
        sta SCREEN
        lda #CH_KADER_RB
        sta SCREEN + 39
        lda #CH_KADER_LO
        sta SCREEN + 24 * 40
        lda #CH_KADER_RO
        sta SCREEN + 24 * 40 + 39
        lda t0
        sta COLRAM
        sta COLRAM + 39
        sta COLRAM + 24 * 40
        sta COLRAM + 24 * 40 + 39
        ldx #23
!row:   jsr rowPtr
        lda #CH_KADER_V
        ldy #0
        sta (ptr2), y
        ldy #39
        sta (ptr2), y
        lda t0
        sta (cptr), y
        ldy #0
        sta (cptr), y
        dex
        bne !row-
        rts

// X = rij: scheidingslijn over de hele breedte, kleur frameCol
drawDivider:
        jsr rowPtr
        ldy #38
!:      lda #CH_KADER_H
        sta (ptr2), y
        lda frameCol
        sta (cptr), y
        dey
        bne !-
        lda #CH_KADER_TL
        sta (ptr2), y
        lda frameCol
        sta (cptr), y
        ldy #39
        lda #CH_KADER_TR
        sta (ptr2), y
        lda frameCol
        sta (cptr), y
        rts

menuHook:                           // rij 23 knippert: wit / donkergrijs
        lda frame
        and #$10
        beq !+
        lda #1
        .byte $2c                   // bit $xxxx: slaat de volgende lda over
!:      lda #11
        ldx #37
!:      sta COLRAM + 23 * 40 + 1, x
        dex
        bpl !-
        rts

// hoge letter: A = schermcode, X = rij, Y = kolom, kleuren t0 (boven) en t1 (onder)
printBigChar:
        sta bigOne
        lda #0
        sta bigOne + 1
        jsr setPos
        lda #<bigOne
        sta ptr
        lda #>bigOne
        sta ptr + 1
        jmp printBigText

// rij 21: icoon en het aantal rekruten in reserve
showReserve:
        ldx #21
        ldy #2
        jsr setPos
        lda #7
        sta t0
        lda #CH_MICON_REKRUUT
        ldx #1
        jsr fillChars
        lda #<reserveText
        sta ptr
        lda #>reserveText
        sta ptr + 1
        jsr printList
        ldx #21
        ldy #25
        jsr setPos
        lda #7
        sta t0
        lda recruits
        jmp print2

// het team: scheidingslijn op rij 11, per soldaat (rij 13, 16, 19) een sprite, naam, treffers, sterren en rang
showTeam:
        ldx #11
        jsr drawDivider
        lda #<teamHead
        sta ptr
        lda #>teamHead
        sta ptr + 1
        jsr printList
        lda #%00001110
        sta $d01c
        lda #COL_SPR_MC1
        sta $d025
        lda #COL_SPR_MENU               // op zwart: donkergrijs, anders zie je geweer en laarzen niet
        sta $d026
        lda #0
        sta t5
!sol:   lda t5                      // rij = 13 + 3 * soldaat
        asl
        adc t5
        adc #13
        sta t4
        lda t5                      // sprite: staand, of liggend als hij gevallen is
        asl
        tay
        lda #44
        sta $d002, y
        lda t4                      // y = 8 * rij + 42: voeten net boven de lijn op rij 20
        asl
        asl
        asl
        clc
        adc #42
        sta $d003, y
        ldx t5
        ldy mission                 // het uniform van deze missie
        lda palSquad, y
        sta $d028, x
        lda #[SPR_BASE + SPR_T_OMLAAG0]
        ldy sqAlive, x
        bne !+
        lda #[SPR_BASE + SPR_T_DOOD]
!:      sta $07f9, x
        ldx t4                      // naam
        ldy #6
        jsr setPos
        ldx t5
        lda #13
        ldy sqAlive, x
        bne !+
        lda #11
!:      sta t0
        lda sqName, x
        jsr printName
        ldx t4                      // treffers
        ldy #14
        jsr setPos
        lda #7
        sta t0
        ldx t5
        lda sqKills, x
        jsr print2
        ldx t5                      // een ster per 3 treffers (hooguit 5)
        lda sqKills, x
        ldy #0
!:      cmp #3
        bcc !+
        sbc #3
        iny
        cpy #5
        bne !-
!:      sty t3
        ldx t4
        ldy #17
        jsr setPos
        lda #7
        sta t0
        ldx t3
        lda #CH_MICON_STER
        jsr fillChars
        ldx t5                      // rang naar het aantal treffers, of gesneuveld
        lda sqAlive, x
        beq !dood+
        lda sqKills, x
        ldy #0
        cmp #3
        bcc !rang+
        iny
        cmp #6
        bcc !rang+
        iny
        cmp #10
        bcc !rang+
        iny
        bne !rang+
!dood:  ldy #4
!rang:  lda rankOfs, y
        sta t3
        lda rankCol, y
        sta t0
        ldx t4
        ldy #24
        jsr setPos
        lda ptr2
        sta cptr
        lda ptr2 + 1
        clc
        adc #[[COLRAM - SCREEN] >> 8]
        sta cptr + 1
        ldx t3
        ldy #0
!:      lda rankText, x
        sta (ptr2), y
        lda t0
        sta (cptr), y
        inx
        iny
        cpy #10
        bne !-
        inc t5
        lda t5
        cmp #3
        beq !+
        jmp !sol-
!:      lda #%00001110
        sta $d015
        rts

rankOfs:    .byte 0, 10, 20, 30, 40
rankCol:    .byte 3, 3, 7, 7, 2
frameCol:   .byte 0
bigOne:     .byte 0, 0

// ---------------------------------------------------------------- titel
titleScreen:
        jsr menuMode
        jsr drawLogo
        lda #2                  // rode rand (kleur < 8: het titelscherm staat in multicolor)
        jsr drawBorder
        lda #<titleText
        sta ptr
        lda #>titleText
        sta ptr + 1
        jsr printList
        // drie grote marcherende soldaten (sprites 1-3, dubbel zo breed en hoog)
        lda #%00001110
        sta $d01c
        sta $d017
        sta $d01d
        lda #COL_SPR_MC1
        sta $d025
        lda #COL_SPR_MENU               // op zwart: donkergrijs, anders zie je geweer en laarzen niet
        sta $d026
        ldx #2
!:      lda #COL_SQUAD
        sta $d028, x
        lda marchStart, x
        sta marchLo, x
        lda #0
        sta marchHi, x
        dex
        bpl !-
        lda #%00001110
        sta $d015
        lda #<titleHook
        sta callHook + 1
        lda #>titleHook
        sta callHook + 2
        jsr muziek_init
        lda #1
        sta musicOn
        jsr waitFire
        lda #0
        sta musicOn
        sta $d017
        sta $d01d
        jsr sfxInit
        rts

marchStart: .byte 96, 48, 0     // achter elkaar, 48 pixels uit elkaar
marchLo:    .fill 3, 0
marchHi:    .fill 3, 0
washTab:    .byte 2, 2, 2, 2, 7, 7, 1, 1, 1, 7, 7, 2, 2, 2, 2, 2

titleHook:                          // elke beeld: soldaten een stap, kleurgolf over de kop, VUUR knippert
        ldx #2
!s:     lda frame
        and #1
        bne !+
        inc marchLo, x
        bne !+
        inc marchHi, x
!:      lda marchHi, x          // voorbij de rechterrand (x = 344): weer van links
        beq !+
        lda marchLo, x
        cmp #88
        bcc !+
        lda #0
        sta marchLo, x
        sta marchHi, x
!:      txa
        asl
        tay
        lda marchLo, x
        sta $d002, y
        lda #171
        sta $d003, y
        lda frame
        and #8
        lsr
        lsr
        lsr
        clc
        adc #[SPR_BASE + SPR_T_RECHTS1]
        sta $07f9, x
        dex
        bpl !s-
        lda #0                  // negende bit van x
        sta t0
        ldx #2
!:      lda marchHi, x
        lsr
        rol t0
        dex
        bpl !-
        lda t0
        asl
        sta $d010
        lda frame               // kleurgolf over rij 1
        lsr
        sta t1
        ldx #37
!:      txa
        clc
        adc t1
        and #15
        tay
        lda washTab, y
        sta COLRAM + 40 + 1, x
        dex
        bpl !-
        lda frame               // "DRUK OP VUUR" knippert
        and #$20
        beq !+
        lda #1
!:      ldx #11
!:      sta COLRAM + 21 * 40 + 14, x
        dex
        bpl !-
        rts

drawLogo:                           // FIRETEAM als multicolor-tekens (tools/logo.py), rij 3-7
        ldx #LOGO_W - 1
!:
    .for (var r = 0; r < LOGO_H; r++) {
        lda logoMap + r * LOGO_W, x
        sta SCREEN + [3 + r] * 40 + [40 - LOGO_W] / 2, x
        lda #[8 + LOGO_FACE]    // bit 3: multicolor
        sta COLRAM + [3 + r] * 40 + [40 - LOGO_W] / 2, x
    }
        dex
        bpl !-
        lda #LOGO_MID
        sta $d022
        lda #LOGO_DEPTH
        sta $d023
        lda #$18                // multicolor-tekens boven en onder de IRQ-wissel
        sta d016Field
        sta hudD016
        sta $d016
        rts

// ---------------------------------------------------------------- briefing
briefingScreen:
        jsr menuMode
        lda #12
        jsr menuFrame
        lda #<briefText
        sta ptr
        lda #>briefText
        sta ptr + 1
        jsr printList
        lda #7                  // missienummer, groot
        sta t0
        lda #8
        sta t1
        lda mission             // missienummer, groot: 1-9 of 10-16 (twee cijfers)
        cmp #9
        bcc !+
        lda #49                 // '1'
        ldx #1
        ldy #BRIEF_DIGIT_COL
        jsr printBigChar
        lda mission             // tweede cijfer: missie 10-16 is mission 9-15
        clc
        adc #48 - 9             // '0' + (mission - 9)
        ldy #BRIEF_DIGIT_COL + 1
        bne !pr+
!:      clc
        adc #49                 // schermcode van '1'
        ldy #BRIEF_DIGIT_COL
!pr:    ldx #1
        jsr printBigChar
        ldx mission             // naam, groot
        lda nameLo, x
        sta ptr
        lda nameHi, x
        sta ptr + 1
        ldx #4
        ldy #2
        jsr setPos
        lda #1
        sta t0
        lda #15
        sta t1
        jsr printBigText
        ldx mission             // drie regels opdracht
        lda briefLo, x
        sta ptr
        lda briefHi, x
        sta ptr + 1
        lda #7
        sta t5
!:      ldx t5
        ldy #2
        jsr setPos
        lda #15
        sta t0
        jsr printText
        inc t5
        lda t5
        cmp #10
        bne !-
        jsr showTeam
        jsr showReserve
        jsr waitFire
        rts

// ---------------------------------------------------------------- uitslag, overwinning, game over
resultScreen:
        jsr menuMode
        lda missionWon
        beq !lost+
        lda #5
        jsr menuFrame
        jsr showWonLine             // de regel van deze missie (doel.asm)
        lda #<wonText
        sta ptr
        lda #>wonText
        sta ptr + 1
        jmp !print+
!lost:  lda #2
        jsr menuFrame
        lda #<lostText
        sta ptr
        lda #>lostText
        sta ptr + 1
!print: jsr printList
        jsr showTeam
        jsr showReserve
        jsr waitFire
        rts

victoryScreen:
        jsr menuMode
        lda #7
        jsr menuFrame
        lda #<victoryText
        sta ptr
        lda #>victoryText
        sta ptr + 1
        jsr printList
        jsr showTeam
        jsr waitFire
        rts

gameOverScreen:
        jsr menuMode
        lda #2
        jsr menuFrame
        lda #<overText
        sta ptr
        lda #>overText
        sta ptr + 1
        jsr printList
        jsr waitFire
        rts
