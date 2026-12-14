// teksten_en.asm — de Engelse schermteksten van FIRETEAM (bouwen met -define ENGLISH)
// Zelfde labels en indeling als teksten.asm. TXT(rij, kolom, kleur, "tekst"); een lijst eindigt met $ff.
// Let op: tijdens de missie staat multicolor aan, daar alleen kleuren 0-7 gebruiken.

titleText:
        TXT(1, 6, 7, "*** ONE TEAM. ONE GOAL. ***")
        TXT(9, 2, 1, "JOYSTICK PORT 2 OR KEYS W A S D")
        TXT(11, 2, 3, "TAP FIRE/RETURN: MOVE TO CROSSHAIR")
        TXT(12, 2, 3, "HOLD: OPEN FIRE. SPACE: GRENADE")
        TXT(14, 8, 7, "" + MISSION_COUNT + " MISSIONS   30 RECRUITS")
        TXT(21, 15, 1, "PRESS FIRE")
        TXT(23, 3, 4, "AN ORIGINAL GAME - KICK ASSEMBLER")
        .byte $ff

briefText:
        TXTB(1, 2, 7, 8, "MISSION")
        TXTB(1, 13, 7, 8, "OF " + MISSION_COUNT)
        TXT(23, 10, 1, "PRESS FIRE TO START")
        .byte $ff

teamHead:
        TXT(11, 2, 15, " TEAM ")
        TXT(11, 12, 15, " KILLS ")
        TXT(11, 23, 15, " RANK ")
        .byte $ff

reserveText:
        TXT(21, 4, 15, "RECRUITS IN RESERVE:")
        .byte $ff

// ranks, 10 characters each: by number of kills (0-2, 3-5, 6-9, 10+), and fallen
rankText:
        .text "PRIVATE   CORPORAL  SERGEANT  LIEUTENANTFALLEN    "

wonText:
        TXTB(1, 2, 13, 5, "MISSION COMPLETE!")        // row 5: the line of the mission (maps.py, showWonLine)
        TXT(7, 2, 13, "REINFORCEMENTS: TWO NEW RECRUITS.")
        TXT(23, 15, 1, "PRESS FIRE")
        .byte $ff

lostText:
        TXTB(1, 2, 10, 2, "MISSION FAILED")
        TXT(5, 2, 15, "THE WHOLE TEAM HAS FALLEN.")
        TXT(6, 2, 15, "NEW RECRUITS WILL TAKE THEIR PLACE.")
        TXT(23, 15, 1, "PRESS FIRE")
        .byte $ff

victoryText:
        TXTB(1, 2, 7, 8, "VICTORY!")
        TXT(5, 2, 15, "ALL MISSIONS ARE COMPLETE.")
        TXT(6, 2, 15, "THE TEAM IS HEADING HOME.")
        TXT(8, 2, 3, "THANK YOU FOR PLAYING.")
        TXT(23, 15, 1, "PRESS FIRE")
        .byte $ff

overText:
        TXTB(1, 2, 10, 2, "GAME OVER")
        TXT(9, 6, 15, "THERE ARE NO RECRUITS LEFT.")
        TXT(11, 2, 15, "YOUR COUNTRY MUST GO ON WITHOUT YOU.")
        TXT(13, 15, 3, "TRY AGAIN.")
        TXT(23, 15, 1, "PRESS FIRE")
        .byte $ff

hudText:
        TXT(1, 2, 15, "ENEMIES")
        TXT(1, 16, 15, "RECRUITS")
        .byte $ff

hudLblTgt:                                          // first word on row 1 for DESTROY and HOLD (doel.asm)
        TXT(1, 2, 15, "TARGETS ")
hudLblHold:
        TXT(1, 2, 15, "HOLD OUT")
hudBoom:
        TXT(1, 11, 7, "TARGET DESTROYED!")

hudWon:
        TXT(1, 11, 5, "MISSION COMPLETE!")
hudLost:
        TXT(1, 10, 2, "THE TEAM HAS FALLEN")

// 30 recruits, 6 characters per name
names:
        .text "JACK  TOMMY OWEN  HARRY OSCAR GEORGE"
        .text "MILES DANNY SAM   LEWIS CONNORRYAN  "
        .text "FINN  KYLE  ARCHIEBEN   CARL  DEAN  "
        .text "NATE  EDDIE LUKE  MASON ETHAN NOAH  "
        .text "LEO   ADAM  JAMIE ROB   WILL  REECE "
