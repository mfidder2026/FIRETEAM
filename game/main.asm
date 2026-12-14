// FIRETEAM — een eigen actiespel voor de C64 (Kick Assembler 5, PAL)
// main.asm: opstart, raster-IRQ, hulproutines, spelverloop. spel.asm: de missie zelf (scrollend veld).
// schermen.asm: titel, briefing en uitslag. Graphics en kaarten maken tools/gfx.py, logo.py en maps.py.
// Geheugen: $0810 code, $2000 sprites, $3000 menutekenset, $3800 speltekenset, $4000 data (tabellen, teksten,
// kaarten, muziek) en daarachter schermen.asm, hulp.asm en doel.asm, $c000 de uitgepakte kaart van de missie.
.encoding "screencode_upper"
#import "gfx/gfxconst.inc"
#import "gfx/logoconst.inc"
#import "mapconst.inc"

.const SCREEN   = $0400
.const COLRAM   = $d800
.const SPRITES  = $2000
.const CHARSET  = $3800
.const MENU_CHARSET = $3000        // titel en menu's: letters, logo, hoge letters, kader, iconen (tools/logo.py)
.const DATA     = $4000
.const START_MISSION = cmdLineVars.containsKey("start") ? cmdLineVars.get("start").asNumber() : 0   // testen
.const SPR_BASE = [SPRITES & $3fff] / 64
.const COL_SPR_MENU = 11                    // tweede spritekleur op de zwarte menu's (in het veld: zwart)
.const LINE_TOP = 66                        // laatste lijn van de statusbalk (rij 0-1): daarna het veld
.const LINE_BAND = 70                       // zwarte strook boven het veld: aan het eind van regel 73 gaat het veld aan
.const LINE_BOT = 252                      // in de onderrand: statusbalk klaarzetten, sprites, muziek
.function toD018(s, c) { .return (((s & $3fff) / $400) << 4) | (((c & $3fff) / $800) << 1) }

// taal: standaard Nederlands; -define ENGLISH bouwt de Engelse versie (teksten_en.asm, Engelse missieteksten).
// De posities hieronder hangen af van de lengte van een woord.
#if ENGLISH
.const BRIEF_DIGIT_COL = 10                 // het grote missienummer achter "MISSION"
#else
.const BRIEF_DIGIT_COL = 9
#endif
.const GREN_COL = 29                        // statusbalk rij 1: granaaticoon, 2 verder de voorraad
.const HUD_FLAG_COL = 35                    // vlag, 3 verder het missienummer (kolom 38)

// zeropage ($02-$3f: het spel keert nooit terug naar BASIC)
.label ptr   = $02
.label ptr2  = $04
.label cptr  = $06
.label t0    = $08
.label t1    = $09
.label t2    = $0a
.label t3    = $0b
.label t4    = $0c
.label t5    = $0d
.label frame = $10
.label joy   = $11          // 1 = ingedrukt: bit 0 op, 1 neer, 2 links, 3 rechts, 4 vuur
.label rnd   = $12

.pseudocommand jeq doel {
        bne !+
        jmp doel
!:
}
.pseudocommand jne doel {
        beq !+
        jmp doel
!:
}
.pseudocommand jcc doel {
        bcs !+
        jmp doel
!:
}
.pseudocommand jcs doel {
        bcc !+
        jmp doel
!:
}
.pseudocommand jmi doel {
        bpl !+
        jmp doel
!:
}
.pseudocommand jpl doel {
        bmi !+
        jmp doel
!:
}

// tekst op het scherm: rij, kolom, kleur, tekst, 0
.macro TXT(rij, kolom, kleur, tekst) {
        .byte rij, kolom, kleur
        .text tekst
        .byte 0
}
// hoge tekst (twee rijen, alleen in de menu's): rij + $80, kolom, kleur boven, kleur onder, tekst, 0
.macro TXTB(rij, kolom, boven, onder, tekst) {
        .byte rij | $80, kolom, boven, onder
        .text tekst
        .byte 0
}

*= $0801 "Basic"
        BasicUpstart(start)
*= $0810 "Code"
start:  jmp main            // vaste ingang: de intro springt hierheen na het laden

