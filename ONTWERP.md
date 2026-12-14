# FIRETEAM — een eigen C64-spel (Kick Assembler 5, PAL)

Een actiespel van bovenaf: je stuurt een klein team soldaten met een vizier over een scrollend slagveld.
Alles is eigen werk: naam, plaatjes, tekenset, sprites, kaarten, teksten en muziek.
Er zit niets in uit bestaande spellen.

## Spelverloop

1. **Intro** (`fireteam` op de diskette): de helikopterscène (zie hieronder), dan plaatje, titel, scrolltekst en muziek.
   Vuur of spatie laadt het spel (`spel`).
2. **Titelscherm**: multicolor-logo, kleurgolf over de kop, mars, drie grote marcherende soldaten. Vuur = beginnen.
3. **Briefing**: missie en naam in hoge letters, de opdracht, en je team (sprite, naam, treffers, sterren, rang).
4. **Missie**: een kaart van 64×48 tekens (vier schermen breed, ruim twee hoog). De camera volgt het team.
   Vijanden komen uit vaste plekken net buiten beeld.
5. **Uitslag**: missie geslaagd of mislukt, met het team (gevallen soldaten liggen). Daarna de volgende missie, een nieuwe
   poging met nieuwe rekruten, of game over.

## Talen

Nederlands en Engels uit dezelfde bron: `-define ENGLISH` neemt `teksten_en.asm`, de Engelse missieteksten in
`maps.asm` en de Engelse intro (zie LEESMIJ.md). Elke tekst past in het kader (kolom 1–38). De Engelse rekruten
hebben Engelse namen (Jack, Tommy, Owen, ...). Rangen: private, corporal, sergeant, lieutenant, fallen.

## Besturing

| | Joystick (poort 2) | Toetsenbord |
|---|---|---|
| Vizier bewegen | stuurknuppel | W A S D |
| Team loopt naar het vizier | vuur kort indrukken (korter dan 10 beelden) | RETURN kort |
| Schieten op het vizier | vuur ingedrukt houden | RETURN vast |
| Handgranaat naar het vizier | — | SPATIE |

Het vizier versnelt als je de richting langer vasthoudt.

Handgranaten (`granaat.asm`): zes per missie, één tegelijk in de lucht. Hij vliegt in 32 beelden in een boog van de
hand van de leider naar het vizier (over muren heen) en ontploft daar 32 beelden lang op sprite 0, dubbel groot:
flits, gele vuurbal, oranje, rood, rook (`BOEM0-4`). Vijanden binnen 14 x 11 eenheden vallen; een doelwit dat zo dicht
bij de klap ligt krijgt 4 treffers. Het eigen team raakt hij niet. Statusbalk rij 1: granaaticoon (teken 239, net
boven de tekenbank) met de voorraad, daarna de vlag en het missienummer.

## Regels

- Een team heeft 3 soldaten. Ze lopen achter elkaar aan over het pad van de leider.
- Gesneuvelden worden voor de volgende poging aangevuld uit de rekruten (30 bij de start, +2 per geslaagde missie,
  hoogstens 99; na 30 namen beginnen de namen weer vooraan).
- Geen rekruten meer en het team is weg: game over.
- Elke missie heeft een opdracht (`objType` uit `maps.py`, uitgevoerd in `doel.asm`):
  - **VERNIETIG_ALLES** (1-3): alle vijanden van die missie uitgeschakeld.
  - **BEVRIJD** (4): de leider komt bij de kooi (punt A, binnen 3 tekens): de kooi gaat open (`patchA` vervangt de
    onderste rij tekens in de kaart) en twee gijzelaars lopen achter het team aan (sprites van vijand 2 en 3, wit; in
    die tijd zijn er hoogstens twee vijanden tegelijk). Dan terug naar de landingsplaats (punt B).
  - **VLAG** (5): bij de vijandelijke vlag (A) gaat de vlag mee (lege mast), dan terug naar onze basis (B).
  - **VERNIETIG** (6, 9, 10): doelwitten zijn tekens met `FLAG_TARGET`. Een kogel van het team die erop stopt, zoekt het
    doelwit (rechthoek in eenheden), haalt een treffer van de teller; bij nul wordt het schroot (een eigen
    kaartwijziging per doelwit) met een ontploffing.
  - **HOUD** (7): de tijd (30 s) loopt alleen terwijl de leider op de top (A) staat; daarna gaat onze vlag omhoog.
  - **VEROVER** (8): eerst alle vijanden, dan naar de oliebron (A).
