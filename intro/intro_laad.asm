// intro_laad.asm — kopie van intro.asm (intro-pakket van de skill) met één toevoeging voor FIRETEAM:
// vuur (joystick 2) of spatie laadt het spel "SPEL" (Engels: "GAME") en start het op $0810. Zie het blok "lader" na cli.
// Daarvoor speelt heli.asm de helikopterscène (VIC-bank 1, $5800-$8fff); daarna gaat het hieronder gewoon verder.
// De tekstregels gebruiken het stencilschrift van het spel (tools/font.py) op $0800, de titel dubbel hoog; "LADEN..."
// staat in VIC-bank 3 (scherm $cc00, tekens $c800), want het spel laadt over $0800 heen.
// Hieronder de oorspronkelijke kop van intro.asm:
// intro.asm — het intro-pakket van de skill c64-kickassembler (Kick Assembler 5, PAL). NIET zelf aanpassen:
// intro.py schrijft instellingen.asm (teksten, kleuren, effecten) en muziek_intro.asm (muziek) en bouwt alles.
//
// Scherm: rij 0-18 het plaatje (multicolor bitmap), rij 19 zwart (de naad), rij 20 de titel (de kleuren lopen),
// rij 22 de ondertitel, rij 24 een scrolltekst. Drie raster-IRQ's per beeld: regel 205 tekststand, 240 de scrollrij,
// 252 terug naar de bitmap; daar draaien ook de muziek en de effecten.
// Geheugen: $0400 tekstscherm, $0c00 kleuren van het plaatje, $1000-$1fff vrij (een SID), $2000 bitmap, $4000 code,
// $4c00 kleur-RAM-bron, $5000 muziek van muziek.py (een SID staat op zijn eigen adres).
.encoding "screencode_upper"
#import "instellingen.asm"
// taal: instellingen.asm (van intro.py) is Nederlands; -define ENGLISH zet er Engelse teksten voor in de plaats
#if ENGLISH
.const ONDERTITEL = "PRESS FIRE OR SPACE TO START"
.const KOLOM_ONDER = 6
.const SCROLLTEKST = "FIRETEAM ... AN ORIGINAL ACTION GAME FOR THE COMMODORE 64.     YOU LEAD A TEAM OF THREE SOLDIERS THROUGH SEVENTEEN MISSIONS: FROM THE TRAINING GROUND AND THE RIVER TO FREEING HOSTAGES, CAPTURING THE FLAG, HAMBURGER HILL, THE DESERT, THE SNOW AND THE CITY. AND THEN: STEALING A HELICOPTER, THE GREEN HELL OF THE JUNGLE, A TROPICAL ISLAND, THE TRENCHES, AN UNDERGROUND BUNKER THE RAIL YARD AND EVEN MARS, IN SPACE SUITS WITH LASERS.     MOVE THE CROSSHAIR WITH THE JOYSTICK IN PORT 2. TAP FIRE AND YOUR TEAM MOVES THERE. HOLD FIRE AND YOUR TEAM OPENS FIRE.     NO JOYSTICK? USE W A S D, RETURN AND SPACE.     WHOEVER FALLS IS REPLACED BY A NEW RECRUIT. THERE ARE THIRTY OF THEM ... TAKE GOOD CARE OF THEM.     MADE IN KICK ASSEMBLER, WITH ORIGINAL GRAPHICS AND ORIGINAL MUSIC.     PRESS FIRE OR SPACE TO LOAD THE GAME ...                                                  "
#else
.const ONDERTITEL = INTRO_ONDERTITEL
.const KOLOM_ONDER = INTRO_KOLOM_ONDER
.const SCROLLTEKST = INTRO_SCROLL
#endif
.var pic = LoadBinary("plaatje.kla", BF_KOALA)

.const RIJ_TITEL = 20
.const RIJ_ONDER = 22
.const RIJ_SCROLL = 24
.const SPLIT_TEKST = 51 + 19 * 8 + 2        // 205: in de zwarte rij 19, vóór de eerste regel van rij 20
.const SPLIT_SCROLL = 51 + 23 * 8 + 5       // 240: in de lege rij 23
.const SPLIT_ONDER = 252                    // onder het scherm

// #if (preprocessor) en niet .if: Kick Assembler zoekt ook in een .if-tak die niet geldt de namen op, en een label in
// .if { } is van buiten niet te zien. intro.py zet de #defines in instellingen.asm.
.macro MuziekInit() {
#if MUZIEK_MIDI
        jsr muziek_init
#endif
#if MUZIEK_SID
        lda #sid.startSong - 1
        jsr sid.init
#endif
}
.macro MuziekPlay() {
#if MUZIEK_MIDI
        jsr muziek_play
#endif
#if MUZIEK_SID
        jsr sid.play
#endif
}

BasicUpstart2(start)

