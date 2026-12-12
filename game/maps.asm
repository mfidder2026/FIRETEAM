// gemaakt door tools/maps.py — niet met de hand wijzigen
mapLo: .byte <map0, <map1, <map2, <map3, <map4, <map5, <map6, <map7, <map8, <map9, <map10, <map11, <map12, <map13, <map14, <map15
mapHi: .byte >map0, >map1, >map2, >map3, >map4, >map5, >map6, >map7, >map8, >map9, >map10, >map11, >map12, >map13, >map14, >map15
nameLo: .byte <name0, <name1, <name2, <name3, <name4, <name5, <name6, <name7, <name8, <name9, <name10, <name11, <name12, <name13, <name14, <name15
nameHi: .byte >name0, >name1, >name2, >name3, >name4, >name5, >name6, >name7, >name8, >name9, >name10, >name11, >name12, >name13, >name14, >name15
briefLo: .byte <brief0, <brief1, <brief2, <brief3, <brief4, <brief5, <brief6, <brief7, <brief8, <brief9, <brief10, <brief11, <brief12, <brief13, <brief14, <brief15
briefHi: .byte >brief0, >brief1, >brief2, >brief3, >brief4, >brief5, >brief6, >brief7, >brief8, >brief9, >brief10, >brief11, >brief12, >brief13, >brief14, >brief15
startX: .byte 54, 146, 146, 146, 134, 130, 130, 150, 146, 146, 154, 154, 146, 146, 150, 146
startY: .byte 178, 178, 178, 178, 178, 178, 178, 178, 178, 178, 178, 178, 166, 178, 178, 178
enemyTotal: .byte 8, 10, 14, 12, 12, 14, 40, 14, 16, 12, 14, 16, 14, 12, 16, 16
enemyFire: .byte 90, 75, 60, 70, 70, 70, 65, 60, 65, 65, 65, 60, 65, 72, 60, 60
spawnCount: .byte 6, 7, 7, 8, 8, 7, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8
spawnBase: .byte 0, 6, 13, 20, 28, 36, 43, 51, 59, 67, 75, 83, 91, 99, 107, 115
objType: .byte 0, 0, 0, 1, 2, 3, 4, 5, 3, 3, 1, 3, 2, 3, 1, 5
objAX: .byte 2, 2, 2, 126, 190, 2, 130, 126, 2, 2, 126, 2, 134, 2, 82, 122
objAY: .byte 2, 2, 2, 46, 34, 2, 66, 42, 2, 2, 38, 2, 38, 2, 50, 94
objBX: .byte 54, 146, 146, 150, 154, 130, 130, 150, 146, 146, 186, 154, 126, 146, 166, 146
objBY: .byte 178, 178, 178, 174, 174, 178, 178, 178, 178, 178, 166, 178, 166, 178, 166, 178
objHold: .byte 0, 0, 0, 0, 0, 0, 30, 0, 0, 0, 0, 0, 0, 0, 0, 0
patchALo: .byte <noPatch, <noPatch, <noPatch, <patchA3, <patchA4, <noPatch, <patchA6, <noPatch, <noPatch, <noPatch, <patchA10, <noPatch, <patchA12, <noPatch, <patchA14, <noPatch
patchAHi: .byte >noPatch, >noPatch, >noPatch, >patchA3, >patchA4, >noPatch, >patchA6, >noPatch, >noPatch, >noPatch, >patchA10, >noPatch, >patchA12, >noPatch, >patchA14, >noPatch
patchBLo: .byte <noPatch, <noPatch, <noPatch, <noPatch, <noPatch, <noPatch, <noPatch, <noPatch, <noPatch, <noPatch, <noPatch, <noPatch, <noPatch, <noPatch, <noPatch, <noPatch
patchBHi: .byte >noPatch, >noPatch, >noPatch, >noPatch, >noPatch, >noPatch, >noPatch, >noPatch, >noPatch, >noPatch, >noPatch, >noPatch, >noPatch, >noPatch, >noPatch, >noPatch
msgLo: .byte 0, 0, 0, <msg3, <msg4, 0, <msg6, <msg7, 0, 0, <msg10, <msg11, <msg12, <msg13, <msg14, <msg15
msgHi: .byte 0, 0, 0, >msg3, >msg4, 0, >msg6, >msg7, 0, 0, >msg10, >msg11, >msg12, >msg13, >msg14, >msg15
wonLo: .byte <won0, <won1, <won2, <won3, <won4, <won5, <won6, <won7, <won8, <won9, <won10, <won11, <won12, <won13, <won14, <won15
wonHi: .byte >won0, >won1, >won2, >won3, >won4, >won5, >won6, >won7, >won8, >won9, >won10, >won11, >won12, >won13, >won14, >won15
palBg: .byte 5, 5, 5, 5, 5, 5, 5, 7, 15, 12, 5, 5, 7, 9, 12, 12
palMc1: .byte 13, 13, 13, 13, 13, 13, 13, 1, 1, 15, 13, 13, 13, 8, 15, 15
palMc2: .byte 9, 9, 9, 9, 9, 9, 9, 9, 11, 11, 9, 9, 9, 11, 11, 9
palBullet: .byte 7, 7, 7, 7, 7, 7, 7, 0, 0, 7, 7, 7, 0, 7, 7, 7
palCram: .byte 6, 6, 6, 7, 6, 7, 7, 6, 3, 2, 7, 6, 6, 7, 7, 2
palSquad: .byte 8, 8, 8, 8, 8, 8, 8, 8, 1, 8, 8, 8, 8, 8, 8, 8
palEnemy: .byte 12, 12, 12, 12, 12, 12, 12, 12, 12, 6, 12, 12, 6, 12, 2, 6
palSprK: .byte 0, 0, 0, 0, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0
tgtCount: .byte 0, 0, 0, 0, 0, 5, 0, 0, 4, 5, 0, 3, 0, 3, 0, 0
tgtBase: .byte 0, 0, 0, 0, 0, 0, 5, 5, 5, 9, 14, 14, 17, 17, 20, 20
objAll: .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 0
tgtX0: .byte 40, 76, 156, 200, 216, 88, 164, 116, 140, 28, 220, 84, 208, 36, 40, 208, 120, 48, 124, 200
tgtX1: .byte 56, 92, 172, 208, 224, 100, 176, 124, 148, 36, 228, 92, 216, 44, 48, 216, 128, 56, 132, 208
tgtY0: .byte 56, 56, 56, 52, 52, 8, 8, 12, 12, 16, 24, 56, 112, 112, 16, 16, 32, 16, 12, 16
tgtY1: .byte 68, 68, 68, 60, 60, 20, 20, 20, 20, 24, 32, 64, 120, 120, 24, 24, 40, 24, 20, 24
tgtHpInit: .byte 10, 10, 10, 6, 6, 10, 10, 6, 6, 4, 4, 4, 4, 4, 5, 5, 5, 4, 4, 4
tgtPatchLo: .byte <wreck5_0, <wreck5_1, <wreck5_2, <wreck5_3, <wreck5_4, <wreck8_0, <wreck8_1, <wreck8_2, <wreck8_3, <wreck9_0, <wreck9_1, <wreck9_2, <wreck9_3, <wreck9_4, <wreck11_0, <wreck11_1, <wreck11_2, <wreck13_0, <wreck13_1, <wreck13_2
tgtPatchHi: .byte >wreck5_0, >wreck5_1, >wreck5_2, >wreck5_3, >wreck5_4, >wreck8_0, >wreck8_1, >wreck8_2, >wreck8_3, >wreck9_0, >wreck9_1, >wreck9_2, >wreck9_3, >wreck9_4, >wreck11_0, >wreck11_1, >wreck11_2, >wreck13_0, >wreck13_1, >wreck13_2
tgtSnipe: .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 0, 0, 0, 1, 1, 1
noPatch: .byte 255
grassTab: .byte 64, 67, 70, 73, 64, 64, 79, 64, 67, 70, 73, 64, 64, 79, 82, 83, 65, 68, 71, 74, 64, 77, 80, 65, 68, 71, 74, 64, 77, 80, 65, 83, 66, 69, 72, 75, 76, 78, 81, 66, 69, 72, 75, 76, 78, 81, 69, 82
spawnX: .byte 162, 82, 226, 34, 130, 234, 42, 114, 202, 234, 66, 178, 226, 82, 122, 170, 146, 98, 34, 226, 82, 162, 102, 158, 34, 226, 74, 194, 154, 226, 98, 34, 234, 122, 26, 226, 18, 98, 234, 34, 226, 90, 178, 34, 230, 26, 234, 66, 202, 90, 178, 82, 186, 58, 202, 34, 226, 98, 178, 26, 226, 42, 218, 98, 178, 26, 234, 34, 98, 178, 234, 34, 162, 226, 82, 42, 218, 82, 178, 26, 234, 58, 226, 34, 226, 82, 178, 26, 234, 106, 162, 42, 218, 74, 186, 50, 210, 114, 154, 26, 234, 74, 186, 30, 226, 98, 162, 34, 226, 178, 34, 226, 82, 178, 130, 18, 234, 42, 218, 98, 162, 26, 234
spawnY: .byte 26, 34, 74, 82, 66, 162, 26, 18, 42, 62, 58, 62, 138, 38, 34, 38, 58, 62, 82, 106, 38, 34, 70, 70, 98, 98, 138, 126, 26, 34, 50, 58, 74, 82, 146, 146, 42, 42, 42, 118, 118, 122, 126, 26, 26, 86, 82, 122, 122, 18, 18, 18, 34, 58, 58, 90, 98, 106, 122, 26, 26, 74, 82, 90, 98, 154, 154, 26, 18, 22, 50, 62, 66, 122, 122, 34, 34, 18, 18, 114, 114, 146, 138, 74, 74, 26, 22, 158, 154, 90, 90, 82, 82, 42, 42, 122, 122, 90, 90, 42, 42, 58, 58, 114, 114, 82, 82, 26, 26, 50, 122, 122, 138, 138, 58, 18, 18, 62, 62, 46, 78, 126, 126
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
map6:     // 1798 bytes ingepakt (3072 uitgepakt)
        .byte 64, 242, 255, 17, 66, 64, 64, 65, 245, 64, 244, 65, 240, 163, 164, 65, 242, 64, 247, 165, 166, 64, 64, 66
        .byte 64, 163, 164, 64, 245, 66, 242, 64, 66, 242, 64, 64, 65, 245, 64, 244, 65, 247, 64, 247, 167, 168, 64, 241
        .byte 65, 241, 64, 124, 125, 126, 64, 64, 66, 241, 64, 240, 66, 240, 64, 240, 65, 244, 64, 242, 65, 64, 241, 65
        .byte 245, 64, 245, 65, 242, 64, 64, 65, 243, 127, 128, 129, 64, 247, 66, 64, 242, 65, 243, 64, 66, 64, 240, 65
        .byte 255, 20, 64, 65, 145, 146, 65, 65, 64, 64, 65, 163, 164, 65, 240, 130, 131, 132, 65, 65, 64, 251, 66, 252
        .byte 64, 249, 66, 64, 64, 65, 240, 147, 148, 65, 65, 64, 64, 65, 243, 133, 134, 135, 65, 65, 64, 242, 65, 64
        .byte 243, 66, 240, 198, 66, 198, 66, 198, 66, 196, 66, 198, 66, 66, 197, 66, 244, 64, 243, 66, 66, 64, 124, 125
        .byte 126, 65, 149, 150, 65, 65, 64, 255, 21, 65, 64, 255, 25, 66, 64, 245, 127, 128, 129, 65, 248, 64, 65, 241
        .byte 165, 166, 65, 245, 66, 240, 201, 200, 243, 202, 66, 196, 66, 198, 66, 201, 200, 243, 202, 66, 241, 64, 244, 130
        .byte 131, 132, 65, 241, 151, 152, 65, 247, 167, 168, 65, 244, 66, 66, 197, 255, 23, 66, 198, 66, 240, 64, 242, 65
        .byte 133, 134, 135, 65, 151, 152, 65, 153, 154, 65, 240, 136, 137, 138, 65, 249, 66, 243, 197, 66, 196, 66, 241, 220
        .byte 66, 244, 198, 66, 199, 66, 244, 64, 243, 65, 241, 153, 154, 65, 155, 156, 65, 240, 139, 140, 141, 65, 242, 145
        .byte 146, 65, 241, 66, 248, 196, 66, 241, 188, 66, 198, 66, 196, 66, 243, 198, 66, 196, 66, 65, 65, 64, 242, 169
        .byte 65, 240, 155, 156, 65, 241, 64, 65, 142, 143, 144, 65, 242, 147, 148, 65, 241, 66, 66, 214, 215, 66, 66, 210
        .byte 211, 66, 243, 220, 66, 189, 66, 248, 65, 240, 196, 65, 64, 245, 255, 17, 65, 149, 150, 65, 240, 66, 240, 216
        .byte 217, 66, 66, 212, 213, 66, 182, 183, 184, 66, 244, 196, 66, 182, 183, 184, 66, 214, 215, 65, 65, 197, 65, 240
        .byte 214, 215, 64, 242, 65, 242, 145, 146, 65, 163, 164, 65, 241, 163, 164, 65, 244, 66, 197, 66, 218, 219, 66, 246
        .byte 64, 64, 204, 205, 206, 66, 243, 65, 216, 217, 65, 243, 216, 217, 64, 242, 65, 124, 125, 126, 65, 147, 148, 65
        .byte 64, 64, 65, 65, 64, 65, 241, 64, 240, 65, 65, 64, 66, 246, 197, 66, 66, 198, 64, 92, 98, 207, 208, 209
        .byte 92, 98, 66, 65, 241, 218, 219, 65, 241, 197, 65, 218, 219, 64, 64, 65, 241, 127, 128, 129, 65, 149, 150, 65
        .byte 64, 240, 65, 64, 240, 163, 164, 64, 64, 66, 66, 64, 66, 242, 197, 66, 210, 211, 66, 241, 65, 64, 93, 101
        .byte 100, 240, 101, 99, 66, 66, 214, 215, 65, 241, 210, 211, 65, 242, 64, 64, 65, 157, 158, 65, 130, 131, 132, 65
        .byte 241, 66, 240, 64, 64, 66, 64, 242, 66, 242, 196, 66, 241, 212, 213, 66, 197, 66, 66, 65, 88, 101, 244, 94
        .byte 66, 216, 217, 65, 198, 65, 65, 212, 213, 65, 198, 65, 240, 64, 64, 65, 159, 160, 65, 133, 134, 135, 65, 241
        .byte 66, 241, 64, 244, 66, 252, 196, 65, 65, 93, 101, 242, 99, 66, 66, 218, 219, 65, 248, 64, 64, 65, 161, 162
        .byte 65, 245, 66, 241, 64, 157, 158, 66, 243, 64, 64, 66, 163, 164, 66, 196, 66, 241, 198, 66, 240, 65, 89, 97
        .byte 97, 101, 101, 97, 95, 66, 65, 241, 197, 65, 65, 196, 65, 214, 215, 65, 65, 64, 240, 65, 245, 151, 152, 65
        .byte 66, 241, 64, 159, 160, 66, 240, 165, 166, 64, 240, 66, 243, 220, 66, 240, 64, 64, 65, 65, 64, 240, 93, 99
        .byte 66, 66, 65, 247, 216, 217, 65, 65, 64, 240, 65, 242, 64, 64, 65, 153, 154, 65, 66, 241, 64, 161, 162, 66
        .byte 240, 167, 168, 64, 240, 66, 240, 210, 211, 66, 240, 64, 182, 183, 184, 64, 197, 65, 198, 65, 93, 99, 65, 241
        .byte 182, 183, 184, 65, 242, 218, 219, 65, 65, 64, 247, 65, 155, 156, 65, 66, 241, 64, 242, 66, 66, 64, 242, 66
        .byte 66, 212, 213, 66, 64, 196, 64, 242, 65, 241, 93, 99, 65, 65, 196, 65, 243, 196, 65, 242, 64, 248, 65, 241
        .byte 64, 240, 66, 64, 242, 66, 66, 64, 242, 66, 66, 64, 247, 65, 241, 93, 101, 98, 65, 251, 64, 248, 65, 241
        .byte 64, 243, 65, 240, 64, 165, 166, 64, 244, 201, 200, 245, 202, 65, 240, 89, 101, 99, 65, 201, 200, 245, 202, 65
        .byte 65, 64, 242, 65, 244, 64, 246, 65, 124, 125, 126, 65, 167, 168, 64, 245, 66, 243, 65, 241, 199, 65, 65, 93
        .byte 99, 65, 251, 64, 241, 65, 157, 158, 65, 124, 125, 126, 64, 245, 169, 65, 127, 128, 129, 65, 65, 64, 246, 66
        .byte 198, 66, 66, 197, 65, 240, 197, 65, 241, 93, 99, 65, 65, 199, 65, 65, 198, 65, 197, 65, 244, 64, 240, 65
        .byte 159, 160, 65, 127, 128, 129, 64, 241, 65, 64, 241, 65, 130, 131, 132, 65, 65, 64, 246, 66, 241, 65, 245, 92
        .byte 101, 95, 65, 253, 64, 64, 65, 161, 162, 65, 130, 131, 132, 64, 241, 65, 243, 133, 134, 135, 65, 169, 64, 64
        .byte 203, 203, 64, 203, 242, 66, 203, 240, 65, 240, 220, 65, 65, 92, 101, 99, 65, 240, 196, 65, 65, 203, 242, 64
        .byte 203, 242, 64, 64, 65, 241, 133, 134, 135, 65, 65, 163, 164, 65, 65, 157, 158, 65, 244, 64, 247, 66, 241, 65
        .byte 243, 93, 101, 95, 65, 243, 66, 64, 242, 65, 242, 64, 64, 65, 145, 146, 65, 243, 64, 240, 65, 159, 160, 65
        .byte 244, 64, 247, 66, 246, 92, 101, 99, 66, 244, 64, 242, 65, 243, 64, 64, 65, 147, 148, 65, 244, 64, 64, 65
        .byte 161, 162, 65, 65, 64, 251, 66, 247, 93, 101, 95, 66, 66, 64, 245, 65, 245, 64, 64, 65, 149, 150, 65, 151
        .byte 152, 65, 65, 64, 242, 65, 65, 85, 169, 85, 64, 240, 85, 64, 85, 65, 65, 64, 240, 66, 245, 64, 240, 92
        .byte 101, 99, 66, 64, 240, 65, 252, 64, 65, 242, 153, 154, 65, 242, 66, 64, 64, 65, 65, 85, 84, 85, 64, 85
        .byte 84, 85, 84, 136, 137, 138, 64, 64, 66, 243, 169, 64, 241, 89, 101, 99, 64, 241, 65, 124, 125, 126, 65, 250
        .byte 145, 146, 65, 65, 155, 156, 65, 136, 137, 138, 65, 66, 84, 85, 84, 85, 84, 64, 84, 85, 84, 151, 152, 65
        .byte 139, 140, 141, 64, 64, 66, 243, 64, 243, 89, 101, 98, 64, 240, 65, 127, 128, 129, 65, 247, 64, 64, 85, 147
        .byte 148, 84, 85, 84, 85, 84, 139, 140, 141, 65, 66, 85, 84, 64, 84, 64, 64, 85, 84, 85, 153, 154, 84, 142
        .byte 143, 144, 64, 64, 66, 242, 64, 245, 89, 101, 98, 65, 240, 130, 131, 132, 65, 247, 84, 85, 84, 149, 150, 85
        .byte 84, 65, 84, 85, 142, 143, 144, 65, 85, 84, 85, 84, 85, 84, 64, 84, 85, 84, 155, 156, 85, 84, 85, 84
        .byte 64, 64, 66, 64, 242, 65, 241, 64, 65, 240, 89, 101, 98, 65, 65, 133, 134, 135, 65, 241, 64, 65, 241, 84
        .byte 85, 84, 85, 84, 65, 84, 85, 84, 85, 84, 85, 84, 85, 84, 163, 164, 84, 85, 84, 85, 65, 85, 65, 85
        .byte 84, 85, 65, 85, 84, 64, 64, 85, 64, 64, 163, 164, 64, 64, 151, 152, 65, 65, 64, 65, 241, 89, 101, 98
        .byte 65, 244, 64, 240, 65, 65, 84, 136, 137, 138, 84, 85, 84, 85, 84, 65, 65, 85, 65, 85, 84, 85, 85, 84
        .byte 64, 84, 85, 124, 125, 126, 65, 65, 85, 84, 85, 84, 85, 84, 85, 163, 164, 64, 242, 153, 154, 65, 65, 64
        .byte 64, 65, 241, 89, 101, 98, 65, 243, 64, 240, 65, 65, 85, 139, 140, 141, 65, 84, 85, 84, 85, 65, 85, 65
        .byte 85, 124, 125, 126, 84, 85, 84, 85, 84, 127, 128, 129, 84, 85, 64, 64, 84, 85, 84, 85, 64, 244, 65, 155
        .byte 156, 65, 65, 64, 240, 65, 241, 89, 101, 98, 65, 241, 64, 241, 65, 65, 84, 142, 143, 144, 84, 85, 84, 85
        .byte 84, 85, 84, 85, 65, 127, 128, 129, 66, 84, 85, 64, 65, 130, 131, 132, 85, 84, 64, 84, 85, 84, 85, 64
        .byte 124, 125, 126, 64, 240, 65, 243, 64, 245, 93, 99, 64, 245, 65, 65, 85, 65, 85, 84, 65, 84, 85, 84, 85
        .byte 84, 145, 146, 85, 130, 131, 132, 66, 64, 240, 84, 133, 134, 135, 84, 85, 84, 85, 64, 85, 66, 64, 127, 128
        .byte 129, 64, 169, 64, 157, 158, 65, 241, 64, 245, 93, 99, 64, 246, 65, 84, 85, 84, 85, 84, 85, 84, 85, 64
        .byte 85, 147, 148, 84, 133, 134, 135, 64, 241, 85, 84, 85, 84, 85, 84, 85, 84, 85, 66, 66, 64, 130, 131, 132
        .byte 64, 240, 159, 160, 65, 65, 64, 247, 93, 99, 64, 247, 65, 84, 85, 65, 85, 65, 85, 84, 85, 84, 149, 150
        .byte 85, 84, 65, 84, 64, 241, 65, 241, 84, 65, 64, 65, 64, 241, 133, 134, 135, 64, 240, 161, 162, 65, 65, 64
        .byte 66, 246, 93, 99, 64, 247, 65, 65, 124, 125, 126, 85, 84, 163, 164, 85, 84, 85, 84, 163, 164, 65, 64, 248
        .byte 65, 163, 164, 64, 65, 65, 64, 243, 65, 240, 66, 247, 93, 99, 66, 64, 246, 65, 65, 127, 128, 129, 65, 85
        .byte 65, 65, 84, 85, 84, 85, 65, 240, 169, 65, 65, 64, 245, 65, 64, 64, 65, 240, 64, 244, 65, 64, 66, 247
        .byte 93, 99, 66, 64, 246, 65, 65, 130, 131, 132, 65, 240, 84, 65, 240, 136, 137, 138, 65, 242, 64, 244, 65, 64
        .byte 240, 163, 164, 64, 64, 66, 66, 64, 163, 164, 65, 64, 66, 247, 93, 99, 66, 64, 247, 65, 133, 134, 135, 65
        .byte 240, 157, 158, 65, 65, 139, 140, 141, 65, 242, 64, 64, 65, 242, 64, 245, 66, 66, 64, 64, 65, 65, 64, 66
        .byte 247, 93, 99, 66, 240, 64, 245, 65, 244, 159, 160, 65, 65, 142, 143, 144, 65, 243, 64, 65, 163, 164, 65, 65
        .byte 64, 241, 169, 64, 243, 65, 241, 64, 66, 246, 93, 99, 66, 241, 64, 244, 65, 244, 161, 162, 65, 243