- Missie 11-16 (`objAll`): de opdracht telt pas als ook alle vijanden uitgeschakeld zijn (`allDown` in `doel.asm`).
- Sluipschutters (missie 10 en de mitrailleursnesten van missie 14, `sluip.asm`): doelwitten met `tgtSnipe`. Om de 70-133 beelden schiet een nest dat nog
  heel is op een soldaat binnen 80 x 56 eenheden (een gewone vijand: 56 x 44), op de borst (hooguit 2 eenheden
  ernaast) en met een lange kogel. De kogel begint net buiten het nest aan de kant van de soldaat; muren houden hem tegen.
- Een kaartwijziging is een lijst (hoog, laag, teken) in de kaartbuffer; daarna tekent het spel het veld opnieuw.
- Een melding (bijvoorbeeld "VLAG BUIT!") staat 3 seconden op rij 1 van de statusbalk.
- Vijanden schieten alleen als ze in beeld zijn en dichtbij genoeg staan.
- Bomen, hutten, hekken, kratten en water houden je tegen; kogels stoppen op bomen, hutten en muren.

## Scrollen

- Kaart: 64×48 tekens in `MAPBUF` (`$c000`), uitgepakt uit `maps.asm`.
- Wereldcoördinaten in eenheden van 2 pixels: x 0–255, y 0–191. Tekencel = (x/4, y/4).
- Camera `camX` 0–208, `camY` 0–207 in pixels. Fijn scrollen met `$d016`/`$d011` (38 kolommen, 24 rijen).
  Bij een nieuwe tekenpositie tekent `redraw` het veld opnieuw (drie uitgerolde blokken, klaar vóór de straal er is).
- Raster-IRQ op regel 66: de statusbalk (rij 0–1, hires op zwart) wisselt naar het veld (multicolor, met scroll).
  Regel 67–73 is een vaste zwarte strook (ECM + multicolor, een ongeldige modus); de IRQ op regel 72 zet op regel 74
  het veld aan. De eerste tekenrij begint door de fijne scroll op regel 67–74 en de rij erboven kan niet getekend
  worden: zonder strook versprong de bovenrand bij elk scrollstapje en kwam er per 8 stapjes een hele rij ineens bij.
  Wereld-y `camY` staat altijd op regel 74. In de menu's is de strook uit (`d011PreBand`/`d011FieldBand` = `$1b`).
  Regel 252: statusbalk terug, sprites uit de schaduwregisters, muziek en geluid.
- Het hoofdprogramma zet de sprites klaar met de nieuwe camera; de IRQ kopieert ze in één keer.
- Kogels zijn tekens (240–247) die over het veld bewegen. Het teken eronder wordt bewaard en teruggezet. Een kogel is
  een lichtspoor van 2×3 multicolor-pixels in `%11`; het vakje krijgt zolang een eigen kleur in kleur-RAM (geel voor
  het team, rood voor de vijand) en de `%11`-pixels van het terrein in dat vakje worden `%10`.

## Geheugen (VIC-bank 0)

| Adres | Inhoud |
|---|---|
| `$02`–`$19` | zeropage (het spel keert nooit terug naar BASIC) |
| `$0334`–`$03fb` | alleen tijdens het laden: de lader van het intro (laadt GAME en DATA, dan `jmp $0810`) |
| `$0400`–`$07e7` | scherm |
| `$0801`–`$1fff` | BASIC-regel, ingang op `$0810`, IRQ en de missie (`spel.asm`); nu tot `$1f89` (bijna vol: nieuwe code gaat in de data) |
| `$2000`–`$2bbf` | 47 sprites (pointer 128 en verder; de laatste 7: granaat en ontploffing) |
| `$2bc0`–`$2fff` | code achter de sprites: `sluip.asm` en `granaat.asm` (vol tot op een paar bytes) |
| `$3000`–`$37ff` | menutekenset: 0–63 eigen letters, 64–149 logo, hoge letters, kader, iconen (`tools/logo.py`) |
| `$3800`–`$3fff` | speltekenset: 0–63 eigen letters, 64–195 vaste terreintekens, 196–238 de tekenbank van de missie, 239 het granaaticoon, 240–247 kogels, 248–254 iconen |
| `$4000`–`$bfff` | data (tekentabellen, tekenbanken en animaties, teksten, de kleinste kaarten, muziek), daarna `schermen.asm`, `hulp.asm`, `doel.asm` en `hoog.asm`. Dit loopt voorbij `$a000`: het spel zet daarom bij de start de BASIC-ROM uit (`$01 = $36`) |
| `$c000`–`$cbff` | kaartbuffer van de lopende missie. In het bestand staan hier eerst kaarten voor `$d000`: `hiInit` zet `$c000`–`$cfff` bij de start (met `sei`, `$01 = $34`) onder de I/O |
| `$d000`–`$dfff` | RAM onder de I/O: ingepakte kaarten (`maps_hoogd.asm`) |
| `$e000`–`$fff9` | RAM onder de KERNAL: de grootste ingepakte kaarten (LZ, zie `pack` in maps.py en `unpackMap`; `maps_hoog.asm`), los op de schijf als bestand DATA. `loadMission` pakt een kaart uit met `$01 = $34` en de NMI op een `rti` |

