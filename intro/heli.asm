// heli.asm — de helikopterscène aan het begin van de intro van FIRETEAM (eigen ontwerp; kaart en sprites: tools/heli.py)
//
// Een transporthelikopter vliegt van bovenaf gezien over oerwoud en een rivier naar een open plek, landt, zet het team
// af en vertrekt weer. Vuur of spatie slaat de scène over. Daarna gaat de intro verder met het plaatje.
//
// Beeld: VIC-bank 1. Tekstscherm multicolor met de tekenset van het spel; de kaart (40 x KAART_H) scrolt verticaal.
// Twee schermen (A $5800, B $5c00): het verborgen scherm wordt in stukjes van 9 rijen alvast met de volgende rij
// klaargezet; bij een nieuwe tekenrij wisselen de IRQ $d018 en $d011 tegelijk. Kleur-RAM is overal gelijk (8 | 6).
// Raster-IRQ op regel 250: scroll, scherm, sprites uit de schaduwregisters, kleuren en het rotorgeluid.
//
// Sprites: 0 rotor (hires, vergroot), 1 glans (hires), 2-3 romp (multicolor), 4-6 het team, 7 schaduw (hires, vergroot).
// Lagere nummers liggen voor hogere: rotor boven alles, het team onder de romp (komt uit de deur), schaduw onderop.
//
// Beweging: elke 'as' (camera, helikopter x/y/hoogte, volume, x/y van drie soldaten) zoekt een doel: de snelheid groeit
// met 'acc' per beeld tot 'vmax' en remt af als (doel - plaats) >> 'shift' kleiner wordt (zacht stoppen).
// Het draaiboek (heliScript) zet doelen en wacht een aantal beelden.
//
// Geheugen: $5800-$5fff schermen, $6000-$67ff tekenset (kopie van het spel), $6800-$6fbf sprites, $7000 code en data,
// $8000 de kaart. Zeropage: $22-$25 en $fb-$fe (de intro gebruikt ze niet; de BASIC is al klaar).

#import "heli_const.inc"
#import "../game/gfx/gfxconst.inc"

.const H_SCR_A = $5800
.const H_SCR_B = $5c00
.const H_CHARS = $6000
.const H_SPR = $6800
.const H_KAART = $8000
.const H_PTR0 = (H_SPR - $4000) / 64
.const H_D018_A = ((H_SCR_A - $4000) / $400) * 16 + ((H_CHARS - $4000) / $800) * 2
.const H_D018_B = ((H_SCR_B - $4000) / $400) * 16 + ((H_CHARS - $4000) / $800) * 2
.const H_LIJN = 250
.const CAM_START = (KAART_H - 25) * 8
.const H_KLEUR_RAM = 8 | 6

.const HC_ROTOR = 0
.const HC_GLANS = 15
.const HC_ROMP = 12
.const HC_TEAM = 8
.const HC_SCHADUW = 9

// assen
.const AX_CAM = 0
.const AX_HX = 1
.const AX_HY = 2
.const AX_HOOG = 3
.const AX_VOL = 4
.const AX_S = 5                     // soldaat i: x = AX_S + 2i, y = AX_S + 2i + 1
.const N_AS = 11

.const zScript = $22
.const zT = $24
.const zSrc = $fb
.const zDst = $fd

// draaiboek
.const OP_EINDE = 0
.const OP_WACHT = 1
.const OP_NAAR = 2
.const OP_ZET = 3
.const OP_TOON = 4
.const OP_HOUDING = 5
.const OP_FADE = 6
.const OP_ANKER = 7
.macro Wacht(n) { .byte OP_WACHT, n }
.macro Naar(ax, t, v, a, s) {
        .var tt = (t + $10000) & $ffff
        .var vv = round(v * 256)
        .byte OP_NAAR, ax, <tt, >tt, <vv, >vv, round(a * 256), s
}
.macro Zet(ax, p) {
        .var pp = (p + $10000) & $ffff
        .byte OP_ZET, ax, <pp, >pp
}
.macro Toon(i, x, y) { .byte OP_TOON, i, <x, >x, y }
.macro Houding(i, f) { .byte OP_HOUDING, i, f + 1 }
.macro Fade(r) { .byte OP_FADE, r & $ff }
.macro Anker() { .byte OP_ANKER }
.macro Einde() { .byte OP_EINDE }
.macro Soldaat(i, x, y, v) {
        Naar(AX_S + 2 * i, x, v, 0.2, 3)
        Naar(AX_S + 2 * i + 1, y, v, 0.2, 3)
}