*=$4000 "Code"
start:  sei
        lda #INTRO_01
        sta $01
        lda #$7f
        sta $dc0d                   // CIA-IRQ's uit: alleen raster-IRQ's
        lda $dc0d
        jsr heliScene               // FIRETEAM: eerst de helikopterscène (heli.asm)
        ldx #0                      // het stencilschrift naar $0800-$0bff
!f:     lda introSet, x
        sta $0800, x
        lda introSet + $100, x
        sta $0900, x
        lda introSet + $200, x
        sta $0a00, x
        lda introSet + $300, x
        sta $0b00, x
        inx
        bne !f-
        lda #0
        sta $d020
        sta $d021
        sta $d015                   // geen sprites
        ldx #0
!w:     lda #$20                    // tekstscherm leeg
        sta $0400, x
        sta $0500, x
        sta $0600, x
        sta $06e8, x
        inx
        bne !w-
!k:     lda kleurBron, x            // kleur-RAM van het plaatje, rij 0-18 (760 bytes)
        sta $d800, x
        lda kleurBron + $100, x
        sta $d900, x
        inx
        bne !k-
!k2:    lda kleurBron + $200, x
        sta $da00, x
        inx
        cpx #[19 * 40 - $200]
        bne !k2-
        ldx #39
        lda #0
!z:     sta $d800 + 19 * 40, x      // rij 19 zwart: de tekststand toont daar de bytes van $0c00 als tekens
        dex
        bpl !z-
        .if (INTRO_TITEL.size() > 0) {
        ldx #0
!t:     lda titel, x                // dubbel hoog: boven teken 64 + c, onder 96 + c
        cmp #$20
        beq !sp+
        ora #$40
        sta $0400 + RIJ_TITEL * 40 + INTRO_KOLOM_TITEL, x
        clc
        adc #$20
!sp:    sta $0400 + [RIJ_TITEL + 1] * 40 + INTRO_KOLOM_TITEL, x
        cmp #$20
        bne !+
        sta $0400 + RIJ_TITEL * 40 + INTRO_KOLOM_TITEL, x
!:      lda #INTRO_P0
        sta $d800 + RIJ_TITEL * 40 + INTRO_KOLOM_TITEL, x
        sta $d800 + [RIJ_TITEL + 1] * 40 + INTRO_KOLOM_TITEL, x
        inx
        cpx #INTRO_TITEL.size()
        bne !t-
        }
        .if (ONDERTITEL.size() > 0) {
        ldx #0
!o:     lda ondertitel, x
        sta $0400 + RIJ_ONDER * 40 + KOLOM_ONDER, x
        lda #INTRO_KLEUR_ONDER
        sta $d800 + RIJ_ONDER * 40 + KOLOM_ONDER, x
        inx
        cpx #ONDERTITEL.size()
        bne !o-
        }
        ldx #39
        lda #INTRO_KLEUR_SCROLL
!s:     sta $d800 + RIJ_SCROLL * 40, x
        dex
        bpl !s-
        MuziekInit()
        lda #<irqTekst
        sta $0314
        lda #>irqTekst
        sta $0315
        lda #SPLIT_TEKST
        sta $d012
        lda #$3b                    // bitmap aan, 25 rijen, yscroll 3, rasterbit 8 = 0
        sta $d011
        lda #$18                    // multicolor, 40 kolommen
        sta $d016
        lda #$38                    // scherm $0c00, bitmap $2000
        sta $d018
        lda #1
        sta $d01a
        asl $d019
        cli
        jmp wachtVuur

// ---------------------------------------------------------------- lader (toegevoegd voor FIRETEAM)
wachtVuur:
#if AUTOTEST
        inc autoT                   // testversie: na een paar seconden vanzelf verder
        bne !+
        inc autoT + 1
        bne !+
        inc autoT + 2
        lda autoT + 2
        cmp #2
        beq laadSpel
!:
#endif
        lda $dc00                   // joystick 2: vuur = bit 4 laag
        and #$10
        beq laadSpel
        lda #$7f                    // spatie: toetsenbordrij 7, bit 4
        sta $dc00
        lda $dc01
        ldx #$ff
        stx $dc00
        and #$10
        bne wachtVuur
.const LADER = $0334                // de lader: het spel vult $0801-$cfff en $e000-$fff9
laadSpel:
        sei
        ldx #laderEind - laderBron  // de lader naar $0334: het spel vult $0801-$cfff en $e000-$fff9
!:      lda laderBron - 1, x
        sta LADER - 1, x
        dex
        bne !-
        lda #$34                    // alles RAM: letters en scherm van "LADEN..." onder de I/O (VIC-bank 3)
        sta $01
