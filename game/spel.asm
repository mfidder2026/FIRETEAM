// spel.asm — de missie: scrollende kaart, statusbalk bovenin, vizier, team, vijanden, kogels
//
// Wereldcoördinaten in eenheden van 2 pixels: x 0-255, y 0-191. Een teken is 4 eenheden; de kaart is 64 x 48 tekens
// en staat uitgepakt in MAPBUF. Een soldaat staat op het midden van zijn voeten.
// De camera (camX, camY) is in pixels: de wereldpixel die linksboven in het speelveld staat. Wereldpixel (px, py)
// staat op schermpositie x = px - camX + 31, beeldlijn y = py - camY + 74.
// Scherm: rij 0-1 statusbalk (hires, zwart), rij 2-24 het veld (multicolor, 38 kolommen, fijn gescrold).
// Elk beeld: na de IRQ op regel 252 eerst de camera toepassen (bij een nieuwe tekenpositie het hele veld opnieuw
// tekenen, sneller dan de straal), dan pas de spellogica; de sprites gaan via schaduwregisters mee in de IRQ.

.const MAPBUF   = $c000
.const MAX_EN   = 4             // vijanden tegelijk (sprites 4-7)
.const MAX_B    = 8             // kogels: 0-3 team, 4-7 vijand; kogel k gebruikt teken CH_KOGEL0 + k
.const TRAIL    = 64            // ringbuffer met het pad van de leider (macht van 2)
.const GAP      = 8             // afstand tussen twee soldaten in de ringbuffer
.const TAP      = 10            // vuur korter dan dit (beelden) = lopen; langer = schieten
.const CAM_MAXX = 208
.const CAM_MAXY = 207
.const SPR_MINY = 74            // sprites die hoger beginnen: niet tonen (statusbalk; geen sprite-DMA op regel 66-67 en 73-74)
.const SPR_MAXY = 250
.const SOL_DX   = 19            // sprite-x = 2*x - camX + SOL_DX: voeten midden onder in de sprite (pixel 12, rij 18)
.const SOL_DY   = 56
.const CUR_DX   = 20            // vizier: midden op pixel (11, 10)
.const CUR_DY   = 64

.label t6  = $0e
.label t7  = $0f
.label v0  = $16                // 16-bit rekenwerk
.label v1  = $17
.label w0  = $18
.const MAX_ANIM = 16                // geanimeerde tekens per missie (gfx.py ANIMS)
.label w1  = $19

// ---------------------------------------------------------------- missie
// uit: A = 1 geslaagd, 0 mislukt
playMission:
        jsr missionSetup
!loop:  jsr waitFrame
#if AUTOTEST
        lda frame
        sta dbgFrame
#endif
        jsr applyCamera             // eerst: het hertekenen moet de straal voorblijven
        jsr bulletChars
        jsr animWater
        jsr animTiles
        jsr readInput
        jsr updateCursor
        jsr updateFire
        jsr moveLeader
        jsr placeSquad
        jsr squadShoot
        jsr spawnEnemies
        jsr updateEnemies
        jsr grenUpdate
        jsr sniperShoot
        jsr moveBullets
        jsr moveCamera
        jsr buildSprites
        jsr updateHud
#if AUTOTEST
        lda frame                   // meting: liep de lus over een beeld heen?
        cmp dbgFrame
        beq !+
        inc dbgOver
        bne !+
        inc dbgOver + 1
!:      inc dbgLoops
        bne !+
        inc dbgLoops + 1
!:
#endif
        jsr checkEnd
        beq !loop-
        lda #0
        sta sprReady
        sta $d015
        jsr sfxInit
        lda result
        rts

missionSetup:
        jsr waitFrame
        lda #0
        sta $d015
        sta sprReady
        jsr clearScreen             // A = 0: zwart, leeg
        ldx mission
        lda mapLo, x
        sta ptr
        lda mapHi, x
        sta ptr + 1
        jsr loadMission             // kaart en tekenbank, ook uit het RAM onder ROM (hoog.asm)
        jsr grenInit
        ldx mission                 // kleuren van het terrein: per missie (de woestijn is geel)
        lda palMc1, x
        sta $d022
        lda palMc2, x
        sta $d023
        ldx mission                 // kleur-RAM van het veld (rij 2-24): multicolor, de vierde kleur van de missie
        lda palCram, x
        ora #8
        sta fieldCram
        ldx #229
!:      sta COLRAM + 80, x
        sta COLRAM + 80 + 230, x
        sta COLRAM + 80 + 460, x
        sta COLRAM + 80 + 690, x
        dex
        cpx #$ff
        bne !-
        ldx mission
        lda enemyTotal, x
        sta toSpawn
        lda enemyFire, x
        sta fireBase
        lda startX, x
        sta leadX
        sta targetX
        sta curX
        lda startY, x
        sta leadY
        sta targetY
        sec
        sbc #24
        sta curY
        ldx #TRAIL - 1              // het hele pad op de startplaats
!:      lda leadX
        sta trailX, x
        lda leadY
        sta trailY, x
        dex
        bpl !-
        lda #0
        sta head
        sta moving
        sta stuck
        sta walkHold
        sta fireHeld
        sta retHeld
        sta shooting
        sta curHold
        sta killed
        sta endTimer
        sta result
        sta shooter
        sta redrawPending
        jsr objSetup                // de opdracht (doel.asm)
        lda #50
        sta spawnTimer
        lda #1
        sta shootTimer
        ldx #2                      // wie doet er mee?
!:      lda sqAlive, x
        sta sqInMis, x
        lda #1
        sta sqDir, x                // omhoog: het team kijkt het veld in
        lda #0
        sta sqDeadT, x
        sta sqShootT, x
        dex
        bpl !-
        ldx #MAX_EN - 1
        lda #0
!:      sta enState, x
        sta enVis, x
        sta enShootT, x
        dex
        bpl !-
        ldx #MAX_B - 1
!:      sta bLife, x
        sta bDrawn, x
        dex
        bpl !-
        // sprites: 0 vizier (hires, wit), 1-3 team, 4-7 vijanden (multicolor)
        lda #%11111110
        sta $d01c
        lda #0
        sta $d017
        sta $d01d
        sta $d01b
        ldx mission                 // kleding per missie (sneeuw: wit-grijze camouflage; Mars: ruimtepak)
        lda #COL_SPR_MC1            // huid
        cpx #MISSIE_LASER
        bne !+
        lda #14                     // Mars: het gezicht wordt een lichtblauw vizier
!:      sta $d025
        lda palSprK, x
        sta $d026
        lda palEnemy, x
        sta enemyCol
        lda palSquad, x
        ldx #2
!:      sta $d028, x
        dex
        bpl !-
        lda #1
        sta $d027
        ldx #3
        lda enemyCol
!:      sta $d02b, x
        dex
        bpl !-
        // camera meteen op zijn plek, en het veld tekenen
        jsr placeSquad
        ldx #0
        jsr camTarget
        sta nextX
        ldx #1
        jsr camTarget
        sta nextY
        jsr patchRedraw
        lda #1
        sta redrawPending
        jsr hudSetup
        jsr waitFrame
        lda #toD018(SCREEN, CHARSET) // de speltekenset (de menu's hebben een eigen)
        sta $d018
        jsr applyCamera             // tekent het veld en zet de fijne scroll klaar voor de IRQ
        ldx mission                 // nu pas de kleuren en de multicolor-modus van het veld
        lda palBg, x
        sta fieldBg
        lda #0
        sta hudBg
        lda #$08                    // statusbalk in hires: alle 16 kleuren
        sta hudD016
        jsr buildSprites
        rts