main:   sei
        cld
        ldx #$ff
        txs
        lda #$36                    // BASIC-ROM uit: de data loopt door tot voorbij $a000 (KERNAL en I/O blijven)
        sta $01
        jsr hiInit                  // kaarten van $c000 naar $d000 (hoog.asm)
        lda #$7f
        sta $dc0d           // CIA-IRQ's uit: alleen onze raster-IRQ
        lda $dc0d
        lda #$ff
        sta $dc02           // poort A: uitgang (toetsenbordkolommen)
        sta $dc00           // geen kolom actief: $dc00 leest alleen joystick 2
        lda #0
        sta $d020
        sta $d015
        sta musicOn
        sta frame
        lda #$5a
        sta rnd
        lda #toD018(SCREEN, CHARSET)
        sta $d018
        lda #$1b
        sta $d011
        jsr menuVars
        lda #<irqTop
        sta $0314
        lda #>irqTop
        sta $0315
        lda #LINE_TOP
        sta $d012
        lda #1
        sta $d01a
        asl $d019
        jsr sfxInit
        jsr muziek_init
#if AUTOTEST
        lda #<brkTrap
        sta $0316
        lda #>brkTrap
        sta $0317
#endif
        cli

titleLoop:
.const REKRUTEN_ERBIJ = 2           // versterking per geslaagde missie
        jsr titleScreen
        jsr newGame
missionLoop:
        jsr prepareSquad    // C=1: geen soldaten meer -> game over
        bcs gameOver
        jsr briefingScreen
        jsr playMission     // A=1 geslaagd, 0 mislukt
        sta missionWon
        beq !+
        lda recruits                // geslaagd: versterking, twee nieuwe rekruten (hoogstens 99)
        clc
        adc #REKRUTEN_ERBIJ
        cmp #100
        bcc !ok+
        lda #99
!ok:    sta recruits
!:      jsr resultScreen
        lda missionWon
        beq missionLoop     // mislukt: opnieuw, met aanvulling uit de rekruten
        inc mission
        lda mission
        cmp #MISSION_COUNT
        bne missionLoop
        jsr victoryScreen
        jmp titleLoop
gameOver:
        jsr gameOverScreen
        jmp titleLoop

// ---------------------------------------------------------------- IRQ
// Regel 66, de laatste lijn van de statusbalk. We komen binnen op cyclus 36-46 (KERNAL-ingang + de instructie
// die bezig was). Eerst $d011: de yscroll van het veld mag op deze lijn geen slechte lijn maken (yscroll 2 komt
// daarom pas na de volgende lijn). Dan achtergrond en $d016 in de rechterrand: na cyclus 57 van regel 66 en voor
// cyclus 16 van regel 67. Sprites die op regel 66-68 beginnen of lopen zijn verborgen: hun DMA zou dit verstoren.
// In het spel is regel 67-73 een zwarte strook (ECM + multicolor = ongeldige modus: alles zwart): de eerste
// tekenrij van het veld begint, afhankelijk van de fijne scroll, op regel 67-74 en de rij erboven kan niet getekend
// worden. Zonder strook zou de bovenrand bij elk scrollstapje verspringen en kwam er per 8 stapjes een hele rij
// ineens bij. Vanaf regel 74 (irqBand) is het veld zichtbaar; wereld-y camY staat altijd op regel 74.
irqTop:
        lda d011Pre
        sta $d011                   // cyclus 44-54
        lda fieldBg
        ldx d016Field
        ldy d011PreBand             // in het spel: d011Pre met ECM
        sty $d011                   // cyclus 60-70: rechterrand van regel 66 (de statusbalk is klaar) of regel 67: 0-7
        sta $d021                   // cyclus 64-74 (regel 67: 1-11)
        stx $d016                   // regel 67, cyclus 5-15
        lda d011FieldBand
        sta $d011                   // de echte yscroll, nog op regel 67 (in het spel met ECM: zwart)
        lda #<irqBand
        sta $0314
        lda #>irqBand
        sta $0315
        lda #LINE_BAND
        sta $d012
        asl $d019
        jmp $ea81

// Regel 70: wachten op regel 73 en dan het veld aan (ECM uit) in de rechterrand van regel 73. Daar valt het niet
// op als de wachtlus 0-6 cycli later klaar is (venster: regel 73 cyclus 57 tot regel 74 cyclus 6). In de linkerrand
// van regel 74 was het venster te krap: bij een slechte lijn op 74 (yscroll 2) begon het veld dan om het andere
// beeld een lijn later en trilde de bovenrand. Op regel 73 zelf (yscroll 1) staat de CPU 40 cycli stil: dan korter
// wachten. Geen sprite-DMA op 73-74: sprites beginnen pas op regel 74 (SPR_MINY).
irqBand:
        ldx d011Field
        ldy #10                     // 10 x 5 cycli
        txa
        and #7
        cmp #1
        bne !+
        ldy #2                      // slechte lijn op 73: de VIC neemt er 40 cycli
