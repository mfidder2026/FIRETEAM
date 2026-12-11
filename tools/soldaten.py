#!/usr/bin/env python3
"""soldaten.py — de sprites van de soldaten van FIRETEAM (eigen tekenwerk), multicolor 12 x 21.
Realistische verhoudingen: kleine helm, smalle schouders, lange benen; licht van linksboven.

  .  doorzichtig      u  eigen kleur van de sprite (uniform)
  s  $d025 (huid)     k  $d026 (schaduw, laarzen, geweer)

Licht van linksboven: de rechter- en onderkant krijgen schaduw (k), de linkerkant geen omlijning. Zo blijven de
figuurtjes slank; een rand van één multicolor-pixel is al twee pixels breed.
Voeten op rij 18, midden tussen kolom 5 en 6, een slagschaduw op rij 19. Lijst FRAMES: per richting (omlaag, omhoog, links, rechts) staan,
stap A, stap B; daarna vallen en liggen. Vijanden: dezelfde houding, met een pet in plaats van een helm.
python3 soldaten.py maakt soldaten.png (vergroot, op gras) om naar te kijken.
"""

E = '............'

# Verhoudingen: hoofd 3 rijen (helm 2, gezicht 1), romp 6, benen 7: ruim vijf hoofden hoog. Hoofd op rij 3-5,
# romp 6-11, benen 12-18 (voeten op rij 18, zoals het spel verwacht), rij 19 een slagschaduw rechts van de voeten.

# ---------------------------------------------------------------- hoofden (rij 3-5)
HELM_V = ['.....uu.....',            # voorkant: helm met schaduwrand, smal gezicht
          '....uuuk....',
          '.....sk.....']
HELM_A = ['.....uu.....',            # achterkant: helm, nek
          '....uuuk....',
          '.....sk.....']
HELM_Z = ['.....uu.....',            # zijkant (naar rechts): helm met rand, gezicht naar voren
          '....uuuuk...',
          '.....usk....']
PET_V = ['.....uk.....',             # vijand: veldpet met klep
         '....kkkk....',
         '.....sk.....']
PET_A = ['.....uk.....',
         '....uuuk....',
         '.....sk.....']
PET_Z = ['.....uk.....',
         '....uuukk...',
         '.....usk....']

# ---------------------------------------------------------------- rompen (rij 6-11)
BODY_V = ['....uuuk....',            # voorkant: smalle schouders, geweer schuin voor de borst, koppel
          '...uuukk....',
          '...uukuk....',
          '...ukuuk....',
          '...s.uus....',
          '....kkk.....']
BODY_A = ['....uuuk....',            # achterkant: ransel op de rug
          '...ukkkk....',
          '...ukuuk....',
          '...ukkkk....',
          '...s.uus....',
          '....kkk.....']
BODY_Z = ['....uuk.....',            # zijkant: ransel achter, geweer schuin naar voren
          '...kuuuk....',
          '...kuuusk...',
          '...kuuukkk..',
          '....uuuk....',
          '....kkkk....']

# ---------------------------------------------------------------- benen (rij 12-18) en slagschaduw (rij 19)
LEGS_V = [['....uuk.....', '....u.uk....', '....u.uk....', '....u.uk....', '....u.uk....', '....u.uk....',
           '...kk.kk....', '.....k.k.k..'],                                          # staan
          ['....uuk.....', '....u.uk....', '....u.uk....', '....u.uk....', '....u.kk....', '....u.......',
           '...kk.......', '.....k.k.k..'],                                          # rechts op
          ['....uuk.....', '....u.uk....', '....u.uk....', '....u.uk....', '....k.uk....', '......uk....',
           '.....kkk....', '.....k.k.k..']]                                          # links op
LEGS_Z = [['....uuk.....', '....uuk.....', '....uuk.....', '....uk......', '....uk......', '....uk......',
           '....kkk.....', '......k.k...'],
          ['....uuk.....', '....uuk.....', '...uu.uk....', '...u..uk....', '...u...uk...', '..uk...uk...',
           '..kk...kkk..', '....k.k.k...'],                                         # pas: niet breder dan het lijf
          ['....uuk.....', '....uuk.....', '....uuuk....', '....uk.uk...', '....uk.uk...', '....uk......',
           '....kkk.....', '......k.k...']]                                         # tussenstand: knie naar voren


# ---------------------------------------------------------------- schieten (vast staan, geweer in de schouder)
AIM_V = ['....uuuk....',             # naar je toe: geweer recht naar voren, ellebogen uit
         '..uuuuuuk...',
         '..s.ukus....',
         '....ukk.....',
         '....uuk.....',
         '....kkk.....']
AIM_A = ['...uuuukk...',             # van je af: loop boven de schouder (zie hoofd), ransel
         '..uukkkuk...',
         '...ukuuk....',
         '...ukkkk....',
         '....uuk.....',
         '....kkk.....']
AIM_Z = ['....uuk.....',             # opzij: geweer op schouderhoogte, ver naar voren
         '...kuussskkk',
         '...kuuukk...',
         '...kuuuk....',
         '....uuuk....',
         '....kkkk....']
LEGS_STAND = ['....uuk.....', '...uu.uk....', '...u..uk....', '...u..uk....', '...u..uk....', '...u..uk....',
              '..kk..kkk...', '....k.k.k...']   # stevig, voeten op schouderbreedte


def barrel(head):
    """de loop van het geweer naast het hoofd (schieten van je af)"""
    out = []
    for i, r in enumerate(head):
        out.append(r[:9] + ('k' if i >= 1 else '.') + r[10:])
    return out