// ptr -> ingepakte kaart (LZ, maps.py): byte c < $80: c+1 letterlijke tekens volgen; c >= $80: kopieer
// ((c >> 4) & 7) + 3 tekens van MAPBUF + ((c & 15) << 8 | volgende byte). Uitpakken naar MAPBUF; daarna wordt
// elk GRAS0 (merkteken van een tint) een grasvariant.
unpackMap:
        lda #<MAPBUF
        sta ptr2
        lda #>MAPBUF
        sta ptr2 + 1
!next:  jsr getByte
        bmi !match+
        tax
        inx                         // X = aantal letterlijke tekens
!lit:   jsr getByte
        jsr putByte
        dex
        bne !lit-
        beq !chk+                   // altijd
!match: pha
        and #$0f
        ora #>MAPBUF
        sta cptr + 1
        jsr getByte
        sta cptr
        pla
        lsr
        lsr
        lsr
        lsr
        and #7
        clc
        adc #3
        tax                         // X = lengte (3-10)
!cp:    ldy #0
        lda (cptr), y
        jsr putByte
        inc cptr
        bne !+
        inc cptr + 1
!:      dex
        bne !cp-
!chk:   lda ptr2 + 1
        cmp #>[MAPBUF + MAP_W * MAP_H]
        bne !next-
        lda #>MAPBUF                // gras: merkteken (gewoon, donker, licht) -> een variant van die tint
        sta ptr2 + 1
        lda #$5a
        sta grassRnd
        ldy #0                      // ptr2 laag is hier 0
!g:     lda (ptr2), y
        sec
        sbc #CH_GRAS0
        cmp #3
        bcs !skip+
        asl
        asl
        asl
        asl
        sta t2                      // tint * 16
        lda grassRnd                // dezelfde LFSR als maps.py: de voorbeeldplaatjes kloppen
        asl
        bcc !+
        eor #$1d
!:      sta grassRnd
        and #15
        ora t2
        tax
        lda grassTab, x
        sta (ptr2), y
!skip:  iny
        bne !g-
        inc ptr2 + 1
        lda ptr2 + 1
        cmp #>[MAPBUF + MAP_W * MAP_H]
        bne !g-
        rts
getByte:                            // A = volgende byte van de kaart (ptr), N volgens bit 7
        ldy #0
        lda (ptr), y
        inc ptr
        bne !+
        inc ptr + 1
!:      cmp #0
        rts
putByte:                            // A -> MAPBUF (ptr2++)
        ldy #0
        sta (ptr2), y
        inc ptr2
        bne !+
        inc ptr2 + 1
!:      rts

// ---------------------------------------------------------------- camera en scrollen
// nextX/nextY -> camX/camY. Fijne scroll klaarzetten voor de IRQ op regel 66; bij een nieuwe tekenpositie
// het veld opnieuw tekenen (direct na de IRQ op regel 252: het tekenen is klaar voor de straal er is).
applyCamera:
        lda nextX
        sta camX
        lda nextY
        sta camY
        lda camX                    // xscroll = 7 - (camX and 7)
        and #7
        eor #7
        ora #$10                    // multicolor, 38 kolommen
        sta d016Field
        lda camY                    // yscroll = (2 - (camY and 7)) and 7: rij 2 begint op lijn 67 + 7 - (camY and 7)
        and #7
        sta t0
        lda #2
        sec
        sbc t0
        and #7
        sta t0
        ora #$18
        sta d011Field
        ora #$40                    // tot regel 74 met ECM: de zwarte strook (zie irqTop)
        sta d011FieldBand
        lda t0                      // yscroll 2 mag pas op regel 67 (66 and 7 = 2: anders een slechte lijn op 66)
        cmp #2
        bne !+
        lda #7
!:      ora #$18
        sta d011Pre
        ora #$40
        sta d011PreBand
        lda #0
        sta redrawn
        lda redrawPending
        beq !done+
        lda #0
        sta redrawPending
        jsr redraw
#if AUTOTEST
        lda $d011                   // meting: op welke lijn was het tekenen klaar? (alleen in het nieuwe beeld)
        bmi !+
        lda $d012
        cmp #200
        bcs !+
        cmp dbgRdMax
        bcc !+
        sta dbgRdMax
!:      lda camY                    // en welke fijne y-scroll is gezien
        and #7
        tax
        inc dbgFine, x
#endif
        lda #1
        sta redrawn
!done:  rts

// het hele veld: 23 rijen x 39 kolommen uit MAPBUF. Per kolom, in drie groepen rijen: de bovenste groep is klaar
// voor de straal bij rij 2 is, de volgende voor hij bij rij 9 is, enzovoort. De bronadressen vult patchRedraw in.
redraw:
        ldx #38
rdLoop1:
        .for (var r = 0; r < 7; r++) {
                lda MAPBUF, x
                sta SCREEN + [2 + r] * 40, x
        }
        dex
        bpl rdLoop1
        ldx #38
rdLoop2:
        .for (var r = 7; r < 14; r++) {
                lda MAPBUF, x
                sta SCREEN + [2 + r] * 40, x
        }
        dex
        bpl rdLoop2
        ldx #38
rdLoop3:
        .for (var r = 14; r < 23; r++) {
                lda MAPBUF, x
                sta SCREEN + [2 + r] * 40, x
        }
        dex
        bpl rdLoop3
        rts

.function rdOp(r) {             // adres van het bronadres (operand van lda) voor veldrij r
        .if (r < 7) .return rdLoop1 + 1 + 6 * r
        .if (r < 14) .return rdLoop2 + 1 + 6 * [r - 7]
        .return rdLoop3 + 1 + 6 * [r - 14]
}

// bronadressen voor redraw: MAPBUF + (nextY / 8 + r) * 64 + nextX / 8
patchRedraw:
        lda nextY
        lsr
        lsr
        lsr
        sta t0                      // kaartrij
        and #3                      // rij * 64: laag = (rij and 3) << 6, hoog = rij >> 2
        lsr
        ror
        ror
        sta t1
        lda nextX
        lsr
        lsr
        lsr
        ora t1
        sta t1
        lda t0
        lsr
        lsr
        ora #>MAPBUF
        sta t2
        .for (var r = 0; r < 23; r++) {
                lda t1
                sta rdOp(r)
                clc
                adc #64
                sta t1
                lda t2
                sta rdOp(r) + 1
                adc #0
                sta t2
        }
        rts

// nieuwe camera: naar het midden tussen leider en vizier, hoogstens 2 pixels per beeld
moveCamera:
        ldx #0
        jsr camTarget
        sta t0
        lda camX
        jsr camStep
        sta nextX
        ldx #1
        jsr camTarget
        sta t0
        lda camY
        jsr camStep
        sta nextY
        lda nextX                   // nieuwe tekenpositie? dan volgend beeld opnieuw tekenen
        eor camX
        and #$f8
        bne !patch+
        lda nextY
        eor camY
        and #$f8
        bne !patch+
        rts
!patch: jsr patchRedraw
        lda #1
        sta redrawPending
        rts

// X = 0 horizontaal, 1 verticaal -> A = gewenste camera: leider + vizier - midden van het veld, zo dat de leider
// niet te dicht bij de rand staat, en binnen de kaart
camTarget:
        lda leadX, x
        clc
        adc curX, x
        sta v0
        lda #0
        adc #0
        sta v1
        lda v0
        sec
        sbc camMid, x
        sta v0
        lda v1
        sbc #0
        sta v1
        lda leadX, x                // ondergrens: 2 * leider - camLo
        asl
        sta w0
        lda #0
        rol
        sta w1
        lda w0
        sec
        sbc camLoL, x
        sta w0
        lda w1
        sbc camLoH, x
        sta w1
        lda v0                      // v < w (met teken)? dan v = w
        cmp w0
        lda v1
        sbc w1
        bvc !+
        eor #$80
