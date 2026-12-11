#!/bin/zsh
# bouw.sh — bouwt FIRETEAM helemaal opnieuw en maakt fireteam.d64 (Nederlands) en fireteam_en.d64 (Engels)
#   ./bouw.sh          graphics, kaarten, muziek, spel en intro (helikopterscène, plaatje, lader) in beide talen, twee diskettes
#   ./bouw.sh test     daarnaast game/build/test.prg: het spel met de testspeler (-define AUTOTEST)
# Het introplaatje (FLUX) wordt niet opnieuw gemaakt: dat doet intro.py één keer (zie LEESMIJ.md).
set -e
cd "${0:A:h}"
S="$HOME/Development/Tools/SKILLS/c64-kickassembler"
C1541="$HOME/Development/Tools/vice-arm64-gtk3-3.10/bin/c1541"

python3 tools/gfx.py
python3 tools/logo.py
python3 tools/maps.py
python3 tools/heli.py                     # de helikopterscène van de intro: kaart en sprites
python3 tools/mars.py
python3 "$S/muziek.py" omzetten muziek/mars.mid -o game/muziek.asm --melodie 1 --bas 2 --drums 3 --rooster 6 --klank1 puls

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
  -write game/build/main.prg spel
"$C1541" -format "fireteam,en" d64 fireteam_en.d64 \
  -write intro/build/intro_laad_en.prg fireteam \
  -write game/build/main_en.prg game
"$C1541" -attach fireteam.d64 -dir
"$C1541" -attach fireteam_en.d64 -dir
print "[bouw] klaar: fireteam.d64 (Nederlands) en fireteam_en.d64 (Engels)  (LOAD\"FIRETEAM\",8 en RUN)"
