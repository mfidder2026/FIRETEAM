// gemaakt door tools/maps.py — niet met de hand wijzigen
mapLo: .byte <map0, <map1, <map2, <map3, <map4, <map5, <map6, <map7, <map8, <map9, <map10, <map11, <map12, <map13, <map14, <map15, <map16
mapHi: .byte >map0, >map1, >map2, >map3, >map4, >map5, >map6, >map7, >map8, >map9, >map10, >map11, >map12, >map13, >map14, >map15, >map16
nameLo: .byte <name0, <name1, <name2, <name3, <name4, <name5, <name6, <name7, <name8, <name9, <name10, <name11, <name12, <name13, <name14, <name15, <name16
nameHi: .byte >name0, >name1, >name2, >name3, >name4, >name5, >name6, >name7, >name8, >name9, >name10, >name11, >name12, >name13, >name14, >name15, >name16
briefLo: .byte <brief0, <brief1, <brief2, <brief3, <brief4, <brief5, <brief6, <brief7, <brief8, <brief9, <brief10, <brief11, <brief12, <brief13, <brief14, <brief15, <brief16
briefHi: .byte >brief0, >brief1, >brief2, >brief3, >brief4, >brief5, >brief6, >brief7, >brief8, >brief9, >brief10, >brief11, >brief12, >brief13, >brief14, >brief15, >brief16
startX: .byte 54, 146, 146, 146, 134, 130, 130, 150, 146, 146, 154, 154, 146, 146, 150, 146, 146
startY: .byte 178, 178, 178, 178, 178, 178, 178, 178, 178, 178, 178, 178, 166, 178, 178, 178, 178
enemyTotal: .byte 8, 10, 14, 12, 12, 14, 40, 14, 16, 12, 14, 16, 14, 10, 16, 16, 16
enemyFire: .byte 90, 75, 60, 70, 70, 70, 65, 60, 65, 65, 65, 60, 65, 80, 60, 60, 60
spawnCount: .byte 6, 7, 7, 8, 8, 7, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8
spawnBase: .byte 0, 6, 13, 20, 28, 36, 43, 51, 59, 67, 75, 83, 91, 99, 107, 115, 123
objType: .byte 0, 0, 0, 1, 2, 3, 4, 5, 3, 3, 1, 3, 2, 3, 1, 5, 3
objAX: .byte 2, 2, 2, 126, 190, 2, 130, 126, 2, 2, 126, 2, 134, 2, 82, 122, 2
objAY: .byte 2, 2, 2, 46, 34, 2, 66, 42, 2, 2, 38, 2, 38, 2, 50, 94, 2
objBX: .byte 54, 146, 146, 150, 154, 130, 130, 150, 146, 146, 186, 154, 126, 146, 166, 146, 146
objBY: .byte 178, 178, 178, 174, 174, 178, 178, 178, 178, 178, 166, 178, 166, 178, 166, 178, 178
objHold: .byte 0, 0, 0, 0, 0, 0, 30, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
patchALo: .byte <noPatch, <noPatch, <noPatch, <patchA3, <patchA4, <noPatch, <patchA6, <noPatch, <noPatch, <noPatch, <patchA10, <noPatch, <patchA12, <noPatch, <patchA14, <noPatch, <noPatch
patchAHi: .byte >noPatch, >noPatch, >noPatch, >patchA3, >patchA4, >noPatch, >patchA6, >noPatch, >noPatch, >noPatch, >patchA10, >noPatch, >patchA12, >noPatch, >patchA14, >noPatch, >noPatch
patchBLo: .byte <noPatch, <noPatch, <noPatch, <noPatch, <noPatch, <noPatch, <noPatch, <noPatch, <noPatch, <noPatch, <noPatch, <noPatch, <noPatch, <noPatch, <noPatch, <noPatch, <noPatch
patchBHi: .byte >noPatch, >noPatch, >noPatch, >noPatch, >noPatch, >noPatch, >noPatch, >noPatch, >noPatch, >noPatch, >noPatch, >noPatch, >noPatch, >noPatch, >noPatch, >noPatch, >noPatch
msgLo: .byte 0, 0, 0, <msg3, <msg4, 0, <msg6, <msg7, 0, 0, <msg10, <msg11, <msg12, <msg13, <msg14, <msg15, <msg16
msgHi: .byte 0, 0, 0, >msg3, >msg4, 0, >msg6, >msg7, 0, 0, >msg10, >msg11, >msg12, >msg13, >msg14, >msg15, >msg16
wonLo: .byte <won0, <won1, <won2, <won3, <won4, <won5, <won6, <won7, <won8, <won9, <won10, <won11, <won12, <won13, <won14, <won15, <won16
wonHi: .byte >won0, >won1, >won2, >won3, >won4, >won5, >won6, >won7, >won8, >won9, >won10, >won11, >won12, >won13, >won14, >won15, >won16
palBg: .byte 5, 5, 5, 5, 5, 5, 5, 7, 15, 12, 5, 5, 7, 9, 12, 12, 2
palMc1: .byte 13, 13, 13, 13, 13, 13, 13, 1, 1, 15, 13, 13, 13, 8, 15, 15, 10
palMc2: .byte 9, 9, 9, 9, 9, 9, 9, 9, 11, 11, 9, 9, 9, 11, 11, 9, 9
palBullet: .byte 7, 7, 7, 7, 7, 7, 7, 0, 0, 7, 7, 7, 0, 7, 7, 7, 3
palCram: .byte 6, 6, 6, 7, 6, 7, 7, 6, 3, 2, 7, 6, 6, 7, 7, 2, 3
palSquad: .byte 8, 8, 8, 8, 8, 8, 8, 8, 1, 8, 8, 8, 8, 8, 8, 8, 1
palEnemy: .byte 12, 12, 12, 12, 12, 12, 12, 12, 12, 6, 12, 12, 6, 12, 2, 6, 5
palSprK: .byte 0, 0, 0, 0, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 0
tgtCount: .byte 0, 0, 0, 0, 0, 5, 0, 0, 4, 5, 0, 3, 0, 3, 0, 0, 3
tgtBase: .byte 0, 0, 0, 0, 0, 0, 5, 5, 5, 9, 14, 14, 17, 17, 20, 20, 20
objAll: .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 0, 1
tgtX0: .byte 40, 76, 156, 200, 216, 88, 164, 116, 140, 28, 220, 84, 208, 36, 40, 208, 120, 48, 124, 200, 32, 120, 208
tgtX1: .byte 56, 92, 172, 208, 224, 100, 176, 124, 148, 36, 228, 92, 216, 44, 48, 216, 128, 56, 132, 208, 44, 132, 220
tgtY0: .byte 56, 56, 56, 52, 52, 8, 8, 12, 12, 16, 24, 56, 112, 112, 16, 16, 32, 16, 12, 16, 36, 12, 36
tgtY1: .byte 68, 68, 68, 60, 60, 20, 20, 20, 20, 24, 32, 64, 120, 120, 24, 24, 40, 24, 20, 24, 48, 24, 48
tgtHpInit: .byte 10, 10, 10, 6, 6, 10, 10, 6, 6, 4, 4, 4, 4, 4, 5, 5, 5, 3, 3, 3, 10, 10, 10
tgtPatchLo: .byte <wreck5_0, <wreck5_1, <wreck5_2, <wreck5_3, <wreck5_4, <wreck8_0, <wreck8_1, <wreck8_2, <wreck8_3, <wreck9_0, <wreck9_1, <wreck9_2, <wreck9_3, <wreck9_4, <wreck11_0, <wreck11_1, <wreck11_2, <wreck13_0, <wreck13_1, <wreck13_2, <wreck16_0, <wreck16_1, <wreck16_2
tgtPatchHi: .byte >wreck5_0, >wreck5_1, >wreck5_2, >wreck5_3, >wreck5_4, >wreck8_0, >wreck8_1, >wreck8_2, >wreck8_3, >wreck9_0, >wreck9_1, >wreck9_2, >wreck9_3, >wreck9_4, >wreck11_0, >wreck11_1, >wreck11_2, >wreck13_0, >wreck13_1, >wreck13_2, >wreck16_0, >wreck16_1, >wreck16_2
tgtSnipe: .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 0, 0, 0, 1, 1, 1, 0, 0, 0
noPatch: .byte 255
grassTab: .byte 64, 67, 70, 73, 64, 64, 79, 64, 67, 70, 73, 64, 64, 79, 82, 83, 65, 68, 71, 74, 64, 77, 80, 65, 68, 71, 74, 64, 77, 80, 65, 83, 66, 69, 72, 75, 76, 78, 81, 66, 69, 72, 75, 76, 78, 81, 69, 82
spawnX: .byte 162, 82, 226, 34, 130, 234, 42, 114, 202, 234, 66, 178, 226, 82, 122, 170, 146, 98, 34, 226, 82, 162, 102, 158, 34, 226, 74, 194, 154, 226, 98, 34, 234, 122, 26, 226, 18, 98, 234, 34, 226, 90, 178, 34, 230, 26, 234, 66, 202, 90, 178, 82, 186, 58, 202, 34, 226, 98, 178, 26, 226, 42, 218, 98, 178, 26, 234, 34, 98, 178, 234, 34, 162, 226, 82, 42, 218, 82, 178, 26, 234, 58, 226, 34, 226, 82, 178, 26, 234, 106, 162, 42, 218, 74, 186, 50, 210, 114, 154, 26, 234, 74, 186, 30, 226, 98, 162, 34, 226, 178, 34, 226, 82, 178, 130, 18, 234, 42, 218, 98, 162, 26, 234, 26, 234, 82, 178, 42, 218, 90, 178
spawnY: .byte 26, 34, 74, 82, 66, 162, 26, 18, 42, 62, 58, 62, 138, 38, 34, 38, 58, 62, 82, 106, 38, 34, 70, 70, 98, 98, 138, 126, 26, 34, 50, 58, 74, 82, 146, 146, 42, 42, 42, 118, 118, 122, 126, 26, 26, 86, 82, 122, 122, 18, 18, 18, 34, 58, 58, 90, 98, 106, 122, 26, 26, 74, 82, 90, 98, 154, 154, 26, 18, 22, 50, 62, 66, 122, 122, 34, 34, 18, 18, 114, 114, 146, 138, 74, 74, 26, 22, 158, 154, 90, 90, 82, 82, 42, 42, 122, 122, 90, 90, 42, 42, 58, 58, 114, 114, 82, 82, 26, 26, 50, 122, 122, 138, 138, 58, 18, 18, 62, 62, 46, 78, 126, 126, 82, 82, 50, 50, 130, 130, 106, 106
#if ENGLISH
name0: .text "TRAINING GROUND"
        .byte 0
brief0:
        .text "ENEMY SCOUTS HAVE BEEN SPOTTED ON"
        .byte 0
        .text "OUR TRAINING GROUND."
        .byte 0
        .text "TRACK THEM DOWN AND TAKE THEM OUT."
        .byte 0
won0: .text "THE AREA IS CLEAR. WELL DONE."
        .byte 0
#else
name0: .text "OEFENTERREIN"
        .byte 0
brief0:
        .text "VIJANDELIJKE VERKENNERS ZIJN OP"
        .byte 0
        .text "ONS OEFENTERREIN GEZIEN."
        .byte 0
        .text "ZOEK ZE OP EN SCHAKEL ZE UIT."
        .byte 0
won0: .text "HET GEBIED IS VRIJ. GOED GEDAAN."
        .byte 0
#endif
#if ENGLISH
name1: .text "THE RIVER"
        .byte 0
brief1:
        .text "THE ENEMY HOLDS THE BRIDGE."
        .byte 0
        .text "CROSS THE RIVER AND CLEAR"
        .byte 0
        .text "THE NORTH BANK."
        .byte 0
won1: .text "THE AREA IS CLEAR. WELL DONE."
        .byte 0
#else
name1: .text "DE RIVIER"
        .byte 0
brief1:
        .text "DE VIJAND HOUDT DE BRUG BEZET."
        .byte 0
        .text "STEEK DE RIVIER OVER EN MAAK"
        .byte 0
        .text "DE NOORDOEVER VRIJ."
        .byte 0