!:      bpl !+
        lda w0
        sta v0
        lda w1
        sta v1
!:      lda leadX, x                // bovengrens: 2 * leider - camHi
        asl
        sta w0
        lda #0
        rol
        sta w1
        lda w0
        sec
        sbc camHi, x
        sta w0
        lda w1
        sbc #0
        sta w1
        lda w0                      // w < v? dan v = w
        cmp v0
        lda w1
        sbc v1
        bvc !+
        eor #$80
!:      bpl !+
        lda w0
        sta v0
        lda w1
        sta v1
!:      lda v1                      // binnen de kaart
        bmi !zero+
        bne !max+
        lda v0
        cmp camMax, x
        bcc !ok+
!max:   lda camMax, x
!ok:    rts
!zero:  lda #0
        rts

// A = camera, t0 = doel -> A = één of twee pixels dichter bij het doel
camStep:
        sta t2
        lda t0
        sec
        sbc t2
        beq !same+
        bcc !down+
        ldx #1
        cmp #12
        bcc !+
        inx
!:      txa
        clc
        adc t2
        rts
!down:  eor #$ff
        adc #1                      // C = 0: A = t2 - t0
        ldx #1
        cmp #12
        bcc !+
        inx
!:      stx t3
        lda t2
        sec
        sbc t3
        rts
!same:  lda t2
        rts

// ---------------------------------------------------------------- statusbalk (rij 0-1, hires op zwart)
hudSetup:
        ldx #79
!:      lda #32
        sta SCREEN, x
        lda #1
        sta COLRAM, x
        dex
        bpl !-
        lda #<hudText
        sta ptr
        lda #>hudText
        sta ptr + 1
        jsr printList
        lda #CH_ICON_DOELWIT        // iconen voor vijanden, rekruten en missie
        sta SCREEN + 40
        lda #CH_ICON_REKRUUT
        sta SCREEN + 40 + 14
        lda #CH_ICON_VLAG
        sta SCREEN + 40 + HUD_FLAG_COL
        lda #10
        sta COLRAM + 40
        lda #7
        sta COLRAM + 40 + 14
        sta COLRAM + 40 + HUD_FLAG_COL
        lda #1
        sta hudDirty
        jmp hudLabel                // DOELEN of HOUD VOL in plaats van VIJANDEN (doel.asm)

updateHud:
        lda hudDirty
        bne !+
        rts
!:      lda #0
        sta hudDirty
        ldx #0
!s:     stx hudI
        lda sqInMis, x
        beq !n+
        ldy hudCol, x               // helm: groen = leeft, rood = gevallen
        lda #CH_ICON_HELM
        sta SCREEN - 1, y
        lda #5
        ldy sqAlive, x
        bne !+
        lda #2
!:      ldy hudCol, x
        sta COLRAM - 1, y
        lda #13                     // naam: lichtgroen, of donkergrijs als hij gevallen is
        ldy sqAlive, x
        bne !+
        lda #11
!:      sta t0
        ldy hudCol, x
        ldx #0
        jsr setPos
        ldx hudI
        lda sqName, x
        jsr printName
        ldx hudI
        lda hudCol, x
        clc
        adc #7
        tay
        ldx #0
        jsr setPos
        lda #7
        sta t0
        ldx hudI
        lda sqKills, x
        jsr print2
!n:     ldx hudI
        inx
        cpx #3
        bne !s-
        lda endTimer                // tijdens een melding staat er iets anders op rij 1
        ora msgTimer
        bne !done+
        lda #7
        sta t0
        ldx #1
        ldy #11
        jsr setPos
        jsr hudGoalNum              // vijanden, doelwitten of seconden
        jsr print2
        ldx #1
        ldy #25
        jsr setPos
        lda recruits
        jsr print2
        ldx #1
        ldy #38
        jsr setPos
        lda mission
        clc
        adc #1
        jmp hudGren                 // en de granaten (granaat.asm)
!done:  rts

// ---------------------------------------------------------------- invoer: joystick in poort 2 en toetsenbord
// joy: bit 0 op, 1 neer, 2 links, 3 rechts, 4 vuur (joystick of RETURN).  keys: bit 0 SPATIE (granaat)
// W A S D bewegen het vizier, net als de joystick.
readInput:
#if AUTOTEST
        ldx #0                      // de testspeler gooit om de 128 beelden een granaat naar zijn vizier
        lda frame
        and #$7e                    // twee beelden: de lus kan er een overslaan
        bne !+
        inx
!:      stx keys
        jmp autoJoy
#else
        lda $dc00
        eor #$ff
        and #$1f
        sta joy
        lda #%11111101              // kolom 1: W (rij 1), A (rij 2), S (rij 5)
        sta $dc00
        lda $dc01
        eor #$ff
        sta t0
        lda #%11111011              // kolom 2: D (rij 2)
        sta $dc00
        lda $dc01
        eor #$ff
        sta t1
        lda #%01111111              // kolom 7: SPATIE (rij 4)
        sta $dc00
        lda $dc01
        eor #$ff
        sta t2
        lda #%11111110              // kolom 0: RETURN (rij 1)
        sta $dc00
        lda $dc01
        eor #$ff
        sta t3
        lda #$ff
        sta $dc00
        lda t0
        and #$02
        beq !+
        lda #$01
        ora joy
        sta joy
!:      lda t0
        and #$20
        beq !+
        lda #$02
        ora joy
        sta joy
!:      lda t0
        and #$04
        beq !+
        lda #$04
        ora joy
        sta joy
!:      lda t1
        and #$04
        beq !+
        lda #$08
        ora joy
        sta joy
!:      lda t2                      // SPATIE: granaat (keys bit 0)
        and #$10
        lsr
        lsr
        lsr
        lsr
        sta keys
        lda t3                      // RETURN: net als de vuurknop (kort lopen, vast schieten)
        and #$02
        beq !+
        lda #$10
        ora joy
        sta joy
!:      rts
#endif

// ---------------------------------------------------------------- vizier en vuurknop
// het vizier ligt op de grond (wereldcoördinaten) en blijft in beeld; vasthouden = sneller
updateCursor:
        lda joy
        and #$0f
        bne !+
        sta curHold
        beq !clamp+
!:      lda curHold
        cmp #24
        bcs !+
        inc curHold
!:      ldx #1
        cmp #16
        bcc !+
        inx
!:      stx t2                      // stap: 1, na 16 beelden 2
        lda joy
        and #$04
        beq !+
        lda curX
        sec
        sbc t2
        bcs !set+
        lda #0
!set:   sta curX
!:      lda joy
        and #$08
        beq !+
        lda curX
        clc
        adc t2
        bcc !set+
        lda #255
!set:   sta curX
!:      lda joy
        and #$01
        beq !+
        lda curY
        sec
        sbc t2
        bcs !set+
        lda #0
!set:   sta curY
!:      lda joy
        and #$02
        beq !clamp+
        lda curY
        clc
        adc t2
        sta curY
!clamp: lda camX                    // x tussen (camX + 4) / 2 en (camX + 300) / 2
        clc
        adc #4
        lsr
        cmp curX
        bcc !+
        sta curX
!:      lda camX
        clc
        adc #44
        lsr
        ora #$80
        cmp curX
        bcs !+
        sta curX
!:      lda camY                    // y tussen (camY + 12) / 2 en (camY + 168) / 2
        clc
        adc #12
        ror
        cmp curY
        bcc !+
        sta curY
!:      lda camY
        clc
        adc #168
        ror
        cmp curY
        bcs !+
        sta curY
!:      rts

// joystick: vuur kort indrukken en loslaten = lopen naar het vizier, vasthouden = schieten.
// toetsenbord: RETURN = lopen, SPATIE (vasthouden) = schieten.
updateFire:
        lda #0
        sta shooting
        lda joy
        and #$10
        beq !rel+
        lda fireHeld
        cmp #255
        beq !+
        inc fireHeld
