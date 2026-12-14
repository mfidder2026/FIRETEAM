<p align="center"><img src="plaatjes/logo.png" alt="FIRETEAM" width="720"></p>

Een eigen actiespel voor de Commodore 64, geschreven in Kick Assembler. Je bestuurt van bovenaf een team van drie
soldaten. Het spel zit in hetzelfde genre als de bekende Amiga-klassiekers, maar alles is zelf gemaakt: de naam, de
graphics, de kaarten, de teksten en de muziek. Er zit niets in uit een bestaand spel.

**Downloaden:** [`fireteam.d64`](https://github.com/mfidder2026/FIRETEAM/releases/latest/download/fireteam.d64)
(Nederlands) of [`fireteam_en.d64`](https://github.com/mfidder2026/FIRETEAM/releases/latest/download/fireteam_en.d64)
(Engels), uit de [nieuwste release](https://github.com/mfidder2026/FIRETEAM/releases/latest).

## Schermafdrukken

| | | |
|:---:|:---:|:---:|
| <img src="plaatjes/heli_vlucht.png" width="300" alt="Intro: de helikopter vliegt over het oerwoud"> | <img src="plaatjes/heli_landing.png" width="300" alt="Hij landt en zet het team af"> | <img src="plaatjes/nl_intro.png" width="300" alt="Introplaatje, scrolltekst en parademars"> |
| Intro: de helikopter vliegt over het oerwoud | Hij landt en zet het team af | Introplaatje, scrolltekst en parademars |
| <img src="plaatjes/nl_titel.png" width="300" alt="Titelscherm met aanvalsmars"> | <img src="plaatjes/nl_briefing.png" width="300" alt="Briefing: de missie en je team"> | <img src="plaatjes/nl_missie1.png" width="300" alt="Missie 1: het oefenterrein"> |
| Titelscherm met aanvalsmars | Briefing: de missie en je team | Missie 1: het oefenterrein |
| <img src="plaatjes/nl_missie2.png" width="300" alt="Missie 2: de rivier"> | <img src="plaatjes/nl_missie3.png" width="300" alt="Missie 3: het vijandelijke kamp"> | <img src="plaatjes/nl_uitslag.png" width="300" alt="Uitslag: treffers, sterren en rangen"> |
| Missie 2: de rivier | Missie 3: het vijandelijke kamp | Uitslag: treffers, sterren en rangen |
| <img src="plaatjes/nl_missie4.png" width="300" alt="Missie 4: de gijzelaars"> | <img src="plaatjes/nl_missie5.png" width="300" alt="Missie 5: verover de vlag"> | <img src="plaatjes/nl_missie6.png" width="300" alt="Missie 6: het vliegveld, een granaat op de landingsbaan"> |
| Missie 4: de gijzelaars | Missie 5: verover de vlag | Missie 6: het vliegveld, een granaat op de landingsbaan |
| <img src="plaatjes/nl_missie7.png" width="300" alt="Missie 7: Hamburger Hill, houd de heuveltop vast"> | <img src="plaatjes/nl_missie8.png" width="300" alt="Missie 8: Operatie Woestijnstorm"> | <img src="plaatjes/nl_missie9.png" width="300" alt="Missie 9: Operatie IJsbeer, de radarpost in de sneeuw"> |
| Missie 7: Hamburger Hill, houd de heuveltop vast | Missie 8: Operatie Woestijnstorm | Missie 9: Operatie IJsbeer, de radarpost in de sneeuw |
| <img src="plaatjes/nl_briefing10.png" width="300" alt="Briefing van missie 10"> | <img src="plaatjes/nl_missie10.png" width="300" alt="Missie 10: de ruïnes, een handgranaat ontploft"> | <img src="plaatjes/nl_missie17.png" width="300" alt="Missie 17: de rode planeet, ruimtepakken en lasers op Mars"> |
| Briefing van missie 10 | Missie 10: de ruïnes, een handgranaat ontploft | Missie 17: de rode planeet, ruimtepakken en lasers op Mars |
| <img src="plaatjes/nl_missie11.png" width="300" alt="Missie 11: Operatie Wervelwind, het vliegveld met de gevangen piloten"> | <img src="plaatjes/nl_missie12.png" width="300" alt="Missie 12: Groene hel, een depot vliegt de lucht in"> | <img src="plaatjes/nl_missie13.png" width="300" alt="Missie 13: het eiland, het vijandelijke fort"> |
| Missie 11: Operatie Wervelwind, het vliegveld met de gevangen piloten | Missie 12: Groene hel, een depot vliegt de lucht in | Missie 13: het eiland, het vijandelijke fort |
| <img src="plaatjes/nl_missie14.png" width="300" alt="Missie 14: de loopgraven"> | <img src="plaatjes/nl_missie15.png" width="300" alt="Missie 15: de bunker"> | <img src="plaatjes/nl_missie16.png" width="300" alt="Missie 16: het rangeerterrein"> |
| Missie 14: de loopgraven | Missie 15: de bunker | Missie 16: het rangeerterrein |

## Spelen

Zet `fireteam.d64` (Nederlands) of `fireteam_en.d64` (Engels) in station 8 (bijvoorbeeld in VICE: slepen naar het
venster), en dan:

```
LOAD"FIRETEAM",8
RUN
```

1. **Intro**: eerst een helikopter die over het oerwoud vliegt, op een open plek landt en het team afzet; vuur of
   spatie slaat dat over. Dan het plaatje, de titel, een scrolltekst en een parademars. Vuur of spatie: het spel laadt.
2. **Titelscherm**: logo, aanvalsmars en marcherende soldaten. Vuur = beginnen.
3. **Briefing**: de missie en je team.
4. **Missie**: het slagveld scrolt mee met je team. Beweeg het vizier met de joystick of met W A S D.
   - **Vuur** of **RETURN kort indrukken**: het team loopt naar het vizier.
   - **Vuur** of **RETURN ingedrukt houden** (iets langer dan kort indrukken): het team schiet gele lichtsporen naar het
     vizier.
   - **SPATIE**: de leider gooit een handgranaat in een boog naar het vizier, over muren heen. Waar hij landt ontploft
     hij: vijanden in de buurt vallen en doelwitten (een sluipschuttersnest, een tank, een radarschotel) krijgen flink
     wat schade. Zes granaten per missie (het groene icoon in de statusbalk); je eigen team raakt hij niet.
5. **Uitslag**. Gevallen soldaten worden aangevuld uit 30 rekruten. Elke geslaagde missie levert twee nieuwe rekruten op als versterking. Geen rekruten meer: game over.

Zeventien missies, elk met een eigen opdracht:

| # | Missie | Opdracht |
|---|---|---|
| 1 | Oefenterrein | schakel alle verkenners uit |
| 2 | De rivier | steek de brug over en maak de noordoever vrij |
| 3 | Het kamp | maak het vijandelijke kamp vrij |
| 4 | De gijzelaars | open de kooi in het gevangenenkamp; de twee piloten lopen achter je team aan terug naar de landingsplaats |
| 5 | Verover de vlag | pak de vijandelijke vlag aan de overkant van de rivier en breng hem naar je eigen basis |
| 6 | Het vliegveld | schiet drie vliegtuigen en twee brandstoftanks kapot (elk kan een paar treffers hebben) |
| 7 | Hamburger Hill | verover de kapotgeschoten heuveltop en houd hem 30 seconden vast, terwijl de vijand blijft komen |
| 8 | Operatie Woestijnstorm | in de woestijn: schakel de bewaking uit en neem dan de oliebron in |
| 9 | Operatie IJsbeer | in de sneeuw, in wit-grijze camouflage: blaas de twee radarschotels en de brandstoftanks op |
| 10 | De ruïnes | in een platgebombardeerde stad: schakel de sluipschutters in hun nesten uit; ze schieten van ver en zuiver, muren geven dekking |
| 11 | Operatie Wervelwind | op een vliegveld: bevrijd twee piloten uit een kooi en breng ze naar de helikopter |
| 12 | Groene hel | diep in het oerwoud, over de rivier: blaas drie munitiedepots op |
| 13 | Het eiland | een tropisch eiland met een fort: pak de vijandelijke vlag en breng hem naar de landingsboten |
| 14 | De loopgraven | niemandsland met loopgraven en prikkeldraad: schakel drie mitrailleursnesten uit die schieten als sluipschutters |
| 15 | De bunker | een ondergronds bunkerstelsel: bevrijd de gevangenen uit hun cel en breng ze via de trap naar buiten |
| 16 | Het rangeerterrein | een station met een rangeerterrein vol wagons: maak het vrij en neem de locomotief in |
| 17 | De rode planeet | op Mars, in ruimtepakken met lasers: blaas de drie zendschotels op waarmee de vijand versterking roept |

Vanaf missie 11 telt elke opdracht pas als ook alle vijanden uitgeschakeld zijn.

De statusbalk laat zien wat er nog over is: vijanden, doelen of seconden.

## Mappen

| Map / bestand | Inhoud |
|---|---|
| `ONTWERP.md` | ontwerp, regels, geheugenkaart |
| `tools/gfx.py` | tekenset (terrein), tekenbanken en animaties per missie, sprites → `game/gfx/` |
| `tools/soldaten.py` | de soldaten als pixeltekeningen; los gestart maakt hij `game/gfx/soldaten.png` |
| `tools/logo.py` | het titellogo en de menutekenset → `game/gfx/menuset.bin`, `logo*.inc`, `logo.png` |
| `tools/font.py` | de eigen letters (ook dubbel hoog), iconen en kaderstukken; los gestart: `game/gfx/font.png` |
| `tools/maps.py` | de zeventien missies (64×48, als tekst) met hun opdracht → `game/maps.asm`, voorbeelden `game/gfx/kaart*.png` |
| `tools/heli.py` | de helikopterscène: landingskaart (40×98) en sprites (helikopter van bovenaf, schaduw, team) → `intro/heli_*` |
| `tools/mars.py` | eigen muziek als MIDI: `muziek/mars.mid` (titel: aanvalsmars) en `muziek/parade.mid` (intro: parademars) |
| `game/main.asm` | opstart, raster-IRQ, spelverloop, geheugenindeling |
| `game/schermen.asm` | titel, briefing, uitslag, overwinning en game over |
| `game/hulp.asm` | wachten, joystick, tekst (ook hoge letters), geluidjes |
| `game/spel.asm` | de missie: scrollen, camera, team, vizier, kogels, vijanden, statusbalk |
| `game/doel.asm` | de opdracht van een missie: kooi, vlag, doelwitten, heuvel vasthouden, gijzelaars die meelopen |
| `game/sluip.asm` | de sluipschutters van missie 10 en de mitrailleursnesten van missie 14 |
| `game/granaat.asm` | handgranaten (SPATIE): worp in een boog, ontploffing, schade |
| `game/teksten.asm` | alle teksten en de namen van de rekruten |
| `game/teksten_en.asm` | hetzelfde in het Engels, met Engelse namen (bouwen met `-define ENGLISH`) |
| `game/autotest.asm` | alleen voor testen: een "speler" die zelf de joystick bedient |
| `intro/` | de intro (gemaakt met `intro.py` van de skill), `intro_laad.asm` met de lader en `heli.asm` (de helikopterscène) |
| `bouw.sh` | bouwt alles en maakt `fireteam.d64` en `fireteam_en.d64` |
| `bouw.ps1` | hetzelfde voor Windows (PowerShell) |
| `plaatjes/` | het logo en de schermafdrukken in `LEESMIJ.md` en `README.md` |
| `README.md` | Engelse handleiding bij de Engelse versie |

## Bouwen

### Wat je nodig hebt

| Gereedschap | Waarvoor | Waar vandaan |
|---|---|---|
| zsh | de bouwscripts | standaard op macOS; op Linux: `sudo apt install zsh` |
| Python 3 met [Pillow](https://pypi.org/project/pillow/) | graphics, kaarten, helikopterscène en muziek (`tools/*.py`) | `pip3 install pillow` |
| Java 8 of nieuwer | voert Kick Assembler uit | macOS: `brew install openjdk` |
| [Kick Assembler](http://theweb.dk/KickAssembler/) 5.x | assembleert het spel en de intro | `KickAss.jar` downloaden en `KICKASS_JAR` zetten |
| [VICE](https://vice-emu.sourceforge.io/) | `c1541` schrijft de diskettes; met `x64sc` speel je ze | macOS: `brew install --cask vice` |

Getest met Kick Assembler 5.14, OpenJDK 27, Python 3 en VICE 3.10 op macOS.

### Zo bouw je

```bash
export KICKASS_JAR=/pad/naar/KickAss.jar
./bouw.sh          # alles, en fireteam.d64 en fireteam_en.d64
./bouw.sh test     # ook game/build/test.prg: het spel met de testspeler
```

Staat `c1541` niet in je `PATH`, zet dan `C1541=/pad/naar/c1541`.

Twee dingen maakt `bouw.sh` niet opnieuw; het resultaat staat in de repo:

- het introplaatje (`intro/plaatje.kla`), één keer gemaakt met FLUX via `intro.py`;
- de muziek (`game/muziek.asm` en `intro/muziek.asm`): `bouw.sh` zet `muziek/mars.mid` (titel: aanvalsmars) en
  `muziek/parade.mid` (intro: parademars) alleen om als `muziek.py` van de C64-skill er is (`C64_SKILL=/pad/naar/map`);
  anders blijven de versies uit de repo staan.

### Bouwen op Windows

`bouw.ps1` doet in PowerShell hetzelfde als `bouw.sh`, zonder zsh. Nodig: Python 3 met Pillow, Java, `KickAss.jar`
en VICE (de Windows-versie met GTK3, voor `c1541.exe`).

```powershell
$env:KICKASS_JAR = 'C:\pad\naar\KickAss.jar'
$env:C1541 = 'C:\pad\naar\vice\bin\c1541.exe'   # als c1541 niet in het PATH staat
.\bouw.ps1                # alles, en fireteam.d64 en fireteam_en.d64
.\bouw.ps1 test           # ook game\build\test.prg: het spel met de testspeler
.\bouw.ps1 test -Start 4  # testspeler die bij missie 5 begint (:start=4)
```

Zonder variabelen zoekt `bouw.ps1` ook in `C:\Development\C64\kick` en `C:\Development\C64\vice-*\bin`. Weigert
PowerShell scripts: `powershell -ExecutionPolicy Bypass -File bouw.ps1`. Het script zet `PYTHONUTF8=1`, zodat
`tools\*.py` net als op de Mac UTF-8 schrijven. `tools/logo.py` vindt Impact op macOS, Windows en Linux (of zet
`LOGO_FONT`). Het resultaat is byte-voor-byte gelijk aan de macOS-build (getest met Kick Assembler 5.25,
Python 3.13, Pillow 13, Temurin Java 21 en VICE 3.10 op Windows 11).

### Engelse versie

Eén bron, twee talen. `-define ENGLISH` kiest bij het bouwen de Engelse teksten:

- spel: `teksten_en.asm` in plaats van `teksten.asm`, en de Engelse missienamen en opdrachten uit `maps.asm`
  (`tools/maps.py` schrijft beide talen, de Engelse staat per missie onder `en=`);
- intro: Engelse ondertitel, scrolltekst en "LOADING..."; de lader laadt het bestand `GAME` in plaats van `SPEL`.

Op `fireteam_en.d64` heten de bestanden `fireteam` en `game`. Los bouwen:
`cd game && ./build.sh main.asm -define ENGLISH` en `cd intro && ./build.sh intro_laad.asm -define ENGLISH`.
Twee posities hangen van de taal af (de vlag in de statusbalk en het missienummer op de briefing); die staan
bovenaan `main.asm`.

De intro heeft ook een testversie: `cd intro && ./build.sh intro_laad.asm -define AUTOTEST` laadt na een paar
seconden vanzelf het spel, zodat je de hele keten (intro, lader, spel) in VICE kunt nalopen zonder joystick.
