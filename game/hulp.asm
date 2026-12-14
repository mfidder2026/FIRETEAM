// hulp.asm — wachten, joystick, tekst op het scherm, geluidjes, spelverloop.
// Staat achter de data (zie main.asm), zodat de code onder $2000 blijft en de sprites op $2000 passen.

// ---------------------------------------------------------------- hulproutines
waitFrame:
        lda frame
!:      cmp frame
        beq !-
        rts

random:                             // A = toevalsgetal (8-bit LFSR)
        lda rnd
        asl
        bcc !+
        eor #$1d
!:      sta rnd
        rts

readJoy:
#if AUTOTEST
        jmp autoJoy
#else
        lda $dc00
        eor #$ff
        and #$1f
        sta joy
        rts
#endif

spacePressed:                       // Z=0 als de spatiebalk is ingedrukt
        lda #$7f
        sta $dc00
        lda $dc01
        ldx #$ff
        stx $dc00
        eor #$ff
        and #$10
        rts

// wacht tot vuur/spatie los is, dan ingedrukt, dan weer los (tijdens het wachten: titel-animatie via callHook)
waitFire:
#if AUTOTEST
#if LANGWACHT
        lda #0                      // 4 x 256 beelden: tijd voor een schermafdruk
        sta waitCount
        lda #4
        sta waitCount + 1
#else
        lda #50
        sta waitCount
        lda #1
        sta waitCount + 1
#endif
!:      jsr waitFrame
        jsr callHook
        dec waitCount
        bne !-
        dec waitCount + 1
        bne !-
        rts
#else
!:      jsr waitFrame
        jsr callHook
        jsr readJoy
        lda joy
        and #$10
        bne !-
        jsr spacePressed
        bne !-
!:      jsr waitFrame
        jsr callHook
        jsr readJoy
        lda joy
        and #$10
        bne !+
        jsr spacePressed
        beq !-
!:      jsr waitFrame
        jsr callHook
        jsr readJoy
        lda joy
        and #$10
        bne !-
        jsr spacePressed
        bne !-
        rts
#endif

// geen jmp (indirect): die leest het hoge byte verkeerd als de pointer op $xxFF staat (gebeurd: crash)
callHook:
        jmp noHook                  // het adres wordt ingevuld via callHook+1/+2
noHook: rts

clearScreen:                        // scherm leeg (spatie), kleur in A
        ldx #0
!:      sta COLRAM, x
        sta COLRAM + $100, x
        sta COLRAM + $200, x
        sta COLRAM + $2e8, x
        inx
        bne !-
        lda #32
!:      sta SCREEN, x
        sta SCREEN + $100, x
        sta SCREEN + $200, x
        sta SCREEN + $2e8, x
        inx
        bne !-
        rts

// ptr -> lijst van TXT-records, afgesloten met $ff
printList:
        ldy #0
        lda (ptr), y
        cmp #$ff
        beq !done+
        jsr printRec
        jmp printList
!done:  rts

// ptr -> één record; daarna wijst ptr naar het volgende
printRec:
        ldy #0
        lda (ptr), y            // rij
        bmi printBigRec
        tax
        iny
        lda (ptr), y            // kolom
        clc
        adc rowLo, x
        sta ptr2
        lda rowHi, x
        adc #0
        sta ptr2 + 1
        iny
        lda (ptr), y            // kleur
        sta t0
        lda ptr
        clc
        adc #3
        sta ptr
        bcc !+
        inc ptr + 1
!:      jsr printText
        rts

printBigRec:                        // rij + $80, kolom, kleur boven, kleur onder, tekst, 0
        and #$7f
        tax
        iny
        lda (ptr), y
        tay
        jsr setPos
        ldy #2
        lda (ptr), y
        sta t0
        iny
        lda (ptr), y
        sta t1
        lda ptr
        clc
        adc #4
        sta ptr
        bcc printBigText
        inc ptr + 1
// ptr -> tekst (0 aan het eind), ptr2 = plek: hoge letters over twee rijen, kleuren t0 (boven) en t1 (onder)
printBigText:
        lda ptr2
        sta cptr
        lda ptr2 + 1
        clc
        adc #[[COLRAM - SCREEN] >> 8]
        sta cptr + 1
        ldy #0
!:      lda (ptr), y
        beq !end+
        tax
        lda bigTop, x
        sta (ptr2), y
        lda t0
        sta (cptr), y
        tya
        pha
        clc
        adc #40
        tay
        lda bigBot, x
        sta (ptr2), y
        lda t1
        sta (cptr), y
        pla
        tay
        iny
        bne !-