!:      lda fireHeld
        cmp #TAP
        bcc !keys+
        lda #1
        sta shooting
        bne !keys+
!rel:   lda fireHeld
        beq !keys+
        cmp #TAP
        bcs !+
        jsr walkToCursor
!:      lda #0
        sta fireHeld
!keys:  rts

walkToCursor:
        lda curX
        sta targetX
        lda curY
        sta targetY
        lda #1
        sta moving
        lda #0
        sta stuck
        rts

// ---------------------------------------------------------------- het team lopen
// de leider loopt om het andere beeld een stap (1 eenheid in x en/of y) naar (targetX, targetY)
moveLeader:
        lda walkHold
        beq !+
        dec walkHold
!:      lda moving
        bne !+
        rts
!:      lda frame
        and #1
        beq !+
        rts
!:      lda #0
        sta stepped
        lda leadX
        cmp targetX
        beq !y+
        bcc !right+
        sbc #1
        jmp !tryx+
!right: adc #1
!tryx:  sta t0
        lda leadY
        sta t1
        jsr walkable
        bcc !y+
        lda t0
        sta leadX
        inc stepped
!y:     lda leadY
        cmp targetY
        beq !chk+
        bcc !down+
        sbc #1
        jmp !tryy+
!down:  adc #1
!tryy:  sta t1
        lda leadX
        sta t0
        jsr walkable
        bcc !chk+
        lda t1
        sta leadY
        inc stepped
!chk:   lda stepped
        beq !still+
        lda #0
        sta stuck
        lda #6
        sta walkHold
        lda head                    // nieuwe plek in het pad
        clc
        adc #1
        and #TRAIL - 1
        sta head
        tax
        lda leadX
        sta trailX, x
        lda leadY
        sta trailY, x
        lda leadX                   // aangekomen?
        cmp targetX
        bne !+
        lda leadY
        cmp targetY
        bne !+
        lda #0
        sta moving
!:      rts
!still: lda leadX
        cmp targetX
        bne !+
        lda leadY
        cmp targetY
        beq !stop+
!:      inc stuck                   // vast tegen iets: na een paar stappen stoppen
        lda stuck
        cmp #6
        bcc !+
!stop:  lda #0
        sta moving
!:      rts

// elke levende soldaat op zijn plek in het pad: rang 0 = leider, rang 1 = GAP stappen terug, ...
placeSquad:
        lda #0
        sta t4
        ldx #0
!s:     lda sqDeadT, x              // val-animatie van een gevallen soldaat
        beq !+
        dec sqDeadT, x
!:      lda sqAlive, x
        beq !n+
        lda t4
        asl
        asl
        asl
        sta t5
        lda head
        sec
        sbc t5
        and #TRAIL - 1
        tay
        lda trailX, y
        sta sqX, x
        sta t0
        lda trailY, y
        sta sqY, x
        sta t1
        tya                         // looprichting: vergelijk met 4 stappen eerder
        sec
        sbc #4
        and #TRAIL - 1
        tay
        lda t0
        sec
        sbc trailX, y
        sta t2
        lda t1
        sec
        sbc trailY, y
        sta t3
        jsr dirOf
        cmp #$ff
        beq !+
        sta sqDir, x
!:      inc t4
!n:     inx
        cpx #3
        bne !s-
        rts

// t2 = dx, t3 = dy (eenheden, met teken) -> A = 0 omlaag, 1 omhoog, 2 links, 3 rechts, $ff stil
dirOf:
        lda t2
        ora t3
        bne !+
        lda #$ff
        rts
!:      lda t2
        bpl !+
        eor #$ff
        clc
        adc #1
!:      sta t6
        lda t3
        bpl !+
        eor #$ff
        clc
        adc #1
!:      cmp t6
        beq !h+
        bcs !v+
!h:     lda t2
        bmi !l+
        lda #3
        rts
!l:     lda #2
        rts
!v:     lda t3
        bmi !u+
        lda #0
        rts
!u:     lda #1
        rts

// t0 = x, t1 = y -> C=1 als je daar kunt staan. X blijft heel.
walkable:
        lda t0
        cmp #2
        bcc !no+
        cmp #254
        bcs !no+
        lda t1
        cmp #8
        bcc !no+
        cmp #190
        bcs !no+
        jsr mapCell
        tay
        lda charFlags, y
        and #FLAG_WALK
        beq !no+
        sec
        rts
!no:    clc
        rts

// t0 = x, t1 = y -> A = teken uit de kaart, ptr wijst ernaar. X blijft heel.
// adres = MAPBUF + (y >> 2) * 64 + (x >> 2) = laag ((y and $0c) << 4) or (x >> 2), hoog (y >> 4) or >MAPBUF
mapCell:
        lda t1
        and #$0c
        asl
        asl
        asl
        asl
        sta ptr
        lda t0
        lsr
        lsr
        ora ptr
        sta ptr
        lda t1
        lsr
        lsr
        lsr
        lsr
        ora #>MAPBUF
        sta ptr + 1
        ldy #0
        lda (ptr), y
        rts

// ---------------------------------------------------------------- sprites (schaduwregisters, de IRQ zet ze neer)
buildSprites:
        lda #0
        sta sMsb
        sta sOn
        ldx #0                      // vizier
        lda curX
        sta t0
        lda curY
        sta t1
        lda #CUR_DX
        sta t2
        lda #CUR_DY
        sta t3
        jsr spritePos
        lda shooting                // knippert tijdens het schieten
        beq !+
        lda frame
        and #2
        lsr
!:      clc
        adc #SPR_BASE + SPR_VIZIER
        sta sPtr
        lda walkHold                // loopanimatie van het team: 0 staan, 1/2 stappen
        beq !+
        lda frame
        lsr
        lsr
        lsr
        and #1
        clc
        adc #1
!:      sta walkAnim
        ldx #0                      // team: sprite 1-3
!s:     lda sqInMis, x
        beq !n+
        stx t4
        lda sqX, x
        sta t0
        lda sqY, x
        sta t1
        lda #SOL_DX
        sta t2
        lda #SOL_DY
        sta t3
        inx
        jsr spritePos
        ldx t4
        lda sqAlive, x
        bne !alive+
        lda #SPR_BASE + SPR_T_DOOD  // geraakt (armen omhoog), op de knieën, liggen
        ldy sqDeadT, x
        beq !f+
        lda #SPR_BASE + SPR_T_VALT
        cpy #13
        bcc !f+
        lda #SPR_BASE + SPR_T_RAAK
        bne !f+
!alive: lda sqShootT, x             // schiet hij net? dan in de schiethouding naar het vizier
        beq !walk+
        dec sqShootT, x
        lda sqAim, x
        clc
        adc #SPR_BASE + SPR_T_SCHIET0
        bne !f+
!walk:  lda sqDir, x                // richting * 3 + stap
        sta t5
        asl
        adc t5
        adc walkAnim
        adc #SPR_BASE + SPR_T_OMLAAG0
!f:     sta sPtr + 1, x
!n:     inx
        cpx #3
        bne !s-
        ldx #0                      // vijanden: sprite 4-7
!e:     lda #0
        sta enVis, x
        lda enState, x
        bne !+
        jsr hostSprite              // lege plek: misschien een gijzelaar (doel.asm)
        jmp !n+
