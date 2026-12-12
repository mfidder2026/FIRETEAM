#!/bin/zsh
# bouw.sh — bouwt FIRETEAM helemaal opnieuw en maakt fireteam.d64 (Nederlands) en fireteam_en.d64 (Engels)
#   ./bouw.sh          graphics, kaarten, muziek, spel en intro (helikopterscène, plaatje, lader) in beide talen, twee diskettes
#   ./bouw.sh test     daarnaast game/build/test.prg: het spel met de testspeler (-define AUTOTEST)
# Het introplaatje (FLUX) wordt niet opnieuw gemaakt: dat doet intro.py één keer (zie LEESMIJ.md).
# Nodig: zsh, Python 3 met Pillow, Java en Kick Assembler (KICKASS_JAR=/pad/naar/KickAss.jar) en c1541 van VICE.
#   C1541=/pad/naar/c1541     als c1541 niet in het PATH staat
#   C64_SKILL=/pad/naar/map   map met muziek.py; zonder muziek.py blijven game/muziek.asm en intro/muziek.asm staan
set -e
cd "${0:A:h}"
S="${C64_SKILL:-$HOME/Development/Tools/SKILLS/c64-kickassembler}"
C1541="${C1541:-$HOME/Development/Tools/vice-arm64-gtk3-3.10/bin/c1541}"
[[ -x "$C1541" ]] || C1541="$(command -v c1541 || true)"
[[ -n "$C1541" ]] || { print -u2 "[bouw] c1541 (VICE) niet gevonden: zet C1541=/pad/naar/c1541"; exit 1 }

python3 tools/gfx.py
python3 tools/logo.py
python3 tools/maps.py
python3 tools/heli.py                     # de helikopterscène van de intro: kaart en sprites
python3 tools/mars.py
if [[ -f "$S/muziek.py" ]]; then                # titel: aanvalsmars (150 bpm), intro: parademars (125 bpm)
  python3 "$S/muziek.py" omzetten muziek/mars.mid -o game/muziek.asm --melodie 1 --bas 2 --drums 3 --rooster 5 --klank1 puls
  python3 "$S/muziek.py" omzetten muziek/parade.mid -o intro/muziek.asm --melodie 1 --bas 2 --drums 3 --rooster 6 --klank1 puls
else
  print "[bouw] muziek.py niet gevonden: game/muziek.asm en intro/muziek.asm uit de repo worden gebruikt"
fi

cd game
if [[ "${1:-}" == "test" ]]; then
  ./build.sh main.asm -define AUTOTEST
  cp build/main.prg build/test.prg
  cp build/main.vs build/test.vs
fi
./build.sh main.asm -define ENGLISH        # Engels eerst: build/main.prg blijft daarna de Nederlandse
cp build/main.prg build/main_en.prg
cp build/main.vs build/main_en.vs
./build.sh main.asm
cd ../intro
./build.sh intro_laad.asm -define ENGLISH
cp build/intro_laad.prg build/intro_laad_en.prg
./build.sh intro_laad.asm
cd ..

rm -f fireteam.d64 fireteam_en.d64
"$C1541" -format "fireteam,26" d64 fireteam.d64 \
  -write intro/build/intro_laad.prg fireteam \
  -write game/build/main.prg spel \
  -write game/build/data.prg data
"$C1541" -format "fireteam,en" d64 fireteam_en.d64 \
  -write intro/build/intro_laad_en.prg fireteam \
  -write game/build/main_en.prg game \
  -write game/build/data.prg data
"$C1541" -attach fireteam.d64 -dir
"$C1541" -attach fireteam_en.d64 -dir
print "[bouw] klaar: fireteam.d64 (Nederlands) en fireteam_en.d64 (Engels)  (LOAD\"FIRETEAM\",8 en RUN)"