map5:     // 1790 bytes ingepakt (3072 uitgepakt)
        .byte 65, 124, 125, 126, 65, 65, 64, 247, 65, 145, 146, 65, 163, 164, 65, 151, 152, 65, 243, 124, 125, 126, 65, 242
        .byte 163, 164, 65, 65, 64, 243, 65, 243, 165, 166, 64, 242, 66, 66, 65, 127, 128, 129, 65, 65, 64, 247, 65, 147
        .byte 148, 65, 241, 153, 154, 65, 243, 127, 128, 129, 65, 246, 64, 243, 65, 151, 152, 65, 240, 167, 168, 64, 240, 124
        .byte 125, 126, 64, 65, 130, 131, 132, 65, 240, 64, 242, 65, 242, 149, 150, 65, 241, 155, 156, 65, 243, 130, 131, 132
        .byte 65, 65, 64, 64, 65, 242, 64, 244, 153, 154, 65, 243, 64, 64, 127, 128, 129, 64, 65, 133, 134, 135, 255, 27
        .byte 65, 133, 134, 135, 65, 65, 64, 247, 66, 64, 240, 155, 156, 65, 124, 125, 126, 65, 65, 64, 65, 130, 131, 132
        .byte 64, 255, 36, 65, 64, 241, 66, 240, 64, 247, 127, 128, 129, 65, 65, 64, 65, 133, 134, 135, 64, 65, 240, 163
        .byte 164, 65, 170, 171, 172, 173, 65, 65, 170, 171, 172, 173, 64, 241, 218, 219, 220, 221, 65, 249, 218, 219, 220, 221
        .byte 66, 64, 242, 170, 171, 172, 173, 64, 240, 130, 131, 132, 65, 251, 174, 175, 176, 177, 65, 65, 174, 175, 176, 177
        .byte 64, 241, 222, 223, 224, 225, 65, 241, 170, 171, 172, 173, 64, 240, 66, 222, 223, 224, 225, 64, 243, 174, 175, 176
        .byte 177, 64, 240, 133, 134, 135, 65, 145, 146, 65, 244, 157, 158, 65, 65, 178, 179, 180, 181, 65, 65, 178, 179, 180
        .byte 181, 64, 241, 226, 227, 228, 229, 65, 241, 174, 175, 176, 177, 64, 64, 66, 66, 226, 227, 228, 229, 64, 243, 178
        .byte 179, 180, 181, 64, 243, 65, 147, 148, 65, 65, 64, 65, 241, 159, 160, 65, 249, 64, 244, 65, 242, 178, 179, 180
        .byte 181, 64, 66, 243, 64, 244, 65, 240, 64, 240, 165, 166, 64, 240, 149, 150, 65, 244, 161, 162, 65, 245, 163, 164
        .byte 65, 65, 64, 244, 65, 65, 212, 65, 65, 64, 242, 66, 243, 64, 241, 212, 64, 64, 65, 65, 64, 241, 167, 168
        .byte 66, 66, 64, 65, 251, 64, 241, 65, 242, 64, 244, 65, 242, 64, 242, 66, 243, 64, 251, 66, 240, 64, 65, 242
        .byte 151, 152, 65, 243, 64, 242, 65, 242, 64, 243, 65, 243, 64, 64, 92, 98, 64, 240, 66, 241, 64, 247, 187, 187
        .byte 64, 244, 212, 65, 240, 153, 154, 64, 252, 65, 240, 64, 241, 65, 243, 64, 64, 93, 99, 255, 27, 64, 65, 240
        .byte 155, 156, 64, 251, 65, 251, 64, 64, 93, 99, 255, 18, 64, 208, 209, 64, 64, 208, 209, 64, 240, 65, 242, 64
        .byte 247, 196, 197, 198, 199, 65, 242, 196, 197, 198, 199, 65, 240, 64, 241, 93, 99, 64, 244, 196, 197, 198, 199, 66
        .byte 243, 64, 210, 211, 64, 64, 210, 211, 64, 187, 64, 240, 65, 240, 66, 241, 64, 243, 200, 201, 202, 203, 65, 242
        .byte 200, 201, 202, 203, 64, 244, 93, 99, 64, 241, 65, 65, 64, 200, 201, 202, 203, 66, 243, 64, 242, 65, 65, 64
        .byte 242, 65, 157, 158, 66, 242, 64, 240, 65, 65, 204, 205, 206, 207, 65, 242, 204, 205, 206, 207, 64, 244, 93, 99
        .byte 64, 240, 65, 241, 204, 205, 206, 207, 66, 243, 64, 240, 65, 243, 64, 240, 65, 159, 160, 66, 242, 64, 240, 65
        .byte 64, 241, 65, 248, 64, 243, 93, 99, 64, 64, 65, 243, 64, 64, 66, 244, 64, 240, 65, 243, 64, 240, 65, 161
        .byte 162, 66, 243, 64, 64, 65, 64, 241, 65, 251, 64, 240, 93, 99, 65, 245, 64, 64, 66, 244, 64, 64, 65, 243
        .byte 64, 230, 64, 241, 65, 66, 243, 64, 244, 65, 252, 64, 65, 93, 99, 65, 245, 64, 240, 66, 242, 64, 240, 65
        .byte 242, 64, 245, 66, 66, 255, 28, 216, 213, 213, 255, 32, 216, 66, 66, 213, 213, 215, 255, 56, 213, 215, 213, 213
        .byte 66, 66, 213, 214, 215, 214, 213, 214, 213, 214, 213, 214, 213, 214, 213, 214, 213, 214, 213, 214, 213, 214, 213, 214
        .byte 213, 214, 213, 214, 213, 214, 213, 214, 213, 214, 213, 214, 213, 214, 213, 214, 213, 214, 213, 214, 213, 214, 213, 214
        .byte 213, 214, 213, 214, 213, 214, 213, 214, 213, 214, 213, 214, 213, 215, 213, 214, 66, 66, 213, 213, 215, 255, 56, 213
        .byte 215, 213, 213, 66, 64, 255, 34, 217, 213, 213, 255, 26, 217, 64, 243, 66, 249, 64, 64, 65, 247, 64, 240, 66
        .byte 240, 93, 99, 66, 247, 255, 19, 64, 169, 64, 64, 66, 169, 66, 248, 64, 65, 157, 158, 65, 157, 158, 65, 242
        .byte 64, 240, 66, 66, 93, 99, 66, 243, 64, 64, 66, 66, 64, 246, 165, 166, 64, 64, 65, 240, 64, 245, 66, 243
        .byte 182, 183, 183, 184, 66, 66, 64, 159, 160, 65, 159, 160, 65, 182, 183, 184, 65, 64, 169, 64, 66, 66, 93, 99
        .byte 66, 242, 64, 240, 182, 183, 183, 184, 64, 244, 167, 168, 64, 64, 65, 163, 164, 65, 64, 242, 151, 152, 64, 66
        .byte 241, 64, 66, 243, 64, 161, 162, 65, 161, 162, 65, 243, 64, 240, 66, 93, 99, 66, 242, 255, 18, 64, 65, 244
        .byte 64, 64, 153, 154, 64, 136, 137, 138, 64, 243, 66, 66, 64, 65, 247, 64, 240, 66, 66, 93, 99, 66, 64, 243
        .byte 169, 64, 252, 65, 241, 145, 146, 65, 240, 155, 156, 64, 139, 140, 141, 64, 64, 163, 164, 65, 65, 64, 240, 65
        .byte 247, 64, 65, 65, 64, 64, 93, 99, 66, 64, 136, 137, 138, 64, 64, 66, 240, 64, 64, 65, 240, 64, 248, 65
        .byte 147, 148, 65, 241, 84, 85, 142, 143, 144, 85, 84, 85, 65, 240, 64, 245, 65, 241, 64, 64, 65, 163, 164, 64
        .byte 93, 99, 66, 64, 139, 140, 141, 64, 64, 66, 169, 66, 64, 157, 158, 65, 241, 169, 64, 242, 65, 241, 149, 150
        .byte 65, 84, 65, 84, 85, 84, 85, 84, 85, 65, 85, 65, 85, 65, 247, 64, 243, 65, 65, 64, 64, 93, 99, 66
        .byte 64, 142, 143, 144, 64, 64, 66, 240, 64, 159, 160, 85, 157, 158, 84, 65, 65, 85, 84, 65, 64, 65, 163, 164
        .byte 65, 240, 84, 85, 65, 65, 84, 85, 84, 85, 84, 65, 84, 85, 84, 124, 125, 126, 65, 65, 124, 125, 126, 65
        .byte 244, 64, 65, 157, 158, 64, 93, 99, 66, 64, 243, 66, 169, 66, 85, 161, 162, 84, 159, 160, 85, 136, 137, 138
        .byte 85, 65, 85, 65, 243, 85, 84, 85, 163, 164, 84, 85, 84, 85, 84, 85, 64, 85, 127, 128, 129, 65, 65, 127
        .byte 128, 129, 65, 65, 136, 137, 138, 65, 65, 64, 65, 159, 160, 64, 93, 99, 66, 64, 245, 66, 64, 85, 84, 64
        .byte 161, 162, 84, 139, 140, 141, 65, 85, 151, 152, 65, 65, 64, 64, 85, 84, 85, 84, 65, 84, 85, 84, 85, 84
        .byte 64, 84, 85, 84, 130, 131, 132, 65, 65, 130, 131, 132, 65, 65, 139, 140, 141, 65, 65, 64, 65, 161, 162, 64
        .byte 93, 99, 66, 241, 64, 151, 152, 64, 64, 84, 85, 84, 85, 84, 85, 84, 85, 142, 143, 144, 85, 84, 153, 154
        .byte 65, 65, 64, 85, 84, 85, 84, 65, 84, 65, 65, 85, 64, 85, 64, 85, 84, 85, 133, 134, 135, 85, 65, 133
        .byte 134, 135, 65, 65, 142, 143, 144, 65, 65, 64, 242, 93, 99, 66, 241, 64, 153, 154, 64, 64, 85, 84, 85, 84
        .byte 85, 84, 64, 84, 85, 84, 85, 84, 85, 155, 156, 65, 65, 64, 64, 85, 84, 85, 124, 125, 126, 85, 84, 85
        .byte 84, 65, 84, 85, 65, 85, 84, 85, 65, 249, 64, 65, 64, 240, 93, 99, 66, 241, 64, 155, 156, 64, 64, 169
        .byte 85, 84, 85, 66, 85, 84, 85, 84, 65, 84, 85, 65, 85, 84, 65, 65, 64, 64, 84, 85, 84, 127, 128, 129
        .byte 84, 65, 64, 85, 84, 163, 164, 85, 84, 65, 84, 65, 249, 64, 240, 66, 66, 93, 99, 66, 241, 64, 243, 84
        .byte 85, 84, 85, 84, 85, 84, 85, 84, 85, 84, 85, 84, 65, 240, 64, 240, 84, 85, 130, 131, 132, 85, 84, 85
        .byte 64, 65, 84, 85, 65, 85, 84, 65, 240, 64, 64, 65, 145, 146, 65, 240, 64, 242, 66, 66, 93, 99, 66, 66
        .byte 64, 243, 157, 158, 64, 84, 85, 84, 66, 84, 85, 84, 85, 163, 164, 64, 85, 64, 240, 66, 64, 240, 84, 133
        .byte 134, 135, 84, 85, 84, 85, 84, 85, 84, 85, 84, 163, 164, 65, 65, 64, 64, 65, 147, 148, 65, 241, 64, 241
        .byte 66, 66, 93, 99, 66, 66, 64, 241, 66, 64, 159, 160, 64, 64, 84, 85, 84, 85, 84, 85, 64, 85, 84, 64
        .byte 240, 65, 64, 66, 66, 64, 64, 65, 65, 85, 84, 65, 84, 85, 84, 65, 136, 137, 138, 65, 64, 64, 65, 65
        .byte 64, 64, 65, 149, 150, 65, 240, 64, 242, 66, 66, 93, 99, 66, 66, 64, 242, 65, 161, 162, 64, 243, 85, 64
        .byte 65, 65, 64, 157, 158, 64, 240, 66, 66, 64, 64, 65, 243, 64, 64, 65, 139, 140, 141, 64, 246, 65, 241, 64
        .byte 242, 66, 66, 93, 99, 66, 66, 64, 242, 65, 251, 159, 160, 64, 64, 66, 241, 64, 65, 124, 125, 126, 65, 240
        .byte 64, 65, 142, 143, 144, 64, 246, 65, 241, 64, 241, 66, 240, 93, 99, 66, 240, 64, 241, 65, 242, 124, 125, 126
        .byte 65, 157, 158, 65, 240, 161, 162, 64, 64, 66, 241, 64, 65, 127, 128, 129, 65, 240, 64, 65, 240, 64, 241, 163
        .byte 164, 64, 64, 124, 125, 126, 65, 240, 64, 241, 66, 240, 93, 99, 66, 240, 64, 240, 65, 65, 64, 240, 65, 127
        .byte 128, 129, 65, 159, 160, 65, 240, 64, 242, 66, 240, 64, 65, 130, 131, 132, 65, 240, 64, 65, 163, 164, 64, 245
        .byte 127, 128, 129, 65, 65, 64, 242, 66, 240, 93, 99, 66, 240, 64, 240, 65, 165, 166, 64, 64, 65, 130, 131, 132
        .byte 65, 161, 162, 65, 240, 64, 240, 163, 164, 66, 240, 64, 65, 133, 134, 135, 65, 244, 64, 64, 163, 164, 64, 241
        .byte 130, 131, 132, 65, 65, 64, 245, 93, 99, 66, 240, 64, 240, 65, 167, 168, 64, 64, 65, 133, 134, 135, 65, 242
        .byte 64, 66, 66, 64, 240, 66, 241, 64, 65, 247, 64, 244, 65, 133, 134, 135, 65, 65, 64, 245, 93, 99, 64, 66
        .byte 66, 64, 240, 65, 65, 64, 240, 65, 246, 64, 66, 66, 64, 240