won1: .text "HET GEBIED IS VRIJ. GOED GEDAAN."
        .byte 0
#endif
#if ENGLISH
name2: .text "THE CAMP"
        .byte 0
brief2:
        .text "OUR TARGET: THE ENEMY CAMP."
        .byte 0
        .text "THEY ARE MANY. KEEP MOVING"
        .byte 0
        .text "AND STAY TOGETHER."
        .byte 0
won2: .text "THE AREA IS CLEAR. WELL DONE."
        .byte 0
#else
name2: .text "HET KAMP"
        .byte 0
brief2:
        .text "ONS DOEL: HET VIJANDELIJKE KAMP."
        .byte 0
        .text "ZE ZIJN MET VELEN. BLIJF IN"
        .byte 0
        .text "BEWEGING EN BLIJF BIJ ELKAAR."
        .byte 0
won2: .text "HET GEBIED IS VRIJ. GOED GEDAAN."
        .byte 0
#endif
patchA3: .byte 2, 94, 202, 2, 95, 203, 2, 96, 204, 255
#if ENGLISH
name3: .text "THE HOSTAGES"
        .byte 0
brief3:
        .text "TWO PILOTS ARE HELD IN A CAGE IN"
        .byte 0
        .text "THE ENEMY CAMP TO THE NORTH."
        .byte 0
        .text "FREE THEM AND BRING THEM TO THE LZ."
        .byte 0
msg3: .byte 1, 4, 7
        .text "HOSTAGES FREED! BACK TO THE LZ!"
        .byte 0
won3: .text "THE HOSTAGES ARE SAFE. GOOD WORK."
        .byte 0
#else
name3: .text "DE GIJZELAARS"
        .byte 0
brief3:
        .text "TWEE PILOTEN ZITTEN GEVANGEN IN EEN"
        .byte 0
        .text "KOOI IN HET KAMP IN HET NOORDEN."
        .byte 0
        .text "BEVRIJD ZE EN BRENG ZE NAAR DE LZ."
        .byte 0
msg3: .byte 1, 3, 7
        .text "GIJZELAARS VRIJ! TERUG NAAR DE LZ!"
        .byte 0
won3: .text "DE GIJZELAARS ZIJN IN VEILIGHEID."
        .byte 0
#endif
patchA4: .byte 1, 110, 188, 1, 111, 64, 255
#if ENGLISH
name4: .text "CAPTURE THE FLAG"
        .byte 0
brief4:
        .text "THE ENEMY FLAG FLIES OVER THEIR"
        .byte 0
        .text "BASE ACROSS THE RIVER. GRAB IT"
        .byte 0
        .text "AND BRING IT BACK TO OUR BASE."
        .byte 0
msg4: .byte 1, 7, 7
        .text "FLAG TAKEN! BACK TO BASE!"
        .byte 0
won4: .text "THE ENEMY FLAG IS OURS."
        .byte 0
#else
name4: .text "VEROVER DE VLAG"
        .byte 0
brief4:
        .text "DE VIJANDELIJKE VLAG WAPPERT IN"
        .byte 0
        .text "HUN BASIS AAN DE OVERKANT. PAK DE"
        .byte 0
        .text "VLAG EN BRENG HEM NAAR ONZE BASIS."
        .byte 0
msg4: .byte 1, 4, 7
        .text "VLAG BUIT! TERUG NAAR DE BASIS!"
        .byte 0
won4: .text "DE VIJANDELIJKE VLAG IS VAN ONS."
        .byte 0
#endif
wreck5_0: .byte 3, 138, 64, 3, 139, 232, 3, 140, 233, 3, 141, 64, 3, 202, 231, 3, 203, 232, 3, 204, 233, 3, 205, 234, 4, 10, 64, 4, 11, 234, 4, 12, 231, 4, 13, 64, 255
wreck5_1: .byte 3, 147, 64, 3, 148, 232, 3, 149, 233, 3, 150, 64, 3, 211, 231, 3, 212, 232, 3, 213, 233, 3, 214, 234, 4, 19, 64, 4, 20, 234, 4, 21, 231, 4, 22, 64, 255
wreck5_2: .byte 3, 167, 64, 3, 168, 232, 3, 169, 233, 3, 170, 64, 3, 231, 231, 3, 232, 232, 3, 233, 233, 3, 234, 234, 4, 39, 64, 4, 40, 234, 4, 41, 231, 4, 42, 64, 255
wreck5_3: .byte 3, 114, 232, 3, 115, 233, 3, 178, 234, 3, 179, 231, 255
wreck5_4: .byte 3, 118, 232, 3, 119, 233, 3, 182, 234, 3, 183, 231, 255
#if ENGLISH
name5: .text "THE AIRFIELD"
        .byte 0
brief5:
        .text "THE ENEMY BOMBS US FROM THIS"
        .byte 0
        .text "AIRFIELD. DESTROY THE THREE PLANES"
        .byte 0
        .text "AND BOTH FUEL TANKS."
        .byte 0
won5: .text "THE AIRFIELD IS OUT OF ACTION."
        .byte 0
#else
name5: .text "HET VLIEGVELD"
        .byte 0
brief5:
        .text "VANAF DIT VLIEGVELD BESTOOKT DE"
        .byte 0
        .text "VIJAND ONS. VERNIETIG DE DRIE"
        .byte 0
        .text "VLIEGTUIGEN EN BEIDE BRANDSTOFTANKS."
        .byte 0
won5: .text "HET VLIEGVELD IS UITGESCHAKELD."
        .byte 0
#endif
patchA6: .byte 2, 160, 192, 2, 161, 193, 255
#if ENGLISH
name6: .text "HAMBURGER HILL"
        .byte 0
brief6:
        .text "THE ENEMY IS DUG IN ON TOP OF THE"
        .byte 0
        .text "HILL. TAKE THE HILLTOP AND HOLD"
        .byte 0
        .text "IT FOR 30 SECONDS."
        .byte 0
msg6: .byte 1, 7, 7
        .text "THE TOP IS OURS. HOLD ON!"
        .byte 0
won6: .text "THE HILL IS IN OUR HANDS."
        .byte 0
#else
name6: .text "HAMBURGER HILL"
        .byte 0
brief6:
        .text "DE VIJAND ZIT INGEGRAVEN OP DE TOP"
        .byte 0
        .text "VAN DE HEUVEL. VEROVER DE TOP EN"
        .byte 0
        .text "HOUD HEM 30 SECONDEN VAST."
        .byte 0
msg6: .byte 1, 6, 7
        .text "DE TOP IS VAN ONS. HOUD VOL!"
        .byte 0
won6: .text "DE HEUVEL IS IN ONZE HANDEN."
        .byte 0
#endif
#if ENGLISH
name7: .text "OPERATION DESERT STORM"
        .byte 0
brief7:
        .text "THE ENEMY HAS SEIZED THE OIL WELL"
        .byte 0
        .text "IN THE DESERT. TAKE OUT THE"
        .byte 0
        .text "GUARDS AND CAPTURE THE WELL."
        .byte 0
msg7: .byte 1, 4, 7
        .text "GUARDS DOWN! TAKE THE OIL WELL!"
        .byte 0
won7: .text "THE OIL WELL IS OURS."
        .byte 0
#else
name7: .text "OPERATIE WOESTIJNSTORM"
        .byte 0
brief7:
        .text "DE VIJAND HEEFT DE OLIEBRON IN DE"
        .byte 0
        .text "WOESTIJN BEZET. SCHAKEL DE BEWAKING"
        .byte 0
        .text "UIT EN NEEM DE OLIEBRON IN."
        .byte 0
msg7: .byte 1, 4, 7
        .text "BEWAKING UIT! NAAR DE OLIEBRON!"
        .byte 0
won7: .text "DE OLIEBRON IS IN ONZE HANDEN."
        .byte 0
#endif
wreck8_0: .byte 0, 150, 64, 0, 151, 236, 0, 152, 64, 0, 214, 233, 0, 215, 234, 0, 216, 235, 1, 22, 64, 1, 23, 236, 1, 24, 64, 255
wreck8_1: .byte 0, 169, 64, 0, 170, 236, 0, 171, 64, 0, 233, 233, 0, 234, 234, 0, 235, 235, 1, 41, 64, 1, 42, 236, 1, 43, 64, 255
wreck8_2: .byte 0, 221, 234, 0, 222, 235, 1, 29, 236, 1, 30, 233, 255
wreck8_3: .byte 0, 227, 234, 0, 228, 235, 1, 35, 236, 1, 36, 233, 255
#if ENGLISH
name8: .text "OPERATION POLAR BEAR"
        .byte 0
brief8:
        .text "DEEP IN THE SNOW THE ENEMY IS"
        .byte 0
        .text "LISTENING IN. BLOW UP BOTH"
        .byte 0
        .text "RADAR DISHES AND THE FUEL TANKS."
        .byte 0
won8: .text "THE RADAR STATION IS DOWN."
        .byte 0
#else
name8: .text "OPERATIE IJSBEER"
        .byte 0
brief8:
        .text "DIEP IN DE SNEEUW LUISTERT DE"
        .byte 0
        .text "VIJAND ONS AF. BLAAS DE TWEE"
        .byte 0
        .text "RADARSCHOTELS EN DE TANKS OP."
        .byte 0
won8: .text "DE RADARPOST IS UITGESCHAKELD."
        .byte 0
#endif
wreck9_0: .byte 1, 7, 217, 1, 8, 218, 1, 71, 219, 1, 72, 196, 255
wreck9_1: .byte 1, 183, 217, 1, 184, 218, 1, 247, 219, 1, 248, 196, 255
wreck9_2: .byte 3, 149, 217, 3, 150, 218, 3, 213, 219, 3, 214, 196, 255
wreck9_3: .byte 7, 52, 217, 7, 53, 218, 7, 116, 219, 7, 117, 196, 255
wreck9_4: .byte 7, 9, 217, 7, 10, 218, 7, 73, 219, 7, 74, 196, 255
#if ENGLISH
name9: .text "THE RUINS"
        .byte 0
brief9:
        .text "THE CITY LIES IN RUINS. SNIPERS"
        .byte 0
        .text "ARE HIDING IN THE RUBBLE."
        .byte 0
        .text "STAY IN COVER AND TAKE THEM OUT."
        .byte 0
won9: .text "THE CITY IS CLEAR. WELL DONE."
        .byte 0
#else
name9: .text "DE RUINES"
        .byte 0
brief9:
        .text "DE STAD LIGT IN PUIN. IN DE"
        .byte 0
        .text "RUINES ZITTEN SLUIPSCHUTTERS."
        .byte 0
        .text "ZOEK DEKKING EN SCHAKEL ZE UIT."
        .byte 0
won9: .text "DE STAD IS VRIJ. GOED GEDAAN."
        .byte 0
#endif
patchA10: .byte 1, 222, 202, 1, 223, 203, 1, 224, 204, 255
#if ENGLISH
name10: .text "OPERATION WHIRLWIND"
        .byte 0
brief10:
        .text "TWO PILOTS SIT CAGED AT THE AIRBASE."
        .byte 0
        .text "TAKE OUT ALL ENEMIES AND GET THE"
        .byte 0
        .text "PILOTS TO THE HELICOPTER."
        .byte 0
msg10: .byte 1, 4, 7
        .text "PILOTS FREED! TO THE HELICOPTER!"
        .byte 0
won10: .text "THE HELICOPTER IS OURS. LIFT OFF!"
        .byte 0
#else
name10: .text "OPERATIE WERVELWIND"
        .byte 0
brief10:
        .text "TWEE PILOTEN ZITTEN IN EEN KOOI OP"
        .byte 0
        .text "HET VLIEGVELD. SCHAKEL ALLE VIJANDEN"
        .byte 0
        .text "UIT EN BRENG ZE NAAR DE HELIKOPTER."
        .byte 0
msg10: .byte 1, 3, 7
        .text "PILOTEN VRIJ! NAAR DE HELIKOPTER!"
        .byte 0