## Helikopterscène (intro)

`intro/heli.asm`, met kaart en sprites uit `tools/heli.py`; draait vóór het plaatje. Vuur of spatie slaat haar over.

- Een transporthelikopter (eigen ontwerp, van bovenaf) vliegt over oerwoud, een rivier met brug en een vijver naar een
  open plek met zandzakken en een hut. Hij daalt (de schaduw schuift onder hem), landt op kale aarde, het team springt
  eruit en rent naar de zandzakken, en de helikopter stijgt weer op en vliegt weg naar het noorden. Ruim 20 seconden.
- Beeld: VIC-bank 1, multicolor-tekst met de tekenset van het spel. De kaart van 40×98 tekens scrolt verticaal met
  `$d011`. Twee schermen (`$5800` en `$5c00`): het verborgen scherm krijgt elk beeld 9 rijen van de volgende stand; bij
  een nieuwe tekenrij wisselt de IRQ (regel 250) scherm en scroll tegelijk. Kleur-RAM is overal gelijk.
- Sprites: rotor (hires, vergroot, zes standen van 30 graden met een veeg bij de tippen), glans (hires, lichtgrijs),
  romp in twee multicolor-sprites (grijs 12 en zwart; de staartrotor draait in drie beelden), het team (sprites van het
  spel) en de schaduw (hires, vergroot, bruin gerasterd zoals de schaduwen in de tekenset). Lagere spritenummers liggen
  voor: de soldaten komen onder de romp uit de deur.
- Beweging: elf 'assen' (camera, helikopter x/y/hoogte, volume, x/y van drie soldaten). Elke as zoekt een doel:
  versnellen met `acc` tot `vmax`, afremmen als `(doel - plaats) >> shift` kleiner wordt. Een draaiboek zet doelen en
  wacht beelden. De helikopter staat eerst in schermcoördinaten; `Anker()` hangt hem aan de kaart voor de landing.
- Geluid: stem 1 ruis door het laagdoorlaatfilter, elke 5 beelden een korte stoot (de slag van de bladen); stem 2 een
  lage brom van 75 Hz door hetzelfde filter (de motor; eerst een hoge turbinetoon, maar die floot te hard). Het volume
  is een as: aanzwellen, zachter bij de landing, wegsterven.
- Kleuren faden in vier stappen in en uit (`fadeTab`).
- Geheugen (intro): `$5800`–`$5fff` schermen, `$6000` tekenset, `$6800` sprites, `$7000` code, `$8000` kaart.
  De muziek van de intro staat op `$5000` en moet vóór `$5800` ophouden (`muziek_intro.asm` controleert dat).

Na de scène gebruiken de tekstregels van de intro (titel, ondertitel, scrolltekst) het stencilschrift van het spel op
`$0800`; de titel staat er dubbel hoog (tekens 64–95 boven, 96–127 onder). "LADEN..." staat in VIC-bank 3 (scherm
`$cc00`, tekens `$c800`), omdat het spel over `$0800` heen laadt; vlak voor de sprong naar het spel gaat bank 0 terug.

## Graphics

- **Letters** (`tools/font.py`): een eigen militair stencilschrift (7×7 in 8×8), hoekig, met de open plekken van een
  sjabloon zoals op legerkisten. Voor alle tekst: intro, menu's en statusbalk. Koppen gebruiken dezelfde letters dubbel
  zo hoog, in de menu's in twee kleuren (boven licht, onder donker).
- **Menu's**: kader met scheidingslijnen (kleur per scherm: grijs briefing, groen geslaagd, rood mislukt en game over,
  geel overwinning), iconen (helm, doelwit, rekruut, vlag, ster). De onderste regel knippert.
- **Statusbalk**: hires (alle 16 kleuren). Rij 0: per soldaat een helm (groen of rood), naam en treffers.
  Rij 1: iconen met vijanden over (bij VERNIETIG: doelen, bij HOUD: seconden), rekruten en missie.