.var heliTekens = LoadBinary("../game/gfx/charset.bin")
.var heliSprites = LoadBinary("heli_sprites.bin")
.var heliKaart = LoadBinary("heli_kaart.bin")
*=H_CHARS "HeliTekens"
        .fill heliTekens.getSize(), heliTekens.get(i)
*=H_SPR "HeliSprites"
        .fill heliSprites.getSize(), heliSprites.get(i)
*=H_KAART "HeliKaart"
        .fill heliKaart.getSize(), heliKaart.get(i)

*=$7000 "HeliCode"
heliScene:
        lda $dd00                   // VIC-bank 1
        and #$fc
        ora #2
        sta $dd00
        lda #0
        sta $d015
        sta $d020
        sta $d021
        sta $d01b                   // sprites voor de achtergrond
        lda #$0b                    // beeld uit tot de eerste IRQ
        sta $d011
        lda #$7c                    // multicolor: romp en team
        sta $d01c
        lda #$81                    // rotor en schaduw vergroot
        sta $d01d
        sta $d017
        lda #0
        sta $d026
        lda #$18
        sta $d016
        ldx #$18                    // geluid
        lda #0
!:      sta $d400, x
        dex
        bpl !-
        lda #$00                    // stem 1: ruis, laag, door het filter: de slag van de rotorbladen
        sta $d400
        lda #$0a
        sta $d401
        lda #$03
        sta $d405
        lda #$04
        sta $d406
        lda #$00                    // stem 2: de motor, een lage brom (75 Hz) door hetzelfde filter (geen hoge fluittoon)
        sta $d407
        lda #$05
        sta $d408
        lda #$00
        sta $d40c
        lda #$50
        sta $d40d
        lda #$11
        sta $d40b
        lda #$00
        sta $d415
        lda #$28
        sta $d416
        lda #$53                    // filter op stem 1 en 2
        sta $d417
        ldx #heliVarsEind - heliVars - 1
        lda #0
!:      sta heliVars, x
        dex
        bpl !-
        lda #<heliScript
        sta zScript
        lda #>heliScript
        sta zScript + 1
        jsr zetKleuren
        jsr draaiboek               // beginstand (tot de eerste Wacht)
        jsr assen
        lda as_posL + AX_CAM        // eerste scherm: A
        sta zT
        lda as_posH + AX_CAM
        jsr camRij
        sta prepRij
        sta toonRij
        lda #1
        sta bufNa                   // tekenen gaat in bufNa ^ 1 = A
        lda #25
        jsr tekenRijen
        lda #0
        sta bufNa
        sta toonBuf
        dec prepRij                 // volgende: de rij erboven
        lda #0
        sta prepVolgende
        lda #H_D018_A
        sta nextD018
        jsr camera
        jsr sprites
        lda #<heliIrq
        sta $0314
        lda #>heliIrq
        sta $0315
        lda #H_LIJN
        sta $d012
        lda #1
        sta $d01a
        asl $d019
        cli

!lus:   lda beeld
!:      cmp beeld
        beq !-
        jsr voorbereiden
        jsr draaiboek
        jsr assen
        jsr camera
        jsr sprites
        jsr fade
        jsr water
        jsr knop
        bne !einde+
        lda klaar
        beq !lus-
!einde: sei
        lda #$0b                    // beeld uit tot het plaatje klaarstaat (anders een paar beelden rommel)
        sta $d011
        lda #0
        sta $d020
        sta $d01a
        sta $d015
        sta $d01c
        sta $d01d
        sta $d017
        ldx #$18
!:      sta $d400, x
        dex
        bpl !-
        asl $d019
        lda $dd00                   // terug naar VIC-bank 0
        ora #3
        sta $dd00
!:      jsr knop                    // wacht tot vuur en spatie los zijn
        bne !-
        rts