map2:     // 1764 bytes ingepakt (3072 uitgepakt)
        .byte 64, 240, 65, 249, 64, 66, 240, 64, 242, 255, 18, 65, 64, 169, 65, 163, 164, 65, 64, 64, 66, 243, 64, 246
        .byte 65, 247, 163, 164, 65, 65, 64, 66, 240, 64, 242, 255, 17, 65, 64, 240, 65, 242, 64, 64, 66, 242, 64, 246
        .byte 65, 124, 125, 126, 65, 65, 157, 158, 65, 242, 255, 37, 185, 64, 66, 242, 64, 245, 65, 127, 128, 129, 65, 65
        .byte 159, 160, 65, 242, 186, 64, 252, 65, 246, 64, 248, 186, 64, 251, 65, 130, 131, 132, 65, 65, 161, 162, 65, 65
        .byte 163, 164, 65, 186, 64, 64, 170, 171, 172, 173, 64, 241, 170, 171, 172, 173, 64, 64, 65, 244, 64, 170, 171, 172
        .byte 173, 64, 64, 170, 171, 172, 173, 64, 186, 64, 241, 124, 125, 126, 64, 244, 65, 133, 134, 135, 65, 246, 186, 64
        .byte 64, 174, 175, 176, 177, 64, 241, 174, 175, 176, 177, 64, 240, 65, 243, 64, 174, 175, 176, 177, 64, 64, 174, 175
        .byte 176, 177, 64, 186, 64, 240, 65, 127, 128, 129, 64, 240, 163, 164, 64, 64, 65, 246, 163, 164, 65, 65, 186, 64
        .byte 64, 178, 179, 180, 181, 64, 240, 66, 178, 179, 180, 181, 64, 242, 187, 187, 65, 65, 64, 178, 179, 180, 181, 64
        .byte 64, 178, 179, 180, 181, 64, 186, 64, 240, 65, 130, 131, 132, 64, 244, 65, 145, 146, 65, 247, 186, 64, 245, 66
        .byte 242, 64, 243, 187, 64, 252, 186, 64, 240, 65, 133, 134, 135, 65, 64, 243, 65, 147, 148, 65, 65, 64, 65, 244
        .byte 186, 64, 243, 202, 203, 204, 66, 242, 64, 247, 202, 203, 204, 64, 242, 208, 64, 64, 186, 64, 240, 65, 242, 64
        .byte 66, 241, 64, 65, 149, 150, 65, 65, 64, 64, 65, 65, 64, 241, 186, 64, 208, 64, 241, 205, 206, 207, 66, 244
        .byte 64, 245, 205, 206, 207, 64, 245, 186, 64, 240, 65, 243, 64, 242, 65, 242, 64, 245, 186, 64, 245, 66, 245, 255
        .byte 19, 64, 186, 64, 64, 65, 242, 64, 240, 163, 164, 64, 64, 65, 242, 64, 64, 65, 242, 64, 186, 64, 245, 66
        .byte 245, 255, 19, 64, 186, 64, 65, 65, 163, 164, 65, 65, 64, 64, 65, 64, 240, 65, 240, 64, 242, 65, 157, 158
        .byte 65, 65, 64, 186, 64, 240, 92, 255, 28, 100, 98, 64, 64, 186, 64, 65, 243, 64, 64, 65, 64, 240, 65, 240
        .byte 64, 242, 65, 159, 160, 65, 65, 64, 186, 64, 240, 89, 255, 28, 97, 95, 64, 64, 186, 64, 64, 65, 244, 64
        .byte 66, 240, 65, 240, 64, 242, 65, 161, 162, 65, 65, 64, 186, 65, 240, 170, 171, 172, 173, 64, 240, 66, 244, 255
        .byte 18, 64, 186, 64, 241, 65, 124, 125, 126, 64, 64, 66, 240, 65, 240, 64, 244, 65, 240, 64, 186, 65, 240, 174
        .byte 175, 176, 177, 64, 241, 66, 244, 64, 246, 65, 65, 187, 187, 65, 240, 64, 186, 64, 242, 127, 128, 129, 64, 64
        .byte 66, 240, 65, 244, 64, 241, 65, 240, 186, 65, 240, 178, 179, 180, 181, 64, 182, 183, 183, 184, 66, 241, 92, 98
        .byte 66, 64, 64, 182, 183, 240, 184, 65, 245, 64, 186, 64, 64, 66, 66, 64, 130, 131, 132, 64, 66, 241, 65, 240
        .byte 124, 125, 126, 65, 65, 165, 166, 64, 157, 158, 65, 186, 65, 243, 64, 243, 66, 241, 93, 99, 66, 64, 244, 65
        .byte 244, 64, 64, 186, 64, 64, 66, 66, 64, 133, 134, 135, 64, 66, 66, 64, 64, 65, 240, 127, 128, 129, 65, 65
        .byte 167, 168, 65, 159, 160, 65, 186, 65, 242, 64, 244, 66, 241, 93, 99, 66, 64, 246, 65, 242, 64, 64, 186, 64
        .byte 64, 66, 66, 64, 241, 66, 66, 124, 125, 126, 65, 240, 130, 131, 132, 65, 65, 64, 64, 65, 161, 162, 65, 185
        .byte 253, 66, 93, 99, 66, 255, 17, 185, 64, 240, 66, 64, 242, 66, 127, 128, 129, 65, 240, 133, 134, 135, 65, 65
        .byte 64, 64, 65, 242, 165, 166, 65, 65, 64, 243, 196, 197, 66, 241, 93, 99, 64, 241, 196, 197, 64, 243, 65, 151
        .byte 152, 65, 65, 64, 241, 66, 243, 64, 130, 131, 132, 65, 245, 64, 64, 65, 242, 167, 168, 65, 64, 244, 198, 199
        .byte 64, 241, 93, 99, 64, 241, 198, 199, 64, 242, 65, 65, 153, 154, 65, 65, 64, 241, 66, 243, 64, 133, 134, 135
        .byte 64, 64, 65, 242, 64, 246, 65, 65, 64, 244, 200, 201, 64, 241, 93, 99, 64, 241, 200, 201, 64, 240, 65, 241
        .byte 155, 156, 65, 65, 64, 241, 66, 242, 64, 65, 241, 64, 245, 66, 241, 64, 64, 65, 242, 64, 64, 65, 242, 64
        .byte 242, 93, 99, 64, 240, 66, 64, 241, 65, 246, 64, 241, 66, 64, 240, 65, 243, 64, 244, 106, 66, 242, 64, 65
        .byte 163, 164, 65, 65, 64, 64, 65, 145, 146, 65, 65, 64, 242, 93, 99, 64, 64, 66, 66, 64, 240, 65, 243, 145
        .byte 146, 65, 65, 64, 165, 166, 64, 66, 64, 163, 164, 65, 243, 64, 242, 108, 116, 119, 116, 114, 66, 240, 64, 65
        .byte 245, 147, 148, 65, 65, 64, 242, 93, 99, 64, 242, 65, 245, 147, 148, 85, 84, 85, 167, 168, 84, 66, 84, 85
        .byte 65, 242, 169, 65, 64, 242, 109, 118, 240, 115, 66, 240, 64, 65, 241, 157, 158, 65, 65, 149, 150, 65, 65, 64
        .byte 242, 93, 99, 64, 240, 157, 158, 65, 65, 157, 158, 65, 241, 149, 150, 65, 85, 84, 85, 84, 64, 165, 166, 84
        .byte 85, 84, 65, 242, 64, 241, 108, 119, 120, 117, 117, 118, 114, 66, 64, 64, 151, 152, 65, 65, 159, 160, 65, 243
        .byte 64, 242, 93, 99, 64, 64, 65, 159, 160, 65, 65, 159, 160, 65, 240, 84, 85, 84, 65, 84, 85, 151, 152, 64
        .byte 167, 168, 85, 124, 125, 126, 65, 241, 64, 241, 109, 120, 118, 119, 117, 118, 115, 66, 64, 65, 153, 154, 65, 65
        .byte 161, 162, 65, 247, 64, 93, 99, 64, 64, 65, 161, 162, 65, 65, 161, 162, 65, 65, 84, 169, 65, 85, 84, 85
        .byte 84, 153, 154, 85, 84, 64, 84, 127, 128, 129, 84, 65, 244, 109, 117, 120, 118, 120, 118, 115, 66, 66, 64, 155
        .byte 156, 65, 243, 64, 240, 65, 145, 146, 65, 65, 64, 93, 99, 64, 64, 65, 246, 85, 65, 65, 157, 158, 84, 85
        .byte 155, 156, 84, 85, 64, 65, 130, 131, 132, 85, 65, 240, 157, 158, 64, 104, 119, 118, 117, 120, 119, 118, 117, 110
        .byte 66, 64, 65, 240, 165, 166, 65, 240, 64, 240, 65, 147, 148, 65, 65, 64, 93, 99, 64, 64, 65, 245, 163, 164
        .byte 65, 84, 159, 160, 85, 84, 65, 64, 85, 65, 85, 84, 133, 134, 135, 84, 85, 65, 65, 159, 160, 64, 64, 109
        .byte 119, 242, 115, 66, 66, 64, 64, 65, 65, 167, 168, 64, 243, 65, 149, 150, 65, 65, 64, 93, 99, 64, 246, 65
        .byte 65, 85, 84, 65, 161, 162, 65, 85, 84, 85, 84, 85, 84, 85, 65, 85, 84, 85, 65, 64, 64, 161, 162, 64
        .byte 64, 109, 120, 117, 118, 118, 119, 115, 66, 240, 64, 248, 65, 242, 64, 93, 99, 64, 242, 65, 243, 84, 85, 65
        .byte 85, 84, 85, 84, 85, 84, 85, 84, 85, 84, 85, 84, 85, 84, 65, 64, 169, 64, 241, 105, 117, 119, 120, 118
        .byte 119, 111, 66, 64, 240, 65, 65, 64, 247, 65, 240, 64, 93, 99, 64, 64, 65, 241, 145, 146, 65, 65, 163, 164
        .byte 84, 85, 84, 85, 65, 85, 84, 85, 84, 85, 84, 85, 84, 85, 84, 64, 245, 66, 109, 117, 119, 117, 115, 66
        .byte 66, 64, 151, 152, 64, 169, 64, 247, 66, 66, 64, 64, 93, 99, 64, 64, 65, 163, 164, 65, 147, 148, 65, 242
        .byte 84, 85, 84, 85, 84, 85, 64, 85, 84, 124, 125, 126, 84, 65, 241, 64, 66, 242, 105, 113, 117, 113, 111, 66
        .byte 66, 64, 153, 154, 64, 245, 151, 152, 64, 64, 66, 241, 93, 99, 64, 64, 65, 241, 149, 150, 65, 244, 85, 64
        .byte 85, 64, 85, 84, 85, 127, 128, 129, 65, 163, 164, 65, 65, 66, 64, 66, 243, 103, 66, 241, 64, 155, 156, 64
        .byte 242, 157, 158, 64, 153, 154, 64, 64, 66, 241, 93, 99, 64, 64, 65, 245, 64, 246, 84, 64, 65, 130, 131, 132
        .byte 65, 241, 64, 66, 64, 66, 248, 64, 245, 159, 160, 64, 155, 156, 64, 64, 66, 241, 93, 99, 64, 64, 65, 163
        .byte 164, 65, 242, 64, 240, 65, 64, 244, 65, 133, 134, 135, 65, 241, 64, 66, 64, 66, 240, 64, 242, 66, 240, 64
        .byte 241, 65, 64, 64, 65, 161, 162, 64, 242, 66, 241, 93, 99, 66, 64, 64, 65, 241, 64, 243, 65, 240, 64, 242
        .byte 65, 245, 64, 241, 66, 66, 64, 157, 158, 64, 249, 65, 64, 247, 66, 89, 101, 98, 66, 64, 241, 65, 64, 244
        .byte 65, 65, 64, 242, 65, 242, 64, 157, 158, 64, 65, 64, 240, 66, 64, 159, 160, 65, 243, 64, 243, 65, 243, 64
        .byte 243, 66, 93, 99, 66, 242, 64, 250, 66, 64, 244, 159, 160, 64, 65, 64, 242, 161, 162, 65, 65, 163, 164, 65
        .byte 65, 64, 244, 65, 157, 158, 65, 65, 64, 243, 66, 93, 99, 66, 245, 64, 242, 169, 64, 240, 66, 64, 241, 65
        .byte 65, 64, 64, 161, 162, 65, 65, 64, 241, 65, 247, 169, 65, 243, 159, 160, 65, 65, 64, 243, 66, 93, 99, 66
        .byte 247, 64, 66, 244, 64, 124, 125, 126, 64, 64, 66, 64, 240, 255, 23, 65, 161, 162, 65, 244, 64, 64, 93, 99
        .byte 66, 246, 169, 66, 240, 64, 240, 66, 240, 127, 128, 129, 64, 64, 66, 64, 240, 65, 246, 64, 240, 65, 244, 151
        .byte 152, 65, 248, 64, 64, 93, 99, 66, 251, 145, 146, 66, 240, 130, 131, 132, 64, 64, 66, 64, 145, 146, 65, 65
        .byte 145, 146, 65, 243, 64, 65, 245, 153, 154, 65, 248, 64, 64, 93, 99, 66, 245, 165, 166, 66, 241, 147, 148, 66
        .byte 240, 133, 134, 135, 64, 64, 66, 64, 147, 148, 65, 65, 147, 148, 65, 252, 155, 156, 65, 248, 64, 64, 93, 99
        .byte 66, 245, 167, 168, 66, 240, 64, 149, 150, 64, 245, 66, 64, 149, 150, 65, 65, 149, 150, 255, 27, 65, 64, 240
        .byte 93, 99, 66, 250, 64, 243, 163, 164, 64, 241, 65, 242
