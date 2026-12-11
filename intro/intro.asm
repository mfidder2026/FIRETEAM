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
!t:     lda titel, x
        sta $0400 + RIJ_TITEL * 40 + INTRO_KOLOM_TITEL, x
        lda #INTRO_P0
        sta $d800 + RIJ_TITEL * 40 + INTRO_KOLOM_TITEL, x
        inx
        cpx #INTRO_TITEL.size()
        bne !t-
        }
        .if (INTRO_ONDERTITEL.size() > 0) {
        ldx #0
!o:     lda ondertitel, x
        sta $0400 + RIJ_ONDER * 40 + INTRO_KOLOM_ONDER, x
        lda #INTRO_KLEUR_ONDER
        sta $d800 + RIJ_ONDER * 40 + INTRO_KOLOM_ONDER, x
        inx
        cpx #INTRO_ONDERTITEL.size()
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
        jmp *

irqTekst:                           // regel 205: tekststand voor rij 20-24
        lda #$1b
        sta $d011
        lda #$08
        sta $d016
        lda #$15                    // scherm $0400, ROM-tekens (hoofdletters)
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
scrollTekst: .text INTRO_SCROLL
        .byte 0
#endif

titel:      .text INTRO_TITEL
ondertitel: .text INTRO_ONDERTITEL
palet:      .byte INTRO_P0, INTRO_P1, INTRO_P2, INTRO_P3, INTRO_P4, INTRO_P5, INTRO_P6, INTRO_P7
flitsKleur: .byte INTRO_FLITS_KICK, INTRO_FLITS_SNARE
teller:     .byte 0
stap:       .byte 0
flits:      .byte 0
scrollD016: .byte INTRO_D016_SCROLL

.errorif (* > $4c00), "code en teksten lopen in de kleur-RAM-bron op $4c00: maak de scrolltekst korter"
*=$4c00 "KleurBron"
kleurBron:  .fill pic.getColorRamSize(), pic.getColorRam(i)
*=$0c00 "Kleuren"
            .fill pic.getScreenRamSize(), pic.getScreenRam(i)
*=$2000 "Bitmap"
            .fill pic.getBitmapSize(), pic.getBitmap(i)

#import "muziek_intro.asm"