knop:                               // uit: A <> 0 als vuur (poort 2) of spatie ingedrukt is
        lda $dc00
        and #$10
        beq !ja+
        lda #$7f
        sta $dc00
        lda $dc01
        ldx #$ff
        stx $dc00
        and #$10
        beq !ja+
        lda #0
        rts
!ja:    lda #1
        rts

// ---------------------------------------------------------------- IRQ (regel 250)
heliIrq:
        lda nextD011
        sta $d011
        lda nextD018
        sta $d018
        lda bufNa
        sta toonBuf
        ldx #15
!:      lda sprXY, x
        sta $d000, x
        dex
        bpl !-
        lda sprMSB
        sta $d010
        lda sprAan
        sta $d015
        ldx #7
!:      lda sprPtr, x
        sta H_SCR_A + $3f8, x
        sta H_SCR_B + $3f8, x
        lda sprKl, x
        sta $d027, x
        dex
        bpl !-
        lda kBg
        sta $d021
        lda kMc1
        sta $d022
        lda kMc2
        sta $d023
        lda kSpr1
        sta $d025
        jsr geluid
        inc beeld
        asl $d019
        jmp $ea81

geluid:                             // de slag van de bladen: elke 5 beelden een korte ruisstoot (2 aan, 3 uit)
        lda as_posL + AX_VOL
        cmp #16
        bcc !+
        lda #15
!:      ora #$10                    // laagdoorlaatfilter
        sta $d418
        dec slagT
        bpl !+
        lda #4
        sta slagT
        lda #$81
        sta $d404
        rts
!:      lda slagT
        cmp #2
        bne !+
        lda #$80
        sta $d404
!:      rts

// ---------------------------------------------------------------- draaiboek
draaiboek:
        lda wachtT
        beq !lees+
        dec wachtT
        rts
!lees:  ldy #0
        lda (zScript), y
        bne !+
        lda #1                      // EINDE
        sta klaar
        rts
!:      cmp #OP_WACHT
        bne !+
        iny
        lda (zScript), y
        sta wachtT
        lda #2
        jmp verder
!:      cmp #OP_NAAR
        bne !+
        iny
        lda (zScript), y
        tax
        iny
        lda (zScript), y
        sta as_tgtL, x
        iny
        lda (zScript), y
        sta as_tgtH, x
        iny
        lda (zScript), y
        sta as_vmaxF, x
        iny
        lda (zScript), y
        sta as_vmaxH, x
        iny
        lda (zScript), y
        sta as_acc, x
        iny
        lda (zScript), y
        sta as_shift, x
        lda #8
        jsr verder
        jmp !lees-
!:      cmp #OP_ZET
        bne !+
        iny
        lda (zScript), y
        tax
        iny
        lda (zScript), y
        sta as_posL, x
        sta as_tgtL, x
        iny
        lda (zScript), y
        sta as_posH, x
        sta as_tgtH, x
        lda #0
        sta as_posF, x
        sta as_velF, x
        sta as_velH, x
        lda #4
        jsr verder
        jmp !lees-
!:      cmp #OP_TOON
        bne !+
        iny
        lda (zScript), y            // soldaat i: x (2 bytes), y (1 byte); stilstaand op die plek
        tax
        lda #1
        sta zicht, x
        txa
        asl
        adc #AX_S
        tax
        iny
        lda (zScript), y
        sta as_posL, x
        sta as_tgtL, x
        iny
        lda (zScript), y
        sta as_posH, x
        sta as_tgtH, x
        iny
        lda (zScript), y
        sta as_posL + 1, x
        sta as_tgtL + 1, x
        lda #0
        sta as_posH + 1, x
        sta as_tgtH + 1, x
        sta as_posF, x
        sta as_posF + 1, x
        sta as_velF, x
        sta as_velH, x
        sta as_velF + 1, x
        sta as_velH + 1, x
        lda #5
        jsr verder
        jmp !lees-
!:      cmp #OP_HOUDING
        bne !+
        iny
        lda (zScript), y
        tax
        iny
        lda (zScript), y
        sta houding, x
        lda #3
        jsr verder
        jmp !lees-