!:      lda introSet, x             // de letters naar $d800
        sta $d800, x
        lda introSet + $100, x
        sta $d900, x
        lda #$20                    // scherm $dc00 leeg
        sta $dc00, x
        sta $dd00, x
        sta $de00, x
        sta $dee8, x
        inx
        bne !-
        ldx #laadTekstEind - laadTekst - 1
!:      lda laadTekst, x
        sta $dc00 + 12 * 40 + 20 - [laadTekstEind - laadTekst] / 2, x
        dex
        bpl !-
        lda #$37
        sta $01
        jmp LADER
laadTekst:
#if ENGLISH
        .text "LOADING..."
#else
        .text "LADEN..."
#endif
laadTekstEind:
#if AUTOTEST
autoT:  .byte 0, 0, 0
#endif

laderBron:
.pseudopc LADER {
        lda #$37                    // basic, io en kernal zichtbaar
        sta $01
        lda #0
        sta $d01a                   // raster-IRQ uit
        asl $d019
        sta $d418                   // geluid uit
        sta $d404
        sta $d40b
        sta $d412
        sta $d020
        sta $d021
        lda #$31                    // de gewone IRQ van de kernal terug
        sta $0314
        lda #$ea
        sta $0315
        lda #$0b                    // beeld uit tot het scherm klaarstaat
        sta $d011
        lda #$c8
        sta $d016
        lda #$76                    // scherm $dc00, tekens $d800: het stencilschrift
        sta $d018
        lda $dd00
        and #$fc                    // VIC-bank 3 ($c000-$ffff)
        sta $dd00
        lda #$81                    // CIA-timer-IRQ weer aan: de kernal verwacht hem
        sta $dc0d
        ldx #laadTekstEind - laadTekst - 1
        lda #13                     // kleur van "LADEN..."
!:      sta $d800 + 12 * 40 + 20 - [laadTekstEind - laadTekst] / 2, x
        dex
        bpl !-
        lda #$1b                    // tekststand
        sta $d011
        cli
        lda #naamEind - naam
        ldx #<naam
        ldy #>naam
        jsr $ffbd                   // SETNAM
        lda #1
        ldx $ba                     // het station waar de intro vandaan kwam (meestal 8)
        bne !+
        ldx #8
!:      ldy #1                      // laden op het adres uit het bestand ($0801)
        jsr $ffba                   // SETLFS
        lda #0
        jsr $ffd5                   // LOAD
        bcs laadFout
        lda #dataEind - dataNaam    // en de extra kaarten: DATA naar $e000 (RAM onder de KERNAL)
        ldx #<dataNaam
        ldy #>dataNaam
        jsr $ffbd                   // SETNAM
        lda #0
        jsr $ffd5                   // LOAD (zelfde station, adres uit het bestand)
        bcs laadFout
        lda #$0b                    // beeld uit, VIC-bank 0 terug: het spel zet zelf zijn scherm aan
        sta $d011
        lda $dd00
        ora #3
        sta $dd00
        jmp $0810                   // de vaste ingang van het spel
laadFout:
        lda #2                      // rode rand: SPEL niet gevonden
        sta $d020
        jmp laadFout
dataNaam: .byte $44, $41, $54, $41 // "DATA" in PETSCII
dataEind:
#if ENGLISH
naam:   .byte $47, $41, $4d, $45   // "GAME" in PETSCII (bestandsnamen zijn geen schermcodes)
#else
naam:   .byte $53, $50, $45, $4c   // "SPEL" in PETSCII (bestandsnamen zijn geen schermcodes)
#endif
naamEind:
}
laderEind:
.errorif laderEind - laderBron > $03fc - LADER, "lader past niet in $0334-$03fb"

irqTekst:                           // regel 205: tekststand voor rij 20-24
        lda #$1b
        sta $d011
        lda #$08
        sta $d016
        lda #$12                    // scherm $0400, tekens $0800: het stencilschrift
        sta $d018
        lda #<irqScroll
        sta $0314
        lda #>irqScroll
        sta $0315
        lda #SPLIT_SCROLL
        sta $d012
        asl $d019
        jmp $ea81

irqScroll:                          // regel 240: de scrollrij schuift (38 kolommen)
        lda scrollD016
        sta $d016
        lda #<irqOnder
        sta $0314
        lda #>irqOnder
        sta $0315
        lda #SPLIT_ONDER
        sta $d012
        asl $d019
        jmp $ea81

irqOnder:                           // regel 252: terug naar de bitmap, dan muziek en effecten
        lda #$3b
        sta $d011
        lda #$18
        sta $d016
        lda #$38
        sta $d018
        lda #<irqTekst
        sta $0314
        lda #>irqTekst
        sta $0315
        lda #SPLIT_TEKST
        sta $d012
        asl $d019
        MuziekPlay()
        jsr effecten
        jmp $ea81