- **Terrein**: multicolor-tekens in aardse kleuren. Achtergrond groen (5), `$d022` lichtgroen (13) voor licht,
  `$d023` donkerbruin (9) voor schaduw, aarde en hout, kleur-RAM (de vierde kleur, per missie, alleen 0–7) blauw (6)
  voor water, geel (7) voor vuur en lampjes waar geen water is (missies 4, 6, 7), cyaan (3) voor het ijs (9), rood (2)
  voor bakstenen en vuur in de stad (10). Eigen kleuren: woestijn (8) zand geel (7), licht wit (1), donker bruin (9),
  zwarte kogels; sneeuw (9) lichtgrijs (15), wit (1), donkergrijs (11); stad (10) grijs (12), lichtgrijs (15),
  donkergrijs (11). Het licht valt overal
  van linksboven; alles werpt een (gerasterde) slagschaduw naar rechtsonder. Geen omlijningen.
  - Gras: een doorlopende textuur van sprieten en plukjes (licht boven, donker eronder) in drie tinten: gewoon,
    donker (dik gras, rond bomen) en licht (droog). `maps.py` legt vlekken van een tint op grotere schaal met ruis;
    het spel kiest bij het uitpakken per cel een van zestien varianten van die tint.
  - Hoog gras: dichte rechte halmen. Paden: egaal donkere aarde, gras groeit over de rand. Water: blauw met
    lichtjes op willekeurige plekken (vier varianten voor open water, bewegend), modderoever, troebel ondiep.
  - Bomen: trossen bladeren met elk een lichte en een donkere kant (twee loofbomen, boompje, den, palm), struik.
  - Hut met rieten dak, bamboe muur en donkere deuropening; zandzakken in verband; hek van paaltjes met
    draad; kisten; keien; houten brug met leuning.
  - **Tekenbanken**: het veld heeft 183 tekens. Wat overal kan voorkomen staat vast in de tekenset (64–195 en
    248–254); de eigen dingen van een missie staan in een bank van hoogstens 44 tekens die het spel bij de start van
    de missie naar 196–239 kopieert, met hun vlaggen (`gfx.py` `BANKS`, `banks.inc`, `loadBank`). Zo hebben
    wachttorens, tenten, kampvuren, roeiboten, riet, landingsbaan, hangaars, windzak, bunker, loopgraven,
    prikkeldraad, dode bomen, jaknikkers, fakkel, pijpleiding, radarschotels, barakken, stadsmuren, puin,
    autowrakken en sluipschuttersnesten allemaal plaats.
  - **Animaties** (`gfx.py` `ANIMS`, `animTiles`): een teken met 2, 4 of 8 beelden krijgt om de 2^shift beelden een
    nieuw beeld (alleen als het verandert): wapperende vlaggen, kampvuren, knipperende lampjes langs de
    landingsbaan, de windzak, brandende (vliegveld) en rokende (sneeuw) wrakken, de jaknikkers, de fakkel bij de
    oliebron en het glinsterende vizier in een sluipschuttersnest. Hoogstens 16 per missie.
  - Kaarten inpakken: `$ff`, aantal, teken voor lange herhalingen en 240–253 voor "het vorige teken nog 2–15 keer".
- **Soldaten** (`tools/soldaten.py`): multicolor-sprites van 12×21 met echte verhoudingen: hoofd 3 rijen, romp 6,
  benen 7 (ruim vijf hoofden hoog), smalle schouders. Uniform in de spritekleur, huid `$d025` (10), schaduw,
  laarzen en geweer `$d026` (zwart; op de zwarte menu's donkergrijs). Team: kaki (8) met helm; vijand: veldgrijs
  (12) met pet. Per missie anders (`kleding` in `maps.py`): in de sneeuw wit (1) met donkergrijze (11) schaduw als
  wit-grijze camouflage, in de stad een donkerblauwe (6) vijand. Een kleine slagschaduw bij de voeten. Per richting drie loopbeelden en een schiethouding (de schutter
  draait naar het vizier); doodgaan in drie stappen: geraakt, op de knieën, plat liggend (even lang als staand).
  De pas blijft klein: een multicolor-pixel is twee pixels breed, dus de voeten staan hooguit zo ver uit elkaar als het
  lijf breed is. Ook bij het schieten staan de voeten op schouderbreedte.
- **Muziek** (`tools/mars.py`, omgezet met `muziek.py`): titel een snelle aanvalsmars (150 bpm, pompende bas in
  zestienden, fanfaremelodie, marstrom met roffels); intro een parademars (125 bpm, trompetmelodie, drumkorps op de
  kleine trom). Eigen melodieën, geen bestaande muziek.
- **Logo**: de tekst in Impact gerenderd, uitgerekt en omgezet naar multicolor-tekens met een verloop en diepte.