!:      cmp #OP_FADE
        bne !+
        iny
        lda (zScript), y
        sta fadeRicht
        lda #0
        sta fadeT
        lda #2
        jsr verder
        jmp !lees-
!:      cmp #OP_ANKER               // de helikopter hangt voortaan aan de grond: y += camera, snelheid += camera
        bne !+
        lda #1
        sta heliWereld
        clc
        lda as_posL + AX_HY
        adc as_posL + AX_CAM
        sta as_posL + AX_HY
        lda as_posH + AX_HY
        adc as_posH + AX_CAM
        sta as_posH + AX_HY
        clc
        lda as_velF + AX_HY
        adc as_velF + AX_CAM
        sta as_velF + AX_HY
        lda as_velH + AX_HY
        adc as_velH + AX_CAM
        sta as_velH + AX_HY
        lda #1
        jsr verder
        jmp !lees-
!:      lda #1                      // onbekend: stop
        sta klaar
        rts
verder: clc
        adc zScript
        sta zScript
        bcc !+
        inc zScript + 1
!:      rts

// ---------------------------------------------------------------- assen
assen:
        ldx #N_AS - 1
!:      jsr as1
        dex
        bpl !-
        rts

as1:    sec                         // D = doel * 256 - plaats (24 bits, 1/256 pixel)
        lda #0
        sbc as_posF, x
        sta d0
        lda as_tgtL, x
        sbc as_posL, x
        sta d1
        lda as_tgtH, x
        sbc as_posH, x
        sta d2
        ldy as_shift, x             // gewenste snelheid = D >> shift
        beq !sh+
!:      lda d2
        asl
        ror d2
        ror d1
        ror d0
        dey
        bne !-
!sh:    lda d2
        sta teken
        bpl !+
        sec
        lda #0
        sbc d0
        sta d0
        lda #0
        sbc d1
        sta d1
        lda #0
        sbc d2
        sta d2
!:      lda d2                      // begrenzen op vmax
        bne !max+
        lda d1
        cmp as_vmaxH, x
        bcc !ok+
        bne !max+
        lda d0
        cmp as_vmaxF, x
        bcc !ok+
!max:   lda as_vmaxF, x
        sta d0
        lda as_vmaxH, x
        sta d1
!ok:    lda teken
        bpl !+
        sec
        lda #0
        sbc d0
        sta d0
        lda #0
        sbc d1
        sta d1
!:      sec                         // e = gewenst - snelheid
        lda d0
        sbc as_velF, x
        sta e0
        lda d1
        sbc as_velH, x
        sta e1
        lda as_velH, x              // zelfde richting en gewenst niet sneller: meteen overnemen (afremmen)
        eor d1
        bmi !versnel+
        lda as_velH, x
        bmi !negv+
        lda e1
        bmi !zet+
        ora e0
        beq !zet+
        jmp !versnel+
!negv:  lda e1
        bpl !zet+
!versnel:
        lda e1                      // anders: snelheid += e, hoogstens acc
        bmi !min+
        bne !plus+
        lda e0
        cmp as_acc, x
        bcc !zet+
        beq !zet+
!plus:  clc
        lda as_velF, x
        adc as_acc, x
        sta as_velF, x
        lda as_velH, x
        adc #0
        sta as_velH, x
        jmp !beweeg+
!min:   cmp #$ff
        bne !minus+
        lda #0
        sec
        sbc e0
        beq !minus+
        cmp as_acc, x
        bcc !zet+
        beq !zet+
!minus: sec
        lda as_velF, x
        sbc as_acc, x
        sta as_velF, x
        lda as_velH, x
        sbc #0
        sta as_velH, x
        jmp !beweeg+
!zet:   lda d0
        sta as_velF, x
        lda d1
        sta as_velH, x
!beweeg:
        ldy #0
        lda as_velH, x
        bpl !+
        dey
!:      clc
        lda as_posF, x
        adc as_velF, x
        sta as_posF, x
        lda as_posL, x
        adc as_velH, x
        sta as_posL, x
        tya
        adc as_posH, x
        sta as_posH, x
        rts