map3:     // 1723 bytes ingepakt (3072 uitgepakt)
        .byte 64, 243, 65, 246, 64, 249, 65, 240, 64, 241, 65, 163, 164, 65, 242, 64, 169, 64, 64, 65, 243, 151, 152, 65
        .byte 65, 64, 65, 244, 64, 243, 65, 242, 169, 65, 65, 64, 251, 65, 65, 64, 240, 65, 246, 64, 242, 65, 242, 153
        .byte 154, 65, 65, 64, 65, 244, 64, 242, 65, 246, 255, 37, 185, 65, 155, 156, 65, 65, 64, 65, 252, 157, 158, 65
        .byte 65, 64, 64, 186, 255, 17, 64, 65, 244, 64, 248, 186, 255, 21, 65, 159, 160, 65, 65, 64, 64, 186, 64, 64
        .byte 170, 171, 172, 173, 64, 248, 65, 244, 64, 241, 170, 171, 172, 173, 64, 240, 186, 65, 246, 124, 125, 126, 65, 246
        .byte 161, 162, 65, 65, 64, 64, 186, 64, 64, 174, 175, 176, 177, 218, 64, 66, 66, 187, 187, 66, 66, 64, 240, 65
        .byte 244, 64, 241, 174, 175, 176, 177, 64, 240, 186, 65, 246, 127, 128, 129, 65, 250, 64, 64, 186, 66, 66, 178, 179
        .byte 180, 181, 66, 245, 64, 242, 65, 240, 187, 187, 65, 64, 240, 178, 179, 180, 181, 64, 240, 186, 65, 242, 163, 164
        .byte 65, 65, 130, 131, 132, 65, 243, 145, 146, 65, 242, 169, 64, 186, 66, 252, 64, 241, 65, 244, 64, 64, 66, 242
        .byte 64, 64, 186, 65, 246, 133, 134, 135, 65, 243, 147, 148, 65, 65, 64, 241, 66, 186, 66, 252, 196, 197, 198, 64
        .byte 65, 244, 64, 218, 66, 242, 64, 64, 186, 255, 18, 65, 149, 150, 65, 65, 64, 241, 66, 186, 66, 243, 211, 212
        .byte 213, 66, 243, 199, 200, 201, 64, 64, 65, 240, 211, 212, 213, 64, 64, 66, 242, 64, 64, 186, 65, 247, 151, 152
        .byte 65, 240, 64, 64, 65, 246, 64, 186, 66, 243, 214, 215, 216, 66, 244, 64, 241, 65, 240, 214, 215, 216, 64, 64
        .byte 66, 242, 64, 64, 186, 64, 65, 246, 153, 154, 65, 64, 65, 246, 124, 125, 126, 64, 186, 66, 253, 92, 98, 64
        .byte 64, 217, 64, 65, 240, 64, 240, 66, 241, 64, 240, 186, 64, 64, 65, 163, 164, 65, 65, 64, 64, 65, 155, 156
        .byte 65, 64, 65, 163, 164, 65, 65, 64, 240, 65, 127, 128, 129, 65, 186, 66, 253, 93, 99, 64, 247, 66, 241, 64
        .byte 240, 186, 64, 64, 65, 242, 64, 64, 65, 241, 64, 65, 242, 64, 240, 65, 130, 131, 132, 65, 186, 64, 66, 170
        .byte 171, 172, 173, 66, 242, 217, 66, 241, 93, 99, 64, 247, 170, 171, 172, 173, 64, 240, 186, 64, 64, 65, 248, 64
        .byte 65, 240, 165, 166, 64, 240, 65, 133, 134, 135, 65, 186, 64, 64, 174, 175, 176, 177, 66, 247, 93, 99, 64, 247
        .byte 174, 175, 176, 177, 64, 240, 186, 64, 241, 65, 124, 125, 126, 64, 242, 65, 241, 167, 168, 64, 240, 65, 242, 186
        .byte 64, 64, 178, 179, 180, 181, 64, 240, 182, 183, 183, 184, 66, 240, 93, 99, 64, 240, 182, 183, 183, 184, 64, 240
        .byte 178, 179, 180, 181, 65, 240, 186, 64, 241, 65, 127, 128, 129, 64, 64, 66, 64, 64, 157, 158, 65, 243, 64, 65
        .byte 242, 186, 65, 240, 64, 249, 66, 93, 99, 64, 248, 65, 243, 186, 64, 242, 130, 131, 132, 64, 64, 66, 66, 64
        .byte 159, 160, 65, 65, 64, 242, 65, 242, 186, 65, 241, 64, 248, 66, 93, 99, 66, 64, 246, 65, 244, 186, 64, 242
        .byte 133, 134, 135, 64, 64, 66, 240, 161, 162, 65, 243, 64, 243, 186, 65, 241, 64, 248, 66, 93, 99, 66, 64, 245
        .byte 65, 245, 186, 64, 247, 66, 240, 65, 65, 64, 64, 157, 158, 65, 65, 64, 243, 185, 253, 64, 93, 99, 66, 255
        .byte 17, 185, 64, 165, 166, 64, 247, 65, 240, 64, 159, 160, 65, 65, 64, 64, 65, 248, 64, 241, 205, 206, 64, 241
        .byte 93, 99, 64, 241, 205, 206, 65, 247, 64, 240, 167, 168, 64, 169, 64, 163, 164, 64, 240, 157, 158, 64, 240, 65
        .byte 161, 162, 65, 65, 64, 64, 65, 124, 125, 126, 65, 244, 64, 241, 207, 208, 64, 241, 93, 99, 64, 241, 207, 208
        .byte 65, 163, 164, 65, 244, 64, 65, 240, 64, 246, 159, 160, 64, 240, 65, 245, 127, 128, 129, 65, 165, 166, 65, 244
        .byte 64, 209, 210, 64, 241, 93, 99, 64, 241, 209, 210, 65, 247, 64, 65, 124, 125, 126, 64, 245, 161, 162, 64, 240
        .byte 65, 245, 130, 131, 132, 65, 167, 168, 64, 65, 136, 137, 138, 65, 65, 64, 244, 93, 99, 64, 243, 65, 65, 124
        .byte 125, 126, 65, 241, 64, 64, 65, 127, 128, 129, 64, 64, 66, 66, 64, 245, 65, 65, 151, 152, 65, 242, 133, 134
        .byte 135, 65, 65, 64, 64, 65, 139, 140, 141, 65, 65, 64, 244, 93, 99, 64, 244, 65, 127, 128, 129, 65, 65, 64
        .byte 241, 65, 130, 131, 132, 64, 242, 65, 65, 64, 240, 65, 241, 153, 154, 65, 250, 142, 143, 144, 65, 65, 64, 244
        .byte 93, 99, 64, 244, 65, 130, 131, 132, 65, 65, 64, 241, 65, 133, 134, 135, 64, 240, 136, 137, 138, 64, 64, 66
        .byte 66, 65, 241, 155, 156, 65, 241, 84, 65, 250, 64, 244, 93, 99, 64, 244, 65, 133, 134, 135, 65, 242, 64, 65
        .byte 64, 243, 139, 140, 141, 64, 64, 66, 66, 65, 243, 85, 84, 85, 84, 85, 65, 65, 84, 85, 65, 246, 64, 244
        .byte 93, 99, 64, 244, 65, 246, 64, 65, 64, 242, 65, 142, 143, 144, 64, 64, 66, 66, 65, 241, 84, 85, 84, 85
        .byte 84, 64, 64, 65, 65, 85, 84, 85, 84, 65, 241, 64, 247, 93, 99, 64, 244, 65, 246, 64, 240, 66, 66, 64
        .byte 64, 65, 64, 242, 66, 66, 65, 241, 157, 158, 85, 84, 85, 84, 85, 84, 65, 65, 85, 84, 65, 84, 65, 240
        .byte 64, 247, 93, 99, 64, 247, 65, 246, 64, 241, 65, 64, 242, 66, 66, 165, 166, 65, 65, 159, 160, 84, 85, 84
        .byte 85, 64, 85, 84, 85, 84, 85, 84, 85, 65, 65, 64, 248, 93, 99, 64, 240, 65, 243, 64, 240, 65, 242, 163
        .byte 164, 65, 85, 64, 85, 84, 85, 84, 66, 242, 167, 168, 85, 84, 161, 162, 85, 84, 85, 84, 85, 64, 85, 84
        .byte 85, 136, 137, 138, 85, 65, 64, 241, 66, 66, 64, 242, 93, 99, 64, 240, 65, 124, 125, 126, 65, 65, 64, 241
        .byte 65, 65, 85, 84, 65, 84, 85, 65, 85, 64, 85, 64, 85, 66, 85, 66, 240, 65, 85, 84, 85, 84, 65, 65
        .byte 163, 164, 85, 84, 64, 84, 85, 65, 139, 140, 141, 84, 85, 65, 240, 64, 66, 240, 64, 241, 93, 99, 64, 64
        .byte 169, 65, 127, 128, 129, 65, 65, 64, 241, 65, 240, 85, 84, 85, 65, 85, 84, 85, 84, 85, 84, 85, 66, 241
        .byte 65, 65, 85, 84, 65, 84, 85, 84, 85, 84, 85, 84, 85, 65, 85, 142, 143, 144, 85, 65, 163, 164, 64, 64
        .byte 66, 240, 64, 241, 93, 99, 64, 240, 65, 130, 131, 132, 65, 65, 64, 241, 65, 84, 85, 84, 85, 84, 85, 163
        .byte 164, 84, 85, 84, 85, 84, 85, 84, 64, 64, 65, 65, 84, 85, 84, 85, 84, 64, 84, 85, 84, 157, 158, 85
        .byte 84, 85, 84, 85, 84, 65, 240, 64, 64, 66, 244, 93, 99, 64, 241, 133, 134, 135, 65, 65, 64, 64, 65, 241
        .byte 84, 85, 84, 64, 84, 85, 65, 85, 84, 64, 84, 85, 64, 145, 146, 64, 65, 240, 64, 64, 84, 85, 84, 85
        .byte 84, 85, 159, 160, 84, 64, 84, 64, 84, 65, 241, 64, 64, 66, 244, 93, 99, 66, 240, 64, 240, 65, 240, 64
        .byte 65, 240, 151, 152, 85, 65, 85, 84, 85, 84, 85, 65, 85, 84, 85, 84, 85, 147, 148, 64, 65, 240, 64, 64
        .byte 85, 84, 85, 84, 85, 84, 161, 162, 64, 84, 85, 84, 64, 243, 66, 245, 93, 99, 66, 240, 64, 240, 65, 240
        .byte 64, 65, 240, 153, 154, 84, 85, 84, 65, 84, 85, 64, 85, 84, 85, 169, 64, 84, 149, 150, 64, 65, 243, 85
        .byte 64, 85, 84, 85, 84, 64, 64, 85, 64, 242, 65, 240, 64, 64, 66, 243, 93, 99, 66, 242, 64, 242, 65, 240
        .byte 155, 156, 65, 84, 145, 146, 85, 84, 85, 84, 85, 84, 85, 84, 85, 64, 240, 65, 65, 163, 164, 65, 240, 151
        .byte 152, 64, 245, 65, 241, 163, 164, 64, 64, 66, 243, 93, 99, 64, 247, 65, 244, 147, 148, 65, 85, 84, 85, 84
        .byte 157, 158, 65, 65, 64, 240, 65, 244, 153, 154, 64, 64, 66, 66, 64, 240, 169, 65, 145, 146, 65, 241, 64, 244
        .byte 89, 101, 98, 64, 246, 65, 244, 149, 150, 65, 65, 64, 64, 65, 159, 160, 65, 240, 64, 240, 65, 163, 164, 65
        .byte 240, 155, 156, 65, 65, 64, 64, 65, 240, 64, 65, 147, 148, 65, 242, 64, 244, 93, 99, 64, 246, 65, 240, 64
        .byte 240, 65, 240, 64, 241, 65, 161, 162, 65, 240, 157, 158, 65, 248, 124, 125, 126, 65, 65, 64, 65, 149, 150, 65
        .byte 65, 64, 247, 93, 99, 64, 244, 192, 193, 64, 243, 65, 64, 243, 65, 243, 159, 160, 65, 246, 169, 65, 127, 128
        .byte 129, 65, 65, 64, 65, 242, 64, 247, 93, 99, 64, 244, 189, 64, 245, 66, 241, 64, 241, 65, 241, 161, 162, 65
        .byte 248, 130, 131, 132, 65, 65, 64, 65, 244, 64, 245, 93, 99, 64, 65, 241, 64, 246, 66, 243, 64, 163, 164, 64
        .byte 64, 65, 253, 133, 134, 135, 65, 65, 64, 64, 65, 136, 137, 138, 65, 65, 64, 245, 93, 99, 64, 65, 242, 64
        .byte 247, 66, 241, 64, 242, 163, 164, 255, 19, 65, 64, 64, 65, 139, 140, 141, 65, 65, 64, 245, 93, 99, 64, 65
        .byte 241, 64, 244, 163, 164, 64, 64, 66, 241, 64, 64, 151, 152, 64, 64, 255, 20, 65, 64, 64, 65, 142, 143, 144
        .byte 65, 65, 64, 245, 93, 99, 64, 65, 240, 64, 242, 66, 66, 64, 242, 66, 242, 64, 153, 154, 64, 64, 255, 28
        .byte 65, 64, 245, 93, 99, 64, 245, 66, 240, 64, 242, 66, 242, 64, 155, 156, 64, 242, 65