def S(rows, top=0):
    rows = [E] * top + list(rows)
    rows += [E] * (21 - len(rows))
    assert len(rows) == 21 and all(len(r) == 12 for r in rows), [r for r in rows if len(r) != 12]
    return rows


def mirror(rows):
    return [r[::-1] for r in rows]


def soldier_set(hv, ha, hz):
    frames = []
    for legs in LEGS_V:
        frames.append(S(hv + BODY_V + legs, top=3))
    for legs in LEGS_V:
        frames.append(S(ha + BODY_A + legs, top=3))
    for legs in LEGS_Z:
        frames.append(mirror(S(hz + BODY_Z + legs, top=3)))       # links
    for legs in LEGS_Z:
        frames.append(S(hz + BODY_Z + legs, top=3))               # rechts
    frames.append(S([hv[0], hv[1], hv[2],                          # valt: op de knieën, hangend naar voren
                     '....uuuk....',
                     '...suuuuk...',
                     '...uuuuuks..',
                     '....uuuuk...',
                     '....kkkk....',
                     '...uuuuuk...',
                     '..uuk.uuuk..',
                     '..kkk..kkk..',
                     '....k.k.k...'], top=8))
    frames.append(S(['.....uk.....',                              # ligt plat: even lang als hij staat
                     'uuussuuuuuuk',
                     'uukk.uukkuuk',
                     '.k.k.k.k.k.k'], top=16))
    frames.append(S(['...s....s...',                              # geraakt: armen omhoog, achterover
                     '...u....u...',
                     '...u' + hv[0][4:8] + 'u...',
                     '...u' + hv[1][4:8] + 'u...',
                     '....' + hv[2][4:8] + '....',
                     '....uuuk....',
                     '....uuuk....',
                     '....uuuk....',
                     '....kkkk....',
                     '....uuuk....',
                     '...uu..uk...',
                     '...uu...uk..',
                     '..uk....uk..',
                     '..uk.....uk.',
                     '..kk.....kk.',
                     '....k.k.k...'], top=4))
    frames.append(S(hv + AIM_V + LEGS_STAND, top=3))              # schieten: omlaag, omhoog, links, rechts
    frames.append(S(barrel(ha) + AIM_A + LEGS_STAND, top=3))
    frames.append(mirror(S(hz + AIM_Z + LEGS_Z[1], top=3)))
    frames.append(S(hz + AIM_Z + LEGS_Z[1], top=3))
    return frames


SQUAD = soldier_set(HELM_V, HELM_A, HELM_Z)
ENEMY = soldier_set(PET_V, PET_A, PET_Z)
NAMES = ['OMLAAG0', 'OMLAAG1', 'OMLAAG2', 'OMHOOG0', 'OMHOOG1', 'OMHOOG2', 'LINKS0', 'LINKS1', 'LINKS2',
         'RECHTS0', 'RECHTS1', 'RECHTS2', 'VALT', 'DOOD', 'RAAK', 'SCHIET0', 'SCHIET1', 'SCHIET2', 'SCHIET3']

if __name__ == '__main__':
    import os, sys
    from PIL import Image
    PAL = [(0, 0, 0), (255, 255, 255), (129, 51, 56), (117, 206, 200), (142, 60, 151), (86, 172, 77), (46, 44, 155),
           (237, 241, 113), (142, 80, 41), (85, 56, 0), (196, 108, 113), (74, 74, 74), (123, 123, 123),
           (169, 255, 159), (112, 109, 235), (178, 178, 178)]
    sets = [(8, 15, 10, 0), (8, 12, 10, 0), (9, 15, 10, 0), (12, 15, 10, 0)]
    if len(sys.argv) > 1:
        sets = [tuple(int(v) for v in a.split(',')) for a in sys.argv[1:]]
    Z = 4
    FW = 26 * Z                                 # breedte per beeld (12 multicolor-pixels = 24 pixels + rand)
    W, H = len(NAMES) * FW, len(sets) * 2 * 22 * Z
    img = Image.new('RGB', (W, H), PAL[5])
    for si, (sq, en, mc1, mc2) in enumerate(sets):
        for gi, (frames, col) in enumerate(((SQUAD, sq), (ENEMY, en))):
            for fi, fr in enumerate(frames):
                ox, oy = fi * FW, (si * 2 + gi) * 22 * Z
                for r, row in enumerate(fr):
                    for c, ch in enumerate(row):
                        if ch == '.':
                            continue
                        rgb = PAL[{'u': col, 's': mc1, 'k': mc2}[ch]]
                        for zy in range(Z):
                            for zx in range(2 * Z):
                                img.putpixel((ox + c * 2 * Z + zx, oy + r * Z + zy), rgb)
    out = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'game', 'gfx', 'soldaten.png')
    img.save(out)
    # zoals in het spel: op een stuk kaart, 1 C64-pixel = 3 beeldpixels
    shot = os.environ.get('SHOT')
    if shot:
        bg = Image.open(shot).convert('RGB').crop((32, 60, 352, 200))
        for si, (sq, en, mc1, mc2) in enumerate(sets[:1]):
            for gi, (frames, col) in enumerate(((SQUAD, sq), (ENEMY, en))):
                for fi, fr in enumerate(frames[:14]):
                    ox, oy = 2 + fi * 22, 10 + gi * 60
                    for r, row in enumerate(fr):
                        for c, ch in enumerate(row):
                            if ch != '.':
                                rgb = PAL[{'u': col, 's': mc1, 'k': mc2}[ch]]
                                bg.putpixel((ox + 2 * c, oy + r), rgb)
                                bg.putpixel((ox + 2 * c + 1, oy + r), rgb)
        bg.resize((bg.width * 3, bg.height * 3), Image.NEAREST).save(out.replace('.png', '_spel.png'))
    print(out)