// ---------------------------------------------------------------- scrollen
camRij:                             // in: zT = camera laag, A = hoog; uit: A = tekenrij (camera / 8)
        sta zT + 1
        lda zT
        lsr zT + 1
        ror
        lsr zT + 1
        ror
        lsr zT + 1
        ror
        rts

camera:
        lda as_posL + AX_CAM
        sta zT
        and #7
        eor #7
        ora #$10                    // 24 rijen, beeld aan, tekstmodus
        sta nextD011
        lda as_posH + AX_CAM
        jsr camRij
        cmp toonRij
        beq !uit+
        sta nieuweRij
        cmp prepRij
        bne !sync+
        lda prepVolgende
        cmp #25
        beq !wissel+
        bne !rest+
!sync:  lda nieuweRij               // (komt niet voor bij gewone snelheden) alles nu tekenen
        sta prepRij
        lda #0
        sta prepVolgende
!rest:  lda #25
        jsr tekenRijen
!wissel:
        lda bufNa
        eor #1
        sta bufNa
        tax
        lda d018Tab, x
        sta nextD018
        lda nieuweRij
        sta toonRij
        sec
        sbc #1
        sta prepRij                 // rij 0 bovenaan: prepRij = $ff, wordt nooit gebruikt
        lda #0
        sta prepVolgende
!uit:   rts

voorbereiden:                       // elk beeld 9 rijen van het verborgen scherm, als er geen wissel onderweg is
        lda toonBuf
        cmp bufNa
        bne !uit+
        lda prepRij
        cmp #KAART_H
        bcs !uit+
        lda #9
        jmp tekenRijen
!uit:   rts

tekenRijen:                         // in: A = hoogstens zoveel rijen; tekent rij prepVolgende.. van kaartrij prepRij+..
        sta tel
!rij:   lda prepVolgende
        cmp #25
        bcs !uit+
        clc
        adc prepRij
        tax
        lda kaartLo, x
        sta zSrc
        lda kaartHi, x
        sta zSrc + 1
        ldx prepVolgende
        lda bufNa
        bne !a+                     // bufNa = 1: teken in A
        lda schermBLo, x
        sta zDst
        lda schermBHi, x
        sta zDst + 1
        jmp !k+
!a:     lda schermALo, x
        sta zDst
        lda schermAHi, x
        sta zDst + 1
!k:     ldy #39
!:      lda (zSrc), y
        sta (zDst), y
        dey
        bpl !-
        inc prepVolgende
        dec tel
        bne !rij-
!uit:   rts

// ---------------------------------------------------------------- sprites
// VIC-plaats: X = 24 + schermx, Y = 55 + schermy (24 rijen: de bovenste zichtbare lijn is 55)
sprites:
        inc rotorF
        lda rotorF
        cmp #6
        bcc !+
        lda #0
        sta rotorF
!:      inc staartF
        lda staartF
        cmp #3
        bcc !+
        lda #0
        sta staartF
!:      lda #$8f                    // helikopter altijd aan (buiten beeld: Y = 0)
        sta sprAan
        lda as_posL + AX_HY         // hy op het scherm
        sta hy
        lda as_posH + AX_HY
        sta hy + 1
        lda heliWereld
        beq !+
        sec
        lda hy
        sbc as_posL + AX_CAM
        sta hy
        lda hy + 1
        sbc as_posH + AX_CAM
        sta hy + 1