map8:     // 1664 bytes ingepakt (3072 uitgepakt)
        .byte 66, 241, 64, 241, 65, 145, 146, 65, 65, 64, 65, 246, 64, 246, 65, 252, 64, 241, 66, 66, 64, 145, 146, 64
        .byte 64, 66, 240, 64, 240, 66, 241, 64, 241, 65, 147, 148, 65, 65, 64, 65, 65, 145, 146, 65, 65, 255, 27, 185
        .byte 64, 241, 66, 66, 64, 147, 148, 64, 64, 66, 66, 64, 241, 66, 66, 64, 240, 65, 65, 64, 65, 149, 150, 65
        .byte 231, 232, 64, 65, 147, 148, 65, 65, 186, 65, 207, 208, 209, 64, 244, 216, 65, 245, 207, 208, 209, 64, 64, 186
        .byte 64, 241, 66, 66, 64, 149, 150, 64, 248, 145, 146, 64, 64, 65, 246, 149, 150, 65, 65, 186, 65, 210, 211, 212
        .byte 64, 241, 196, 197, 64, 217, 64, 64, 196, 197, 65, 241, 210, 211, 212, 64, 64, 186, 64, 242, 66, 64, 242, 65
        .byte 241, 64, 241, 65, 147, 148, 64, 64, 145, 146, 64, 240, 65, 163, 164, 65, 242, 186, 65, 213, 214, 215, 64, 241
        .byte 198, 199, 64, 218, 64, 64, 198, 199, 64, 64, 65, 65, 213, 214, 215, 64, 64, 186, 64, 247, 65, 151, 152, 65
        .byte 241, 64, 64, 65, 149, 150, 64, 64, 147, 148, 64, 241, 65, 244, 186, 65, 255, 24, 64, 186, 64, 242, 145, 146
        .byte 64, 240, 65, 153, 154, 65, 145, 146, 65, 64, 64, 65, 240, 64, 64, 149, 150, 64, 64, 66, 64, 65, 241, 64
        .byte 247, 206, 64, 247, 206, 64, 250, 147, 148, 64, 65, 64, 65, 155, 156, 65, 147, 148, 64, 240, 65, 231, 232, 64
        .byte 243, 66, 64, 249, 65, 65, 255, 22, 64, 66, 66, 64, 64, 149, 150, 65, 65, 64, 65, 241, 149, 150, 64, 249
        .byte 66, 66, 64, 247, 65, 240, 255, 22, 64, 66, 66, 64, 240, 65, 240, 64, 65, 242, 64, 245, 66, 244, 64, 64
        .byte 65, 242, 64, 241, 65, 219, 220, 221, 222, 64, 245, 219, 220, 221, 222, 64, 244, 66, 66, 64, 64, 65, 241, 64
        .byte 245, 65, 242, 64, 248, 145, 146, 65, 65, 186, 64, 240, 65, 223, 224, 225, 226, 64, 245, 223, 224, 225, 226, 64
        .byte 242, 186, 64, 66, 64, 247, 66, 242, 65, 240, 145, 146, 64, 240, 145, 146, 64, 64, 145, 146, 64, 64, 147, 148
        .byte 65, 65, 186, 64, 241, 227, 228, 229, 230, 64, 245, 227, 228, 229, 230, 64, 242, 186, 64, 64, 169, 64, 246, 66
        .byte 241, 64, 65, 240, 147, 148, 64, 240, 147, 148, 64, 64, 147, 148, 64, 64, 149, 150, 64, 65, 186, 64, 242, 182
        .byte 183, 184, 64, 64, 65, 65, 64, 241, 182, 183, 184, 64, 243, 186, 64, 249, 66, 241, 64, 65, 240, 149, 150, 65
        .byte 65, 64, 149, 150, 64, 64, 149, 150, 64, 243, 186, 64, 247, 65, 92, 98, 65, 64, 248, 186, 64, 64, 169, 64
        .byte 242, 169, 64, 240, 66, 241, 64, 65, 246, 64, 248, 185, 248, 64, 93, 99, 65, 185, 249, 64, 250, 66, 66, 64
        .byte 64, 65, 242, 165, 166, 65, 241, 64, 242, 66, 200, 201, 64, 250, 93, 99, 65, 244, 64, 243, 200, 201, 64, 252
        .byte 165, 166, 65, 240, 167, 168, 64, 244, 66, 240, 202, 203, 64, 250, 93, 99, 65, 240, 151, 152, 65, 65, 64, 243
        .byte 202, 203, 64, 247, 65, 64, 240, 65, 167, 168, 65, 241, 64, 241, 169, 64, 240, 66, 240, 204, 205, 64, 250, 93
        .byte 99, 65, 240, 153, 154, 65, 65, 64, 64, 165, 166, 64, 64, 204, 205, 64, 247, 65, 163, 164, 64, 65, 245, 64
        .byte 246, 66, 241, 64, 248, 65, 93, 99, 65, 240, 155, 156, 65, 65, 64, 64, 167, 168, 66, 66, 64, 249, 65, 65
        .byte 64, 65, 65, 169, 65, 243, 64, 165, 166, 64, 65, 242, 64, 64, 66, 66, 64, 248, 65, 93, 99, 65, 244, 64
        .byte 64, 66, 243, 64, 240, 65, 240, 64, 241, 65, 65, 231, 232, 65, 244, 64, 64, 167, 168, 64, 65, 163, 164, 65
        .byte 65, 64, 252, 65, 93, 99, 65, 244, 64, 64, 66, 243, 64, 231, 232, 65, 240, 64, 246, 65, 243, 64, 242, 65
        .byte 242, 64, 243, 65, 241, 64, 243, 93, 99, 65, 241, 64, 252, 65, 64, 247, 145, 146, 65, 241, 64, 245, 65, 65
        .byte 64, 242, 65, 163, 164, 65, 65, 64, 243, 93, 99, 255, 30, 64, 147, 148, 65, 241, 64, 64, 66, 242, 106, 64
        .byte 244, 65, 242, 64, 243, 93, 99, 64, 246, 65, 248, 64, 240, 65, 242, 64, 64, 149, 150, 65, 240, 64, 64, 66
        .byte 66, 108, 116, 240, 118, 116, 240, 114, 64, 240, 65, 245, 64, 240, 93, 99, 64, 246, 65, 244, 145, 146, 64, 242
        .byte 65, 163, 164, 65, 65, 231, 232, 65, 242, 64, 64, 108, 116, 117, 120, 119, 118, 117, 120, 119, 118, 117, 116, 114
        .byte 64, 245, 65, 64, 240, 93, 101, 98, 66, 240, 64, 241, 65, 245, 147, 148, 64, 242, 65, 242, 64, 64, 65, 242
        .byte 64, 64, 109, 118, 118, 117, 242, 120, 241, 115, 64, 249, 89, 101, 99, 66, 64, 241, 65, 64, 65, 231, 232, 65
        .byte 242, 149, 150, 65, 65, 64, 240, 65, 249, 64, 104, 117, 117, 118, 118, 119, 120, 120, 117, 117, 118, 119, 119, 120
        .byte 110, 65, 64, 240, 65, 242, 64, 64, 66, 93, 99, 64, 64, 151, 152, 65, 65, 64, 65, 243, 64, 65, 242, 64
        .byte 243, 65, 246, 64, 64, 109, 117, 118, 119, 117, 118, 120, 117, 118, 120, 117, 119, 115, 65, 65, 64, 240, 65, 145
        .byte 146, 65, 241, 64, 93, 99, 64, 64, 153, 154, 65, 169, 64, 65, 243, 64, 65, 242, 64, 64, 66, 64, 169, 65
        .byte 65, 231, 232, 65, 231, 232, 65, 240, 64, 64, 105, 113, 118, 120, 119, 117, 119, 117, 119, 118, 120, 113, 111, 65
        .byte 64, 241, 65, 147, 148, 65, 65, 145, 146, 64, 93, 99, 64, 65, 155, 156, 65, 65, 64, 65, 243, 64, 241, 85
        .byte 64, 240, 66, 64, 240, 65, 245, 64, 242, 105, 113, 240, 118, 113, 240, 111, 65, 64, 243, 65, 149, 150, 65, 65
        .byte 147, 148, 64, 93, 99, 64, 65, 242, 64, 65, 243, 84, 85, 64, 85, 84, 64, 84, 85, 84, 64, 240, 65, 240
        .byte 64, 65, 240, 231, 232, 64, 241, 66, 241, 103, 64, 64, 65, 65, 64, 244, 65, 242, 149, 150, 64, 93, 99, 64
        .byte 65, 242, 169, 65, 241, 85, 84, 85, 84, 85, 84, 85, 84, 85, 64, 85, 84, 85, 64, 242, 65, 240, 64, 250
        .byte 65, 242, 64, 241, 65, 244, 64, 93, 99, 64, 244, 65, 241, 84, 85, 84, 85, 84, 85, 84, 85, 84, 85, 64
        .byte 85, 64, 250, 66, 64, 163, 164, 64, 64, 66, 64, 64, 65, 145, 146, 65, 65, 64, 244, 65, 242, 93, 99, 64
        .byte 65, 64, 242, 65, 241, 85, 84, 85, 84, 85, 64, 85, 84, 85, 84, 64, 84, 85, 84, 65, 65, 64, 246, 66
        .byte 64, 242, 66, 64, 64, 65, 147, 148, 65, 65, 64, 245, 65, 241, 93, 99, 64, 65, 241, 169, 65, 241, 85, 84
        .byte 85, 84, 65, 84, 85, 84, 85, 84, 85, 84, 64, 163, 164, 65, 65, 64, 246, 66, 64, 242, 66, 66, 64, 64
        .byte 149, 150, 65, 65, 64, 245, 65, 145, 146, 65, 93, 99, 65, 65, 151, 152, 65, 243, 84, 85, 145, 146, 65, 85
        .byte 84, 64, 84, 85, 84, 85, 84, 85, 84, 65, 64, 240, 65, 242, 64, 64, 66, 246, 64, 64, 65, 240, 64, 245
        .byte 65, 147, 148, 65, 93, 99, 65, 65, 153, 154, 65, 244, 84, 147, 148, 85, 84, 85, 64, 85, 84, 85, 84, 85
        .byte 84, 64, 242, 65, 151, 152, 65, 65, 64, 243, 66, 242, 64, 65, 241, 64, 242, 231, 232, 64, 65, 149, 150, 65
        .byte 93, 99, 65, 65, 155, 156, 65, 244, 85, 149, 150, 84, 85, 84, 85, 84, 64, 84, 85, 84, 85, 64, 242, 65
        .byte 153, 154, 65, 65, 64, 65, 145, 146, 64, 64, 66, 241, 64, 64, 65, 242, 64, 244, 65, 241, 93, 99, 65, 250
        .byte 84, 85, 65, 85, 84, 64, 84, 85, 145, 146, 65, 65, 64, 241, 65, 155, 156, 65, 65, 64, 65, 147, 148, 64
        .byte 64, 66, 66, 64, 241, 65, 145, 146, 65, 65, 64, 244, 65, 241, 93, 99, 255, 21, 65, 147, 148, 65, 169, 64
        .byte 241, 65, 242, 64, 65, 149, 150, 65, 65, 64, 243, 65, 147, 148, 65, 65, 64, 165, 166, 64, 245, 93, 99, 65
        .byte 242, 64, 243, 65, 240, 64, 65, 145, 146, 65, 240, 149, 150, 65, 65, 64, 241, 65, 241, 165, 166, 65, 242, 64
        .byte 243, 65, 149, 150, 65, 65, 64, 167, 168, 64, 245, 93, 99, 65, 242, 64, 247, 65, 147, 148, 65, 244, 151, 152
        .byte 65, 241, 169, 65, 167, 168, 65, 242, 64, 243, 65, 242, 64, 240, 66, 242, 64, 240, 93, 99, 65, 243, 64, 242
        .byte 169, 64, 240, 65, 149, 150, 64, 65, 243, 153, 154, 65, 247, 64, 65, 250, 64, 64, 66, 243, 64, 240, 93, 99
        .byte 64, 64, 65, 242, 64, 245, 65, 64, 245, 65, 155, 156, 65, 245, 231, 232, 65, 247, 145, 146, 65, 65, 64, 64
        .byte 66, 243, 64, 240, 93, 99, 64, 240, 65, 241, 64, 245, 65, 64, 245, 65, 251, 145, 146, 65, 244, 147, 148, 65
        .byte 65, 64, 64, 66, 243, 64, 240, 93, 99, 64, 64, 65, 241, 64, 251, 65, 250, 231, 232, 65, 240, 147, 148, 65
        .byte 240, 231, 232, 65, 65, 149, 150, 65, 65, 64, 64, 66, 243, 64, 240, 93, 99, 65, 243, 64, 248, 231, 232, 65
        .byte 163, 164, 65, 65, 64, 242, 65, 246, 149, 150, 65, 65, 64, 241, 65, 242, 64, 64, 66, 242, 64, 241, 93, 99
        .byte 65, 243, 64, 250, 65, 242, 64, 242