effecten:
        .if (INTRO_TITEL.size() > 0) {
        inc teller                  // de titel: elke 4 beelden schuiven de kleuren één teken op
        lda teller
        lsr
        lsr
        sta stap
        ldx #0
!c:     txa
        clc
        adc stap
        and #7
        tay
        lda palet, y
        sta $d800 + RIJ_TITEL * 40 + INTRO_KOLOM_TITEL, x
        sta $d800 + [RIJ_TITEL + 1] * 40 + INTRO_KOLOM_TITEL, x
        inx
        cpx #INTRO_TITEL.size()
        bne !c-
        }
#if FLITS
        lda muziek_slag             // kick of snare: de rand 4 beelden in kleur ($d020 alleen bij een wissel)
        beq !geen+
        cmp #3
        bcs !geen+
        tax
        lda flitsKleur - 1, x
        sta $d020
        lda #4
        sta flits
!geen:  lda #0
        sta muziek_slag
        lda flits
        beq !rust+
        dec flits
        bne !rust+
        lda #0
        sta $d020
!rust:
#endif
#if BLIKSEM
        jsr bliksem
#endif
#if SCROLL
        jsr schuif
#endif
        rts

#if BLIKSEM
bliksem:                            // af en toe een dubbele flits van de achtergrond
        lda flitsStap
        bne !bezig+
        dec wacht
        bne !uit+
        lda #1
        sta flitsStap
!bezig: ldx flitsStap
        lda bliksemReeks - 1, x
        bmi !einde+
        sta $d021
        inc flitsStap
        rts
!einde: lda #0
        sta flitsStap
        jsr willekeur
        ora #$80                    // 128-255 beelden wachten: 2,5 tot 5 seconden
        sta wacht
!uit:   rts
willekeur:
        lda toeval
        asl
        bcc !+
        eor #$1d
!:      sta toeval
        rts
bliksemReeks: .byte 1, 1, 0, 0, 15, 1, 0, $ff
wacht:      .byte 100
flitsStap:  .byte 0
toeval:     .byte $a5
#endif

#if SCROLL
schuif:                             // de scrolltekst: pixels via $d016, per 8 pixels de tekens één plaats op
        lda scrollD016
        sec
        sbc #INTRO_SCROLLSNELHEID
        bcs !zet+
        adc #8
        sta scrollD016
        ldx #0
!s:     lda $0400 + RIJ_SCROLL * 40 + 1, x
        sta $0400 + RIJ_SCROLL * 40, x
        inx
        cpx #39
        bne !s-
scrollLees:
        lda scrollTekst             // het adres hier schuift mee door de tekst
        bne !teken+
        lda #<scrollTekst
        sta scrollLees + 1
        lda #>scrollTekst
        sta scrollLees + 2
        jmp scrollLees
!teken: sta $0400 + RIJ_SCROLL * 40 + 39
        inc scrollLees + 1
        bne !+
        inc scrollLees + 2
!:      rts
!zet:   sta scrollD016
        rts
scrollTekst: .text SCROLLTEKST
        .byte 0
#endif

titel:      .text INTRO_TITEL
ondertitel: .text ONDERTITEL
palet:      .byte INTRO_P0, INTRO_P1, INTRO_P2, INTRO_P3, INTRO_P4, INTRO_P5, INTRO_P6, INTRO_P7
flitsKleur: .byte INTRO_FLITS_KICK, INTRO_FLITS_SNARE
teller:     .byte 0
stap:       .byte 0
flits:      .byte 0
scrollD016: .byte INTRO_D016_SCROLL

// het stencilschrift van het spel: 0-63 gewone letters, 64-95 bovenhelft en 96-127 onderhelft van letter 0-31
.var spelSet = LoadBinary("../game/gfx/charset.bin")
introSet:
.for (var c = 0; c < 64; c++) {
    .for (var r = 0; r < 8; r++) .byte spelSet.get(c * 8 + r)
}
.for (var c = 0; c < 32; c++) {
    .byte 0
    .for (var r = 1; r < 8; r++) .byte spelSet.get(c * 8 + floor((r - 1) / 2))
}
.for (var c = 0; c < 32; c++) {
    .for (var r = 0; r < 7; r++) .byte spelSet.get(c * 8 + floor((r + 7) / 2))
    .byte 0
}

.errorif (* > $4c00), "code en teksten lopen in de kleur-RAM-bron op $4c00: maak de scrolltekst korter"
*=$4c00 "KleurBron"
kleurBron:  .fill pic.getColorRamSize(), pic.getColorRam(i)
*=$0c00 "Kleuren"
            .fill pic.getScreenRamSize(), pic.getScreenRam(i)
*=$2000 "Bitmap"
            .fill pic.getBitmapSize(), pic.getBitmap(i)

#import "muziek_intro.asm"
#import "heli.asm"                  // FIRETEAM: de helikopterscène