won10: .text "DE HELIKOPTER IS VAN ONS. WEG!"
        .byte 0
#endif
wreck11_0: .byte 1, 10, 213, 1, 11, 214, 1, 74, 215, 1, 75, 216, 255
wreck11_1: .byte 1, 52, 213, 1, 53, 214, 1, 116, 215, 1, 117, 216, 255
wreck11_2: .byte 2, 30, 213, 2, 31, 214, 2, 94, 215, 2, 95, 216, 255
#if ENGLISH
name11: .text "GREEN HELL"
        .byte 0
brief11:
        .text "DEEP IN THE JUNGLE LIE THREE"
        .byte 0
        .text "AMMUNITION DEPOTS. BLOW THEM UP"
        .byte 0
        .text "AND TAKE OUT ALL ENEMIES."
        .byte 0
msg11: .byte 1, 7, 7
        .text "DEPOTS GONE! NOW THE REST!"
        .byte 0
won11: .text "THE JUNGLE IS CLEAR."
        .byte 0
#else
name11: .text "GROENE HEL"
        .byte 0
brief11:
        .text "DIEP IN HET OERWOUD LIGGEN DRIE"
        .byte 0
        .text "MUNITIEDEPOTS. BLAAS ZE OP EN"
        .byte 0
        .text "SCHAKEL ALLE VIJANDEN UIT."
        .byte 0
msg11: .byte 1, 8, 7
        .text "DEPOTS WEG! NU DE REST!"
        .byte 0
won11: .text "HET OERWOUD IS SCHOON."
        .byte 0
#endif
patchA12: .byte 1, 224, 188, 1, 225, 64, 255
#if ENGLISH
name12: .text "THE ISLAND"
        .byte 0
brief12:
        .text "THERE IS A FORT ON THE ISLAND."
        .byte 0
        .text "GRAB THEIR FLAG, TAKE OUT ALL"
        .byte 0
        .text "ENEMIES AND BRING IT TO THE BOATS."
        .byte 0
msg12: .byte 1, 5, 7
        .text "FLAG TAKEN! BACK TO THE BOATS!"
        .byte 0
won12: .text "THE ISLAND IS OURS."
        .byte 0
#else
name12: .text "HET EILAND"
        .byte 0
brief12:
        .text "OP HET EILAND STAAT EEN FORT. PAK"
        .byte 0
        .text "HUN VLAG, SCHAKEL ALLE VIJANDEN UIT"
        .byte 0
        .text "EN BRENG DE VLAG NAAR DE BOTEN."
        .byte 0
msg12: .byte 1, 4, 7
        .text "VLAG BUIT! TERUG NAAR DE BOTEN!"
        .byte 0
won12: .text "HET EILAND IS VAN ONS."
        .byte 0
#endif
wreck13_0: .byte 1, 12, 220, 1, 13, 221, 1, 76, 222, 1, 77, 196, 255
wreck13_1: .byte 0, 223, 220, 0, 224, 221, 1, 31, 222, 1, 32, 196, 255
wreck13_2: .byte 1, 50, 220, 1, 51, 221, 1, 114, 222, 1, 115, 196, 255
#if ENGLISH
name13: .text "THE TRENCHES"
        .byte 0
brief13:
        .text "NO MANS LAND. THREE MACHINE GUNS"
        .byte 0
        .text "FIRE FROM THEIR NESTS. TAKE THEM"
        .byte 0
        .text "OUT, THEN ALL OTHER ENEMIES."
        .byte 0
msg13: .byte 1, 6, 7
        .text "NESTS SILENT! NOW THE REST!"
        .byte 0
won13: .text "THE TRENCHES ARE OURS."
        .byte 0
#else
name13: .text "DE LOOPGRAVEN"
        .byte 0
brief13:
        .text "NIEMANDSLAND. DRIE MITRAILLEURS"
        .byte 0
        .text "SCHIETEN UIT HUN NESTEN. SCHAKEL"
        .byte 0
        .text "ZE UIT EN DAARNA ALLE VIJANDEN."
        .byte 0
msg13: .byte 1, 8, 7
        .text "NESTEN STIL! NU DE REST!"
        .byte 0
won13: .text "DE LOOPGRAVEN ZIJN VAN ONS."
        .byte 0
#endif
patchA14: .byte 2, 147, 202, 2, 148, 203, 2, 149, 204, 255
#if ENGLISH
name14: .text "THE BUNKER"
        .byte 0
brief14:
        .text "OUR MEN ARE LOCKED IN A CELL IN"
        .byte 0
        .text "THE BUNKER COMPLEX. TAKE OUT ALL"
        .byte 0
        .text "ENEMIES AND GET THEM OUTSIDE."
        .byte 0
msg14: .byte 1, 7, 7
        .text "CELL OPEN! TO THE STAIRS!"
        .byte 0
won14: .text "EVERYONE IS BACK ON TOP."
        .byte 0
#else
name14: .text "DE BUNKER"
        .byte 0
brief14:
        .text "IN HET BUNKERSTELSEL ZITTEN ONZE"
        .byte 0
        .text "MANNEN IN EEN CEL. SCHAKEL ALLE"
        .byte 0
        .text "VIJANDEN UIT. BRENG ZE NAAR BUITEN."
        .byte 0
msg14: .byte 1, 8, 7
        .text "CEL OPEN! NAAR DE TRAP!"
        .byte 0
won14: .text "IEDEREEN IS WEER BOVEN."
        .byte 0
#endif
#if ENGLISH
name15: .text "THE RAIL YARD"
        .byte 0
brief15:
        .text "THE ENEMY HOLDS THE STATION AND"
        .byte 0
        .text "THE RAIL YARD. TAKE OUT ALL"
        .byte 0
        .text "ENEMIES AND SEIZE THE ENGINE."
        .byte 0
msg15: .byte 1, 6, 7
        .text "ALL QUIET! TAKE THE ENGINE!"
        .byte 0
won15: .text "THE TRAIN IS OURS. ALL ABOARD!"
        .byte 0
#else
name15: .text "HET RANGEERTERREIN"
        .byte 0
brief15:
        .text "DE VIJAND HEEFT HET STATION EN HET"
        .byte 0
        .text "RANGEERTERREIN. SCHAKEL ALLE"
        .byte 0
        .text "VIJANDEN UIT EN NEEM DE LOC IN."
        .byte 0
msg15: .byte 1, 4, 7
        .text "ALLES STIL! NAAR DE LOCOMOTIEF!"
        .byte 0
won15: .text "DE TREIN IS VAN ONS. INSTAPPEN!"
        .byte 0
#endif
wreck16_0: .byte 2, 72, 64, 2, 73, 215, 2, 74, 64, 2, 136, 212, 2, 137, 213, 2, 138, 214, 2, 200, 64, 2, 201, 215, 2, 202, 64, 255
wreck16_1: .byte 0, 222, 64, 0, 223, 215, 0, 224, 64, 1, 30, 212, 1, 31, 213, 1, 32, 214, 1, 94, 64, 1, 95, 215, 1, 96, 64, 255
wreck16_2: .byte 2, 116, 64, 2, 117, 215, 2, 118, 64, 2, 180, 212, 2, 181, 213, 2, 182, 214, 2, 244, 64, 2, 245, 215, 2, 246, 64, 255
#if ENGLISH
name16: .text "THE RED PLANET"
        .byte 0
brief16:
        .text "ON MARS THE ENEMY IS CALLING FOR"
        .byte 0
        .text "BACKUP. BLOW UP THE THREE DISHES"
        .byte 0
        .text "AND TAKE OUT ALL ENEMIES."
        .byte 0
msg16: .byte 1, 7, 7
        .text "DISHES DOWN! NOW THE REST!"
        .byte 0
won16: .text "MARS IS OURS."
        .byte 0
#else
name16: .text "DE RODE PLANEET"
        .byte 0
brief16:
        .text "OP MARS ROEPT DE VIJAND VERSTERKING"
        .byte 0
        .text "OP. BLAAS DE DRIE ZENDSCHOTELS OP"
        .byte 0
        .text "EN SCHAKEL ALLE VIJANDEN UIT."
        .byte 0
msg16: .byte 1, 6, 7
        .text "SCHOTELS KAPOT! NU DE REST!"
        .byte 0
won16: .text "MARS IS VAN ONS."
        .byte 0
