// granaat.asm — handgranaten: SPATIE gooit er een in een boog naar het vizier; daar ontploft hij.
// Per missie GREN_START granaten (statusbalk). Eén tegelijk in de lucht. Hij vliegt over muren heen.
// De ontploffing doodt vijanden binnen BOOM_RX x BOOM_RY eenheden en geeft doelwitten in die buurt GREN_HITS
// treffers (een sluipschuttersnest is dan meteen weg, een tank na twee). Het eigen team raakt hij niet.
// Granaat en ontploffing gebruiken sprite 0 (het vizier is zolang weg); de ontploffing dubbel groot.

.const GREN_START = 6
.const GREN_T     = 32              // beelden in de lucht (een macht van 2: stap = afstand * 8 / 256)
.const BOOM_T     = 32              // beelden ontploffing
.const BOOM_RX    = 14              // straal in eenheden (2 pixels)
.const BOOM_RY    = 11
.const GREN_HITS  = 4

grenInit:
        lda #GREN_START
        sta grenLeft
        lda #0
        sta grenSt
        lda #1                      // SPATIE nog vast van het menu: pas na loslaten gooien
        sta grenKey
        rts

// in de hoofdlus, na de vijanden
grenUpdate:
        lda grenSt
        beq !idle+
        inc grenT
        cmp #1
        bne !boom+
        clc                         // in de lucht: 8.8-positie plus stap
        lda gxL
        adc gsxL
        sta gxL
        lda gxH
        adc gsxH
        sta gxH
        clc
        lda gyL
        adc gsyL
        sta gyL
        lda gyH
        adc gsyH
        sta gyH
        lda grenT
        cmp #GREN_T
        bne !+
        lda #2                      // geland: ontploffen
        sta grenSt
        lda #0
        sta grenT
        lda gtX
        sta gxH
        lda gtY
        sta gyH
        jmp grenBoom
!:      rts
!boom:  lda grenT
        cmp #BOOM_T
        bne !+
        lda #0
        sta grenSt
!:      rts

!idle:  ldx grenKey                  // SPATIE net ingedrukt?
        lda keys
        and #1
        sta grenKey
        beq !no+
        cpx #0
        bne !no+
        lda grenLeft
        beq !no+
        ldx #0                      // wie gooit: de leider, de eerste die nog leeft
!f:     lda sqAlive, x
        bne !got+
        inx
        cpx #3
        bne !f-
!no:    rts
!got:   stx grenWho
        dec grenLeft
        lda #1
        sta hudDirty
        sta grenSt
        lda #0
        sta grenT
        lda #$80
        sta gxL
        sta gyL
        lda curX                    // doel: het vizier
        sta gtX
        lda curY
        sta gtY
        lda leadX                   // begin: de hand van de leider
        sta gxH
        lda leadY
        sec
        sbc #6
        bcs !+
        lda #0
!:      sta gyH
        lda gtX                     // stap x = (doel - begin) * 8, 16 bits met teken
        sec
        sbc gxH
        sta gsxL
        lda #0
        sbc #0
        sta gsxH
        lda gtY
        sec
        sbc gyH
        sta gsyL
        lda #0
        sbc #0
        sta gsyH
        ldx #3
!:      asl gsxL
        rol gsxH
        asl gsyL
        rol gsyH
        dex
        bne !-
        lda #0                      // gooigeluid: kort tikje
        jmp sfxPlay

// de klap: vijanden en doelwitten in de buurt
grenBoom:
        ldy #MAX_EN - 1
!e:     lda enState, y
        cmp #1
        bne !n+
        lda enX, y
        sec
        sbc gxH
        bcs !+
        eor #$ff
        adc #1
!:      cmp #BOOM_RX
        bcs !n+
        lda enY, y
        sec
        sbc gyH
        bcs !+
        eor #$ff
        adc #1
!:      cmp #BOOM_RY
        bcs !n+
        lda #2                      // geveld
        sta enState, y
        lda #100
        sta enTimer, y
        inc killed
        ldx grenWho
        inc sqKills, x
        lda #1
        sta hudDirty
!n:     dey
        bpl !e-
        ldy mission                 // doelwitten: het punt van het doelwit dat het dichtst bij de klap ligt
        lda tgtCount, y
        bne !+
        jmp !snd+