!:      lda enemyCol
        sta $d02b, x
        stx t4
        lda enX, x
        sta t0
        lda enY, x
        sta t1
        lda #SOL_DX
        sta t2
        lda #SOL_DY
        sta t3
        txa
        clc
        adc #4
        tax
        jsr spritePos
        ldx t4
        lda #0
        rol
        sta enVis, x
        lda enState, x
        cmp #1
        beq !alive+
        lda #SPR_BASE + SPR_V_DOOD
        ldy enTimer, x
        cpy #84
        bcc !f+
        lda #SPR_BASE + SPR_V_VALT
        cpy #94
        bcc !f+
        lda #SPR_BASE + SPR_V_RAAK
        bne !f+
!alive: lda enShootT, x
        beq !walk+
        dec enShootT, x
        lda enDir, x
        clc
        adc #SPR_BASE + SPR_V_SCHIET0
        bne !f+
!walk:  lda enWalk, x
        beq !+
        dec enWalk, x
        lda frame
        lsr
        lsr
        lsr
        and #1
        clc
        adc #1
!:      sta t5
        lda enDir, x
        sta t6
        asl
        adc t6
        adc t5
        adc #SPR_BASE + SPR_V_OMLAAG0
!f:     sta sPtr + 4, x
!n:     inx
        cpx #MAX_EN
        jne !e-
        jsr grenSprite              // sprite 0: granaat of ontploffing (granaat.asm)
        lda #1
        sta sprReady
        rts

// X = sprite, t0/t1 = wereldpositie, t2/t3 = verschuiving -> sX, sY, sMsb, sOn (met de camera van het volgende
// beeld). C=1 als hij te zien is. X blijft heel.
spritePos:
        lda t0                      // x = 2 * t0 + t2 - nextX (9 bits)
        asl
        sta v0
        lda #0
        rol
        sta v1
        lda v0
        clc
        adc t2
        sta v0
        bcc !+
        inc v1
!:      lda v0
        sec
        sbc nextX
        sta v0
        lda v1
        sbc #0
        bmi !hide+                  // links buiten beeld
        beq !lo+
        lda v0                      // 256 of meer: zichtbaar tot 343
        cmp #[344 - 256]
        bcs !hide+
        lda bitTab, x
        ora sMsb
        sta sMsb
!lo:    lda v0
        sta sX, x
        lda t1                      // y = 2 * t1 + t3 - nextY
        asl
        sta v0
        lda #0
        rol
        sta v1
        lda v0
        clc
        adc t3
        sta v0
        bcc !+
        inc v1
!:      lda v0
        sec
        sbc nextY
        sta v0
        lda v1
        sbc #0
        bne !hide+                  // boven het scherm of ver eronder
        lda v0
        cmp #SPR_MINY
        bcc !hide+
        cmp #SPR_MAXY + 1
        bcs !hide+
        sta sY, x
        lda bitTab, x
        ora sOn
        sta sOn
        sec
        rts
!hide:  clc
        rts

// in de IRQ op regel 252: schaduwregisters naar de VIC
copySprites:
        .for (var i = 0; i < 8; i++) {
                lda sX + i
                sta $d000 + 2 * i
                lda sY + i
                sta $d001 + 2 * i
                lda sPtr + i
                sta SCREEN + $3f8 + i
        }
        lda sMsb
        sta $d010
        lda sOn
        sta $d015
        rts

// ---------------------------------------------------------------- water (golfjes)
// om het andere beeld wisselt één waterteken van beeld: zo glinstert het water
animWater:
        lda frame
        and #1
        bne !done+
        ldx waterIdx
        inx
        cpx #WATER_COUNT
        bcc !+
        ldx #0
!:      stx waterIdx
        txa
        asl
        asl
        asl
        tay
        ldx #8
!:      lda CHARSET + CH_WATER0 * 8, y
        pha
        lda waterAnim, y
        sta CHARSET + CH_WATER0 * 8, y
        pla
        sta waterAnim, y
        iny
        dex
        bne !-
!done:  rts

// ---------------------------------------------------------------- tekenbank en geanimeerde tekens (gfx.py)
// de eigen tekens van de missie (en hun vlaggen) naar CHARSET + BANK0 * 8; de animaties beginnen opnieuw
loadBank:
        ldx mission
        lda bankCLo, x
        sta ptr
        lda bankCHi, x
        sta ptr + 1
        lda #<[CHARSET + BANK0 * 8]
        sta ptr2
        lda #>[CHARSET + BANK0 * 8]
        sta ptr2 + 1
        lda bankCount, x
        sta t0
        beq !f+
!c:     ldy #7
!:      lda (ptr), y
        sta (ptr2), y
        dey
        bpl !-
        lda ptr
        clc
        adc #8
        sta ptr
        bcc !+
        inc ptr + 1
!:      lda ptr2
        clc
        adc #8
        sta ptr2
        bcc !+
        inc ptr2 + 1
!:      dec t0
        bne !c-
!f:     lda bankFLo, x
        sta ptr
        lda bankFHi, x
        sta ptr + 1
        ldy bankCount, x
        beq !a+
!:      dey
        lda (ptr), y
        sta charFlags + BANK0, y
        cpy #0
        bne !-
!a:     ldx #MAX_ANIM - 1
        lda #$ff
!:      sta animLast, x
        dex
        bpl !-
        rts

// per geanimeerd teken: beeld = (frame >> shift) and (aantal - 1); alleen kopiëren als het beeld verandert
animTiles:
        ldx mission
        lda animLo, x
        sta ptr
        lda animHi, x
        sta ptr + 1
        ldx #0
!e:     ldy #0
        lda (ptr), y                // code; 0 = einde
        bne !+
        rts
!:      sta t0
        iny
        lda (ptr), y                // shift
        tay
        lda frame
!:      dey
        bmi !+
        lsr
        bpl !-                      // altijd (na lsr is bit 7 nul)
!:      ldy #2
        and (ptr), y                // aantal beelden - 1
        cmp animLast, x
        beq !n+
        sta animLast, x
        asl                         // bron: beelden + 8 * beeld
        asl
        asl
        ldy #3
        clc
        adc (ptr), y
        sta ptr2
        iny
        lda (ptr), y
        adc #0
        sta ptr2 + 1
        lda #0                      // doel: CHARSET + 8 * code
        sta w1
        lda t0
        asl
        rol w1
        asl
        rol w1
        asl
        rol w1
        sta w0
        lda w1
        clc
        adc #>CHARSET
        sta w1
        ldy #7
!:      lda (ptr2), y
        sta (w0), y
        dey
        bpl !-
!n:     inx
        lda ptr
        clc
        adc #5
        sta ptr
        bcc !e-
        inc ptr + 1
        bne !e-                     // altijd
        
// ---------------------------------------------------------------- einde van de missie
// uit: A = 0 doorgaan, anders klaar (result = 1 geslaagd, 0 mislukt)
checkEnd:
        lda endTimer
        bne !count+
        lda sqAlive
        ora sqAlive + 1
        ora sqAlive + 2
        bne !+
        lda #0                      // iedereen gevallen
        sta result
        lda #<hudLost
        sta ptr
        lda #>hudLost
        sta ptr + 1
        jmp !start+
!:      jsr objUpdate               // opdracht volbracht? (doel.asm)
        bcc !no+
        lda #1
        sta result
        lda #<hudWon
        sta ptr
        lda #>hudWon
        sta ptr + 1
!start: ldx #39                     // rij 1 leeg, dan de melding
        lda #32
!:      sta SCREEN + 40, x
        dex
        bpl !-
        jsr printRec
        lda #120
        sta endTimer
!no:    lda #0
        rts
!count: dec endTimer
        bne !no-
        lda #1
        rts

// ---------------------------------------------------------------- schieten
// om de 5 beelden schiet de volgende levende soldaat op het vizier
squadShoot:
        lda shooting
        bne !+
        rts
!:      dec shootTimer
        beq !+
        rts
!:      lda #5
        sta shootTimer
        ldy #3                      // de volgende levende soldaat
!:      inc shooter
        lda shooter
        cmp #3
        bcc !+
        lda #0
        sta shooter