#endif
map3:     // 1119 bytes ingepakt (3072 uitgepakt)
        .byte 0, 64, 160, 0, 0, 65, 208, 6, 176, 0, 224, 0, 160, 2, 1, 163, 164, 176, 10, 0, 169, 208, 4, 1
        .byte 151, 152, 128, 13, 240, 8, 208, 3, 0, 169, 240, 13, 208, 0, 240, 3, 192, 13, 160, 6, 1, 153, 154, 240
        .byte 54, 240, 1, 144, 6, 0, 185, 240, 142, 240, 142, 240, 142, 176, 142, 2, 65, 155, 156, 240, 54, 208, 6, 1
        .byte 157, 158, 144, 13, 0, 186, 240, 15, 240, 20, 240, 11, 160, 0, 0, 186, 240, 185, 240, 185, 2, 65, 159, 160
        .byte 192, 202, 3, 170, 171, 172, 173, 240, 15, 240, 56, 225, 15, 240, 242, 2, 124, 125, 126, 224, 6, 1, 161, 162
        .byte 192, 202, 11, 174, 175, 176, 177, 218, 64, 66, 66, 187, 187, 66, 66, 240, 3, 144, 0, 145, 81, 240, 239, 128
        .byte 6, 2, 127, 128, 129, 240, 185, 160, 12, 7, 186, 66, 66, 178, 179, 180, 181, 66, 193, 149, 208, 1, 1, 187
        .byte 187, 144, 14, 145, 145, 224, 239, 144, 35, 2, 130, 131, 132, 176, 6, 1, 145, 146, 176, 70, 145, 141, 241, 207
        .byte 193, 154, 224, 8, 193, 152, 240, 242, 2, 133, 134, 135, 176, 6, 1, 147, 148, 176, 13, 0, 66, 241, 206, 177
        .byte 149, 2, 196, 197, 198, 224, 56, 0, 218, 241, 235, 240, 185, 176, 6, 1, 149, 150, 242, 7, 145, 149, 2, 211
        .byte 212, 213, 177, 149, 2, 199, 200, 201, 160, 4, 130, 85, 241, 233, 240, 185, 144, 52, 128, 14, 240, 6, 193, 206
        .byte 2, 214, 215, 216, 241, 150, 144, 5, 130, 149, 241, 233, 240, 5, 128, 116, 240, 5, 129, 60, 241, 205, 209, 149
        .byte 4, 92, 98, 64, 64, 217, 192, 26, 193, 153, 128, 206, 160, 34, 128, 4, 128, 180, 210, 244, 0, 64, 161, 123
        .byte 241, 206, 193, 149, 1, 93, 99, 240, 15, 242, 235, 192, 10, 160, 11, 208, 10, 161, 187, 2, 186, 64, 66, 145
        .byte 17, 161, 149, 0, 217, 243, 27, 176, 0, 209, 43, 240, 4, 195, 61, 1, 165, 166, 144, 3, 145, 252, 193, 78
        .byte 241, 207, 243, 31, 241, 105, 160, 2, 146, 202, 208, 2, 1, 167, 168, 208, 3, 128, 206, 193, 171, 3, 182, 183
        .byte 183, 184, 211, 28, 147, 216, 193, 168, 179, 203, 179, 7, 129, 233, 1, 64, 64, 144, 200, 243, 60, 144, 242, 240
        .byte 15, 129, 233, 243, 31, 224, 3, 176, 206, 129, 188, 145, 233, 0, 64, 177, 8, 227, 198, 240, 11, 212, 25, 177
        .byte 156, 240, 2, 196, 49, 129, 252, 161, 233, 145, 72, 240, 11, 244, 78, 244, 88, 240, 19, 244, 44, 243, 36, 144
        .byte 13, 176, 200, 144, 0, 240, 142, 176, 142, 0, 64, 132, 95, 240, 142, 212, 215, 163, 132, 240, 20, 196, 63, 240
        .byte 185, 160, 14, 1, 205, 206, 144, 0, 179, 31, 1, 205, 206, 240, 185, 128, 0, 131, 196, 3, 169, 64, 163, 164
        .byte 128, 0, 1, 157, 158, 144, 3, 177, 72, 241, 59, 160, 14, 1, 207, 208, 245, 27, 1, 207, 208, 208, 34, 176
        .byte 54, 224, 15, 1, 159, 160, 240, 3, 161, 123, 1, 165, 166, 208, 8, 1, 209, 210, 245, 27, 1, 209, 210, 240
        .byte 185, 243, 182, 128, 0, 1, 161, 162, 240, 3, 161, 187, 131, 196, 3, 65, 136, 137, 138, 224, 13, 211, 31, 225
        .byte 58, 227, 245, 244, 161, 178, 124, 193, 250, 128, 4, 2, 139, 140, 141, 245, 214, 211, 32, 177, 123, 160, 2, 164
        .byte 56, 240, 89, 176, 114, 240, 185, 3, 65, 142, 143, 144, 245, 214, 230, 32, 161, 188, 160, 2, 164, 120, 0, 64
        .byte 133, 211, 145, 233, 144, 6, 144, 180, 2, 65, 65, 84, 240, 185, 240, 12, 246, 31, 209, 252, 0, 64, 192, 14
        .byte 134, 19, 214, 124, 3, 65, 65, 85, 84, 134, 198, 134, 136, 134, 202, 240, 8, 245, 27, 240, 3, 230, 175, 150
        .byte 82, 214, 124, 150, 199, 0, 84, 144, 4, 150, 198, 240, 11, 245, 27, 240, 3, 194, 230, 128, 4, 195, 38, 176
        .byte 196, 166, 198, 134, 138, 135, 15, 150, 138, 240, 15, 243, 31, 240, 4, 176, 29, 195, 38, 149, 143, 1, 159, 160
        .byte 150, 199, 0, 64, 183, 70, 134, 202, 240, 15, 181, 30, 224, 9, 209, 179, 183, 137, 161, 149, 5, 167, 168, 85
        .byte 84, 161, 162, 166, 198, 151, 138, 133, 211, 0, 85, 178, 8, 177, 156, 183, 159, 161, 60, 176, 2, 151, 78, 0
        .byte 85, 151, 180, 3, 64, 85, 66, 85, 148, 189, 183, 13, 1, 163, 164, 135, 7, 134, 201, 134, 19, 166, 205, 145
        .byte 234, 213, 27, 0, 169, 246, 40, 182, 195, 182, 197, 0, 84, 151, 252, 132, 191, 167, 240, 199, 140, 0, 85, 134
        .byte 83, 0, 85, 128, 34, 161, 233, 247, 155, 246, 105, 183, 140, 1, 163, 164, 200, 69, 144, 4, 183, 4, 134, 199
        .byte 247, 68, 209, 232, 211, 29, 214, 11, 183, 1, 152, 11, 168, 9, 2, 64, 145, 146, 176, 26, 183, 140, 135, 132
        .byte 0, 64, 136, 10, 241, 229, 163, 28, 177, 154, 195, 61, 1, 151, 152, 200, 51, 182, 197, 1, 147, 148, 176, 26
        .byte 183, 70, 133, 190, 167, 6, 211, 39, 248, 219, 232, 229, 1, 153, 154, 151, 14, 183, 136, 4, 169, 64, 84, 149
        .byte 150, 192, 5, 183, 137, 137, 3, 240, 22, 248, 217, 241, 154, 144, 179, 2, 84, 145, 146, 199, 139, 135, 136, 144
        .byte 4, 160, 35, 1, 151, 152, 240, 19, 145, 182, 249, 87, 240, 15, 192, 6, 130, 5, 150, 198, 196, 196, 226, 182
        .byte 197, 246, 0, 169, 193, 196, 192, 15, 1, 89, 101, 130, 224, 240, 20, 242, 65, 161, 7, 160, 93, 160, 35, 160
        .byte 180, 184, 230, 146, 5, 240, 12, 243, 31, 192, 26, 208, 27, 164, 128, 212, 0, 241, 55, 0, 64, 226, 68, 245
        .byte 217, 160, 0, 1, 192, 193, 192, 0, 240, 0, 177, 6, 192, 6, 216, 35, 240, 10, 245, 218, 144, 0, 0, 189
        .byte 243, 35, 241, 220, 212, 128, 229, 198, 240, 55, 245, 216, 240, 11, 233, 20, 165, 56, 240, 185, 241, 246, 146, 129
        .byte 245, 211, 250, 221, 240, 14, 234, 177, 133, 56, 240, 185, 240, 6, 246, 17, 250, 219, 224, 13, 217, 149, 1, 64
        .byte 64, 153, 135, 240, 185, 240, 185, 182, 246, 240, 13, 186, 224, 195, 38, 249, 18, 0, 64, 153, 199, 240, 185, 240
        .byte 185, 240, 7, 245, 217, 227, 37, 249, 18, 2, 64, 155, 156, 176, 1
map8:     // 1106 bytes ingepakt (3072 uitgepakt)
        .byte 0, 66, 128, 0, 0, 64, 128, 4, 6, 65, 145, 146, 65, 65, 64, 65, 208, 14, 144, 4, 160, 23, 224, 14
        .byte 240, 17, 128, 2, 1, 145, 146, 144, 49, 144, 3, 224, 0, 1, 147, 148, 160, 11, 144, 9, 0, 185, 240, 84
        .byte 240, 84, 176, 84, 192, 47, 1, 147, 148, 160, 49, 176, 48, 144, 30, 6, 64, 65, 149, 150, 65, 231, 232, 176
        .byte 71, 4, 186, 65, 207, 208, 209, 192, 23, 0, 216, 208, 14, 160, 150, 0, 186, 192, 47, 1, 149, 150, 224, 23
        .byte 0, 64, 160, 53, 224, 14, 128, 137, 128, 147, 2, 210, 211, 212, 144, 4, 3, 196, 197, 64, 217, 144, 219, 144
        .byte 14, 160, 214, 160, 174, 0, 64, 160, 3, 160, 13, 192, 68, 176, 193, 3, 64, 65, 163, 164, 160, 14, 4, 186
        .byte 65, 213, 214, 215, 144, 4, 3, 198, 199, 64, 218, 161, 27, 128, 13, 161, 22, 176, 238, 176, 27, 1, 151, 152
        .byte 176, 19, 128, 136, 0, 64, 160, 117, 224, 30, 0, 186, 240, 22, 240, 184, 160, 23, 176, 238, 177, 7, 1, 153
        .byte 154, 144, 8, 160, 30, 0, 64, 160, 181, 0, 66, 224, 249, 176, 23, 0, 206, 240, 184, 241, 155, 144, 4, 128
        .byte 118, 128, 12, 1, 155, 156, 161, 2, 0, 64, 144, 139, 240, 239, 240, 24, 240, 184, 240, 184, 176, 120, 144, 208
        .byte 160, 13, 240, 182, 224, 124, 240, 25, 240, 184, 240, 184, 224, 126, 192, 12, 241, 232, 162, 70, 192, 30, 160, 4
        .byte 3, 219, 220, 221, 222, 208, 23, 242, 89, 160, 121, 240, 19, 242, 77, 240, 187, 128, 146, 144, 5, 3, 223, 224
        .byte 225, 226, 208, 23, 226, 153, 0, 186, 241, 202, 194, 68, 128, 14, 161, 7, 144, 54, 144, 54, 160, 144, 144, 4
        .byte 3, 227, 228, 229, 230, 208, 23, 226, 217, 128, 174, 0, 169, 241, 231, 144, 1, 128, 14, 161, 71, 144, 118, 144
        .byte 118, 128, 182, 178, 211, 3, 64, 182, 183, 184, 209, 214, 163, 26, 241, 106, 242, 63, 161, 139, 161, 244, 144, 182
        .byte 208, 182, 241, 46, 3, 64, 65, 92, 98, 240, 22, 242, 236, 162, 240, 210, 251, 240, 17, 192, 23, 240, 84, 3
        .byte 185, 64, 93, 99, 240, 83, 192, 108, 241, 231, 210, 76, 1, 165, 166, 224, 19, 2, 66, 200, 201, 240, 184, 128
        .byte 4, 131, 160, 240, 17, 1, 64, 64, 243, 209, 192, 23, 163, 197, 1, 167, 168, 242, 63, 1, 202, 203, 240, 184
        .byte 211, 221, 145, 58, 176, 23, 244, 17, 128, 6, 144, 5, 1, 167, 168, 208, 19, 195, 119, 1, 204, 205, 240, 184
        .byte 211, 221, 129, 122, 128, 22, 3, 165, 166, 64, 64, 244, 81, 161, 10, 224, 13, 241, 231, 192, 1, 208, 25, 163
        .byte 224, 129, 186, 128, 22, 1, 167, 168, 242, 11, 193, 212, 2, 65, 65, 169, 192, 17, 132, 107, 192, 18, 242, 11
        .byte 228, 156, 212, 204, 192, 0, 208, 251, 128, 139, 224, 16, 132, 5, 161, 12, 240, 184, 244, 154, 244, 228, 144, 1
        .byte 164, 253, 240, 23, 240, 18, 240, 18, 241, 140, 195, 223, 240, 184, 228, 54, 242, 137, 240, 20, 209, 215, 245, 11
        .byte 131, 159, 240, 184, 240, 184, 240, 184, 144, 73, 228, 231, 0, 106, 240, 25, 245, 88, 240, 23, 240, 32, 242, 125
        .byte 144, 208, 164, 207, 4, 108, 116, 116, 116, 118, 134, 10, 0, 114, 240, 29, 144, 22, 245, 160, 208, 13, 161, 7
        .byte 193, 10, 196, 253, 7, 64, 64, 108, 116, 117, 120, 119, 118, 166, 73, 166, 16, 228, 54, 2, 93, 101, 98, 208
        .byte 1, 192, 14, 177, 71, 210, 56, 192, 18, 3, 109, 118, 118, 117, 150, 138, 0, 120, 134, 143, 0, 115, 240, 184
        .byte 4, 64, 64, 89, 101, 99, 176, 3, 145, 193, 224, 203, 240, 29, 176, 18, 7, 104, 117, 117, 118, 118, 119, 120
        .byte 120, 134, 199, 3, 119, 119, 120, 110, 245, 245, 1, 64, 66, 149, 160, 164, 37, 192, 17, 240, 18, 240, 13, 134
        .byte 133, 134, 207, 2, 117, 118, 120, 151, 11, 1, 119, 115, 181, 244, 197, 128, 149, 160, 129, 122, 0, 169, 246, 233
        .byte 180, 205, 0, 64, 132, 192, 132, 253, 197, 50, 5, 105, 113, 118, 120, 119, 117, 135, 75, 3, 118, 120, 113, 111
        .byte 208, 253, 162, 193, 133, 160, 180, 164, 240, 17, 0, 85, 192, 241, 240, 15, 128, 4, 4, 105, 113, 113, 113, 118
        .byte 135, 138, 183, 83, 161, 64, 163, 1, 151, 97, 246, 236, 7, 65, 84, 85, 64, 85, 84, 64, 84, 135, 179, 226
        .byte 51, 177, 195, 144, 0, 0, 103, 241, 214, 176, 13, 128, 182, 215, 161, 164, 192, 0, 85, 135, 182, 167, 238, 135
        .byte 178, 151, 116, 242, 21, 240, 24, 228, 244, 176, 18, 229, 160, 183, 172, 247, 239, 240, 184, 160, 241, 132, 124, 144
        .byte 243, 176, 8, 240, 26, 132, 159, 197, 116, 231, 234, 151, 247, 167, 180, 240, 21, 192, 243, 146, 76, 160, 73, 240
        .byte 25, 168, 96, 247, 230, 136, 122, 199, 239, 136, 72, 240, 21, 216, 134, 209, 241, 208, 25, 128, 9, 147, 224, 177
        .byte 58, 151, 174, 128, 9, 183, 179, 168, 173, 242, 125, 194, 70, 194, 75, 224, 24, 128, 73, 147, 224, 148, 101, 183
        .byte 171, 1, 147, 148, 216, 112, 167, 183, 193, 55, 242, 64, 241, 139, 133, 49, 160, 135, 147, 224, 148, 165, 160, 14
        .byte 2, 85, 149, 150, 184, 180, 167, 243, 160, 4, 164, 101, 162, 194, 242, 73, 247, 209, 152, 95, 240, 32, 167, 173
        .byte 184, 241, 216, 81, 199, 100, 240, 118, 248, 80, 249, 155, 240, 32, 224, 14, 128, 73, 162, 241, 198, 235, 248, 209
        .byte 176, 72, 148, 107, 243, 218, 245, 77, 185, 131, 246, 175, 160, 13, 179, 197, 247, 146, 128, 11, 228, 5, 250, 32
        .byte 249, 21, 165, 193, 196, 34, 148, 190, 180, 64, 245, 79, 160, 21, 212, 236, 211, 224, 227, 114, 145, 66, 176, 14
        .byte 233, 37, 247, 166, 244, 226, 250, 153, 242, 77, 245, 112, 233, 188, 176, 14, 228, 253, 162, 192, 244, 231, 213, 157
        .byte 240, 19, 245, 115, 240, 13, 235, 13, 217, 243, 244, 232, 250, 223, 240, 184, 240, 28, 250, 255, 187, 80, 164, 252
        .byte 182, 178, 250, 216, 250, 162, 208, 23, 132, 253, 229, 12, 240, 199, 250, 57, 228, 231, 243, 220, 240, 21, 240, 27
        .byte 160, 23