map10:     // 1622 bytes ingepakt (3072 uitgepakt)
        .byte 65, 163, 164, 64, 241, 66, 66, 64, 243, 65, 240, 64, 241, 165, 166, 64, 64, 65, 241, 169, 64, 241, 65, 252
        .byte 64, 64, 165, 166, 64, 247, 65, 240, 64, 250, 65, 65, 64, 241, 167, 168, 64, 64, 65, 163, 164, 65, 65, 64
        .byte 241, 65, 240, 169, 65, 248, 64, 64, 167, 168, 64, 247, 65, 145, 146, 255, 23, 64, 65, 242, 64, 240, 65, 252
        .byte 64, 249, 169, 64, 240, 147, 148, 64, 240, 170, 171, 172, 173, 64, 251, 66, 66, 64, 64, 65, 240, 64, 240, 65
        .byte 251, 64, 241, 170, 171, 172, 173, 64, 241, 65, 241, 64, 149, 150, 64, 240, 174, 175, 176, 177, 64, 250, 66, 66
        .byte 182, 183, 184, 64, 242, 65, 240, 182, 183, 184, 65, 245, 64, 242, 174, 175, 176, 177, 64, 242, 124, 125, 126, 64
        .byte 243, 178, 179, 180, 181, 64, 249, 66, 245, 64, 240, 65, 251, 64, 242, 178, 179, 180, 181, 64, 242, 127, 128, 129
        .byte 64, 241, 65, 255, 17, 64, 66, 245, 196, 197, 198, 65, 251, 64, 251, 130, 131, 132, 64, 151, 152, 65, 65, 64
        .byte 253, 66, 246, 199, 200, 201, 64, 65, 243, 64, 65, 243, 64, 251, 133, 134, 135, 64, 153, 154, 65, 65, 64, 253
        .byte 187, 187, 66, 245, 64, 240, 65, 243, 64, 187, 65, 242, 255, 18, 64, 155, 156, 65, 65, 64, 248, 66, 240, 64
        .byte 64, 66, 247, 64, 64, 65, 251, 255, 20, 64, 65, 65, 64, 246, 66, 242, 64, 64, 66, 247, 92, 98, 65, 251
        .byte 64, 250, 66, 64, 163, 164, 64, 240, 65, 240, 64, 244, 66, 243, 64, 240, 66, 240, 182, 183, 184, 66, 66, 64
        .byte 93, 99, 65, 240, 182, 183, 184, 65, 241, 255, 17, 64, 66, 64, 240, 66, 64, 157, 158, 65, 65, 64, 244, 66
        .byte 210, 211, 212, 213, 64, 241, 66, 245, 64, 93, 99, 65, 247, 64, 210, 211, 212, 213, 64, 247, 66, 240, 64, 240
        .byte 66, 64, 159, 160, 65, 65, 64, 245, 214, 215, 216, 217, 64, 241, 66, 244, 64, 64, 93, 99, 65, 246, 64, 64
        .byte 214, 215, 216, 217, 64, 245, 66, 246, 64, 161, 162, 65, 65, 64, 245, 218, 219, 220, 221, 64, 242, 66, 242, 64
        .byte 240, 93, 99, 65, 245, 64, 240, 218, 219, 220, 221, 64, 244, 66, 243, 64, 240, 66, 64, 240, 65, 65, 255, 25
        .byte 64, 93, 99, 64, 65, 242, 64, 243, 66, 253, 64, 163, 164, 64, 241, 65, 65, 64, 250, 187, 64, 248, 93, 99
        .byte 64, 65, 242, 64, 242, 255, 17, 66, 64, 241, 124, 125, 126, 65, 65, 255, 25, 64, 93, 99, 64, 65, 242, 64
        .byte 241, 66, 242, 187, 66, 249, 64, 241, 127, 128, 129, 65, 65, 255, 25, 64, 93, 99, 64, 65, 243, 64, 241, 255
        .byte 20, 66, 64, 130, 131, 132, 65, 65, 255, 21, 64, 66, 240, 64, 93, 99, 64, 65, 244, 64, 241, 66, 250, 222
        .byte 66, 242, 64, 133, 134, 135, 65, 65, 255, 20, 64, 66, 241, 64, 93, 99, 64, 65, 244, 64, 241, 66, 243, 64
        .byte 64, 66, 248, 64, 64, 65, 241, 255, 20, 64, 66, 241, 64, 93, 99, 64, 65, 244, 64, 241, 66, 244, 64, 66
        .byte 248, 65, 65, 255, 62, 208, 64, 64, 205, 205, 207, 255, 56, 205, 207, 205, 205, 65, 65, 205, 206, 207, 206, 205
        .byte 206, 205, 206, 205, 206, 205, 206, 205, 206, 205, 206, 205, 206, 205, 206, 205, 206, 205, 206, 205, 206, 205, 206, 205
        .byte 206, 205, 206, 205, 206, 205, 206, 205, 206, 205, 206, 205, 206, 205, 206, 205, 206, 205, 206, 205, 206, 205, 206, 205
        .byte 206, 205, 206, 205, 206, 205, 207, 205, 206, 65, 65, 205, 205, 207, 255, 56, 205, 207, 205, 205, 65, 65, 255, 62
        .byte 209, 65, 240, 64, 247, 65, 245, 64, 65, 65, 64, 240, 66, 242, 64, 240, 93, 99, 65, 241, 64, 240, 255, 20
        .byte 66, 65, 65, 64, 245, 84, 169, 64, 65, 240, 151, 152, 65, 240, 64, 65, 163, 164, 64, 64, 66, 169, 66, 241
        .byte 64, 64, 93, 99, 65, 240, 151, 152, 64, 64, 66, 250, 64, 242, 66, 66, 65, 65, 64, 241, 85, 169, 85, 84
        .byte 85, 84, 85, 84, 85, 65, 153, 154, 65, 244, 64, 240, 66, 241, 64, 240, 93, 99, 65, 240, 153, 154, 64, 64
        .byte 66, 240, 64, 243, 66, 241, 64, 163, 164, 64, 64, 66, 66, 65, 64, 240, 84, 85, 84, 65, 84, 85, 65, 65
        .byte 124, 125, 126, 85, 155, 156, 65, 151, 152, 65, 240, 163, 164, 64, 244, 65, 65, 93, 99, 65, 240, 155, 156, 64
        .byte 64, 66, 240, 64, 124, 125, 126, 64, 248, 66, 66, 64, 240, 84, 85, 84, 85, 157, 158, 65, 85, 84, 127, 128
        .byte 129, 84, 65, 240, 153, 154, 65, 240, 64, 240, 163, 164, 64, 240, 151, 152, 65, 93, 99, 65, 242, 64, 64, 66
        .byte 240, 64, 127, 128, 129, 64, 240, 163, 164, 64, 243, 66, 66, 64, 240, 85, 84, 85, 84, 159, 160, 85, 65, 85
        .byte 130, 131, 132, 85, 65, 85, 65, 155, 156, 65, 136, 137, 138, 64, 64, 65, 242, 153, 154, 65, 93, 99, 65, 242
        .byte 64, 243, 130, 131, 132, 64, 244, 66, 64, 242, 65, 65, 85, 84, 85, 84, 85, 161, 162, 65, 85, 84, 133, 134
        .byte 135, 84, 85, 84, 85, 65, 240, 139, 140, 141, 65, 240, 136, 137, 138, 65, 155, 156, 65, 93, 99, 65, 64, 65
        .byte 124, 125, 126, 64, 157, 158, 64, 64, 133, 134, 135, 64, 157, 158, 64, 240, 165, 166, 64, 124, 125, 126, 64, 64
        .byte 157, 158, 85, 84, 85, 84, 85, 84, 65, 65, 85, 65, 85, 84, 65, 84, 85, 65, 85, 65, 65, 142, 143, 144
        .byte 65, 240, 139, 140, 141, 65, 241, 93, 99, 64, 64, 65, 127, 128, 129, 64, 159, 160, 64, 243, 159, 160, 64, 240
        .byte 167, 168, 64, 127, 128, 129, 64, 64, 159, 160, 84, 163, 164, 85, 84, 85, 84, 163, 164, 85, 65, 85, 84, 65
        .byte 84, 85, 64, 64, 65, 244, 142, 143, 144, 65, 241, 93, 99, 64, 64, 65, 130, 131, 132, 65, 161, 162, 64, 243
        .byte 161, 162, 64, 65, 240, 64, 64, 130, 131, 132, 65, 64, 161, 162, 64, 84, 85, 84, 65, 84, 65, 65, 85, 84
        .byte 85, 84, 64, 84, 85, 84, 64, 64, 65, 249, 64, 64, 93, 99, 64, 64, 65, 133, 134, 135, 65, 65, 64, 240
        .byte 66, 240, 64, 241, 65, 65, 145, 146, 64, 133, 134, 135, 65, 64, 241, 85, 84, 145, 146, 85, 84, 85, 65, 85
        .byte 84, 64, 84, 85, 84, 64, 246, 65, 243, 64, 64, 93, 99, 64, 64, 65, 243, 64, 240, 66, 240, 64, 241, 65
        .byte 65, 147, 148, 64, 240, 65, 65, 64, 241, 84, 85, 147, 148, 84, 85, 84, 64, 64, 85, 84, 85, 84, 65, 245
        .byte 64, 247, 93, 99, 64, 64, 65, 243, 64, 66, 245, 64, 64, 65, 149, 150, 65, 242, 66, 64, 242, 149, 150, 65
        .byte 84, 64, 84, 85, 84, 85, 157, 158, 65, 65, 84, 124, 125, 126, 84, 85, 84, 64, 243, 65, 240, 93, 99, 64
        .byte 64, 65, 64, 243, 66, 245, 64, 65, 243, 157, 158, 65, 64, 64, 163, 164, 64, 243, 84, 64, 163, 164, 65, 159
        .byte 160, 65, 84, 85, 127, 128, 129, 85, 64, 85, 84, 85, 64, 240, 65, 241, 93, 99, 64, 65, 240, 64, 242, 66
        .byte 66, 223, 224, 225, 226, 66, 66, 65, 145, 146, 65, 241, 159, 160, 65, 66, 64, 251, 161, 162, 84, 85, 84, 130
        .byte 131, 132, 84, 85, 84, 85, 84, 66, 64, 240, 65, 240, 93, 99, 65, 241, 64, 240, 66, 241, 227, 228, 229, 230
        .byte 66, 64, 65, 147, 148, 65, 65, 64, 65, 161, 162, 65, 66, 64, 244, 163, 164, 64, 244, 85, 84, 85, 133, 134
        .byte 135, 85, 84, 85, 66, 85, 84, 64, 240, 65, 240, 93, 99, 65, 240, 64, 240, 66, 242, 231, 232, 233, 234, 66
        .byte 64, 65, 149, 150, 65, 244, 66, 64, 124, 125, 126, 64, 64, 65, 240, 64, 64, 66, 66, 64, 240, 84, 85, 84
        .byte 85, 64, 85, 84, 169, 84, 85, 84, 64, 241, 65, 240, 93, 99, 65, 240, 64, 240, 66, 246, 64, 240, 65, 240
        .byte 163, 164, 65, 241, 66, 64, 127, 128, 129, 64, 64, 65, 157, 158, 64, 64, 66, 240, 64, 64, 85, 64, 240, 85
        .byte 84, 85, 84, 85, 66, 240, 64, 241, 65, 65, 93, 99, 65, 240, 64, 64, 66, 245, 64, 240, 65, 64, 240, 65
        .byte 244, 66, 64, 130, 131, 132, 64, 64, 65, 159, 160, 64, 64, 66, 240, 64, 136, 137, 138, 84, 165, 166, 85, 84
        .byte 85, 84, 66, 240, 64, 241, 65, 65, 93, 99, 65, 240, 64, 64, 66, 241, 169, 66, 240, 64, 151, 152, 65, 65
        .byte 64, 64, 65, 65, 136, 137, 138, 65, 65, 66, 64, 133, 134, 135, 64, 240, 161, 162, 64, 64, 66, 240, 64, 139
        .byte 140, 141, 64, 167, 168, 84, 64, 241, 66, 66, 64, 240, 65, 240, 93, 99, 65, 240, 64, 240, 66, 243, 64, 64
        .byte 153, 154, 65, 65, 64, 240, 65, 139, 140, 141, 65, 65, 66, 64, 244, 65, 65, 64, 64, 66, 240, 64, 142, 143
        .byte 144, 64, 64, 66, 64, 163, 164, 64, 64, 66, 240, 64, 240, 65, 65, 93, 99, 65, 240, 64, 240, 66, 241, 64
        .byte 240, 65, 155, 156, 65, 65, 64, 240, 65, 142, 143, 144, 65, 65
map14:     // 1618 bytes ingepakt (3072 uitgepakt)
        .byte 66, 64, 242, 66, 241, 255, 17, 64, 66, 242, 64, 253, 65, 240, 64, 64, 65, 242, 64, 66, 243, 212, 255, 28
        .byte 216, 214, 66, 64, 64, 208, 255, 27, 216, 218, 66, 66, 211, 66, 240, 255, 21, 64, 66, 242, 64, 241, 66, 66
        .byte 64, 249, 65, 246, 64, 64, 66, 66, 211, 66, 66, 211, 66, 226, 66, 255, 21, 64, 66, 242, 64, 240, 66, 241
        .byte 64, 248, 65, 246, 64, 64, 226, 66, 211, 66, 66, 211, 66, 240, 210, 64, 245, 212, 216, 250, 218, 66, 66, 64
        .byte 92, 100, 98, 66, 212, 216, 250, 218, 65, 244, 210, 64, 64, 66, 211, 66, 66, 211, 66, 66, 64, 211, 64, 65
        .byte 242, 64, 65, 211, 226, 65, 65, 64, 246, 226, 211, 64, 240, 93, 101, 99, 66, 211, 226, 66, 64, 247, 226, 211
        .byte 65, 244, 211, 64, 64, 66, 211, 66, 66, 211, 66, 66, 64, 207, 64, 65, 244, 211, 65, 242, 64, 245, 207, 64
        .byte 240, 93, 101, 99, 66, 207, 66, 66, 64, 248, 211, 65, 244, 207, 64, 66, 66, 211, 66, 66, 211, 66, 66, 64
        .byte 240, 65, 244, 211, 65, 244, 64, 247, 93, 101, 99, 66, 241, 64, 248, 211, 65, 244, 64, 64, 66, 66, 211, 66
        .byte 64, 211, 66, 64, 240, 65, 241, 92, 100, 100, 98, 211, 92, 100, 240, 96, 240, 100, 247, 101, 240, 100, 251, 98
        .byte 211, 92, 100, 240, 98, 65, 65, 64, 64, 66, 66, 211, 66, 64, 211, 64, 241, 65, 241, 93, 101, 97, 95, 211
        .byte 89, 97, 97, 95, 196, 197, 198, 89, 97, 246, 101, 240, 97, 251, 95, 211, 89, 97, 97, 101, 99, 65, 65, 64
        .byte 64, 66, 66, 211, 66, 64, 211, 64, 240, 206, 64, 65, 240, 93, 99, 65, 65, 207, 65, 241, 199, 200, 201, 65
        .byte 65, 64, 241, 210, 64, 240, 93, 101, 99, 66, 210, 66, 240, 187, 187, 64, 245, 207, 65, 240, 93, 99, 65, 65
        .byte 206, 64, 66, 66, 211, 66, 64, 211, 64, 242, 65, 240, 93, 99, 65, 249, 64, 241, 211, 64, 240, 93, 101, 99
        .byte 66, 211, 66, 242, 64, 246, 65, 240, 93, 99, 65, 65, 64, 240, 66, 211, 66, 64, 211, 64, 66, 64, 240, 65
        .byte 240, 93, 99, 65, 249, 64, 241, 211, 64, 240, 93, 101, 99, 66, 211, 66, 242, 64, 246, 65, 240, 93, 99, 65
        .byte 65, 64, 241, 211, 66, 64, 211, 64, 242, 65, 240, 93, 99, 65, 248, 64, 242, 211, 64, 240, 93, 101, 99, 66
        .byte 211, 66, 242, 64, 246, 65, 240, 93, 99, 65, 65, 64, 241, 211, 66, 64, 211, 64, 240, 210, 64, 64, 65, 65
        .byte 93, 99, 65, 65, 210, 65, 243, 64, 244, 211, 64, 240, 93, 101, 99, 66, 211, 66, 242, 64, 64, 187, 64, 242
        .byte 210, 65, 240, 93, 99, 65, 65, 210, 64, 240, 211, 64, 66, 211, 64, 240, 211, 64, 240, 65, 93, 99, 65, 65
        .byte 211, 65, 241, 64, 246, 211, 64, 240, 93, 101, 99, 66, 211, 66, 242, 64, 245, 211, 65, 240, 93, 99, 65, 65
        .byte 211, 64, 240, 211, 64, 66, 211, 64, 240, 211, 64, 241, 93, 99, 65, 65, 211, 65, 240, 64, 247, 211, 64, 240
        .byte 93, 101, 99, 66, 211, 66, 242, 64, 245, 211, 65, 240, 93, 99, 65, 65, 211, 64, 240, 211, 64, 66, 211, 66
        .byte 64, 64, 211, 64, 240, 65, 93, 99, 65, 65, 211, 65, 205, 65, 64, 244, 205, 64, 64, 211, 64, 240, 93, 101
        .byte 99, 66, 211, 66, 66, 205, 66, 66, 64, 242, 205, 64, 64, 211, 65, 240, 93, 99, 65, 65, 211, 64, 240, 211
        .byte 64, 66, 211, 66, 66, 64, 211, 64, 64, 65, 65, 93, 99, 65, 65, 211, 65, 64, 249, 211, 64, 64, 66, 93
        .byte 101, 99, 66, 211, 66, 241, 64, 246, 211, 65, 240, 93, 99, 65, 65, 211, 64, 240, 211, 64, 66, 211, 66, 240
        .byte 211, 64, 65, 240, 93, 99, 65, 65, 211, 64, 241, 65, 65, 64, 244, 211, 64, 66, 66, 93, 101, 99, 66, 211
        .byte 66, 241, 64, 244, 65, 65, 211, 65, 240, 93, 99, 65, 65, 211, 64, 240, 211, 66, 66, 211, 66, 240, 207, 64
        .byte 65, 240, 93, 99, 65, 65, 209, 216, 241, 214, 65, 65, 64, 208, 216, 241, 215, 64, 66, 66, 93, 101, 99, 66
        .byte 209, 216, 241, 214, 64, 240, 208, 216, 241, 215, 65, 240, 93, 99, 65, 65, 207, 64, 240, 211, 66, 66, 211, 66
        .byte 66, 64, 240, 65, 240, 93, 99, 65, 65, 64, 253, 66, 66, 93, 101, 99, 66, 243, 64, 244, 65, 243, 93, 99
        .byte 65, 65, 64, 241, 211, 66, 64, 211, 64, 242, 65, 240, 93, 99, 65, 64, 250, 66, 243, 93, 101, 99, 66, 244
        .byte 64, 243, 65, 64, 242, 93, 99, 64, 243, 211, 66, 64, 211, 64, 243, 65, 65, 93, 99, 65, 64, 248, 66, 245
        .byte 93, 101, 99, 66, 244, 64, 249, 93, 99, 64, 241, 66, 66, 211, 66, 64, 211, 64, 64, 92, 100, 242, 101, 101
        .byte 255, 20, 100, 101, 240, 255, 19, 100, 101, 101, 100, 242, 98, 211, 66, 64, 211, 64, 64, 93, 255, 56, 101, 99
        .byte 211, 66, 64, 211, 64, 64, 89, 97, 242, 101, 101, 255, 20, 97, 101, 240, 255, 19, 97, 101, 101, 97, 242, 95
        .byte 211, 66, 64, 211, 64, 240, 65, 242, 93, 99, 65, 65, 64, 246, 66, 246, 93, 101, 99, 64, 245, 66, 240, 64
        .byte 245, 93, 99, 64, 64, 66, 241, 211, 66, 64, 211, 64, 64, 65, 210, 65, 241, 93, 99, 65, 65, 212, 216, 241
        .byte 214, 64, 240, 208, 216, 241, 218, 66, 240, 93, 101, 99, 64, 212, 216, 241, 214, 64, 66, 66, 208, 216, 241, 218
        .byte 64, 240, 93, 99, 64, 64, 210, 66, 240, 211, 66, 64, 211, 64, 240, 211, 65, 241, 93, 99, 65, 65, 211, 226
        .byte 64, 244, 66, 241, 226, 211, 66, 240, 93, 101, 99, 64, 211, 226, 64, 243, 66, 64, 241, 226, 211, 64, 240, 93
        .byte 99, 64, 64, 211, 66, 240, 211, 66, 64, 211, 64, 240, 211, 65, 241, 93, 99, 65, 65, 211, 64, 244, 66, 243
        .byte 211, 66, 240, 93, 101, 99, 64, 211, 64, 250, 211, 64, 240, 93, 99, 64, 64, 211, 66, 240, 211, 66, 64, 211
        .byte 64, 240, 211, 65, 241, 93, 99, 65, 64, 211, 64, 244, 66, 243, 211, 66, 240, 93, 101, 99, 64, 211, 64, 64
        .byte 65, 65, 64, 246, 211, 64, 240, 93, 99, 64, 64, 211, 66, 240, 211, 66, 64, 211, 64, 240, 207, 65, 241, 93
        .byte 99, 64, 64, 207, 64, 244, 187, 187, 66, 241, 207, 66, 240, 93, 101, 99, 64, 207, 64, 65, 65, 187, 65, 64
        .byte 242, 65, 65, 64, 207, 64, 240, 93, 99, 64, 64, 207, 66, 240, 211, 66, 64, 211, 64, 242, 65, 240, 93, 99
        .byte 64, 247, 66, 246, 64, 93, 101, 99, 65, 245, 64, 240, 65, 241, 64, 241, 93, 99, 64, 64, 66, 241, 211, 66
        .byte 64, 211, 64, 243, 65, 65, 93, 99, 64, 247, 66, 246, 64, 93, 101, 99, 65, 246, 64, 64, 65, 241, 64, 241
        .byte 93, 99, 64, 64, 66, 241, 211, 66, 64, 211, 64, 245, 93, 99, 64, 247, 66, 245, 64, 64, 93, 101, 99, 65
        .byte 246, 64, 65, 242, 64, 241, 93, 99, 66, 243, 211, 66, 64, 211, 64, 240, 210, 64, 241, 93, 99, 64, 64, 210
        .byte 64, 244, 66, 243, 210, 64, 240, 93, 101, 99, 65, 210, 65, 250, 210, 64, 240, 93, 99, 66, 66, 210, 64, 64
        .byte 66, 211, 66, 64, 211, 64, 240, 211, 64, 241, 93, 99, 64, 64, 211, 64, 64, 205, 64, 241, 66, 243, 211, 66
        .byte 64, 64, 93, 101, 99, 65, 211, 65, 246, 205, 65, 65, 64, 211, 64, 240, 93, 99, 66, 66, 211, 66, 240, 211
        .byte 66, 64, 211, 64, 240, 211, 64, 241, 93, 99, 64, 64, 211, 64, 244, 66, 243, 211, 66, 64, 64, 93, 101, 99
        .byte 65, 211, 65, 244, 64, 243, 211, 64, 240, 93, 99, 64, 64, 211, 66, 240, 211, 66, 64, 211, 64, 240, 211, 64
        .byte 241, 93, 99, 64, 64, 211, 64, 244, 66, 243, 211, 66, 66, 64, 93, 101, 99, 64, 211, 65, 64, 249, 211, 64
        .byte 240, 93, 99, 64, 64, 211, 66, 240, 211, 66, 66, 211, 64, 240, 211, 64, 241, 93, 99, 64, 64, 209, 216, 250
        .byte 215, 66, 240, 93, 101, 99, 64, 209, 216, 250, 215, 64, 240, 93, 99, 64, 64, 211, 66, 240, 211, 66, 66, 211
        .byte 64, 240, 211, 64, 241, 89, 95, 64, 248, 66, 246, 93, 101, 99, 255, 19, 64, 89, 95, 64, 64, 211, 66, 240
        .byte 211, 66, 66, 211, 64, 240, 207, 255, 18, 64, 66, 245, 93, 101, 99, 64, 241, 66, 222, 223, 64, 253, 207, 66
        .byte 240, 211, 66, 66, 211, 255, 27, 64, 66, 240, 93, 101, 99, 66, 242, 224, 225, 255, 17, 64, 66, 240, 211, 66
        .byte 66, 211, 64, 243, 205, 255, 21, 64, 66, 66, 93, 101, 99, 66, 244, 64, 251, 205, 64, 64, 66, 240, 211, 66
        .byte 66, 211, 255, 28, 64, 66, 66, 93, 101, 99, 66, 244, 255, 17, 64, 66, 240, 211, 66, 64, 209, 255, 24, 216
        .byte 214, 64, 240, 66, 66, 93, 101, 99, 66, 240, 208, 255, 23, 216, 215, 66, 255, 29, 64, 66, 240, 93, 101, 99
        .byte 66, 242, 64, 242, 65, 242, 64, 247, 66, 241