!:      lda as_posL + AX_HX
        sta hx
        lda as_posH + AX_HX
        sta hx + 1
        // 0 rotor: (hx, hy + 34)
        lda hx
        sta sx
        lda hx + 1
        sta sx + 1
        lda #34
        jsr syHy
        ldx #0
        jsr zetSprite
        lda #H_PTR0 + HS_ROTOR0
        clc
        adc rotorF
        sta sprPtr + 0
        // 1 glans en 2 romp boven: (hx + 12, hy + 36); 3 romp onder: (hx + 12, hy + 57)
        clc
        lda hx
        adc #12
        sta sx
        lda hx + 1
        adc #0
        sta sx + 1
        lda #36
        jsr syHy
        ldx #1
        jsr zetSprite
        ldx #2
        jsr zetSprite
        lda #57
        jsr syHy
        ldx #3
        jsr zetSprite
        lda #H_PTR0 + HS_GLANS
        sta sprPtr + 1
        lda #H_PTR0 + HS_ROMP_BOVEN
        sta sprPtr + 2
        lda #H_PTR0 + HS_ROMP_ONDER0
        clc
        adc staartF
        sta sprPtr + 3
        // 7 schaduw: (hx + hoogte, hy + 34 + hoogte * 3/4)
        lda as_posL + AX_HOOG
        sta zT
        clc
        adc hx
        sta sx
        lda hx + 1
        adc #0
        sta sx + 1
        lda zT
        lsr
        sta zT + 1
        lsr
        clc
        adc zT + 1
        adc #34
        jsr syHy
        ldx #7
        jsr zetSprite
        lda #H_PTR0 + HS_SCHADUW
        sta sprPtr + 7
        // 4-6 het team
        ldx #0
!sol:   stx sNr
        lda zicht, x
        bne !+
        jmp !volgende+
!:      lda sprAan
        ora bitTab + 4, x
        sta sprAan
        txa
        asl
        clc
        adc #AX_S
        tay                         // y = as van x, y + 1 = as van y
        clc                         // plaats: (x + 12, y - camera + 37)
        lda as_posL, y
        adc #12
        sta sx
        lda as_posH, y
        adc #0
        sta sx + 1
        sec
        lda as_posL + 1, y
        sbc as_posL + AX_CAM
        sta sy
        lda as_posH + 1, y
        sbc as_posH + AX_CAM
        sta sy + 1
        clc
        lda sy
        adc #37
        sta sy
        lda sy + 1
        adc #0
        sta sy + 1
        txa
        clc
        adc #4
        tax
        jsr zetSprite
        ldx sNr                     // beeld: lopen in de richting van de grootste snelheid, anders de houding
        txa
        asl
        clc
        adc #AX_S
        tay
        lda as_velF, y
        sta zT
        lda as_velH, y
        jsr abs16
        sta ax1
        lda zT
        sta ax0
        lda as_velF + 1, y
        sta zT
        lda as_velH + 1, y
        jsr abs16
        sta ay1
        lda zT
        sta ay0
        lda ax1                     // beweegt hij? (een van beide >= 1/4 pixel per beeld)
        ora ay1
        bne !loopt+
        lda ax0
        cmp #$40
        bcs !loopt+
        lda ay0
        cmp #$40
        bcs !loopt+
        lda houding, x              // stilstaan
        beq !staan+
        sec
        sbc #1
        jmp !ptr+
!staan: ldy richting, x
        lda richtingBeeld, y
        jmp !ptr+
!loopt: lda ay1                     // |vx| > |vy| ?
        cmp ax1
        bcc !hor+
        bne !ver+
        lda ay0
        cmp ax0
        bcc !hor+
!ver:   lda as_velH + 1, y
        bmi !op+
        lda #0                      // omlaag
        beq !r+
!op:    lda #1
        bne !r+
!hor:   lda as_velH, y
        bmi !li+
        lda #3                      // rechts
        bne !r+
!li:    lda #2
!r:     sta richting, x
        tay
        lda beeld
        lsr
        lsr
        lsr
        and #3
        tax
        lda loopStap, x
        clc
        adc richtingBeeld, y
        ldx sNr
!ptr:   clc
        adc #H_PTR0
        sta sprPtr + 4, x
!volgende:
        inx
        cpx #3
        beq !+
        jmp !sol-
!:      rts

abs16:                              // in: A = hoog, zT = laag; uit: A = hoog van |waarde|, zT = laag
        bpl !+
        eor #$ff
        pha
        lda zT
        eor #$ff
        clc
        adc #1
        sta zT
        pla
        adc #0
!:      rts

syHy:                               // sy = hy + A
        clc
        adc hy
        sta sy
        lda hy + 1
        adc #0
        sta sy + 1
        rts

zetSprite:                          // in: x = sprite, sx/sy = VIC-plaats (16 bits); buiten 0-255 verticaal: Y = 0
        txa
        asl
        tay
        lda sx
        sta sprXY, y
        lda sy + 1
        bne !weg+
        lda sy
        sta sprXY + 1, y
        jmp !msb+