!end:   iny
        tya
        clc
        adc ptr
        sta ptr
        bcc !+
        inc ptr + 1
!:      rts

// ptr -> tekst (0 aan het eind), ptr2 = schermadres, t0 = kleur; daarna wijst ptr voorbij de 0
printText:
        lda ptr2
        sta cptr
        lda ptr2 + 1
        clc
        adc #[[COLRAM - SCREEN] >> 8]
        sta cptr + 1
        ldy #0
!:      lda (ptr), y
        beq !end+
        sta (ptr2), y
        lda t0
        sta (cptr), y
        iny
        bne !-
!end:   iny
        tya
        clc
        adc ptr
        sta ptr
        bcc !+
        inc ptr + 1
!:      rts

// ptr2 = schermadres: zet A (0-99) als twee cijfers neer, kleur t0
print2:
        ldx #0
!:      cmp #10
        bcc !+
        sbc #10
        inx
        bne !-
!:      pha
        txa
        clc
        adc #48
        ldy #0
        sta (ptr2), y
        pla
        clc
        adc #48
        iny
        sta (ptr2), y
        lda ptr2
        sta cptr
        lda ptr2 + 1
        clc
        adc #[[COLRAM - SCREEN] >> 8]
        sta cptr + 1
        lda t0
        sta (cptr), y
        dey
        sta (cptr), y
        rts

// ptr2 = schermadres: naam nummer A (6 tekens), kleur t0
printName:
        asl
        sta t1
        asl
        adc t1                  // A*6
        tax
        lda ptr2
        sta cptr
        lda ptr2 + 1
        clc
        adc #[[COLRAM - SCREEN] >> 8]
        sta cptr + 1
        ldy #0
!:      lda names, x
        sta (ptr2), y
        lda t0
        sta (cptr), y
        inx
        iny
        cpy #6
        bne !-
        rts

// X = rij, Y = kolom -> ptr2
setPos:
        tya
        clc
        adc rowLo, x
        sta ptr2
        lda rowHi, x
        adc #0
        sta ptr2 + 1
        rts

// ---------------------------------------------------------------- geluid (stem 3)
sfxInit:
        ldx #$18
        lda #0
!:      sta $d400, x
        dex
        bpl !-
        lda #$0f
        sta $d418
        rts

// A = 0 schot team, 1 schot vijand (ook: treffer op een doelwit), 2 iemand valt, 3 ontploffing
sfxPlay:
        tax
        lda musicOn
        bne !done+
        lda #0
        sta $d412
        sta $d40e
        sta sfxSweep
        lda sfxFreq, x
        ldy #$81                    // ruis
        cpx #2
        bcs !+
        bit laserOn                 // Mars: een schot is een laser, een zaagtand die omlaag zwiept
        bpl !+
        ldy #$21
        sty sfxSweep
        lda #$38
!:      sta sfxF
        sta $d40f
        lda sfxAD, x
        sta $d413
        lda #$00
        sta $d414
        sty $d412
        lda #20
        sta sfxTimer
!done:  rts

sfxUpdate:
        lda sfxSweep
        beq !+
        lda sfxF
        sec
        sbc #2
        sta sfxF
        sta $d40f
!:      lda sfxTimer
        beq !+
        dec sfxTimer
        bne !+
        lda #$80
        sta $d412
!:      rts

sfxFreq: .byte $22, $12, $06, $02         // 3: ontploffing (een doelwit)
sfxAD:   .byte $08, $09, $0b, $0c
sfxTimer: .byte 0
sfxF:     .byte 0
sfxSweep: .byte 0

// ---------------------------------------------------------------- spelverloop
newGame:
        lda #START_MISSION          // 0; testen: KickAss-optie :start=5 begint bij missie 6
        sta mission
        lda #30
        sta recruits
        lda #0
        sta nextName
        ldx #2
!:      lda #0
        sta sqAlive, x
        sta sqKills, x
        dex
        bpl !-
        rts

// vul het team aan tot 3 uit de rekruten; C=1 als er niemand meer is
prepareSquad:
        ldx #0
!:      lda sqAlive, x
        bne !next+
        lda recruits
        beq !next+
        dec recruits
        lda nextName
        sta sqName, x
        inc nextName
        lda nextName                // na 30 namen weer vooraan (er komen rekruten bij)
        cmp #30
        bne !wrap+
        lda #0
        sta nextName
!wrap:
        lda #0
        sta sqKills, x
        lda #1
        sta sqAlive, x
!next:  inx
        cpx #3
        bne !-
        lda sqAlive
        ora sqAlive + 1
        ora sqAlive + 2
        bne !+
        sec
        rts
!:      clc
        rts

