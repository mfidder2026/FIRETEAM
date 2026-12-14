// teksten.asm — alle schermteksten van FIRETEAM (eigen tekst)
// TXT(rij, kolom, kleur, "tekst"); een lijst eindigt met $ff.
// Let op: tijdens de missie staat multicolor aan, daar alleen kleuren 0-7 gebruiken.

titleText:
        TXT(1, 6, 7, "*** EEN TEAM. EEN DOEL. ***")
        TXT(9, 2, 1, "JOYSTICK POORT 2 OF TOETSEN W A S D")
        TXT(11, 2, 3, "VUUR/RETURN KORT: TEAM LOOPT NAAR HET")
        TXT(12, 2, 3, "VIZIER. VAST: VUUR. SPATIE: GRANAAT")
        TXT(14, 8, 7, "" + MISSION_COUNT + " MISSIES   30 REKRUTEN")
        TXT(21, 14, 1, "DRUK OP VUUR")
        TXT(23, 4, 4, "EEN EIGEN SPEL - KICK ASSEMBLER")
        .byte $ff

briefText:
        TXTB(1, 2, 7, 8, "MISSIE")
        TXTB(1, 12, 7, 8, "VAN " + MISSION_COUNT)
        TXT(23, 6, 1, "DRUK OP VUUR OM TE BEGINNEN")
        .byte $ff

teamHead:
        TXT(11, 2, 15, " TEAM ")
        TXT(11, 12, 15, " TREFFERS ")
        TXT(11, 23, 15, " RANG ")
        .byte $ff

reserveText:
        TXT(21, 4, 15, "REKRUTEN IN RESERVE:")
        .byte $ff

// rangen, 10 tekens: naar het aantal treffers (0-2, 3-5, 6-9, 10+), en gevallen
rankText:
        .text "SOLDAAT   KORPORAAL SERGEANT  LUITENANT GESNEUVELD"

wonText:
        TXTB(1, 2, 13, 5, "MISSIE GESLAAGD!")         // rij 5: de regel van de missie (maps.py, showWonLine)
        TXT(7, 2, 13, "VERSTERKING: TWEE NIEUWE REKRUTEN.")
        TXT(23, 14, 1, "DRUK OP VUUR")
        .byte $ff

lostText:
        TXTB(1, 2, 10, 2, "MISSIE MISLUKT")
        TXT(5, 2, 15, "HET HELE TEAM IS GEVALLEN.")
        TXT(6, 2, 15, "NIEUWE REKRUTEN NEMEN HUN PLAATS IN.")
        TXT(23, 14, 1, "DRUK OP VUUR")
        .byte $ff

victoryText:
        TXTB(1, 2, 7, 8, "OVERWINNING!")
        TXT(5, 2, 15, "ALLE MISSIES ZIJN VOLBRACHT.")
        TXT(6, 2, 15, "HET TEAM KEERT TERUG NAAR HUIS.")
        TXT(8, 2, 3, "BEDANKT VOOR HET SPELEN.")
        TXT(23, 14, 1, "DRUK OP VUUR")
        .byte $ff

overText:
        TXTB(1, 2, 10, 2, "GAME OVER")
        TXT(9, 6, 15, "ER ZIJN GEEN REKRUTEN MEER.")
        TXT(11, 3, 15, "HET LAND MOET HET ZONDER JE STELLEN.")
        TXT(13, 3, 3, "PROBEER HET OPNIEUW.")
        TXT(23, 14, 1, "DRUK OP VUUR")
        .byte $ff

hudText:
        TXT(1, 2, 15, "VIJANDEN")
        TXT(1, 16, 15, "REKRUTEN")
        .byte $ff

hudLblTgt:                                          // eerste woord op rij 1 bij VERNIETIG en HOUD (doel.asm)
        TXT(1, 2, 15, "DOELEN  ")
hudLblHold:
        TXT(1, 2, 15, "HOUD VOL")
hudBoom:
        TXT(1, 12, 7, "DOEL VERNIETIGD!")

hudWon:
        TXT(1, 12, 5, "MISSIE GESLAAGD!")
hudLost:
        TXT(1, 10, 2, "HET TEAM IS GEVALLEN")

// 30 rekruten, 6 tekens per naam
names:
        .text "BRAM  SJOERDKOEN  DIRK  HENK  JOOST "
        .text "WOUTERFLORISJASPERMILAN SANDERTIJMEN"
        .text "LUUK  GIJS  NIELS ROEL  STIJN THIJS "
        .text "MAURO ARJEN RUBEN BAS   TIM   LARS  "
        .text "DAAN  PIM   JESSE MARCO EVERT TEUN  "