!:      ldx shooter
        lda sqAlive, x
        bne !found+
        dey
        bne !--
        rts
!found: ldx #3                      // vrij kogelslot 0-3
!:      lda bLife, x
        beq !free+
        dex
        bpl !-
        rts
!free:  ldy shooter
        lda sqX, y
        sta t0
        lda sqY, y
        sec
        sbc #4                      // borsthoogte
        sta t1
        lda curX
        sta t2
        lda curY
        sta t3
        lda shooter
        jsr fireBullet
        lda #40
        sta bLife, x
        ldy shooter                 // schutter kijkt naar het vizier en neemt de schiethouding aan
        lda curX
        sec
        sbc sqX, y
        jsr halfDiff
        sta t2
        lda curY
        sec
        sbc sqY, y
        jsr halfDiff
        sta t3
        jsr dirOf
        ldy shooter
        cmp #$ff
        beq !+
        sta sqAim, y
!:      lda #10
        sta sqShootT, y
        lda #0
        jsr sfxPlay
        rts

// X = kogelslot, A = eigenaar (soldaat 0-2, $ff vijand), t0/t1 = start, t2/t3 = doel. X blijft heel.
fireBullet:
        sta bOwner, x
        lda t0
        sta bX, x
        lda t1
        sta bY, x
        lda #1
        sta t5
        lda t2
        sec
        sbc t0
        bcs !+
        eor #$ff
        adc #1
        ldy #$ff
        sty t5
!:      sta t4                      // |dx|
        lda t5
        sta bSX, x
        lda #1
        sta t5
        lda t3
        sec
        sbc t1
        bcs !+
        eor #$ff
        adc #1
        ldy #$ff
        sty t5
!:      sta t6                      // |dy|
        lda t5
        sta bSY, x
        lda t4
        cmp t6
        bcc !ymaj+
        lda #1
        sta bXMaj, x
        lda t4
        sta bMaj, x
        lda t6
        sta bMin, x
        jmp !+
!ymaj:  lda #0
        sta bXMaj, x
        lda t6
        sta bMaj, x
        lda t4
        sta bMin, x
!:      lda bMaj, x
        bne !+
        lda #0                      // doel = start: recht omhoog
        sta bXMaj, x
        lda #$ff
        sta bSY, x
        lda #1
        sta bMaj, x
!:      lsr
        sta bErr, x
        lda #40
        sta bLife, x
        rts

// X = kogel: één stap langs zijn lijn. C=0 als hij weg is (rand, of iets wat kogels tegenhoudt).
stepBullet:
        lda bXMaj, x
        beq !ymaj+
        lda bX, x
        clc
        adc bSX, x
        sta bX, x
        lda bErr, x
        clc
        adc bMin, x
        bcs !over+
        cmp bMaj, x
        bcc !keep+
!over:  sbc bMaj, x
        sta bErr, x
        lda bY, x
        clc
        adc bSY, x
        sta bY, x
        jmp !check+
!ymaj:  lda bY, x
        clc
        adc bSY, x
        sta bY, x
        lda bErr, x
        clc
        adc bMin, x
        bcs !over2+
        cmp bMaj, x
        bcc !keep+
!over2: sbc bMaj, x
        sta bErr, x
        lda bX, x
        clc
        adc bSX, x
        sta bX, x
        jmp !check+
!keep:  sta bErr, x
!check: lda bX, x
        beq !gone+
        cmp #255
        beq !gone+
        sta t0
        lda bY, x
        beq !gone+
        cmp #191
        bcs !gone+
        sta t1
        jsr mapCell
        tay
        lda charFlags, y
        and #FLAG_STOP
        bne !stop+
        sec
        rts
!stop:  lda charFlags, y            // een doelwit, geraakt door het team?
        and #FLAG_TARGET
        beq !gone+
        cpx #4
        bcs !gone+
        jsr hitTarget
!gone:  lda #0
        sta bLife, x
        clc
        rts

// alle kogels verder: team 3 stappen per beeld, vijand 2
moveBullets:
        ldx #MAX_B - 1
!b:     lda bLife, x
        beq !n+
        dec bLife, x
        beq !n+
        lda bulletSpd               // team 3 stappen per beeld (lasers 4), vijand 2
        cpx #4
        bcc !+
        lda #2
!:      sta bSteps
!s:     jsr stepBullet
        bcc !n+
        jsr hitBullet
        bcc !n+
        dec bSteps
        bne !s-
!n:     dex
        bpl !b-
        rts

// X = kogel: raakt hij iemand? C=0 raak (kogel weg), C=1 vliegt door. Raak: binnen 3 eenheden opzij en tot
// 8 eenheden boven de voeten.
hitBullet:
        cpx #4
        bcs !enb+
        ldy #MAX_EN - 1             // kogel van het team: vijanden
!e:     lda enState, y
        cmp #1
        bne !en+
        lda bX, x
        sec
        sbc enX, y
        bcs !+
        eor #$ff
        adc #1
!:      cmp #3
        bcs !en+
        lda enY, y
        sec
        sbc bY, x
        bcc !en+
        cmp #8
        bcs !en+
        jsr killEnemy
        lda #0
        sta bLife, x
        clc
        rts
!en:    dey
        bpl !e-
        sec
        rts
!enb:   ldy #2                      // kogel van de vijand: het team
!q:     lda sqAlive, y
        beq !qn+
        lda bX, x
        sec
        sbc sqX, y
        bcs !+
        eor #$ff
        adc #1
!:      cmp #3
        bcs !qn+
        lda sqY, y
        sec
        sbc bY, x
        bcc !qn+
        cmp #8
        bcs !qn+
        jsr killSoldier
        lda #0
        sta bLife, x
        clc
        rts
!qn:    dey
        bpl !q-
        sec
        rts

// Y = vijand, X = kogel (de eigenaar krijgt de treffer)
killEnemy:
        stx t7
        sty t6
        lda #2
        sta enState, y
        lda #100
        sta enTimer, y
        inc killed
        lda bOwner, x
        tax
        inc sqKills, x
        lda #2
        jsr sfxPlay
        lda #1
        sta hudDirty
        ldx t7
        ldy t6
        rts

// Y = soldaat, X = kogel
killSoldier:
        stx t7
        sty t6
        ldx #0                      // rang = levende soldaten vóór deze
        lda #0
        sta t5
!:      cpx t6
        beq !+
        lda sqAlive, x
        beq !nx+
        inc t5
!nx:    inx
        bne !-
!:      lda #0
        sta sqAlive, y
        lda #20
        sta sqDeadT, y
        lda t5
        bne !+
        lda head                    // de leider viel: de volgende neemt zijn plek in het pad
        sec
        sbc #GAP
        and #TRAIL - 1
        sta head
        tax
        lda trailX, x
        sta leadX
        lda trailY, x
        sta leadY
!:      lda #2
        jsr sfxPlay
        lda #1
        sta hudDirty
        ldx t7
        ldy t6
        rts

// kogels als tekens: kogel k krijgt teken CH_KOGEL0 + k, een kopie van het teken onder hem met een stip erin.
// Eerst de tekens van vorig beeld terugzetten (niet nodig als het veld net helemaal opnieuw is getekend).
bulletChars:
        ldx #MAX_B - 1
!e:     lda bDrawn, x
        beq !n+
        lda bScrLo, x               // eerst de kleur van het vakje terug (het hertekenen raakt kleur-RAM niet)
        sta ptr2
        lda bScrHi, x
        clc
        adc #>[COLRAM - SCREEN]
        sta ptr2 + 1
        lda fieldCram
        ldy #0
        sta (ptr2), y
        lda redrawn                 // net hertekend: het teken staat er al goed
        bne !n+
        lda bScrHi, x
        sta ptr2 + 1
        lda bUnder, x
        sta (ptr2), y