!:      sta grenN
        lda tgtBase, y
        sta grenTB
        ldx #0
!t:     stx grenI
        lda tgtHp, x
        beq !nt+
        txa
        clc
        adc grenTB
        tay
        lda gxH                     // x ingeklemd in [x0, x1 - 1]
        cmp tgtX0, y
        bcs !+
        lda tgtX0, y
!:      cmp tgtX1, y
        bcc !+
        lda tgtX1, y
        sbc #1
!:      sta t0
        lda gyH
        cmp tgtY0, y
        bcs !+
        lda tgtY0, y
!:      cmp tgtY1, y
        bcc !+
        lda tgtY1, y
        sbc #1
!:      sta t1
        lda t0                      // dichtbij genoeg?
        sec
        sbc gxH
        bcs !+
        eor #$ff
        adc #1
!:      cmp #BOOM_RX
        bcs !nt+
        lda t1
        sec
        sbc gyH
        bcs !+
        eor #$ff
        adc #1
!:      cmp #BOOM_RY
        bcs !nt+
        lda #GREN_HITS
        sta grenK
!h:     ldx grenI
        lda tgtHp, x
        beq !nt+
        jsr hitTarget               // t0/t1 blijven heel
        dec grenK
        bne !h-
!nt:    ldx grenI
        inx
        cpx grenN
        bne !t-
!snd:   lda #3                      // de knal (na de tikjes van hitTarget)
        jmp sfxPlay

// aan het eind van buildSprites: sprite 0 wordt granaat of ontploffing. Registers $d017/$d01d/$d027 meteen:
// hooguit één beeld te vroeg, dat valt niet op.
grenSprite:
        lda grenSt
        bne !+
        sta $d017
        sta $d01d
        lda #1                      // wit vizier
        sta $d027
        rts
!:      lda sOn
        and #$fe
        sta sOn
        lda sMsb
        and #$fe
        sta sMsb
        lda gxH
        sta t0
        lda grenSt
        cmp #1
        bne !boom+
        ldx grenT                   // in de lucht: hoogte van de boog eraf
        lda gyH
        sec
        sbc arcTab, x
        bcs !+
        lda #0
!:      sta t1
        lda #CUR_DX
        sta t2
        lda #CUR_DY
        sta t3
        ldx #0
        jsr spritePos
        lda grenT
        lsr
        lsr
        and #1
        clc
        adc #SPR_BASE + SPR_GRANAAT0
        sta sPtr
        lda #0
        sta $d017
        sta $d01d
        sta $d027                   // zwart
        rts
!boom:  lda gyH
        sta t1
        lda #CUR_DX - 11            // dubbel groot: het midden (11, 10) ligt op (22, 20)
        sta t2
        lda #CUR_DY - 10
        sta t3
        ldx #0
        jsr spritePos
        lda grenT
        lsr
        lsr
        tax
        lda boomFr, x
        clc
        adc #SPR_BASE + SPR_BOEM0
        sta sPtr
        lda boomCol, x
        sta $d027
        lda #1
        sta $d017
        sta $d01d
        rts

// statusbalk: na het missienummer (A) ook het granaaticoon en de voorraad
hudGren:
        jsr print2
        lda #CH_GRANAAT
        sta SCREEN + 40 + GREN_COL
        lda #5
        sta COLRAM + 40 + GREN_COL
        ldx #1
        ldy #GREN_COL + 2
        jsr setPos
        lda grenLeft
        jmp print2

arcTab:     .fill GREN_T, floor(i * (GREN_T - i) / 20)
boomFr:     .byte 0, 1, 1, 2, 2, 3, 3, 4
boomCol:    .byte 1, 7, 7, 8, 8, 2, 12, 11
grenSt:     .byte 0                 // 0 niets, 1 in de lucht, 2 ontploffing
grenT:      .byte 0
grenKey:    .byte 0
grenLeft:   .byte 0
grenWho:    .byte 0
grenN:      .byte 0
grenTB:     .byte 0
grenI:      .byte 0
grenK:      .byte 0
gxL:        .byte 0
gxH:        .byte 0
gyL:        .byte 0
gyH:        .byte 0
gsxL:       .byte 0
gsxH:       .byte 0
gsyL:       .byte 0
gsyH:       .byte 0
gtX:        .byte 0
gtY:        .byte 0
