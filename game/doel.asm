// doel.asm — de opdracht van een missie. Staat in het datablok (de code onder $2000 is vol).
// tools/maps.py zet per missie klaar: soort (objType), plek A en B (eenheden), vasthoudtijd, kaartwijzigingen
// (patchA/patchB: hoog, laag, teken ... $ff), een melding voor de statusbalk en de doelwitten.
//
//   VERNIETIG_ALLES  alle vijanden uitschakelen (missie 1-3)
//   BEVRIJD          naar A (de kooi gaat open, de gijzelaars lopen achter het team aan), dan terug naar B (de LZ)
//   VLAG             naar A (de vlag gaat mee), dan terug naar B (onze basis)
//   VERNIETIG        alle doelwitten kapotschieten (tekens met FLAG_TARGET, elk doelwit heeft een aantal treffers)
//   HOUD             naar A en daar blijven tot de tijd om is (de tijd loopt alleen als de leider op de top staat)
//   VEROVER          alle vijanden uitschakelen, dan naar A
// objAll (missie 11-16): de opdracht telt pas als ook alle vijanden uitgeschakeld zijn

.const REACH = 12                   // A of B bereikt: leider binnen 12 eenheden (3 tekens) in x en in y
.const HOSTAGES = 2                 // gevangenen; ze gebruiken de sprites van vijand 2 en 3 (die komen dan niet)
.const COL_HOSTAGE = 1              // wit

// in missionSetup
objSetup:
        lda #0
        sta objStage
        sta hostOn
        sta msgTimer
        sta holdFrames
        lda #MAX_EN - 1
        sta enTop
        ldx mission
        lda objHold, x
        sta holdLeft
        lda palBullet, x
        ora #8
        sta bulletCol
        lda #8 | 2                  // vijand: rode kogels
        ldy #3
        cpx #MISSIE_LASER
        bne !+
        lda #8 | 5                  // Mars: groene lasers, die van het team sneller
        iny
!:      sta bulletColE
        sty bulletSpd
        tya
        and #4
        asl
        asl
        asl
        asl
        asl                         // $80 als lasers
        sta laserOn
        lda tgtCount, x
        sta tgtLeft
        beq !done+
        ldy tgtBase, x
        ldx #0
!:      lda tgtHpInit, y
        sta tgtHp, x
        iny
        inx
        cpx tgtLeft
        bne !-
!done:  rts

// elk beeld vanuit checkEnd (als de missie nog loopt): C=1 als de opdracht volbracht is
objUpdate:
        lda msgTimer                // melding op de statusbalk: na een tijdje de gewone regel terug
        beq !+
        dec msgTimer
        bne !+
        jsr hudSetup
!:      lda hostOn
        beq !+
        jsr hostUpdate
!:      ldx mission
        lda objType, x
        cmp #OBJ_BEVRIJD
        jeq !twee+
        cmp #OBJ_VLAG
        jeq !twee+
        cmp #OBJ_VERNIETIG
        jeq !tgt+
        cmp #OBJ_HOUD
        jeq !houd+
        cmp #OBJ_VEROVER
        jeq !verover+
        lda killed                  // VERNIETIG_ALLES
        cmp enemyTotal, x
        jcs !won+
        rts                         // C=0

!twee:  lda objStage                // naar A, dan naar B
        jne !b+
        jsr nearA
        jcc !no+
        inc objStage
        jsr patchA
        jsr showMsg
        ldx mission
        lda objType, x
        cmp #OBJ_BEVRIJD
        jne !no+
        jsr freeHostages
        jmp !no+
!b:     jsr nearB
        jcc !no+
        jsr allDown
        jcc !no+
        jsr patchB
        jmp !won+

!tgt:   lda tgtLeft
        jne !no+
        jsr allDown
        jcs !won+
        lda objStage                // doelwitten weg, er lopen nog vijanden rond: één keer melden
        jne !no+
        inc objStage
        jsr showMsg
        jmp !no+

!houd:  jsr nearA
        jcc !no+                    // niet op de top: de tijd staat stil
        lda objStage
        bne !+
        inc objStage
        jsr showMsg
!:      inc holdFrames
        lda holdFrames
        cmp #50
        jcc !no+
        lda #0
        sta holdFrames
        lda #1
        sta hudDirty
        dec holdLeft
        jne !no+
        jsr patchA                  // onze vlag gaat omhoog
        jmp !won+

!verover:
        lda objStage
        jne !a+
        lda killed
        cmp enemyTotal, x
        jcc !no+
        inc objStage
        jsr showMsg
        jmp !no+