!weg:   lda #0
        sta sprXY + 1, y
!msb:   lda sx + 1
        and #1
        beq !laag+
        lda sprMSB
        ora bitTab, x
        sta sprMSB
        rts
!laag:  lda bitTab, x
        eor #$ff
        and sprMSB
        sta sprMSB
        rts

// ---------------------------------------------------------------- kleuren (in- en uitfaden)
fade:   lda fadeRicht
        beq !uit+
        inc fadeT
        lda fadeT
        and #3
        bne !uit+
        lda fadeNiv
        clc
        adc fadeRicht
        bmi !stop+
        cmp #4
        bcs !stop+
        sta fadeNiv
        jmp zetKleuren
!stop:  lda #0
        sta fadeRicht
!uit:   rts

zetKleuren:
        lda #COL_BG
        jsr fk
        sta kBg
        lda #COL_MC1
        jsr fk
        sta kMc1
        lda #COL_MC2
        jsr fk
        sta kMc2
        lda #COL_SPR_MC1
        jsr fk
        sta kSpr1
        ldx #7
!:      stx zT
        lda sprBasis, x
        jsr fk
        ldx zT
        sta sprKl, x
        dex
        bpl !-
        lda #COL_CRAM
        jsr fk
        ora #8
        ldx #0
!:      sta $d800, x
        sta $d900, x
        sta $da00, x
        sta $dae8, x
        inx
        bne !-
        rts
fk:     asl                         // A = kleur -> die kleur op fadeNiv
        asl
        ora fadeNiv
        tay
        lda fadeTab, y
        rts

// ---------------------------------------------------------------- water (zoals in het spel)
water:  lda beeld
        and #1
        bne !uit+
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
!:      lda H_CHARS + CH_WATER0 * 8, y
        pha
        lda waterAnim, y
        sta H_CHARS + CH_WATER0 * 8, y
        pla
        sta waterAnim, y
        iny
        dex
        bne !-
!uit:   rts

// ---------------------------------------------------------------- het draaiboek (50 beelden per seconde)
// Helikopter: eerst in schermcoördinaten (hij hangt in beeld terwijl het land onder hem door schuift), na Anker()
// in kaartcoördinaten (hij vliegt naar de landingsplaats en blijft daar, hoe de camera ook nog uitloopt).
heliScript:
        Zet(AX_CAM, CAM_START)
        Zet(AX_HX, 150)
        Zet(AX_HY, 250)
        Zet(AX_HOOG, 40)
        Zet(AX_VOL, 0)
        Fade(1)
        Naar(AX_VOL, 15, 0.15, 0.004, 4)
        Naar(AX_CAM, 0, 1.5, 0.012, 6)
        Naar(AX_HY, 136, 1.2, 0.03, 5)
        Wacht(90)
        Naar(AX_HX, 170, 0.3, 0.004, 5)       // zachtjes slingeren
        Wacht(130)
        Naar(AX_HX, 150, 0.3, 0.004, 5)
        Wacht(130)
        Naar(AX_HX, LZ_X, 0.25, 0.004, 5)
        Wacht(40)
        Anker()
        Naar(AX_HY, LZ_Y, 1.6, 0.01, 5)       // naar de landingsplaats
        Wacht(150)
        Naar(AX_HOOG, 0, 0.35, 0.004, 5)      // dalen: de schaduw schuift onder de helikopter
        Naar(AX_VOL, 12, 0.05, 0.002, 4)
        Wacht(150)
        Toon(0, LZ_X - 9, LZ_Y + 4)            // het team springt eruit
        Soldaat(0, 76, 64, 1.0)
        Houding(0, HS_T_SCHIET1)
        Wacht(18)
        Toon(1, LZ_X + 9, LZ_Y + 4)
        Soldaat(1, 244, 64, 1.0)
        Houding(1, HS_T_SCHIET1)
        Wacht(18)
        Toon(2, LZ_X - 9, LZ_Y + 4)
        Soldaat(2, 84, 134, 1.0)
        Houding(2, HS_T_SCHIET0)
        Wacht(80)
        Naar(AX_HOOG, 40, 0.5, 0.006, 5)      // opstijgen
        Naar(AX_VOL, 15, 0.1, 0.004, 4)
        Wacht(50)
        Naar(AX_HY, -110, 2.2, 0.02, 4)       // en weg, naar het noorden
        Wacht(40)
        Naar(AX_VOL, 0, 0.1, 0.002, 4)
        Wacht(110)
        Fade(-1)
        Wacht(20)
        Einde()