map9:     // 1104 bytes ingepakt (3072 uitgepakt)
        .byte 0, 64, 128, 0, 5, 219, 64, 64, 66, 217, 218, 128, 0, 0, 169, 144, 0, 2, 65, 65, 65, 144, 4, 8
        .byte 219, 66, 169, 66, 66, 66, 93, 101, 99, 128, 18, 176, 18, 0, 219, 128, 28, 144, 44, 160, 8, 1, 64, 198
        .byte 192, 0, 176, 63, 128, 28, 208, 63, 144, 34, 160, 69, 144, 44, 224, 31, 176, 68, 144, 44, 160, 63, 0, 197
        .byte 208, 63, 128, 0, 7, 207, 211, 211, 211, 209, 64, 64, 203, 128, 132, 0, 213, 128, 136, 9, 209, 64, 201, 64
        .byte 64, 201, 66, 203, 211, 213, 128, 72, 160, 31, 3, 207, 209, 65, 203, 128, 134, 128, 167, 3, 66, 203, 213, 66
        .byte 160, 57, 224, 120, 3, 200, 66, 66, 206, 240, 71, 0, 202, 240, 120, 128, 193, 128, 12, 160, 31, 0, 206, 160
        .byte 102, 176, 68, 144, 206, 160, 167, 144, 169, 0, 213, 160, 87, 0, 202, 128, 72, 1, 226, 227, 240, 120, 128, 70
        .byte 160, 63, 0, 206, 128, 0, 240, 223, 240, 120, 240, 63, 144, 195, 176, 44, 1, 228, 229, 160, 68, 0, 205, 208
        .byte 104, 241, 23, 176, 225, 0, 199, 208, 63, 145, 78, 224, 64, 129, 3, 128, 28, 0, 205, 192, 71, 128, 28, 225
        .byte 61, 208, 202, 160, 31, 0, 202, 176, 101, 225, 22, 128, 0, 145, 7, 144, 44, 2, 197, 66, 198, 193, 124, 160
        .byte 44, 209, 195, 224, 120, 240, 95, 225, 169, 160, 62, 145, 71, 2, 66, 66, 201, 241, 196, 241, 196, 240, 109, 209
        .byte 28, 0, 201, 193, 165, 144, 248, 0, 210, 240, 120, 160, 44, 0, 100, 242, 64, 242, 64, 242, 64, 0, 101, 240
        .byte 96, 240, 120, 240, 64, 2, 66, 66, 97, 242, 128, 242, 128, 242, 128, 162, 95, 0, 205, 128, 84, 176, 51, 128
        .byte 56, 194, 168, 177, 73, 242, 14, 240, 104, 240, 108, 128, 18, 192, 223, 160, 63, 242, 177, 241, 53, 144, 44, 0
        .byte 203, 128, 173, 160, 168, 128, 155, 128, 24, 128, 131, 147, 4, 160, 140, 178, 222, 240, 206, 240, 59, 193, 56, 2
        .byte 169, 217, 218, 241, 196, 177, 61, 193, 195, 241, 25, 178, 41, 144, 148, 1, 64, 203, 128, 142, 240, 208, 241, 194
        .byte 144, 44, 0, 199, 241, 194, 1, 226, 227, 144, 73, 177, 27, 0, 95, 240, 120, 241, 173, 242, 54, 242, 202, 192
        .byte 46, 145, 130, 177, 71, 6, 202, 66, 197, 64, 93, 99, 196, 240, 120, 241, 237, 192, 104, 129, 131, 242, 201, 227
        .byte 68, 242, 53, 144, 157, 0, 98, 240, 120, 241, 173, 144, 137, 128, 173, 0, 210, 128, 72, 144, 27, 192, 44, 178
        .byte 189, 176, 206, 193, 128, 128, 31, 240, 120, 161, 24, 160, 13, 242, 201, 178, 254, 144, 132, 164, 59, 129, 190, 241
        .byte 116, 244, 92, 224, 76, 240, 206, 144, 69, 243, 64, 192, 44, 0, 197, 241, 210, 176, 66, 244, 95, 176, 15, 176
        .byte 63, 176, 51, 208, 43, 241, 196, 240, 108, 241, 215, 196, 97, 2, 220, 221, 222, 240, 120, 240, 208, 178, 63, 2
        .byte 96, 96, 96, 162, 64, 2, 98, 196, 92, 210, 64, 197, 69, 2, 101, 101, 101, 181, 72, 3, 223, 224, 225, 88
        .byte 245, 72, 242, 64, 133, 95, 1, 101, 99, 133, 40, 0, 93, 149, 128, 0, 101, 165, 127, 245, 128, 245, 156, 133
        .byte 97, 1, 98, 199, 245, 136, 245, 156, 146, 128, 0, 95, 133, 104, 0, 89, 242, 128, 245, 192, 146, 157, 165, 191
        .byte 162, 128, 0, 96, 242, 128, 242, 128, 240, 99, 240, 66, 176, 14, 0, 199, 144, 103, 148, 95, 193, 165, 240, 107
        .byte 160, 81, 176, 229, 3, 65, 65, 217, 218, 241, 37, 144, 189, 212, 239, 144, 18, 162, 221, 246, 34, 208, 108, 176
        .byte 34, 144, 84, 0, 197, 160, 34, 144, 131, 160, 168, 144, 141, 224, 77, 160, 34, 166, 31, 148, 55, 128, 144, 176
        .byte 152, 0, 66, 128, 164, 0, 201, 144, 166, 2, 65, 203, 213, 198, 116, 243, 175, 0, 206, 128, 118, 148, 55, 150
        .byte 180, 134, 188, 0, 219, 166, 94, 242, 53, 147, 60, 144, 205, 214, 189, 246, 189, 177, 181, 192, 205, 246, 246, 246
        .byte 222, 176, 87, 145, 3, 145, 181, 246, 246, 150, 91, 161, 176, 161, 71, 246, 49, 177, 162, 246, 222, 240, 105, 145
        .byte 245, 214, 246, 134, 92, 244, 172, 161, 109, 230, 150, 144, 34, 0, 169, 246, 222, 194, 183, 209, 109, 160, 83, 145
        .byte 27, 241, 227, 161, 23, 246, 116, 177, 111, 244, 95, 224, 201, 199, 14, 192, 203, 0, 197, 199, 125, 144, 84, 246
        .byte 250, 224, 202, 212, 95, 209, 165, 0, 65, 196, 113, 244, 163, 198, 116, 0, 203, 144, 165, 1, 211, 210, 247, 208
        .byte 160, 87, 248, 30, 160, 82, 246, 1, 176, 66, 160, 15, 182, 126, 247, 144, 167, 153, 144, 70, 144, 43, 133, 136
        .byte 242, 64, 242, 64, 133, 75, 133, 40, 149, 79, 176, 34, 144, 8, 230, 150, 134, 92, 224, 41, 133, 136, 242, 128
        .byte 242, 128, 245, 194, 182, 63, 168, 8, 0, 169, 166, 63, 150, 126, 144, 4, 179, 204, 228, 95, 247, 208, 242, 202
        .byte 184, 124, 248, 4, 247, 144, 144, 69, 128, 192, 244, 93, 0, 64, 201, 1, 240, 103, 192, 110, 0, 219, 150, 64
        .byte 176, 145, 160, 138, 198, 63, 211, 64, 249, 31, 160, 34, 0, 200, 150, 163, 211, 20, 0, 66, 146, 167, 247, 208
        .byte 160, 16, 198, 252, 225, 79, 1, 89, 97, 195, 161, 249, 77, 208, 87, 160, 206, 0, 66, 183, 126, 243, 166, 241
        .byte 226, 160, 110, 229, 40, 249, 77, 246, 105, 128, 56, 144, 62, 248, 48, 167, 204, 169, 128, 144, 12, 144, 72, 133
        .byte 104, 240, 76, 167, 125, 224, 86, 128, 148, 242, 232, 208, 75, 248, 14, 177, 18, 1, 92, 100, 180, 33, 216, 103
        .byte 242, 199, 246, 8, 240, 67, 250, 141, 241, 215, 248, 97, 240, 63, 160, 110, 145, 78, 0, 219, 132, 64, 0, 198
        .byte 211, 255, 144, 15, 167, 90, 134, 91, 210, 167, 248, 31, 225, 37, 243, 83, 144, 62, 241, 196, 217, 60, 166, 87
        .byte 241, 215, 248, 97, 198, 77, 208, 108, 228, 82, 168, 153, 155, 2, 246, 114, 226, 177, 248, 31, 250, 234, 240, 108
        .byte 144, 68, 0, 198, 208, 107, 128, 4, 183, 153, 241, 165, 245, 29, 240, 120, 0, 64, 160, 26, 131, 64, 176, 63
