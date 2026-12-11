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
| Team loopt naar het vizier | vuur kort indrukken (korter dan 10 beelden) | RETURN |
| Schieten op het vizier | vuur ingedrukt houden | SPATIE |

Het vizier versnelt als je de richting langer vasthoudt.

## Regels

- Een team heeft 3 soldaten. Ze lopen achter elkaar aan over het pad van de leider.
- Gesneuvelden worden voor de volgende poging aangevuld uit de rekruten (20).
- Geen rekruten meer en het team is weg: game over.
- Een missie is geslaagd als alle vijanden van die missie zijn uitgeschakeld.
- Vijanden schieten alleen als ze in beeld zijn en dichtbij genoeg staan.
- Bomen, hutten, hekken, kratten en water houden je tegen; kogels stoppen op bomen, hutten en muren.

## Scrollen

- Kaart: 64×48 tekens in `MAPBUF` (`$c000`), uitgepakt uit `maps.asm`.
- Wereldcoördinaten in eenheden van 2 pixels: x 0–255, y 0–191. Tekencel = (x/4, y/4).
- Camera `camX` 0–208, `camY` 0–207 in pixels. Fijn scrollen met `$d016`/`$d011` (38 kolommen, 24 rijen).
  Bij een nieuwe tekenpositie tekent `redraw` het veld opnieuw (drie uitgerolde blokken, klaar vóór de straal er is).
- Raster-IRQ op regel 66: de statusbalk (rij 0–1, hires op zwart) wisselt naar het veld (multicolor, met scroll).
  Regel 252: statusbalk terug, sprites uit de schaduwregisters, muziek en geluid.
- Het hoofdprogramma zet de sprites klaar met de nieuwe camera; de IRQ kopieert ze in één keer.
- Kogels zijn tekens (240–247) die over het veld bewegen. Het teken eronder wordt bewaard en teruggezet. Een kogel is
  een lichtspoor van 2×3 multicolor-pixels in `%11`; het vakje krijgt zolang een eigen kleur in kleur-RAM (geel voor
  het team, rood voor de vijand) en de `%11`-pixels van het terrein in dat vakje worden `%10`.

## Geheugen (VIC-bank 0)

| Adres | Inhoud |
|---|---|
| `$02`–`$19` | zeropage (het spel keert nooit terug naar BASIC) |
| `$0400`–`$07e7` | scherm |
| `$0801`–`$1fff` | BASIC-regel, ingang op `$0810`, IRQ en de missie (`spel.asm`); nu tot `$1e15` |
| `$2000`–`$29ff` | 40 sprites (pointer 128 en verder); plaats tot `$2fff` (64 sprites) |
| `$3000`–`$37ff` | menutekenset: 0–63 eigen letters, 64–149 logo, hoge letters, kader, iconen (`tools/logo.py`) |
| `$3800`–`$3fff` | speltekenset: 0–63 eigen letters, 64–196 terrein en iconen, 240–247 kogels |
| `$4000`–`$730c` | data (tekentabellen, teksten, kaarten, muziek), daarna `schermen.asm` en `hulp.asm` (onder `$a000`) |
| `$c000`–`$cbff` | kaartbuffer van de lopende missie |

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
  zachte hoge driehoek (de turbine). Het volume is een as: aanzwellen, zachter bij de landing, wegsterven.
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
  Rij 1: iconen met vijanden over, rekruten en missie.
- **Terrein**: multicolor-tekens in aardse kleuren. Achtergrond groen (5), `$d022` lichtgroen (13) voor licht,
  `$d023` donkerbruin (9) voor schaduw, aarde en hout, kleur-RAM blauw (6) alleen voor water. Het licht valt overal
  van linksboven; alles werpt een (gerasterde) slagschaduw naar rechtsonder. Geen omlijningen.
  - Gras: een doorlopende textuur van sprieten en plukjes (licht boven, donker eronder) in drie tinten: gewoon,
    donker (dik gras, rond bomen) en licht (droog). `maps.py` legt vlekken van een tint op grotere schaal met ruis;
    het spel kiest bij het uitpakken per cel een van zestien varianten van die tint.
  - Hoog gras: dichte rechte halmen. Paden: egaal donkere aarde, gras groeit over de rand. Water: blauw met
    lichtjes op willekeurige plekken (vier varianten voor open water, bewegend), modderoever, troebel ondiep.
  - Bomen: trossen bladeren met elk een lichte en een donkere kant (twee loofbomen, boompje, den, palm), struik.
  - Hut met rieten dak, bamboe muur en donkere deuropening; zandzakken in verband; hek van paaltjes met
    draad; kisten; keien; houten brug met leuning.
- **Soldaten** (`tools/soldaten.py`): multicolor-sprites van 12×21 met echte verhoudingen: hoofd 3 rijen, romp 6,
  benen 7 (ruim vijf hoofden hoog), smalle schouders. Uniform in de spritekleur, huid `$d025` (10), schaduw,
  laarzen en geweer `$d026` (zwart; op de zwarte menu's donkergrijs). Team: kaki (8) met helm; vijand: veldgrijs
  (12) met pet. Een kleine slagschaduw bij de voeten. Per richting drie loopbeelden en een schiethouding (de schutter
  draait naar het vizier); doodgaan in drie stappen: geraakt, op de knieën, plat liggend (even lang als staand).
  De pas blijft klein: een multicolor-pixel is twee pixels breed, dus de voeten staan hooguit zo ver uit elkaar als het
  lijf breed is. Ook bij het schieten staan de voeten op schouderbreedte.
- **Muziek** (`tools/mars.py`, omgezet met `muziek.py`): titel een snelle aanvalsmars (150 bpm, pompende bas in
  zestienden, fanfaremelodie, marstrom met roffels); intro een parademars (125 bpm, trompetmelodie, drumkorps op de
  kleine trom). Eigen melodieën, geen bestaande muziek.
- **Logo**: de tekst in Impact gerenderd, uitgerekt en omgezet naar multicolor-tekens met een verloop en diepte.