!n:     dex
        bpl !e-
!draw:  ldx #MAX_B - 1
!b:     lda #0
        sta bDrawn, x
        lda bLife, x
        beq !n+
        lda bX, x                   // kolom op het scherm
        lsr
        lsr
        sta t0
        lda camX
        lsr
        lsr
        lsr
        sta t1
        lda t0
        sec
        sbc t1
        cmp #39
        bcs !n+                     // links of rechts buiten beeld
        sta t2
        lda bY, x                   // rij op het scherm
        lsr
        lsr
        sta t0
        lda camY
        lsr
        lsr
        lsr
        sta t1
        lda t0
        sec
        sbc t1
        cmp #23
        bcs !n+
        tay
        lda rowLo + 2, y
        clc
        adc t2
        sta ptr2
        lda rowHi + 2, y
        adc #0
        sta ptr2 + 1
        jsr bulletChar
!n:     dex
        bpl !b-
        rts

// X = kogel, ptr2 = schermadres
bulletChar:
        lda ptr2
        sta bScrLo, x
        lda ptr2 + 1
        sta bScrHi, x
        lda bX, x
        sta t0
        lda bY, x
        sta t1
        jsr mapCell                 // A = het teken onder de kogel
        sta bUnder, x
        sta cptr                    // bron: CHARSET + teken * 8
        lda #0
        asl cptr
        rol
        asl cptr
        rol
        asl cptr
        rol
        ora #>CHARSET
        sta cptr + 1
        txa                         // doel: teken CH_KOGEL0 + x
        asl
        asl
        asl
        clc
        adc #<[CHARSET + CH_KOGEL0 * 8]
        sta ptr
        lda #>[CHARSET + CH_KOGEL0 * 8]
        sta ptr + 1
        ldy #7                      // het terrein eronder, met %11 als %10: in dit vakje is %11 de kogelkleur
!:      lda (cptr), y
        sta t5
        lsr
        and t5
        and #$55                    // de lage bit van elk %11-paar
        eor t5
        sta (ptr), y
        dey
        bpl !-
        lda bX, x                   // de kogel: een lichtspoor van 2 x 3 pixels in %11 (geel van het team, rood van de vijand)
        and #3
        tay
        lda dotKeep, y
        sta t5
        lda dotDark, y
        sta t7
        lda bY, x
        and #3
        tay
        lda dotRow, y
        tay
        lda (ptr), y
        and t5
        ora t7
        sta (ptr), y
        iny
        lda (ptr), y
        and t5
        ora t7
        sta (ptr), y
        iny
        lda (ptr), y
        and t5
        ora t7
        sta (ptr), y
        txa
        clc
        adc #CH_KOGEL0
        ldy #0
        sta (ptr2), y
        lda ptr2 + 1                // en de kleur van het vakje
        clc
        adc #>[COLRAM - SCREEN]
        sta ptr2 + 1
        lda bulletCol               // team: geel (woestijn: zwart)
        cpx #4
        bcc !+
        lda bulletColE              // vijand: rood (Mars: groene lasers)
!:      sta (ptr2), y
        lda #1
        sta bDrawn, x
        rts

// ---------------------------------------------------------------- vijanden
// een vijand komt uit een van de vaste plekken van de kaart, als die in of vlak bij het beeld ligt maar niet te
// dicht bij de leider
spawnEnemies:
        lda toSpawn
        bne !+
        rts
!:      dec spawnTimer
        beq !+
        rts
!:      lda #20                     // niets gevonden: zo meteen opnieuw proberen
        sta spawnTimer
        ldx enTop                   // met gijzelaars: alleen plek 0 en 1
!:      lda enState, x
        beq !free+
        dex
        bpl !-
        rts
!free:  ldy mission
        lda spawnCount, y
        sta t5
        jsr random
        and #7
!:      cmp t5
        bcc !+
        sbc t5
        jmp !-
!:      clc
        adc spawnBase, y
        tay
        lda camX                    // in beeld of tot 32 eenheden erbuiten?
        lsr
        sta t0
        lda spawnX, y
        sec
        sbc t0
        bcs !+
        eor #$ff
        adc #1
        cmp #33
        bcs !no+
        bcc !xok+
!:      cmp #[152 + 32]
        bcs !no+
!xok:   lda camY
        lsr
        sta t0
        lda spawnY, y
        sec
        sbc t0
        bcs !+
        eor #$ff
        adc #1
        cmp #33
        bcs !no+
        bcc !yok+
!:      cmp #[92 + 32]
        bcs !no+
!yok:   lda spawnX, y               // niet te dicht bij de leider
        sec
        sbc leadX
        bcs !+
        eor #$ff
        adc #1
!:      cmp #36
        bcs !far+
        lda spawnY, y
        sec
        sbc leadY
        bcs !+
        eor #$ff
        adc #1
!:      cmp #36
        bcs !far+
!no:    rts
!far:   dec toSpawn
        lda #1
        sta enState, x
        lda spawnX, y
        sta enX, x
        sta enTX, x
        lda spawnY, y
        sta enY, x
        sta enTY, x
        lda #0
        sta enDir, x
        sta enWalk, x
        jsr random                  // eerste schot: niet allemaal tegelijk
        and #63
        clc
        adc fireBase
        sta enFire, x
        jsr random                  // volgende vijand
        and #63
        clc
        adc #60
        sta spawnTimer
        rts

updateEnemies:
        ldx #MAX_EN - 1
!e:     lda enState, x
        beq !n+
        cmp #1
        beq !alive+
        dec enTimer, x              // gevallen: na een tijdje verdwijnen
        bne !n+
        lda #0
        sta enState, x
        beq !n+
!alive: jsr enemyMove
        jsr enemyShoot
!n:     dex
        bpl !e-
        rts

// X = vijand: om de 4 beelden een stap naar zijn doel (1 eenheid in x en/of y)
enemyMove:
        txa
        clc
        adc frame
        and #3
        beq !+
        rts
!:      lda #0
        sta stepped
        sta tried
        lda enX, x
        cmp enTX, x
        beq !y+
        inc tried
        bcc !r+
        sbc #1
        jmp !tx+
!r:     adc #1
!tx:    sta t0
        lda enY, x
        sta t1
        jsr walkable
        bcc !y+
        lda t0
        sta enX, x
        inc stepped
!y:     lda enY, x
        cmp enTY, x
        beq !chk+
        inc tried
        bcc !d+
        sbc #1
        jmp !ty+
!d:     adc #1
!ty:    sta t1
        lda enX, x
        sta t0
        jsr walkable
        bcc !chk+
        lda t1
        sta enY, x
        inc stepped
!chk:   lda stepped
        beq !+
        lda #10
        sta enWalk, x
        rts
!:      lda tried                   // niets gelukt: vast, of aangekomen -> nieuw doel
        bne !think+
        lda enX, x
        cmp enTX, x
        bne !done+
        lda enY, x
        cmp enTY, x
        bne !done+
!think: jmp enemyThink
!done:  rts

// X = vijand: nieuw doel. 3 op 4 keer ergens bij het team, anders een stukje rondlopen.
enemyThink:
        jsr random
        and #3
        beq !wander+
        jsr random
        and #31
        sec
        sbc #16
        tay
        lda leadX
        jsr addSigned
        sta t0
        jsr random
        and #31
        sec
        sbc #16
        tay
        lda leadY
        jsr addSigned
        sta t1
        jmp !clamp+
!wander:
        jsr random
        and #31
        sec
        sbc #16
        tay
        lda enX, x
        jsr addSigned
        sta t0
        jsr random
        and #31
        sec
        sbc #16
        tay
        lda enY, x
        jsr addSigned
        sta t1