map7:     // 1080 bytes ingepakt (3072 uitgepakt)
        .byte 0, 65, 240, 0, 8, 65, 163, 164, 65, 65, 64, 64, 66, 64, 240, 19, 2, 222, 64, 66, 240, 32, 160, 32
        .byte 176, 19, 144, 0, 1, 165, 166, 208, 50, 240, 0, 128, 14, 0, 221, 224, 23, 160, 19, 2, 66, 66, 222, 160
        .byte 32, 176, 98, 208, 46, 5, 165, 166, 65, 65, 167, 168, 160, 50, 3, 222, 65, 65, 221, 192, 0, 0, 169, 144
        .byte 77, 240, 19, 192, 91, 240, 32, 208, 44, 208, 120, 160, 50, 160, 19, 208, 132, 240, 19, 128, 19, 0, 216, 240
        .byte 156, 240, 32, 128, 18, 240, 202, 240, 19, 240, 199, 240, 19, 0, 217, 144, 143, 208, 43, 144, 32, 1, 187, 187
        .byte 240, 238, 224, 19, 128, 81, 176, 81, 224, 201, 240, 142, 3, 64, 200, 201, 202, 128, 19, 1, 196, 197, 240, 157
        .byte 160, 240, 128, 140, 176, 91, 240, 19, 144, 81, 176, 138, 176, 75, 161, 100, 3, 64, 203, 204, 205, 128, 19, 1
        .byte 198, 199, 128, 19, 0, 209, 240, 234, 224, 202, 1, 66, 66, 208, 81, 160, 46, 240, 0, 0, 65, 177, 163, 3
        .byte 64, 206, 207, 208, 176, 0, 129, 100, 240, 234, 144, 128, 0, 169, 160, 194, 144, 32, 161, 248, 128, 32, 128, 81
        .byte 224, 0, 0, 209, 240, 255, 1, 65, 209, 144, 0, 129, 164, 208, 32, 240, 198, 241, 30, 176, 44, 144, 118, 240
        .byte 199, 160, 19, 1, 92, 98, 128, 0, 1, 187, 187, 160, 14, 224, 42, 208, 200, 0, 169, 240, 32, 0, 66, 144
        .byte 58, 1, 167, 168, 224, 0, 0, 187, 192, 19, 1, 93, 99, 224, 199, 240, 41, 224, 200, 241, 34, 2, 66, 167
        .byte 168, 192, 175, 240, 200, 242, 155, 128, 14, 1, 219, 218, 130, 233, 242, 232, 226, 232, 176, 157, 162, 124, 240, 48
        .byte 144, 19, 3, 182, 183, 183, 184, 178, 157, 179, 25, 160, 92, 0, 220, 176, 19, 0, 220, 241, 82, 240, 156, 240
        .byte 19, 240, 19, 242, 222, 227, 40, 144, 89, 195, 46, 128, 19, 161, 248, 144, 89, 208, 18, 208, 81, 242, 152, 243
        .byte 100, 0, 66, 243, 45, 129, 248, 161, 248, 240, 143, 240, 19, 240, 19, 162, 157, 240, 151, 243, 172, 240, 255, 240
        .byte 83, 176, 91, 2, 210, 211, 212, 240, 19, 146, 157, 240, 19, 211, 171, 2, 222, 64, 220, 192, 46, 240, 141, 211
        .byte 141, 4, 66, 213, 214, 215, 182, 211, 37, 244, 28, 179, 21, 0, 184, 227, 45, 224, 173, 224, 143, 161, 248, 144
        .byte 94, 0, 220, 240, 18, 244, 28, 228, 137, 128, 17, 1, 163, 164, 212, 116, 240, 202, 176, 16, 160, 58, 243, 117
        .byte 244, 27, 224, 19, 196, 53, 244, 181, 208, 143, 1, 66, 221, 128, 18, 160, 122, 243, 117, 130, 93, 1, 100, 101
        .byte 244, 32, 179, 49, 244, 240, 177, 241, 240, 153, 229, 39, 197, 24, 133, 89, 1, 101, 101, 245, 31, 227, 240, 147
        .byte 171, 128, 96, 196, 58, 225, 182, 245, 73, 197, 88, 0, 97, 149, 154, 197, 31, 196, 136, 211, 116, 243, 117, 212
        .byte 60, 192, 45, 245, 147, 1, 97, 95, 178, 154, 1, 101, 98, 192, 18, 161, 248, 147, 46, 129, 248, 196, 46, 145
        .byte 63, 128, 139, 208, 156, 149, 28, 197, 212, 224, 202, 2, 89, 101, 99, 224, 18, 1, 169, 64, 132, 16, 160, 141
        .byte 243, 117, 208, 242, 128, 98, 133, 29, 149, 215, 131, 53, 240, 241, 1, 64, 66, 244, 31, 128, 19, 132, 80, 160
        .byte 76, 227, 117, 1, 66, 66, 226, 54, 2, 92, 101, 101, 165, 217, 0, 220, 240, 199, 196, 27, 132, 178, 240, 254
        .byte 230, 48, 128, 58, 144, 32, 208, 56, 3, 92, 101, 97, 95, 196, 55, 128, 132, 176, 58, 244, 27, 227, 122, 176
        .byte 141, 147, 46, 130, 200, 182, 188, 144, 122, 133, 29, 0, 95, 208, 45, 144, 0, 240, 182, 164, 31, 246, 214, 246
        .byte 239, 192, 158, 160, 0, 166, 137, 225, 189, 240, 141, 197, 220, 130, 199, 241, 0, 247, 49, 231, 59, 150, 200, 209
        .byte 196, 225, 73, 160, 89, 0, 222, 166, 30, 243, 71, 128, 129, 243, 241, 231, 59, 0, 89, 181, 217, 192, 48, 1
        .byte 157, 158, 144, 14, 144, 77, 161, 248, 0, 93, 167, 162, 226, 202, 212, 48, 192, 46, 183, 63, 240, 142, 128, 52
        .byte 1, 159, 160, 199, 212, 144, 14, 0, 221, 247, 224, 160, 53, 180, 74, 132, 53, 0, 169, 240, 47, 240, 200, 160
        .byte 19, 1, 161, 162, 244, 56, 247, 222, 241, 71, 164, 14, 192, 45, 226, 10, 4, 108, 116, 116, 116, 114, 241, 122
        .byte 240, 19, 199, 224, 240, 60, 180, 77, 231, 10, 183, 208, 5, 108, 117, 120, 119, 118, 117, 136, 139, 3, 66, 64
        .byte 157, 158, 128, 46, 240, 18, 167, 224, 241, 2, 226, 102, 227, 248, 152, 17, 1, 104, 120, 137, 6, 3, 119, 119
        .byte 119, 110, 128, 17, 1, 159, 160, 129, 189, 240, 18, 148, 30, 241, 68, 167, 174, 240, 43, 168, 253, 10, 161, 162
        .byte 65, 65, 105, 119, 119, 120, 120, 117, 111, 144, 16, 1, 161, 162, 240, 44, 244, 27, 242, 113, 176, 158, 0, 221
        .byte 144, 80, 242, 76, 5, 65, 105, 113, 113, 113, 111, 240, 143, 240, 18, 244, 30, 208, 112, 241, 233, 128, 122, 128
        .byte 0, 151, 210, 240, 0, 0, 65, 246, 162, 176, 142, 244, 31, 160, 19, 198, 249, 240, 45, 168, 17, 165, 125, 192
        .byte 9, 224, 143, 176, 142, 2, 89, 101, 98, 240, 19, 240, 158, 208, 46, 0, 169, 169, 65, 240, 0, 160, 0, 228
        .byte 6, 244, 27, 176, 193, 240, 44, 147, 126, 144, 58, 208, 0, 249, 194, 183, 210, 240, 19, 244, 31, 248, 242, 176
        .byte 88, 144, 122, 208, 0, 186, 2, 218, 196, 3, 64, 64, 223, 224, 242, 215, 240, 151, 129, 253, 128, 19, 1, 223
        .byte 224, 241, 74, 218, 4, 250, 66, 170, 66, 240, 19, 244, 30, 201, 114, 240, 62, 144, 51, 160, 12, 240, 134, 240
        .byte 71, 243, 86, 212, 32, 242, 107, 217, 43, 131, 126, 240, 0, 240, 0, 242, 79, 244, 27, 241, 29, 241, 5, 144
        .byte 53, 0, 222, 171, 191, 224, 0, 161, 142, 144, 52, 176, 12, 244, 27, 241, 29, 201, 40, 160, 50, 1, 163, 164
map14:     // 961 bytes ingepakt (3072 uitgepakt)
        .byte 1, 66, 64, 144, 1, 0, 66, 128, 6, 160, 1, 240, 10, 176, 4, 240, 9, 192, 10, 2, 65, 65, 65, 160
        .byte 46, 128, 49, 160, 27, 2, 66, 212, 216, 240, 66, 240, 66, 192, 66, 0, 214, 128, 0, 0, 208, 240, 66, 240
        .byte 66, 192, 66, 3, 218, 66, 66, 211, 240, 7, 240, 10, 240, 23, 160, 3, 240, 10, 192, 51, 160, 54, 128, 5
        .byte 128, 129, 2, 211, 66, 226, 240, 9, 240, 10, 240, 25, 240, 6, 240, 172, 176, 182, 0, 226, 176, 189, 2, 66
        .byte 66, 210, 208, 10, 240, 65, 192, 122, 3, 64, 92, 100, 98, 240, 64, 176, 121, 192, 177, 129, 5, 192, 253, 1
        .byte 64, 211, 192, 52, 2, 65, 211, 226, 144, 49, 192, 10, 1, 226, 211, 128, 1, 4, 93, 101, 99, 66, 211, 240
        .byte 195, 145, 89, 192, 177, 129, 92, 209, 61, 0, 207, 208, 176, 177, 114, 208, 10, 0, 207, 193, 93, 0, 207, 240
        .byte 8, 128, 1, 209, 114, 0, 207, 208, 187, 144, 0, 241, 135, 241, 143, 160, 1, 145, 96, 240, 7, 241, 174, 208
        .byte 184, 0, 64, 129, 254, 176, 51, 4, 92, 100, 100, 98, 211, 130, 10, 3, 100, 96, 96, 96, 130, 16, 194, 22
        .byte 2, 101, 101, 101, 242, 22, 146, 22, 178, 13, 0, 98, 241, 248, 208, 173, 11, 93, 101, 97, 95, 211, 89, 97
        .byte 97, 95, 196, 197, 198, 130, 79, 194, 87, 130, 32, 226, 87, 162, 87, 162, 77, 1, 101, 99, 241, 248, 128, 1
        .byte 0, 206, 144, 47, 0, 93, 130, 119, 0, 207, 144, 53, 2, 199, 200, 201, 177, 80, 145, 5, 145, 96, 0, 210
        .byte 128, 6, 1, 187, 187, 225, 148, 194, 135, 0, 206, 242, 59, 160, 46, 146, 138, 242, 204, 161, 174, 209, 93, 240
        .byte 27, 242, 195, 145, 81, 178, 61, 193, 195, 242, 202, 242, 212, 242, 222, 240, 8, 242, 242, 129, 176, 242, 191, 242
        .byte 201, 225, 144, 242, 220, 240, 6, 242, 196, 243, 58, 146, 155, 178, 136, 0, 210, 241, 208, 242, 217, 226, 227, 178
        .byte 169, 147, 142, 163, 138, 162, 217, 0, 66, 145, 92, 145, 92, 162, 137, 161, 114, 241, 169, 242, 221, 240, 7, 161
        .byte 177, 163, 202, 243, 187, 162, 65, 211, 202, 240, 10, 242, 220, 240, 6, 243, 240, 211, 250, 128, 0, 243, 197, 1
        .byte 65, 205, 209, 81, 0, 205, 242, 218, 128, 129, 0, 205, 192, 8, 148, 89, 243, 243, 180, 61, 162, 63, 195, 244
        .byte 241, 81, 178, 217, 0, 66, 226, 224, 241, 169, 243, 243, 196, 125, 131, 192, 243, 243, 144, 46, 227, 149, 0, 66
        .byte 244, 159, 224, 41, 243, 242, 147, 60, 160, 128, 161, 133, 146, 138, 0, 209, 160, 90, 128, 49, 160, 98, 0, 215
        .byte 196, 221, 181, 14, 128, 1, 181, 23, 210, 135, 228, 251, 242, 196, 240, 10, 208, 21, 193, 224, 244, 231, 160, 53
        .byte 243, 54, 242, 192, 130, 138, 240, 10, 208, 24, 245, 95, 192, 9, 177, 81, 1, 93, 99, 193, 172, 210, 191, 179
        .byte 135, 240, 10, 192, 58, 245, 94, 240, 8, 245, 178, 210, 60, 146, 15, 146, 30, 242, 22, 242, 22, 242, 32, 242
        .byte 22, 230, 8, 0, 98, 178, 62, 0, 93, 130, 32, 246, 69, 246, 69, 246, 69, 246, 69, 246, 69, 130, 32, 0
        .byte 99, 178, 62, 178, 86, 242, 97, 242, 99, 242, 94, 242, 99, 246, 134, 130, 76, 178, 63, 245, 113, 240, 19, 245
        .byte 217, 240, 19, 224, 9, 149, 182, 144, 6, 178, 62, 179, 141, 146, 138, 160, 65, 229, 41, 128, 126, 166, 223, 199
        .byte 14, 1, 66, 66, 183, 23, 197, 179, 146, 164, 194, 62, 161, 114, 163, 202, 0, 226, 240, 20, 1, 66, 226, 144
        .byte 129, 150, 224, 215, 78, 160, 0, 177, 91, 133, 183, 164, 193, 247, 63, 244, 201, 229, 151, 231, 92, 240, 10, 210
        .byte 217, 247, 119, 247, 65, 133, 139, 247, 142, 247, 152, 167, 162, 241, 80, 247, 177, 247, 59, 162, 142, 149, 182, 145
        .byte 156, 144, 1, 1, 187, 187, 144, 6, 129, 164, 166, 223, 145, 133, 0, 187, 177, 81, 128, 49, 161, 156, 152, 11
        .byte 247, 59, 194, 197, 240, 10, 230, 215, 145, 95, 240, 178, 160, 52, 246, 242, 242, 60, 179, 134, 240, 10, 248, 86
        .byte 248, 96, 208, 49, 246, 242, 242, 60, 245, 178, 240, 21, 176, 6, 248, 96, 145, 74, 248, 110, 215, 150, 211, 128
        .byte 199, 52, 240, 20, 193, 2, 152, 96, 195, 142, 241, 51, 168, 245, 177, 58, 183, 64, 213, 178, 129, 92, 132, 89
        .byte 247, 148, 184, 222, 209, 114, 0, 65, 132, 79, 183, 204, 152, 246, 247, 122, 249, 68, 247, 142, 249, 88, 249, 98
        .byte 243, 150, 247, 118, 249, 64, 249, 138, 247, 148, 168, 94, 129, 177, 240, 10, 247, 176, 183, 122, 244, 0, 149, 182
        .byte 165, 14, 224, 66, 0, 215, 198, 221, 250, 14, 181, 24, 247, 116, 249, 254, 134, 130, 0, 95, 240, 10, 246, 214
        .byte 246, 224, 240, 10, 186, 72, 249, 250, 232, 13, 240, 10, 245, 215, 182, 225, 2, 66, 222, 223, 240, 10, 193, 150
        .byte 249, 251, 240, 10, 240, 10, 192, 2, 213, 96, 1, 224, 225, 240, 10, 240, 20, 250, 190, 169, 81, 240, 10, 245
        .byte 87, 245, 161, 240, 10, 180, 86, 249, 251, 240, 10, 240, 10, 245, 89, 245, 163, 240, 10, 234, 247, 250, 13, 240
        .byte 66, 192, 88, 245, 91, 183, 44, 240, 66, 250, 19, 240, 9, 240, 10, 240, 10, 245, 157, 176, 0, 241, 143, 224
        .byte 1