!:      lda #LINE_BAND + 3
!:      cmp $d012
        bne !-
!:      dey
        bne !-
        nop
        stx $d011                   // regel 73, cyclus 59-65 (rechterrand; 63+ is al regel 74, cyclus 0-2)
        lda #<irqBot
        sta $0314
        lda #>irqBot
        sta $0315
        lda #LINE_BOT
        sta $d012
        asl $d019
        jmp $ea81

irqBot:                             // regel 252: statusbalk voor het volgende beeld, sprites, muziek, geluid
        lda #$1b                    // yscroll 3: de statusbalk begint op lijn 51
        sta $d011
        lda hudD016
        sta $d016
        lda hudBg
        sta $d021
        lda sprReady
        beq !+
        jsr copySprites
        lda #0
        sta sprReady
!:      lda #<irqTop
        sta $0314
        lda #>irqTop
        sta $0315
        lda #LINE_TOP
        sta $d012
        asl $d019
        inc frame
        lda musicOn
        beq !+
        jsr muziek_play
!:      jsr sfxUpdate
        jmp $ea81

#import "spel.asm"

// ---------------------------------------------------------------- variabelen
musicOn:    .byte 0
fieldBg:    .byte 0                 // IRQ-waarden: veld (vanaf regel 67) en statusbalk (tot regel 66)
hudBg:      .byte 0
d011Pre:    .byte $1b
d011Field:  .byte $1b
d011PreBand:   .byte $1b            // in het spel d011Pre / d011Field met ECM ($40): zwarte strook tot regel 74
d011FieldBand: .byte $1b
d016Field:  .byte $08
hudD016:    .byte $08
sprReady:   .byte 0                 // 1: de schaduwregisters van de sprites zijn klaar voor de IRQ
mission:    .byte 0
missionWon: .byte 0
recruits:   .byte 0
nextName:   .byte 0
waitCount:  .word 0

rowLo:      .fill 25, <[SCREEN + i * 40]
rowHi:      .fill 25, >[SCREEN + i * 40]

.errorif * > SPRITES, "code loopt over de sprites heen: $" + toHexString(*)

*= SPRITES "Sprites"
        .import binary "gfx/sprites.bin"
#import "sluip.asm"                 // sluipschutters en mitrailleursnesten (achter de sprites: daar is nog plek)
#import "granaat.asm"               // handgranaten (SPATIE)
.errorif * > MENU_CHARSET, "sprites en code lopen de menutekenset in: $" + toHexString(*)
*= MENU_CHARSET "Menutekens"
        .import binary "gfx/menuset.bin"
*= CHARSET "Tekenset"
        .import binary "gfx/charset.bin"

*= DATA "Data"
#import "gfx/gfxtab.inc"
#import "gfx/banks.inc"              // tekenbanken en animaties per missie (gfx.py)
#if ENGLISH
#import "teksten_en.asm"
#else
#import "teksten.asm"
#endif
#import "maps.asm"
#if AUTOTEST
muziek_init:                        // testspeler: geen muziek (scheelt ruimte voor autotest.asm)
muziek_play:
        rts
#else
#import "muziek.asm"                // tools/mars.py -> muziek.py (eigen mars)
#endif
#import "gfx/logo.inc"
#import "schermen.asm"
#import "hulp.asm"
#import "doel.asm"                  // de opdracht van een missie
#import "hoog.asm"                  // kaarten in het RAM onder I/O en KERNAL
#if AUTOTEST
#import "autotest.asm"
#endif
.errorif * > MAPBUF, "data loopt de kaartbuffer in: $" + toHexString(*)

*= MAPBUF "Kaarten voor $d000"      // in het bestand op $c000; hiInit zet ze onder de I/O
.pseudopc $d000 {
#import "maps_hoogd.asm"
hoogdEind:
}
.errorif hoogdEind > $e000, "kaarten onder de I/O: te groot"

.segmentdef Hoog [start=$e000, max=$fff9]
.file [name="build/data.prg", segments="Hoog"]
.segment Hoog
#import "maps_hoog.asm"
.segment Default
.errorif BANK_MISSIONS != MISSION_COUNT, "gfx.py BANKS: een bank per missie"
