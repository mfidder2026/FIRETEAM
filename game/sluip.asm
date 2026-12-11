// sluip.asm — sluipschutters (missie 10): nesten in de ruïnes die van ver en zuiver op het team schieten.
// Een nest is een doelwit (maps.py: tgtSnipe = 1); zolang het heel is, schiet om de 70-133 beelden een van de
// nesten op een soldaat binnen bereik. De kogel begint net buiten het nest, aan de kant van de soldaat (in het
// nest zelf zou hij meteen stoppen); muren houden hem tegen, dus dekking helpt.

.const SNIPE_RX = 80                // bereik (eenheden van 2 pixels): verder dan een gewone vijand (56 x 44)
.const SNIPE_RY = 56

sniperShoot:
        dec snipeT
        beq !+
        rts
!:      jsr random
        and #63
        clc
        adc #70
        sta snipeT
        ldy mission
        lda tgtCount, y
        bne !+
        rts
!:      sta snipeN
        jsr random                  // begin bij een willekeurig nest
        and #7
!:      cmp snipeN
        bcc !+
        sbc snipeN
        jmp !-
!:      sta snipeI
        lda snipeN
        sta snipeK
!try:   ldx snipeI                  // x = nest, y = zijn plek in de tabellen
        txa
        clc
        ldy mission
        adc tgtBase, y
        tay
        lda tgtHp, x
        beq !next+
        lda tgtSnipe, y
        beq !next+
        jsr snipeAt
        bcs !done+
!next:  inc snipeI
        lda snipeI
        cmp snipeN
        bcc !+
        lda #0
        sta snipeI
!:      dec snipeK
        bne !try-
!done:  rts

// Y = doelwit (tabelindex). Schiet op een levende soldaat binnen bereik; C=1 als er geschoten is.
snipeAt:
        sty snipeY
        lda tgtX0, y                // midden van het nest
        clc
        adc tgtX1, y
        ror
        sta snipeCX
        lda tgtY0, y
        clc
        adc tgtY1, y
        ror
        sta snipeCY
        jsr random                  // een willekeurige levende soldaat binnen bereik
        and #3
        cmp #3
        bne !+
        lda #0
!:      tax
        lda #3
        sta snipeK2
!s:     lda sqAlive, x
        beq !n+
        lda sqX, x
        sec
        sbc snipeCX
        bcs !+
        eor #$ff
        adc #1
!:      cmp #SNIPE_RX
        bcs !n+
        lda sqY, x
        sec
        sbc snipeCY
        bcs !+
        eor #$ff
        adc #1
!:      cmp #SNIPE_RY
        bcc !got+
!n:     inx
        cpx #3
        bne !+
        ldx #0
!:      dec snipeK2
        bne !s-
        clc
        rts
!got:   stx snipeK2                 // mikpunt: de borst, -2..+1 ernaast
        jsr random
        and #3
        sec
        sbc #2
        clc
        ldx snipeK2
        adc sqX, x
        sta t2
        lda sqY, x
        sec
        sbc #4
        sta t3
        ldy snipeY                  // begin: het mikpunt, ingeklemd tot net buiten het nest
        lda t2
        cmp tgtX0, y
        bcs !+
        lda tgtX0, y
        sbc #1                      // C=0: -2
        jmp !x+
!:      cmp tgtX1, y
        bcc !x+
        lda tgtX1, y
        adc #0                      // C=1: +1
!x:     sta t0
        lda t3
        cmp tgtY0, y
        bcs !+
        lda tgtY0, y
        sbc #1
        jmp !y+
!:      cmp tgtY1, y
        bcc !y+
        lda tgtY1, y
        adc #0
!y:     sta t1
        lda t0                      // ligt het begin nog in het nest (soldaat recht ervoor of erachter)?
        cmp tgtX0, y                // dan alleen in y naar buiten; in x is het al goed
        bcc !ok+
        cmp tgtX1, y
        bcs !ok+
        lda t1
        cmp tgtY0, y
        bcc !ok+
        cmp tgtY1, y
        bcs !ok+
        clc                         // de soldaat staat in het nest: kan niet
        rts
!ok:    ldy #7                      // vrij kogelslot 4-7
!:      lda bLife, y
        beq !free+
        dey
        cpy #3
        bne !-
        clc
        rts
!free:  tya
        tax
        lda #$ff
        jsr fireBullet
        lda #90                     // ver
        sta bLife, x
        lda #1
        jsr sfxPlay
        sec
        rts

snipeT:     .byte 60
snipeN:     .byte 0
snipeI:     .byte 0
snipeK:     .byte 0
snipeK2:    .byte 0
snipeY:     .byte 0
snipeCX:    .byte 0
snipeCY:    .byte 0