map13:     // 955 bytes ingepakt (3072 uitgepakt)
        .byte 3, 66, 213, 214, 66, 176, 3, 11, 209, 210, 64, 64, 64, 65, 65, 64, 64, 196, 66, 66, 128, 12, 144, 3
        .byte 0, 197, 192, 3, 240, 30, 128, 12, 160, 47, 0, 65, 144, 15, 144, 12, 2, 66, 215, 216, 192, 3, 1, 211
        .byte 212, 208, 47, 160, 9, 1, 66, 198, 144, 3, 160, 90, 144, 3, 2, 203, 204, 205, 208, 42, 0, 197, 144, 47
        .byte 0, 196, 192, 112, 2, 66, 217, 218, 128, 20, 128, 1, 208, 47, 144, 22, 144, 74, 240, 30, 160, 3, 3, 206
        .byte 207, 208, 66, 144, 0, 240, 137, 192, 78, 160, 44, 1, 215, 216, 240, 137, 144, 23, 192, 188, 3, 197, 66, 223
        .byte 224, 240, 38, 144, 196, 192, 45, 144, 115, 0, 222, 240, 187, 2, 64, 217, 218, 144, 47, 1, 223, 224, 192, 187
        .byte 0, 219, 224, 76, 1, 225, 226, 208, 41, 145, 21, 129, 6, 0, 66, 209, 11, 240, 185, 224, 47, 1, 225, 226
        .byte 240, 188, 240, 186, 240, 136, 176, 47, 177, 76, 160, 47, 176, 250, 208, 50, 160, 55, 0, 198, 240, 137, 0, 222
        .byte 240, 42, 241, 123, 209, 91, 240, 136, 241, 131, 192, 56, 240, 184, 240, 45, 240, 51, 224, 152, 208, 47, 1, 200
        .byte 199, 226, 3, 0, 201, 242, 0, 242, 7, 242, 3, 242, 10, 242, 6, 241, 130, 241, 202, 224, 76, 128, 12, 1
        .byte 92, 98, 242, 68, 177, 138, 240, 30, 240, 137, 242, 70, 240, 137, 176, 114, 1, 93, 99, 241, 198, 176, 54, 128
        .byte 3, 177, 155, 240, 136, 193, 134, 240, 137, 240, 137, 1, 89, 95, 224, 54, 242, 170, 240, 40, 2, 198, 64, 202
        .byte 131, 1, 128, 12, 147, 1, 243, 4, 211, 6, 0, 196, 243, 7, 163, 1, 1, 65, 65, 163, 8, 128, 89, 211
        .byte 8, 241, 205, 240, 137, 240, 137, 178, 94, 240, 137, 242, 109, 208, 43, 1, 65, 198, 241, 205, 192, 117, 240, 137
        .byte 4, 197, 64, 92, 101, 95, 240, 137, 241, 234, 144, 3, 160, 19, 0, 198, 209, 202, 160, 115, 241, 196, 209, 205
        .byte 130, 160, 240, 137, 0, 196, 225, 204, 243, 180, 241, 201, 162, 91, 242, 99, 226, 218, 241, 81, 241, 204, 240, 30
        .byte 1, 65, 65, 130, 2, 242, 13, 226, 5, 164, 64, 242, 3, 242, 13, 194, 7, 1, 66, 66, 148, 66, 148, 62
        .byte 176, 55, 227, 120, 242, 100, 179, 92, 240, 41, 241, 202, 240, 152, 1, 66, 222, 244, 129, 241, 131, 131, 236, 131
        .byte 128, 0, 65, 128, 119, 1, 93, 99, 224, 41, 241, 201, 0, 66, 179, 200, 160, 43, 161, 136, 241, 144, 242, 99
        .byte 176, 56, 196, 223, 129, 144, 241, 200, 144, 211, 0, 198, 128, 114, 144, 28, 242, 198, 240, 48, 241, 199, 130, 158
        .byte 0, 95, 208, 41, 241, 199, 240, 137, 144, 12, 163, 1, 178, 255, 131, 4, 179, 47, 243, 5, 0, 91, 179, 48
        .byte 195, 6, 128, 55, 243, 8, 195, 58, 241, 204, 241, 133, 240, 139, 1, 89, 100, 164, 160, 241, 132, 241, 203, 224
        .byte 49, 144, 120, 192, 55, 128, 55, 0, 219, 144, 57, 128, 115, 128, 19, 144, 29, 180, 223, 209, 132, 2, 197, 65
        .byte 222, 132, 212, 240, 137, 133, 55, 210, 168, 246, 65, 240, 186, 150, 29, 181, 96, 241, 132, 241, 202, 192, 50, 226
        .byte 2, 242, 13, 242, 4, 1, 66, 91, 242, 2, 244, 81, 242, 5, 242, 99, 246, 65, 240, 185, 150, 29, 180, 160
        .byte 241, 132, 242, 168, 241, 131, 180, 210, 128, 249, 241, 201, 230, 216, 132, 224, 128, 90, 241, 132, 214, 8, 240, 48
        .byte 241, 199, 177, 135, 0, 197, 144, 114, 0, 198, 247, 25, 244, 35, 183, 6, 161, 40, 166, 2, 243, 61, 240, 137
        .byte 240, 137, 160, 3, 0, 89, 246, 97, 240, 137, 240, 137, 0, 65, 179, 0, 0, 197, 243, 7, 243, 1, 147, 3
        .byte 179, 55, 128, 3, 243, 8, 243, 2, 149, 172, 242, 84, 243, 139, 247, 124, 3, 64, 92, 100, 94, 240, 207, 240
        .byte 137, 241, 131, 211, 136, 240, 45, 240, 50, 243, 220, 248, 37, 243, 142, 244, 169, 241, 61, 241, 127, 193, 137, 148
        .byte 31, 241, 89, 240, 30, 212, 229, 1, 196, 196, 148, 121, 242, 3, 242, 9, 242, 3, 244, 113, 242, 3, 228, 81
        .byte 240, 43, 240, 137, 242, 68, 243, 95, 224, 39, 240, 39, 161, 135, 240, 44, 240, 137, 242, 68, 243, 222, 240, 30
        .byte 147, 185, 244, 137, 240, 137, 243, 140, 176, 113, 249, 90, 241, 89, 233, 112, 160, 8, 2, 196, 64, 222, 193, 205
        .byte 160, 10, 247, 122, 240, 137, 243, 223, 240, 152, 176, 43, 224, 74, 147, 129, 176, 74, 211, 200, 249, 195, 243, 222
        .byte 176, 22, 217, 177, 250, 12, 241, 201, 240, 137, 128, 12, 208, 74, 243, 223, 241, 239, 250, 53, 128, 133, 241, 202
        .byte 240, 137, 240, 137, 2, 64, 89, 101, 246, 225, 240, 137, 154, 124, 160, 119, 2, 215, 216, 219, 182, 1, 138, 183
        .byte 241, 144, 243, 139, 229, 29, 240, 136, 176, 47, 192, 198, 1, 217, 218, 192, 55, 144, 198, 244, 131, 240, 137, 244
        .byte 222, 240, 137, 186, 250, 192, 78, 0, 65, 138, 126, 203, 52, 244, 195, 144, 118, 193, 125, 244, 223, 240, 137, 242
        .byte 146, 131, 235, 1, 215, 216, 241, 203, 129, 144, 0, 197, 176, 9, 249, 214, 196, 224, 240, 136, 240, 137, 171, 60
        .byte 170, 254, 144, 15, 211, 200, 192, 74, 196, 245, 244, 223, 240, 137, 241, 204, 1, 64, 64