// ---------------------------------------------------------------- tabellen en variabelen
d018Tab:        .byte H_D018_A, H_D018_B
schermALo:      .fill 25, <(H_SCR_A + i * 40)
schermAHi:      .fill 25, >(H_SCR_A + i * 40)
schermBLo:      .fill 25, <(H_SCR_B + i * 40)
schermBHi:      .fill 25, >(H_SCR_B + i * 40)
kaartLo:        .fill KAART_H, <(H_KAART + i * KAART_W)
kaartHi:        .fill KAART_H, >(H_KAART + i * KAART_W)
bitTab:         .byte 1, 2, 4, 8, 16, 32, 64, 128
sprBasis:       .byte HC_ROTOR, HC_GLANS, HC_ROMP, HC_ROMP, HC_TEAM, HC_TEAM, HC_TEAM, HC_SCHADUW
richtingBeeld:  .byte HS_T_OMLAAG0, HS_T_OMHOOG0, HS_T_LINKS0, HS_T_RECHTS0
loopStap:       .byte 1, 0, 2, 0
fadeTab:        .byte 0, 0, 0, 0,   0, 12, 15, 1,   0, 9, 2, 2,    0, 11, 12, 3
                .byte 0, 6, 4, 4,   0, 9, 11, 5,    0, 0, 6, 6,    0, 12, 15, 7
                .byte 0, 9, 8, 8,   0, 0, 9, 9,     0, 9, 8, 10,   0, 0, 11, 11
                .byte 0, 11, 11, 12, 0, 11, 5, 13,  0, 6, 14, 14,  0, 11, 12, 15

heliVars:
as_posF:        .fill N_AS, 0
as_posL:        .fill N_AS, 0
as_posH:        .fill N_AS, 0
as_velF:        .fill N_AS, 0
as_velH:        .fill N_AS, 0
as_tgtL:        .fill N_AS, 0
as_tgtH:        .fill N_AS, 0
as_vmaxF:       .fill N_AS, 0
as_vmaxH:       .fill N_AS, 0
as_acc:         .fill N_AS, 0
as_shift:       .fill N_AS, 0
sprXY:          .fill 16, 0
sprPtr:         .fill 8, 0
sprKl:          .fill 8, 0
zicht:          .fill 3, 0
houding:        .fill 3, 0
richting:       .fill 3, 0
sprMSB:         .byte 0
sprAan:         .byte 0
nextD011:       .byte 0
nextD018:       .byte 0
bufNa:          .byte 0
toonBuf:        .byte 0
toonRij:        .byte 0
prepRij:        .byte 0
prepVolgende:   .byte 0
nieuweRij:      .byte 0
tel:            .byte 0
beeld:          .byte 0
wachtT:         .byte 0
klaar:          .byte 0
heliWereld:     .byte 0
fadeNiv:        .byte 0
fadeRicht:      .byte 0
fadeT:          .byte 0
kBg:            .byte 0
kMc1:           .byte 0
kMc2:           .byte 0
kSpr1:          .byte 0
rotorF:         .byte 0
staartF:        .byte 0
slagT:          .byte 0
waterIdx:       .byte 0
d0:             .byte 0
d1:             .byte 0
d2:             .byte 0
e0:             .byte 0
e1:             .byte 0
teken:          .byte 0
hx:             .word 0
hy:             .word 0
sx:             .word 0
sy:             .word 0
sNr:            .byte 0
ax0:            .byte 0
ax1:            .byte 0
ay0:            .byte 0
ay1:            .byte 0
heliVarsEind:
#import "../game/gfx/gfxtab.inc"
.errorif (* > H_KAART), "heli.asm: code en data lopen in de kaart op $8000"