!a:     jsr nearA
        jcc !no+
        jsr patchA
!won:   lda #0                      // de eindmelding komt nu op de statusbalk
        sta msgTimer
        sec
        rts
!no:    clc
        rts

// C=1 als de missie geen 'alle vijanden' eist, of als ze allemaal uitgeschakeld zijn
allDown:
        ldx mission
        lda objAll, x
        beq !+
        lda killed
        cmp enemyTotal, x
        rts
!:      sec
        rts

// C=1 als de leider bij A (of B) staat
nearA:  ldx mission
        lda objAX, x
        sta t0
        lda objAY, x
        jmp !+
nearB:  ldx mission
        lda objBX, x
        sta t0
        lda objBY, x
!:      sta t1
        lda leadX
        sec
        sbc t0
        bcs !+
        eor #$ff
        adc #1
!:      cmp #REACH
        bcs !far+
        lda leadY
        sec
        sbc t1
        bcs !+
        eor #$ff
        adc #1
!:      cmp #REACH
        bcs !far+
        sec                         // dichtbij
        rts
!far:   clc
        rts

// ---------------------------------------------------------------- kaart wijzigen
patchA: ldx mission
        lda patchALo, x
        sta ptr
        lda patchAHi, x
        sta ptr + 1
        jmp applyPatch
patchB: ldx mission
        lda patchBLo, x
        sta ptr
        lda patchBHi, x
        sta ptr + 1
// ptr -> lijst (hoog, laag, teken) ... $ff: tekens in MAPBUF vervangen en het veld opnieuw laten tekenen
applyPatch:
!l:     ldy #0
        lda (ptr), y
        cmp #$ff
        beq !done+
        clc
        adc #>MAPBUF
        sta ptr2 + 1
        iny
        lda (ptr), y
        sta ptr2
        iny
        lda (ptr), y
        ldy #0
        sta (ptr2), y
        lda ptr
        clc
        adc #3
        sta ptr
        bcc !l-
        inc ptr + 1
        bne !l-
!done:  jsr patchRedraw
        lda #1
        sta redrawPending
        rts

// ---------------------------------------------------------------- meldingen op de statusbalk (rij 1)
showMsg:
        ldx mission
        lda msgLo, x
        sta ptr
        lda msgHi, x
        sta ptr + 1
        bne showRec
        rts
showRec:                            // ptr -> TXT-regel voor rij 1
        ldx #39
        lda #32
!:      sta SCREEN + 40, x
        dex
        bpl !-
        jsr printRec
        lda #150                    // 3 seconden
        sta msgTimer
        rts

// het getal op de statusbalk (rij 1, achter het eerste woord) -> A
hudGoalNum:
        ldx mission
        lda objType, x
        cmp #OBJ_VERNIETIG
        bne !+
        lda tgtLeft
        rts
!:      cmp #OBJ_HOUD
        bne !+
        lda holdLeft
        rts
!:      lda enemyTotal, x
        sec
        sbc killed
        rts

// het eerste woord op rij 1: DOELEN of HOUD VOL in plaats van VIJANDEN
hudLabel:
        ldx mission
        lda objType, x
        cmp #OBJ_VERNIETIG
        bne !+
        lda #<hudLblTgt
        ldy #>hudLblTgt
        jmp !p+
!:      cmp #OBJ_HOUD
        beq !+
        rts
!:      lda #<hudLblHold
        ldy #>hudLblHold
!p:     sta ptr
        sty ptr + 1
        jmp printRec

// ---------------------------------------------------------------- doelwitten
// t0/t1 = plek van de kogel (eenheden), X = kogel (blijft heel). Een kogel van het team raakt een teken met
// FLAG_TARGET: welk doelwit? Eén treffer eraf; bij nul wordt het schroot.
hitTarget:
        stx tgtSaveX
        ldy mission
        lda tgtCount, y
        beq !out+
        sta tgtN
        lda tgtBase, y
        tay
        ldx #0
!t:     lda tgtHp, x
        beq !next+
        lda t0
        cmp tgtX0, y
        bcc !next+
        cmp tgtX1, y
        bcs !next+
        lda t1
        cmp tgtY0, y
        bcc !next+
        cmp tgtY1, y
        bcs !next+
        dec tgtHp, x                // raak
        bne !tik+
        lda tgtPatchLo, y           // kapot
        sta ptr
        lda tgtPatchHi, y
        sta ptr + 1
        jsr applyPatch
        dec tgtLeft
        lda #1
        sta hudDirty
        lda #3                      // ontploffing
        jsr sfxPlay
        lda tgtLeft
        beq !out+
        lda #<hudBoom
        sta ptr
        lda #>hudBoom
        sta ptr + 1
        jsr showRec
        jmp !out+