map16:     // 954 bytes ingepakt (3072 uitgepakt)
        .byte 3, 65, 65, 65, 64, 192, 3, 0, 66, 240, 11, 240, 11, 240, 11, 192, 11, 1, 165, 166, 208, 11, 160, 3
        .byte 1, 65, 196, 160, 2, 1, 199, 200, 240, 9, 240, 11, 240, 11, 224, 11, 2, 64, 167, 168, 240, 52, 2, 64
        .byte 196, 64, 192, 1, 1, 201, 202, 224, 9, 3, 216, 217, 218, 219, 240, 11, 224, 11, 176, 146, 240, 8, 176, 58
        .byte 128, 63, 240, 3, 176, 11, 3, 220, 221, 222, 223, 208, 55, 2, 203, 204, 205, 208, 53, 144, 210, 224, 5, 0
        .byte 196, 208, 184, 208, 127, 240, 8, 4, 66, 224, 225, 226, 227, 208, 55, 2, 206, 207, 208, 208, 53, 145, 18, 128
        .byte 3, 0, 169, 192, 3, 192, 193, 0, 197, 176, 1, 129, 48, 240, 11, 240, 52, 3, 64, 209, 210, 211, 240, 54
        .byte 241, 102, 241, 102, 208, 127, 240, 11, 224, 52, 224, 55, 240, 182, 144, 254, 240, 1, 161, 46, 144, 2, 0, 169
        .byte 240, 11, 240, 53, 0, 198, 240, 182, 1, 66, 66, 129, 217, 225, 170, 177, 238, 225, 120, 240, 7, 241, 101, 241
        .byte 158, 240, 5, 1, 64, 197, 128, 127, 129, 63, 241, 241, 225, 47, 144, 10, 160, 222, 193, 57, 240, 5, 240, 3
        .byte 241, 233, 1, 65, 65, 128, 222, 240, 1, 192, 6, 145, 30, 241, 102, 161, 45, 128, 11, 194, 83, 225, 53, 177
        .byte 238, 129, 30, 176, 1, 241, 100, 145, 93, 192, 3, 144, 71, 241, 102, 241, 102, 241, 233, 129, 94, 210, 183, 0
        .byte 66, 209, 55, 241, 102, 144, 135, 241, 102, 0, 90, 193, 54, 208, 193, 241, 239, 241, 152, 241, 102, 208, 193, 144
        .byte 193, 1, 66, 197, 144, 58, 0, 91, 241, 102, 193, 183, 209, 242, 0, 196, 160, 10, 240, 0, 241, 170, 240, 7
        .byte 0, 196, 243, 95, 241, 120, 243, 143, 179, 125, 208, 2, 3, 65, 65, 237, 238, 145, 175, 146, 83, 1, 237, 238
        .byte 192, 53, 163, 96, 1, 237, 238, 208, 3, 131, 229, 241, 243, 144, 48, 128, 0, 0, 169, 176, 2, 177, 238, 0
        .byte 196, 243, 54, 195, 219, 241, 242, 241, 169, 194, 0, 1, 167, 168, 241, 237, 241, 238, 144, 1, 208, 11, 1, 92
        .byte 95, 227, 176, 226, 210, 244, 51, 128, 57, 164, 15, 193, 238, 2, 88, 96, 94, 243, 51, 176, 11, 131, 96, 209
        .byte 242, 1, 201, 202, 176, 56, 164, 140, 244, 119, 241, 238, 180, 136, 0, 96, 196, 179, 228, 153, 178, 46, 160, 8
        .byte 164, 207, 243, 241, 244, 188, 241, 238, 228, 203, 176, 10, 228, 159, 164, 207, 176, 58, 1, 199, 200, 243, 53, 192
        .byte 127, 225, 238, 210, 46, 148, 176, 148, 239, 148, 159, 180, 237, 241, 102, 1, 201, 202, 161, 175, 144, 49, 161, 48
        .byte 1, 165, 166, 227, 111, 241, 239, 176, 3, 1, 88, 101, 164, 209, 208, 1, 178, 83, 193, 242, 144, 113, 160, 3
        .byte 132, 61, 241, 235, 209, 241, 0, 197, 177, 47, 212, 159, 243, 0, 243, 174, 242, 208, 241, 169, 181, 51, 240, 0
        .byte 147, 96, 208, 0, 208, 0, 0, 169, 227, 241, 128, 135, 242, 155, 161, 173, 181, 115, 241, 175, 1, 89, 98, 177
        .byte 253, 145, 189, 241, 238, 3, 65, 65, 165, 166, 192, 2, 240, 54, 193, 46, 214, 13, 192, 254, 147, 96, 146, 83
        .byte 241, 238, 166, 13, 1, 167, 168, 243, 245, 242, 76, 146, 81, 198, 77, 177, 252, 0, 169, 195, 95, 244, 129, 145
        .byte 175, 246, 79, 128, 9, 128, 113, 241, 102, 209, 235, 243, 1, 198, 160, 244, 10, 241, 238, 132, 16, 241, 152, 241
        .byte 102, 241, 175, 214, 27, 241, 235, 241, 238, 227, 52, 129, 196, 241, 102, 243, 1, 162, 82, 128, 193, 243, 96, 247
        .byte 13, 209, 241, 149, 131, 241, 153, 0, 64, 241, 101, 242, 59, 182, 94, 242, 80, 241, 168, 128, 2, 181, 195, 128
        .byte 10, 247, 188, 210, 209, 144, 11, 178, 83, 243, 96, 225, 102, 134, 119, 225, 128, 146, 83, 148, 60, 128, 10, 0
        .byte 196, 144, 245, 179, 18, 240, 51, 243, 95, 162, 252, 162, 81, 148, 61, 162, 83, 176, 56, 195, 152, 240, 51, 240
        .byte 9, 128, 58, 131, 96, 161, 48, 0, 197, 128, 11, 242, 210, 240, 5, 240, 11, 240, 51, 200, 137, 168, 137, 211
        .byte 96, 144, 11, 227, 18, 242, 83, 240, 11, 240, 103, 165, 128, 208, 11, 248, 225, 240, 182, 240, 3, 240, 173, 192
        .byte 11, 0, 169, 184, 145, 224, 113, 232, 224, 184, 212, 241, 102, 160, 7, 0, 196, 225, 221, 240, 52, 240, 7, 249
        .byte 28, 208, 7, 192, 193, 208, 2, 241, 99, 131, 90, 240, 182, 240, 9, 248, 222, 246, 126, 144, 254, 209, 48, 130
        .byte 156, 165, 213, 249, 40, 240, 5, 193, 150, 0, 87, 240, 3, 249, 236, 249, 181, 243, 53, 162, 39, 240, 3, 209
        .byte 149, 147, 31, 128, 3, 2, 228, 229, 230, 240, 55, 128, 1, 193, 48, 227, 127, 241, 99, 240, 6, 178, 251, 179
        .byte 96, 2, 231, 232, 233, 240, 183, 242, 55, 224, 255, 241, 99, 179, 85, 240, 182, 179, 96, 2, 234, 235, 236, 241
        .byte 119, 241, 178, 230, 34, 241, 100, 240, 5, 246, 25, 241, 102, 240, 252, 225, 169, 177, 48, 210, 210, 241, 128, 250
        .byte 219, 241, 102, 160, 69, 245, 249, 209, 173, 128, 193, 195, 18, 243, 52, 208, 56, 243, 96, 161, 45, 195, 18, 144
        .byte 135, 178, 210, 240, 192, 244, 46, 249, 39, 243, 94, 247, 201, 243, 10, 1, 64, 64
map15:     // 830 bytes ingepakt (3072 uitgepakt)
        .byte 0, 66, 160, 0, 0, 64, 192, 6, 240, 1, 160, 10, 128, 6, 1, 65, 65, 224, 19, 192, 6, 0, 65, 176
        .byte 50, 240, 7, 240, 4, 176, 12, 240, 34, 240, 34, 240, 34, 208, 49, 192, 33, 176, 2, 1, 196, 197, 240, 7
        .byte 144, 5, 3, 203, 204, 205, 206, 240, 34, 240, 150, 224, 46, 1, 196, 197, 192, 32, 176, 4, 1, 198, 199, 240
        .byte 6, 144, 6, 3, 207, 208, 209, 210, 240, 34, 240, 214, 224, 46, 1, 198, 199, 240, 32, 128, 6, 1, 200, 201
        .byte 240, 34, 144, 6, 3, 211, 212, 213, 214, 192, 6, 1, 92, 98, 241, 21, 240, 46, 1, 200, 201, 240, 32, 224
        .byte 19, 0, 202, 240, 34, 240, 6, 1, 93, 99, 240, 34, 160, 46, 0, 202, 240, 114, 240, 34, 240, 34, 1, 64
        .byte 187, 240, 54, 144, 13, 241, 97, 129, 144, 240, 112, 176, 53, 176, 53, 0, 218, 241, 196, 241, 196, 241, 196, 241
        .byte 196, 241, 196, 161, 196, 240, 50, 208, 24, 240, 47, 128, 33, 176, 0, 1, 93, 99, 160, 2, 3, 219, 220, 221
        .byte 222, 160, 50, 226, 40, 176, 50, 0, 217, 242, 64, 242, 64, 242, 64, 226, 64, 3, 223, 224, 225, 226, 242, 99
        .byte 242, 64, 192, 54, 208, 2, 241, 179, 208, 11, 194, 156, 240, 46, 241, 176, 240, 53, 242, 134, 240, 50, 240, 7
        .byte 208, 1, 241, 176, 241, 176, 144, 6, 146, 40, 160, 3, 226, 40, 240, 34, 226, 153, 240, 47, 241, 176, 194, 61
        .byte 242, 104, 242, 114, 242, 64, 242, 64, 242, 64, 242, 64, 240, 8, 240, 18, 240, 34, 240, 34, 240, 43, 192, 51
        .byte 240, 50, 243, 32, 240, 34, 240, 20, 240, 34, 240, 43, 160, 32, 240, 51, 243, 33, 176, 9, 163, 4, 240, 202
        .byte 240, 34, 192, 45, 146, 40, 208, 47, 242, 64, 242, 64, 242, 113, 242, 64, 242, 64, 242, 102, 227, 124, 240, 0
        .byte 242, 156, 240, 18, 240, 34, 240, 34, 224, 47, 242, 156, 240, 202, 240, 34, 240, 34, 240, 34, 240, 44, 228, 188
        .byte 195, 1, 240, 34, 176, 6, 3, 227, 228, 229, 230, 240, 34, 240, 34, 240, 46, 242, 62, 242, 113, 242, 64, 3
        .byte 231, 232, 233, 234, 242, 64, 242, 64, 242, 64, 1, 217, 217, 240, 1, 240, 34, 240, 34, 240, 41, 240, 33, 243
        .byte 221, 240, 10, 240, 34, 244, 28, 245, 161, 160, 48, 240, 19, 240, 2, 240, 11, 240, 34, 244, 29, 195, 1, 240
        .byte 114, 164, 52, 242, 160, 160, 6, 242, 64, 242, 64, 242, 64, 242, 113, 242, 100, 242, 64, 181, 124, 240, 44, 240
        .byte 52, 240, 112, 241, 176, 241, 149, 240, 0, 242, 8, 241, 179, 240, 46, 241, 176, 240, 52, 242, 152, 176, 5, 176
        .byte 5, 241, 176, 242, 49, 241, 176, 240, 50, 0, 64, 208, 186, 164, 19, 246, 60, 242, 64, 242, 113, 242, 64, 242
        .byte 64, 242, 64, 210, 104, 242, 137, 240, 52, 240, 34, 240, 45, 240, 32, 243, 32, 240, 188, 240, 50, 240, 34, 241
        .byte 26, 240, 33, 240, 7, 247, 184, 144, 5, 0, 169, 243, 242, 240, 33, 176, 6, 241, 97, 240, 34, 128, 13, 0
        .byte 169, 228, 24, 0, 66, 129, 76, 224, 51, 2, 65, 163, 164, 208, 190, 3, 187, 64, 215, 216, 241, 94, 129, 173
        .byte 240, 34, 1, 64, 169, 160, 27, 145, 76, 242, 230, 1, 65, 169, 213, 227, 244, 137, 241, 158, 0, 66, 136, 117
        .byte 240, 34, 243, 240, 242, 230, 248, 10, 160, 3, 210, 156, 161, 97, 246, 247, 208, 5, 136, 79, 232, 187, 184, 6
        .byte 176, 32, 168, 92, 160, 5, 1, 215, 216, 232, 156, 128, 0, 136, 92, 208, 188, 225, 185, 144, 33, 137, 26, 144
        .byte 30, 168, 6, 240, 6, 0, 64, 184, 80, 137, 39, 162, 32, 0, 169, 240, 2, 0, 64, 137, 86, 249, 52, 248
        .byte 126, 240, 53, 240, 19, 242, 28, 240, 4, 227, 241, 240, 34, 227, 182, 240, 29, 242, 151, 210, 32, 240, 41, 240
        .byte 53, 249, 109, 168, 135, 217, 53, 152, 139, 201, 26, 242, 30, 240, 34, 168, 115, 240, 10, 241, 175, 241, 176, 242
        .byte 152, 249, 223, 240, 41, 176, 53, 136, 118, 234, 60, 234, 10, 152, 249, 244, 249, 242, 28, 240, 42, 131, 183, 136
        .byte 249, 242, 152, 194, 232, 241, 175, 218, 138, 248, 153, 248, 239, 241, 179, 242, 224, 195, 241, 250, 141, 208, 50, 250
        .byte 26, 240, 44, 251, 17, 144, 0, 153, 101, 169, 113, 243, 182, 201, 69, 251, 22, 251, 32, 240, 49, 242, 153, 250
        .byte 254, 203, 76, 152, 6, 1, 215, 216, 242, 129, 0, 66, 248, 32, 243, 248, 192, 11, 2, 169, 64, 169, 139, 186
        .byte 240, 51, 241, 176, 248, 186, 248, 31, 243, 238, 240, 34, 128, 13