map7:     // 1508 bytes ingepakt (3072 uitgepakt)
        .byte 65, 249, 163, 164, 65, 65, 64, 64, 66, 64, 248, 222, 64, 66, 253, 64, 243, 65, 241, 165, 166, 64, 241, 65
        .byte 253, 64, 221, 64, 244, 222, 64, 243, 66, 66, 222, 66, 242, 222, 66, 244, 64, 243, 165, 166, 65, 65, 167, 168
        .byte 64, 241, 65, 222, 65, 65, 221, 65, 244, 169, 65, 240, 64, 253, 66, 253, 64, 241, 65, 65, 167, 168, 64, 245
        .byte 65, 64, 242, 221, 65, 244, 64, 250, 216, 64, 241, 255, 17, 66, 64, 64, 65, 241, 64, 253, 65, 244, 64, 250
        .byte 217, 65, 64, 240, 66, 242, 64, 240, 66, 241, 187, 187, 66, 240, 64, 64, 65, 241, 64, 247, 221, 64, 64, 221
        .byte 64, 242, 65, 242, 64, 241, 65, 65, 64, 246, 200, 201, 202, 64, 240, 196, 197, 64, 240, 66, 245, 64, 64, 65
        .byte 65, 169, 65, 65, 64, 242, 66, 64, 247, 221, 64, 240, 65, 65, 169, 65, 245, 64, 196, 197, 64, 241, 203, 204
        .byte 205, 64, 240, 198, 199, 64, 240, 209, 66, 244, 64, 64, 65, 242, 64, 242, 66, 66, 221, 64, 244, 66, 66, 64
        .byte 240, 65, 248, 64, 198, 199, 64, 241, 206, 207, 208, 65, 243, 196, 197, 64, 66, 244, 64, 64, 65, 65, 222, 65
        .byte 65, 169, 64, 241, 221, 66, 241, 169, 64, 241, 66, 240, 221, 64, 64, 65, 246, 209, 64, 245, 65, 240, 209, 65
        .byte 241, 198, 199, 64, 66, 245, 221, 65, 244, 64, 241, 66, 242, 64, 240, 66, 241, 64, 64, 165, 166, 65, 246, 64
        .byte 245, 92, 98, 65, 240, 187, 187, 65, 65, 64, 64, 66, 244, 64, 240, 65, 243, 64, 64, 169, 66, 248, 165, 166
        .byte 64, 64, 167, 168, 65, 246, 187, 64, 244, 93, 99, 65, 244, 64, 64, 66, 244, 64, 240, 65, 243, 64, 240, 66
        .byte 240, 64, 240, 66, 242, 167, 168, 66, 64, 241, 65, 245, 64, 245, 93, 99, 65, 243, 64, 219, 218, 241, 219, 218
        .byte 241, 219, 218, 241, 219, 218, 241, 219, 218, 240, 64, 240, 66, 240, 169, 66, 241, 64, 243, 65, 241, 64, 241, 182
        .byte 183, 183, 184, 64, 64, 93, 99, 65, 65, 182, 183, 183, 184, 64, 243, 66, 220, 64, 243, 220, 64, 65, 65, 64
        .byte 248, 66, 243, 255, 21, 64, 93, 99, 65, 243, 64, 243, 66, 220, 64, 64, 222, 64, 240, 220, 64, 246, 169, 64
        .byte 241, 222, 64, 240, 66, 64, 244, 221, 64, 251, 93, 99, 65, 241, 64, 243, 66, 240, 220, 64, 243, 220, 64, 169
        .byte 64, 64, 169, 64, 241, 65, 255, 31, 64, 93, 99, 65, 64, 246, 66, 240, 220, 64, 243, 220, 64, 245, 65, 65
        .byte 64, 243, 222, 64, 245, 66, 210, 211, 212, 64, 249, 93, 99, 64, 247, 66, 240, 220, 64, 241, 222, 64, 220, 66
        .byte 66, 64, 242, 65, 240, 64, 247, 221, 64, 241, 66, 213, 214, 215, 182, 183, 184, 64, 246, 93, 99, 64, 246, 182
        .byte 183, 184, 66, 220, 64, 243, 220, 66, 240, 64, 241, 65, 240, 64, 245, 169, 64, 243, 66, 66, 220, 66, 64, 249
        .byte 93, 99, 64, 248, 66, 66, 220, 64, 66, 64, 163, 164, 64, 220, 66, 240, 64, 240, 65, 241, 64, 245, 66, 64
        .byte 240, 165, 166, 64, 240, 220, 64, 250, 93, 99, 64, 250, 220, 66, 66, 64, 241, 220, 66, 240, 64, 240, 65, 241
        .byte 64, 244, 66, 221, 66, 64, 64, 167, 168, 64, 240, 220, 64, 248, 92, 100, 101, 99, 64, 250, 220, 64, 66, 64
        .byte 241, 220, 66, 240, 64, 240, 65, 65, 222, 65, 64, 244, 66, 240, 64, 244, 220, 64, 243, 92, 100, 241, 101, 240
        .byte 99, 64, 250, 220, 64, 240, 66, 240, 220, 66, 66, 222, 64, 240, 65, 240, 64, 65, 65, 64, 242, 66, 240, 64
        .byte 244, 220, 64, 92, 100, 241, 101, 101, 97, 242, 101, 99, 64, 242, 169, 64, 244, 220, 64, 243, 220, 64, 247, 65
        .byte 240, 64, 241, 66, 240, 64, 241, 92, 100, 241, 101, 101, 97, 241, 95, 64, 242, 93, 101, 98, 66, 64, 243, 169
        .byte 64, 241, 220, 64, 240, 169, 64, 64, 220, 64, 241, 222, 64, 240, 221, 64, 65, 169, 65, 64, 241, 66, 241, 64
        .byte 92, 100, 101, 101, 97, 241, 95, 64, 65, 241, 64, 242, 89, 101, 99, 66, 64, 245, 169, 64, 210, 211, 212, 65
        .byte 240, 64, 64, 220, 64, 247, 65, 241, 64, 240, 222, 66, 66, 92, 100, 101, 97, 97, 95, 64, 220, 64, 65, 64
        .byte 64, 65, 241, 64, 242, 66, 93, 99, 64, 248, 213, 214, 215, 65, 241, 64, 220, 64, 245, 66, 66, 65, 241, 64
        .byte 241, 66, 92, 101, 101, 95, 64, 241, 220, 65, 244, 64, 244, 93, 99, 64, 163, 164, 64, 247, 65, 241, 64, 64
        .byte 220, 64, 240, 165, 166, 64, 66, 241, 65, 65, 165, 166, 64, 241, 92, 101, 97, 95, 66, 64, 242, 65, 221, 65
        .byte 65, 165, 166, 64, 245, 93, 99, 64, 246, 169, 64, 240, 65, 240, 64, 240, 220, 64, 240, 167, 168, 66, 242, 65
        .byte 65, 167, 168, 64, 64, 92, 100, 101, 95, 66, 240, 64, 242, 65, 241, 167, 168, 64, 245, 93, 99, 64, 240, 165
        .byte 166, 64, 245, 65, 240, 64, 240, 220, 64, 242, 66, 242, 65, 242, 92, 101, 101, 95, 64, 66, 66, 221, 64, 243
        .byte 65, 240, 64, 247, 93, 101, 98, 66, 66, 167, 168, 64, 244, 65, 241, 64, 240, 220, 64, 242, 66, 242, 65, 241
        .byte 92, 101, 97, 95, 64, 240, 66, 66, 64, 241, 65, 242, 64, 240, 222, 64, 241, 222, 64, 89, 101, 99, 66, 241
        .byte 64, 244, 222, 65, 65, 64, 241, 220, 64, 242, 66, 242, 65, 241, 89, 95, 64, 248, 65, 157, 158, 65, 65, 64
        .byte 64, 65, 240, 64, 169, 64, 241, 93, 99, 66, 242, 64, 241, 65, 241, 64, 240, 222, 64, 220, 66, 241, 64, 242
        .byte 66, 65, 244, 64, 247, 65, 159, 160, 65, 65, 64, 64, 65, 242, 64, 64, 221, 64, 93, 99, 66, 242, 64, 240
        .byte 65, 241, 221, 64, 241, 66, 220, 66, 66, 169, 66, 64, 243, 65, 246, 64, 246, 161, 162, 64, 242, 65, 240, 64
        .byte 242, 93, 99, 66, 242, 64, 240, 65, 242, 64, 240, 66, 210, 211, 212, 66, 240, 64, 241, 221, 64, 64, 65, 243
        .byte 108, 116, 240, 114, 64, 240, 66, 255, 17, 64, 93, 99, 66, 241, 64, 241, 65, 243, 64, 64, 66, 213, 214, 215
        .byte 66, 240, 64, 242, 65, 64, 65, 157, 158, 65, 65, 108, 117, 120, 119, 118, 117, 114, 64, 64, 66, 64, 157, 158
        .byte 66, 66, 64, 66, 64, 247, 93, 99, 66, 66, 64, 242, 65, 244, 64, 64, 66, 242, 64, 243, 65, 65, 64, 65
        .byte 159, 160, 65, 104, 120, 241, 119, 240, 110, 64, 66, 64, 159, 160, 66, 66, 221, 66, 64, 247, 93, 99, 64, 221
        .byte 64, 242, 65, 241, 222, 65, 65, 64, 64, 66, 242, 64, 243, 65, 65, 64, 65, 161, 162, 65, 65, 105, 119, 119
        .byte 120, 120, 117, 111, 64, 64, 66, 64, 161, 162, 66, 241, 64, 247, 93, 99, 64, 244, 65, 243, 64, 240, 66, 241
        .byte 221, 64, 221, 64, 64, 165, 166, 65, 246, 105, 113, 240, 111, 65, 64, 246, 66, 64, 247, 93, 99, 64, 250, 165
        .byte 166, 64, 66, 244, 64, 64, 167, 168, 64, 65, 240, 157, 158, 65, 250, 64, 163, 164, 64, 244, 65, 65, 64, 241
        .byte 93, 99, 64, 250, 167, 168, 66, 245, 64, 243, 65, 65, 159, 160, 65, 241, 64, 65, 242, 163, 164, 65, 240, 64
        .byte 245, 65, 65, 64, 241, 89, 101, 98, 64, 249, 66, 247, 64, 243, 169, 65, 161, 162, 255, 17, 65, 222, 64, 249
        .byte 93, 99, 64, 246, 221, 66, 241, 64, 244, 169, 64, 64, 165, 166, 64, 64, 65, 245, 157, 158, 65, 245, 157, 158
        .byte 65, 65, 64, 249, 93, 99, 64, 246, 66, 242, 64, 242, 222, 64, 241, 167, 168, 64, 64, 65, 245, 159, 160, 65
        .byte 245, 159, 160, 65, 65, 64, 64, 223, 224, 64, 245, 93, 99, 64, 246, 66, 221, 66, 66, 64, 240, 223, 224, 65
        .byte 242, 64, 241, 65, 242, 64, 65, 240, 161, 162, 65, 245, 161, 162, 65, 240, 64, 248, 93, 99, 64, 245, 66, 241
        .byte 221, 64, 240, 65, 245, 64, 240, 65, 163, 164, 65, 65, 64, 65, 243, 169, 65, 249, 64, 247, 93, 99, 64, 244
        .byte 66, 243, 64, 240, 65, 241, 222, 65, 65, 64, 240, 169, 64, 255, 28, 65, 64, 243, 93, 99, 64, 244, 66, 242
        .byte 64, 241, 65, 244, 64, 64, 65, 240, 222, 65, 222, 65, 222, 65, 247, 169, 65, 241, 64, 64, 65, 65, 163, 164
        .byte 65, 65, 64, 243, 93, 99, 64, 244, 66, 242, 64, 241, 65, 241, 222, 64, 241, 65, 163, 164