!tik:   lda #1
        jsr sfxPlay
        jmp !out+
!next:  iny
        inx
        cpx tgtN
        bne !t-
!out:   ldx tgtSaveX
        rts

// ---------------------------------------------------------------- gijzelaars
freeHostages:
        lda #1
        sta hostOn
        lda #1                      // vanaf nu alleen nog vijanden in plek 0 en 1
        sta enTop
        ldx mission
        ldy #HOSTAGES - 1
!:      lda objAX, x
        sta hostX, y
        lda objAY, x
        sec
        sbc #6                      // bij de deur van de kooi
        sta hostY, y
        lda #0
        sta hostDir, y
        sta hostWalk, y
        dey
        bpl !-
        rts

// elk beeld: elke gijzelaar loopt (1 eenheid in x en y) naar zijn plek achter het team in het pad
hostUpdate:
        ldx #0                      // hoeveel soldaten leven er? de gijzelaars komen daarachter
        ldy #2
!:      lda sqAlive, y
        beq !+
        inx
!:      dey
        bpl !--
        stx hostRank
        ldy #0
!h:     sty hostI
        lda hostRank                // plek in het pad: (rang + i) * GAP terug
        clc
        adc hostI
        asl
        asl
        asl
        sta t5
        lda head
        sec
        sbc t5
        and #TRAIL - 1
        tax
        lda #0
        sta t2
        sta t3
        ldy hostI
        lda trailX, x
        cmp hostX, y
        beq !y+
        bcc !l+
        lda #1
        bne !sx+
!l:     lda #$ff
!sx:    sta t2
        clc
        adc hostX, y
        sta hostX, y
!y:     lda trailY, x
        cmp hostY, y
        beq !d+
        bcc !u+
        lda #1
        bne !sy+
!u:     lda #$ff
!sy:    sta t3
        clc
        adc hostY, y
        sta hostY, y
!d:     lda t2
        ora t3
        beq !n+
        lda #10
        sta hostWalk, y
        jsr dirOf                   // t2/t3 -> richting
        cmp #$ff
        beq !n+
        ldy hostI
        sta hostDir, y
!n:     ldy hostI
        lda hostWalk, y
        beq !+
        lda hostWalk, y
        sec
        sbc #1
        sta hostWalk, y
!:      iny
        cpy #HOSTAGES
        jne !h-
        rts

// in buildSprites, voor een lege vijandplek X (0-3): staat daar een gijzelaar? (alleen plek 2 en 3)
hostSprite:
        lda hostOn
        beq !out+
        cpx #4 - HOSTAGES
        bcc !out+
        stx hostI
        lda hostX - [4 - HOSTAGES], x
        sta t0
        lda hostY - [4 - HOSTAGES], x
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
        ldx hostI
        lda #COL_HOSTAGE
        sta $d02b, x
        lda #0
        ldy hostWalk - [4 - HOSTAGES], x
        beq !+
        lda frame
        lsr
        lsr
        lsr
        and #1
        clc
        adc #1
!:      sta t5
        lda hostDir - [4 - HOSTAGES], x
        sta t6
        asl
        adc t6
        adc t5
        adc #SPR_BASE + SPR_T_OMLAAG0
        sta sPtr + 4, x
!out:   rts

// ---------------------------------------------------------------- uitslag: de regel van deze missie
showWonLine:
        ldx mission
        lda wonLo, x
        sta ptr
        lda wonHi, x
        sta ptr + 1
        ldx #5
        ldy #2
        jsr setPos
        lda #15
        sta t0
        jmp printText

// ---------------------------------------------------------------- variabelen
objStage:   .byte 0
msgTimer:   .byte 0
holdLeft:   .byte 0
holdFrames: .byte 0
tgtLeft:    .byte 0
tgtN:       .byte 0
tgtSaveX:   .byte 0
tgtHp:      .fill MAX_TGT + 1, 0
bulletCol:  .byte 8 | 7
bulletColE: .byte 8 | 2
bulletSpd:  .byte 3
laserOn:    .byte 0
enTop:      .byte MAX_EN - 1
hostOn:     .byte 0
hostRank:   .byte 0
hostI:      .byte 0
hostX:      .fill HOSTAGES, 0
hostY:      .fill HOSTAGES, 0
hostDir:    .fill HOSTAGES, 0
hostWalk:   .fill HOSTAGES, 0