!clamp: lda t0
        cmp #2
        bcs !+
        lda #2
!:      cmp #253
        bcc !+
        lda #253
!:      sta enTX, x
        lda t1
        cmp #8
        bcs !+
        lda #8
!:      cmp #189
        bcc !+
        lda #189
!:      sta enTY, x
        lda enTX, x                 // kijk de kant op waar hij heen gaat
        sec
        sbc enX, x
        jsr halfDiff
        sta t2
        lda enTY, x
        sec
        sbc enY, x
        jsr halfDiff
        sta t3
        jsr dirOf
        cmp #$ff
        beq !+
        sta enDir, x
!:      rts

// A = basis, Y = verschil met teken -> A = basis + verschil, zonder rondslaan (blijft 0-255). X blijft heel.
addSigned:
        sty t6
        clc
        adc t6
        ldy t6
        bmi !neg+
        bcc !ok+
        lda #255
        rts
!neg:   bcs !ok+
        lda #0
!ok:    rts

// A = verschil net na sbc (C = geen lening) -> A = verschil / 2, met teken (past altijd in een byte)
halfDiff:
        bcc !+
        lsr
        rts
!:      sec
        ror
        rts

// X = vijand: af en toe schieten op een soldaat die dichtbij genoeg is (alleen als hij zelf in beeld is)
enemyShoot:
        dec enFire, x
        beq !+
        rts
!:      jsr random
        and #63
        clc
        adc fireBase
        sta enFire, x
        lda enVis, x
        bne !+
        rts
!:      jsr random                  // doel: een willekeurige levende soldaat
        and #3
        cmp #3
        bne !+
        lda #0
!:      tay
        lda #3
        sta t5
!:      lda sqAlive, y
        bne !got+
        iny
        cpy #3
        bne !+
        ldy #0
!:      dec t5
        bne !--
        rts
!got:   lda sqX, y                  // dichtbij genoeg?
        sec
        sbc enX, x
        bcs !+
        eor #$ff
        adc #1
!:      cmp #56
        bcs !no+
        lda sqY, y
        sec
        sbc enY, x
        bcs !+
        eor #$ff
        adc #1
!:      cmp #44
        bcs !no+
        sty t7                      // t7 = de soldaat waarop hij schiet
        lda sqX, y                  // kijk naar het doel
        sec
        sbc enX, x
        jsr halfDiff
        sta t2
        lda sqY, y
        sec
        sbc enY, x
        jsr halfDiff
        sta t3
        jsr dirOf
        cmp #$ff
        beq !+
        sta enDir, x
!:      lda #12                     // schiethouding
        sta enShootT, x
        jsr random                  // niet precies mikken: -8..+7 opzij, en borst (-4) met -4..+3 in de hoogte
        and #15
        sec
        sbc #8
        sta t3
        ldy t7
        lda sqX, y
        ldy t3
        jsr addSigned
        sta t2
        jsr random
        and #7
        sec
        sbc #8
        sta t3
        ldy t7
        lda sqY, y
        ldy t3
        jsr addSigned
        sta t3
        lda enX, x
        sta t0
        lda enY, x
        sec
        sbc #4
        sta t1
        ldy #7                      // vrij kogelslot 4-7
!:      lda bLife, y
        beq !free+
        dey
        cpy #3
        bne !-
!no:    rts
!free:  stx curEn
        tya
        tax
        lda #$ff
        jsr fireBullet
        lda #45
        sta bLife, x
        lda #1
        jsr sfxPlay
        ldx curEn
        rts

// ---------------------------------------------------------------- tabellen en variabelen
bitTab:     .byte 1, 2, 4, 8, 16, 32, 64, 128
hudCol:     .byte 1, 14, 27
camMid:     .byte 152, 84               // halve veldbreedte / -hoogte in pixels
camLoL:     .byte <271, <164            // leider minstens 32 pixels van de rechter-/onderrand
camLoH:     .byte >271, >164
camHi:      .byte 32, 30                // en van de linker-/bovenrand
camMax:     .byte CAM_MAXX, CAM_MAXY
dotKeep:    .byte $0f, $c3, $f0, $f0       // twee pixels naast elkaar, binnen het teken
dotRow:     .byte 0, 1, 3, 5                // drie lijnen, binnen het teken
dotDark:    .byte $f0, $3c, $0f, $0f

// camX/camY, nextX/nextY, leadX/leadY en curX/curY staan per paar achter elkaar (index 0 = x, 1 = y)
camX:       .byte 0
camY:       .byte 0
nextX:      .byte 0
nextY:      .byte 0
leadX:      .byte 0
leadY:      .byte 0
curX:       .byte 0
curY:       .byte 0
redrawPending: .byte 0
redrawn:    .byte 0
grassRnd:   .byte 0
waterIdx:   .byte 0

targetX:    .byte 0
targetY:    .byte 0
moving:     .byte 0
stepped:    .byte 0
stuck:      .byte 0
walkHold:   .byte 0
walkAnim:   .byte 0
animLast:   .fill MAX_ANIM, $ff
fireHeld:   .byte 0
retHeld:    .byte 0
shooting:   .byte 0
keys:       .byte 0
curHold:    .byte 0
head:       .byte 0
hudDirty:   .byte 0
fieldCram:  .byte 8 | COL_CRAM
enemyCol:   .byte COL_ENEMY
hudI:       .byte 0
killed:     .byte 0
toSpawn:    .byte 0
spawnTimer: .byte 0
fireBase:   .byte 0
endTimer:   .byte 0
result:     .byte 0
shooter:    .byte 0
shootTimer: .byte 0
trailX:     .fill TRAIL, 0
trailY:     .fill TRAIL, 0

sX:         .fill 8, 0              // schaduwregisters van de sprites
sY:         .fill 8, 0
sPtr:       .fill 8, 0
sMsb:       .byte 0
sOn:        .byte 0

sqName:     .fill 3, 0
sqAlive:    .fill 3, 0
sqKills:    .fill 3, 0
sqInMis:    .fill 3, 0
sqX:        .fill 3, 0
sqY:        .fill 3, 0
sqDir:      .fill 3, 0
sqDeadT:    .fill 3, 0
sqShootT:   .fill 3, 0                // > 0: schiethouding
sqAim:      .fill 3, 0                // richting naar het vizier bij het schieten

enState:    .fill MAX_EN, 0         // 0 leeg, 1 leeft, 2 gevallen
enX:        .fill MAX_EN, 0
enY:        .fill MAX_EN, 0
enDir:      .fill MAX_EN, 0
enShootT:   .fill MAX_EN, 0
enWalk:     .fill MAX_EN, 0
enTX:       .fill MAX_EN, 0
enTY:       .fill MAX_EN, 0
enFire:     .fill MAX_EN, 0
enTimer:    .fill MAX_EN, 0
enVis:      .fill MAX_EN, 0

bLife:      .fill MAX_B, 0
bDrawn:     .fill MAX_B, 0
bX:         .fill MAX_B, 0
bY:         .fill MAX_B, 0
bSX:        .fill MAX_B, 0
bSY:        .fill MAX_B, 0
bMaj:       .fill MAX_B, 0
bMin:       .fill MAX_B, 0
bErr:       .fill MAX_B, 0
bXMaj:      .fill MAX_B, 0
bOwner:     .fill MAX_B, 0
bScrLo:     .fill MAX_B, 0
bScrHi:     .fill MAX_B, 0
bUnder:     .fill MAX_B, 0
bSteps:     .byte 0
#if AUTOTEST
dbgFrame:   .byte 0
dbgOver:    .word 0
dbgLoops:   .word 0
dbgRdMax:   .byte 0
dbgFine:    .fill 8, 0
#endif
tried:      .byte 0
curEn:      .byte 0