map13:     // 1262 bytes ingepakt (3072 uitgepakt)
        .byte 66, 213, 214, 66, 244, 209, 210, 64, 240, 65, 65, 64, 64, 196, 66, 66, 64, 240, 66, 241, 197, 255, 17, 66
        .byte 64, 245, 65, 240, 64, 242, 65, 66, 215, 216, 66, 244, 211, 212, 64, 245, 66, 209, 210, 64, 64, 66, 198, 66
        .byte 241, 198, 66, 245, 203, 204, 205, 66, 242, 64, 240, 197, 64, 241, 196, 64, 240, 197, 64, 240, 66, 217, 218, 66
        .byte 66, 64, 213, 214, 66, 64, 248, 66, 211, 212, 64, 64, 66, 252, 206, 207, 208, 66, 66, 213, 214, 66, 64, 253
        .byte 66, 241, 64, 64, 215, 216, 64, 249, 66, 66, 64, 241, 66, 240, 197, 66, 223, 224, 66, 246, 64, 240, 215, 216
        .byte 66, 66, 64, 242, 197, 64, 240, 222, 64, 242, 66, 241, 64, 64, 217, 218, 64, 241, 223, 224, 64, 242, 66, 66
        .byte 219, 64, 245, 66, 225, 226, 66, 243, 64, 64, 219, 64, 240, 217, 218, 64, 66, 64, 223, 224, 64, 249, 66, 240
        .byte 64, 245, 65, 225, 226, 64, 241, 66, 241, 64, 245, 66, 242, 64, 252, 225, 226, 64, 246, 222, 64, 247, 65, 243
        .byte 64, 64, 198, 64, 247, 222, 66, 242, 64, 244, 222, 64, 247, 66, 243, 64, 251, 65, 244, 64, 250, 66, 241, 64
        .byte 249, 65, 240, 64, 241, 66, 245, 64, 245, 200, 199, 247, 201, 64, 64, 200, 199, 250, 201, 64, 64, 200, 199, 250
        .byte 201, 64, 64, 200, 199, 247, 201, 64, 245, 65, 245, 64, 251, 66, 64, 240, 92, 98, 64, 64, 65, 249, 64, 64
        .byte 66, 247, 64, 247, 65, 245, 64, 250, 197, 64, 241, 93, 99, 64, 65, 244, 64, 240, 65, 240, 64, 64, 66, 240
        .byte 222, 66, 243, 64, 248, 65, 242, 255, 20, 64, 89, 95, 64, 65, 240, 64, 245, 65, 240, 64, 64, 66, 246, 64
        .byte 240, 198, 64, 202, 241, 64, 240, 202, 242, 64, 240, 202, 242, 64, 240, 202, 242, 64, 196, 64, 202, 242, 64, 240
        .byte 202, 242, 64, 65, 65, 202, 242, 66, 198, 66, 202, 242, 64, 240, 65, 255, 31, 64, 92, 98, 64, 249, 65, 240
        .byte 64, 64, 66, 246, 64, 241, 65, 198, 65, 64, 249, 196, 64, 250, 197, 64, 92, 101, 95, 64, 248, 65, 240, 64
        .byte 241, 66, 243, 196, 66, 66, 64, 64, 198, 65, 241, 64, 241, 197, 64, 244, 65, 245, 64, 244, 93, 99, 64, 248
        .byte 196, 65, 65, 64, 244, 66, 243, 196, 66, 66, 64, 65, 242, 64, 243, 66, 64, 241, 65, 246, 64, 243, 89, 95
        .byte 64, 64, 66, 241, 64, 242, 65, 65, 64, 245, 66, 247, 65, 65, 200, 199, 199, 201, 64, 64, 200, 199, 251, 201
        .byte 65, 65, 200, 199, 249, 201, 64, 64, 200, 199, 249, 201, 66, 66, 200, 199, 199, 201, 66, 66, 65, 242, 64, 240
        .byte 66, 241, 64, 241, 65, 248, 64, 241, 92, 98, 66, 243, 64, 241, 65, 241, 64, 244, 66, 247, 222, 65, 241, 64
        .byte 240, 66, 240, 64, 242, 65, 242, 196, 65, 240, 198, 65, 65, 64, 196, 64, 93, 99, 66, 243, 64, 240, 65, 242
        .byte 64, 242, 66, 197, 64, 242, 66, 241, 64, 65, 242, 198, 64, 247, 65, 248, 64, 241, 93, 99, 66, 242, 198, 64
        .byte 64, 65, 243, 64, 242, 66, 66, 64, 198, 64, 197, 64, 66, 197, 66, 66, 64, 65, 242, 64, 248, 65, 247, 64
        .byte 242, 93, 95, 66, 243, 64, 64, 65, 244, 64, 253, 65, 202, 241, 64, 198, 64, 202, 242, 64, 64, 65, 202, 242
        .byte 64, 240, 202, 242, 64, 64, 91, 202, 242, 66, 64, 64, 202, 242, 65, 240, 202, 242, 64, 240, 202, 242, 64, 240
        .byte 65, 240, 64, 248, 65, 243, 64, 247, 66, 89, 100, 98, 66, 241, 64, 241, 65, 246, 64, 250, 65, 240, 196, 64
        .byte 240, 65, 240, 64, 241, 65, 240, 219, 65, 64, 240, 197, 64, 64, 196, 66, 66, 197, 66, 240, 93, 99, 66, 241
        .byte 64, 241, 65, 241, 197, 65, 222, 65, 196, 65, 64, 247, 198, 64, 197, 65, 65, 64, 240, 65, 242, 64, 240, 65
        .byte 242, 64, 243, 66, 244, 93, 95, 66, 242, 64, 241, 65, 247, 64, 248, 65, 65, 200, 199, 245, 201, 64, 64, 200
        .byte 199, 252, 201, 66, 91, 200, 199, 252, 201, 65, 65, 200, 199, 245, 201, 64, 64, 65, 248, 64, 240, 65, 242, 64
        .byte 244, 66, 243, 93, 98, 66, 242, 64, 241, 65, 245, 64, 240, 65, 240, 64, 244, 65, 245, 196, 65, 65, 64, 222
        .byte 64, 65, 242, 64, 244, 66, 243, 93, 99, 66, 66, 198, 66, 66, 64, 241, 65, 245, 64, 241, 65, 65, 64, 244
        .byte 65, 247, 64, 241, 65, 242, 197, 64, 197, 64, 64, 198, 64, 66, 243, 93, 99, 66, 242, 64, 242, 65, 240, 196
        .byte 65, 65, 64, 64, 219, 64, 240, 65, 196, 64, 243, 65, 255, 26, 64, 66, 242, 89, 95, 66, 242, 255, 24, 64
        .byte 65, 64, 202, 241, 64, 197, 64, 202, 242, 64, 240, 202, 242, 64, 240, 202, 242, 64, 64, 66, 202, 242, 66, 240
        .byte 202, 242, 64, 240, 202, 242, 64, 240, 202, 242, 65, 240, 64, 245, 66, 64, 242, 196, 64, 246, 65, 64, 243, 92
        .byte 100, 94, 64, 242, 66, 66, 255, 18, 64, 65, 242, 64, 244, 196, 66, 66, 64, 250, 65, 240, 64, 242, 93, 99
        .byte 64, 244, 66, 66, 64, 244, 196, 64, 247, 65, 241, 64, 244, 66, 240, 64, 250, 65, 243, 64, 64, 89, 95, 64
        .byte 244, 255, 17, 66, 64, 240, 65, 240, 196, 196, 66, 200, 199, 253, 201, 64, 64, 200, 255, 18, 199, 201, 66, 66
        .byte 200, 199, 253, 201, 65, 65, 66, 241, 255, 18, 64, 65, 245, 64, 92, 98, 64, 244, 66, 245, 64, 66, 245, 64
        .byte 240, 65, 241, 66, 240, 255, 19, 64, 65, 245, 64, 93, 99, 64, 244, 66, 248, 196, 66, 242, 64, 241, 65, 240
        .byte 64, 250, 196, 64, 245, 197, 64, 240, 65, 241, 64, 93, 99, 64, 245, 66, 245, 196, 66, 244, 209, 210, 64, 196
        .byte 64, 222, 65, 64, 243, 209, 210, 64, 246, 65, 64, 250, 93, 99, 64, 246, 66, 250, 64, 64, 211, 212, 64, 244
        .byte 198, 65, 64, 64, 211, 212, 64, 241, 197, 64, 247, 209, 210, 64, 243, 93, 99, 64, 247, 66, 240, 196, 66, 244
        .byte 197, 64, 246, 65, 242, 255, 18, 64, 211, 212, 64, 243, 93, 99, 64, 248, 66, 245, 197, 64, 246, 213, 214, 65
        .byte 241, 255, 27, 64, 89, 101, 98, 66, 242, 64, 253, 213, 214, 64, 196, 64, 240, 215, 216, 219, 65, 65, 196, 64
        .byte 240, 213, 214, 64, 198, 64, 250, 196, 64, 244, 93, 99, 66, 243, 64, 252, 215, 216, 64, 242, 217, 218, 65, 240
        .byte 64, 241, 215, 216, 64, 64, 65, 65, 64, 240, 66, 241, 64, 249, 93, 99, 66, 243, 64, 252, 217, 218, 64, 243
        .byte 66, 65, 213, 214, 65, 64, 240, 217, 218, 64, 64, 65, 65, 64, 240, 66, 240, 64, 241, 196, 64, 222, 64, 243
        .byte 93, 99, 66, 243, 255, 21, 64, 197, 64, 196, 65, 215, 216, 65, 240, 64, 244, 198, 64, 64, 197, 66, 209, 210
        .byte 64, 249, 93, 99, 66, 244, 255, 22, 64, 66, 65, 217, 218, 65, 242, 64, 64, 197, 64, 244, 211, 212, 64, 242
        .byte 197, 64, 242, 66, 93, 99, 66, 243, 64, 249, 65, 65, 64, 247
map15:     // 1086 bytes ingepakt (3072 uitgepakt)
        .byte 66, 243, 64, 245, 66, 242, 64, 246, 66, 64, 240, 65, 65, 64, 253, 65, 244, 64, 244, 66, 242, 64, 247, 66
        .byte 241, 255, 31, 64, 65, 245, 64, 243, 66, 241, 64, 64, 196, 197, 64, 244, 66, 241, 64, 240, 203, 204, 205, 206
        .byte 64, 247, 203, 204, 205, 206, 64, 247, 65, 242, 196, 197, 65, 65, 64, 242, 66, 66, 64, 241, 198, 199, 64, 245
        .byte 66, 66, 64, 241, 207, 208, 209, 210, 64, 247, 207, 208, 209, 210, 64, 247, 65, 242, 198, 199, 65, 65, 64, 248
        .byte 200, 201, 64, 251, 211, 212, 213, 214, 64, 244, 92, 98, 64, 211, 212, 213, 214, 64, 246, 65, 243, 200, 201, 65
        .byte 65, 255, 17, 64, 202, 255, 18, 64, 66, 66, 93, 99, 64, 251, 65, 202, 65, 245, 255, 23, 64, 187, 65, 240
        .byte 64, 245, 66, 240, 93, 99, 64, 247, 187, 64, 64, 65, 249, 64, 64, 65, 241, 64, 64, 255, 56, 218, 65, 244
        .byte 64, 244, 66, 64, 243, 65, 245, 64, 64, 66, 243, 93, 99, 66, 241, 64, 219, 220, 221, 222, 65, 242, 219, 220
        .byte 221, 222, 65, 248, 255, 40, 217, 223, 224, 225, 226, 217, 242, 223, 224, 225, 226, 217, 248, 65, 240, 64, 241, 66
        .byte 241, 64, 241, 65, 246, 64, 241, 66, 249, 64, 241, 255, 20, 65, 64, 244, 66, 241, 64, 241, 65, 245, 64, 247
        .byte 66, 245, 64, 240, 255, 20, 65, 64, 241, 219, 220, 221, 222, 66, 240, 64, 64, 219, 220, 221, 222, 65, 242, 64
        .byte 250, 66, 243, 64, 240, 255, 20, 65, 217, 241, 223, 224, 225, 226, 217, 242, 223, 224, 225, 226, 255, 47, 217, 64
        .byte 243, 66, 242, 255, 36, 64, 65, 246, 64, 65, 244, 64, 243, 66, 243, 255, 19, 64, 66, 255, 18, 64, 65, 242
        .byte 64, 240, 65, 243, 64, 243, 66, 243, 64, 244, 66, 219, 220, 221, 222, 66, 64, 243, 66, 66, 255, 17, 64, 65
        .byte 65, 219, 220, 221, 222, 64, 240, 65, 242, 255, 20, 217, 223, 224, 225, 226, 255, 28, 217, 223, 224, 225, 226, 217
        .byte 245, 64, 242, 66, 243, 64, 241, 66, 248, 255, 32, 64, 65, 243, 66, 247, 64, 243, 66, 66, 255, 38, 64, 65
        .byte 245, 66, 242, 64, 240, 219, 220, 221, 222, 64, 253, 227, 228, 229, 230, 255, 24, 64, 65, 245, 217, 245, 223, 224
        .byte 225, 226, 217, 253, 231, 232, 233, 234, 255, 32, 217, 66, 242, 255, 34, 64, 65, 65, 64, 248, 66, 64, 248, 66
        .byte 242, 64, 251, 66, 66, 64, 248, 65, 65, 64, 241, 65, 240, 64, 246, 66, 242, 64, 246, 66, 242, 64, 251, 66
        .byte 66, 64, 246, 219, 220, 221, 222, 65, 245, 64, 64, 219, 220, 221, 222, 64, 66, 245, 64, 244, 255, 30, 217, 223
        .byte 224, 225, 226, 217, 247, 223, 224, 225, 226, 217, 253, 66, 66, 64, 243, 65, 246, 64, 244, 255, 19, 65, 64, 245
        .byte 66, 244, 64, 243, 66, 64, 243, 65, 247, 64, 242, 255, 21, 65, 64, 246, 66, 244, 64, 242, 66, 64, 242, 65
        .byte 247, 219, 220, 221, 222, 255, 23, 65, 64, 241, 65, 64, 242, 66, 240, 219, 220, 221, 222, 64, 241, 217, 253, 223
        .byte 224, 225, 226, 255, 36, 217, 223, 224, 225, 226, 217, 241, 66, 66, 64, 241, 65, 246, 255, 20, 64, 65, 244, 64
        .byte 248, 66, 243, 64, 242, 66, 66, 64, 241, 65, 244, 255, 20, 64, 92, 98, 64, 65, 64, 253, 66, 243, 64, 242
        .byte 66, 240, 64, 240, 169, 65, 242, 64, 240, 65, 240, 64, 252, 93, 99, 255, 19, 64, 66, 66, 169, 66, 64, 243
        .byte 66, 240, 202, 64, 64, 65, 243, 64, 240, 65, 163, 164, 64, 64, 66, 66, 64, 241, 187, 64, 215, 216, 64, 66
        .byte 66, 93, 99, 64, 242, 187, 64, 250, 169, 64, 66, 64, 240, 202, 64, 240, 66, 240, 64, 240, 65, 242, 169, 64
        .byte 240, 65, 240, 64, 64, 66, 66, 64, 241, 66, 244, 93, 99, 64, 242, 66, 64, 169, 64, 250, 65, 242, 64, 240
        .byte 66, 240, 64, 240, 65, 243, 64, 240, 65, 240, 64, 64, 66, 240, 64, 64, 66, 245, 93, 99, 64, 240, 66, 241
        .byte 64, 242, 66, 66, 64, 244, 65, 163, 164, 65, 65, 64, 240, 66, 240, 64, 169, 65, 244, 64, 241, 215, 216, 64
        .byte 66, 240, 64, 241, 215, 216, 66, 242, 93, 99, 64, 64, 66, 240, 215, 216, 64, 242, 66, 66, 64, 64, 65, 240
        .byte 64, 64, 65, 242, 64, 240, 215, 216, 66, 64, 64, 65, 65, 169, 65, 241, 64, 245, 66, 66, 64, 163, 164, 64
        .byte 64, 66, 240, 215, 216, 66, 93, 99, 66, 66, 169, 66, 241, 64, 245, 163, 164, 65, 65, 64, 64, 65, 242, 64
        .byte 240, 66, 240, 64, 240, 65, 243, 64, 252, 66, 243, 93, 99, 66, 242, 64, 246, 65, 242, 64, 250, 65, 65, 64
        .byte 65, 243, 64, 240, 65, 65, 64, 242, 65, 64, 241, 66, 243, 93, 99, 66, 241, 64, 247, 65, 242, 64, 248, 163
        .byte 164, 65, 65, 64, 65, 241, 169, 65, 64, 64, 65, 242, 169, 64, 240, 215, 216, 66, 245, 93, 99, 66, 241, 64
        .byte 251, 169, 64, 242, 66, 242, 64, 64, 255, 19, 65, 64, 241, 66, 245, 93, 99, 66, 241, 64, 248, 65, 242, 64
        .byte 64, 169, 64, 66, 242, 64, 64, 65, 240, 169, 65, 64, 64, 65, 242, 163, 164, 65, 246, 66, 245, 93, 99, 66
        .byte 240, 64, 245, 65, 240, 64, 65, 163, 164, 65, 64, 241, 66, 244, 64, 240, 65, 240, 64, 65, 250, 163, 164, 65
        .byte 65, 64, 66, 244, 93, 99, 66, 66, 64, 244, 65, 247, 64, 64, 66, 245, 64, 64, 65, 242, 64, 65, 163, 164
        .byte 65, 251, 64, 66, 244, 93, 99, 66, 64, 243, 65, 249, 64, 66, 242, 169, 66, 240, 64, 163, 164, 65, 241, 64
        .byte 65, 246, 169, 65, 244, 64, 66, 244, 93, 99, 66, 64, 244, 65, 244, 64, 242, 66, 246, 64, 64, 65, 242, 64
        .byte 65, 242, 169, 65, 169, 65, 240, 215, 216, 65, 65, 64, 241, 66, 242, 64, 93, 99, 64, 246, 65, 243, 64, 242
        .byte 66, 241, 169, 64, 169, 66, 169, 64, 65, 243, 64, 241, 65, 250, 64, 240, 66, 240, 64, 240, 93, 99, 64, 247
        .byte 65, 242, 64, 249, 66, 66
