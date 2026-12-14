#!/usr/bin/env python3
"""gfx.py — tekenset en sprites van FIRETEAM.

Het veld scrolt. Daarom heeft elk terreinteken dezelfde kleur in het kleur-RAM en zijn er voor al het terrein vier
kleuren:  0 = $d021 groen (gras)   1 = $d022 lichtgroen (licht)   2 = $d023 donkerbruin (schaduw, aarde)
          3 = kleur-RAM blauw (alleen water)
Bomen en struiken worden met licht en schaduw berekend (licht van linksboven), paden en water krijgen
automatisch randen (16 varianten per soort, naar welke buren ook pad of water zijn).

Uitvoer (game/gfx/):
  charset.bin   2048 bytes: 0-63 de eigen letters (font.py), 64-239 en 248-254 terrein en iconen, 240-247 kogels (het spel
                vult ze zelf), 255 leeg ($3fff moet 0 zijn: dat toont de VIC in lege rasterregels)
  sprites.bin   64 bytes per sprite
  gfxconst.inc  constanten;  gfxtab.inc: vlaggen per teken;  tiles.json: naam -> tekencode (voor maps.py)
  preview.png   alles uitvergroot
"""
import os, re, struct, zlib, math, random, json
import font

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, 'game', 'gfx')

PAL = [(0, 0, 0), (255, 255, 255), (129, 51, 56), (117, 206, 200), (142, 60, 151), (86, 172, 77), (46, 44, 155),
       (237, 241, 113), (142, 80, 41), (85, 56, 0), (196, 108, 113), (74, 74, 74), (123, 123, 123),
       (169, 255, 159), (112, 109, 235), (178, 178, 178)]                      # colodore
BG, MC1, MC2, CRAM = 5, 13, 9, 6
TCOL = [BG, MC1, MC2, CRAM]
FIRST, BULLET0, LAST = 64, 240, 254        # 240-247 kogels; daarna nog 248-254 (255: $3fff moet 0 zijn)

FLAG_WALK, FLAG_STOP, FLAG_TARGET = 1, 2, 4      # TARGET: een doelwit dat kapot kan (missie VERNIETIG)
BAYER = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]


def dith(v, x, y):
    """True met kans v (0..1), geordend (Bayer 4x4)"""
    return v * 16 > BAYER[y % 4][x % 4] + 0.5


class Canvas:
    """cw x ch tekens; pixels 0-3 (zie boven), 4 pixels breed per teken"""
    def __init__(self, cw, ch, fill=0):
        self.cw, self.ch, self.w, self.h = cw, ch, cw * 4, ch * 8
        self.p = [[fill] * self.w for _ in range(self.h)]

    def get(self, x, y):
        return self.p[y][x] if 0 <= x < self.w and 0 <= y < self.h else None

    def set(self, x, y, v):
        if 0 <= x < self.w and 0 <= y < self.h:
            self.p[y][x] = v

    def char(self, cx, cy):
        out = []
        for r in range(8):
            v = 0
            for c in range(4):
                v = (v << 2) | self.p[cy * 8 + r][cx * 4 + c]
            out.append(v)
        return out


TILES = {}          # naam -> (8 bytes, vlaggen)
ORDER = []


def add(name, data, walk, stop, target=False):
    assert name not in TILES, name
    TILES[name] = (tuple(data), (FLAG_WALK if walk else 0) | (FLAG_STOP if stop else 0) | (FLAG_TARGET if target else 0))
    ORDER.append(name)


def add_canvas(name, cv, walk, stop, walkmask=None, target=False):
    """alle tekens van een object; walkmask[cy][cx] = True: daar kun je lopen (bijvoorbeeld schaduw)"""
    for cy in range(cv.ch):
        for cx in range(cv.cw):
            w = walk if walkmask is None else walkmask[cy][cx]
            s = stop if walkmask is None else (stop and not walkmask[cy][cx])
            add(f'{name}_{cx}_{cy}', cv.char(cx, cy), w, s, target)


# ---------------------------------------------------------------- gras: doorlopende textuur in drie tinten
# Elke variant is willekeurige ruis met dezelfde dichtheid, zodat losse cellen overal tegen elkaar passen (geen
# zichtbaar raster). Een plukje is een lichte punt boven een donkere: licht van boven, schaduw eronder.
# Drie tinten voor vlekken op grotere schaal (maps.py): gewoon, donker (dik gras in de schaduw), licht (droog,
# in de zon). De eerste variant van elke tint staat als merkteken in de kaart; het spel kiest bij het uitpakken.
GRASS_LEVELS = {'GRAS': (0.012, 0.04), 'GRASD': (0.06, 0.022), 'GRASL': (0.008, 0.09)}   # (donker, licht) per pixel
GRASS_VARIANTS = 7


def texture(cv, seed, p_dark=0.055, p_light=0.05, mask=None):
    """grassprieten op de grondpixels (waarde 0) van een canvas; mask[y][x] False = niet aankomen"""
    r = random.Random(seed)
    for y in range(cv.h):
        for x in range(cv.w):
            if cv.p[y][x] != 0 or (mask is not None and not mask[y][x]):
                continue
            v = r.random()
            if v < p_light * 0.3:                                # plukje: licht met schaduw eronder
                cv.p[y][x] = 1
                if y + 1 < cv.h and cv.p[y + 1][x] == 0 and (mask is None or mask[y + 1][x]):
                    cv.p[y + 1][x] = 2
            elif v < p_light:
                cv.p[y][x] = 1
            elif v < p_light + p_dark:
                cv.p[y][x] = 2


for i in range(GRASS_VARIANTS):                                  # eerst de drie merktekens: opeenvolgende codes
    for lvl, (pd, pl) in GRASS_LEVELS.items():
        cv = Canvas(1, 1)
        texture(cv, sum(map(ord, lvl)) * 31 + i, pd, pl)
        add(f'{lvl}{i}', cv.char(0, 0), True, False)
# losse dingen in het gewone gras: een steentje en een klaverpol
for name, rows in {'GRAS_STEEN': ['....', '....', '....', '.ll.', 'llgo', '.oo.', '....', '....'],
                   'GRAS_POL': ['....', '.l..', 'lgl.', 'glgl', 'ogo.', '.o..', '....', '....']}.items():
    cv = Canvas(1, 1)
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            cv.p[y][x] = {'.': 0, 'g': 0, 'l': 1, 'o': 2, 'd': 3}[ch]
    texture(cv, 900 + len(name), 0.04, 0.03, [[rows[y][x] == '.' for x in range(4)] for y in range(8)])
    add(name, cv.char(0, 0), True, False)

HOOG = {}                                                        # hoog gras: dichte rechte halmen
for i in range(2):                                               # top licht, voet donker, per kolom verschoven
    r = random.Random(77 + i)
    cv = Canvas(1, 1)
    offs = [(0, 5, 2, 7), (3, 6, 1, 4)][i]
    for x in range(4):
        for y in range(8):
            ph = (y + offs[x]) % 5
            cv.p[y][x] = (1, 1, 0, 0, 2)[ph]
    HOOG[f'HOOGGRAS{i}'] = cv
    add(f'HOOGGRAS{i}', cv.char(0, 0), True, False)


# ---------------------------------------------------------------- pad en water: 16 randvarianten
def edge_tile(base_fn, edge_fn, mask, seed):
    """mask-bits: 1 noord, 2 oost, 4 zuid, 8 west = die buur is van dezelfde soort"""
    r = random.Random(seed)
    cv = Canvas(1, 1)
    for y in range(8):
        for x in range(4):
            cv.p[y][x] = base_fn(x, y, r)
    R = 4.0                                                      # buitenhoeken rond, straal 4 pixels
    grass = [[False] * 4 for _ in range(8)]
    for y in range(8):
        for x in range(4):
            d = 9.0
            n, sth, w, e = y, 7 - y, x * 2, (3 - x) * 2
            if not mask & 1: d = min(d, n)
            if not mask & 4: d = min(d, sth)
            if not mask & 8: d = min(d, w)
            if not mask & 2: d = min(d, e)
            for open1, open2, a, b in ((not mask & 1, not mask & 8, n, w), (not mask & 1, not mask & 2, n, e),
                                       (not mask & 4, not mask & 8, sth, w), (not mask & 4, not mask & 2, sth, e)):
                if open1 and open2 and a < R and b < R:
                    d = min(d, R - math.hypot(R - a, R - b))
            v = edge_fn(d, x, y, r)
            if v is not None:
                cv.p[y][x] = v
            grass[y][x] = d < 0.0
    texture(cv, seed + 5000, mask=grass)                         # het gras langs de rand: dezelfde sprieten
    return cv.char(0, 0)


def path_base(x, y, r):                                          # aarde: egaal donker, een enkel steentje
    v = r.random()                                               # (weinig: dezelfde tegel komt vaak terug)
    if v < 0.03: return 1
    if v < 0.06: return 0
    return 2


def path_edge(d, x, y, r):
    if d < 0.0:
        return 0
    if d < 0.9:                                                  # gras groeit een beetje over de rand
        return 0 if r.random() < 0.6 else 2
    return None


def glints(seed, phase):
    """een of twee lichtjes per teken, op willekeurige plekken (geen raster); in het tweede beeld schuiven ze op"""
    r = random.Random(seed * 7 + 1)
    out = set()
    for _ in range(r.choice((1, 1, 2))):
        x, y = r.randrange(0, 3), r.randrange(0, 8)
        out |= {(x, y), (x + 1, y)} if phase == 0 else {(x + 1, y)}
    return out


def water_base_fn(seed, phase):
    g = glints(seed, phase)
    return lambda x, y, r: 1 if (x, y) in g else 3


def water_edge(d, x, y, r):
    if d < 0.0:
        return 0
    if d < 0.9:                                                  # oever: modder met hier en daar riet
        v = r.random()
        return 2 if v < 0.7 else (1 if v < 0.85 else 0)
    if d < 1.9:                                                  # ondiep: troebel, de oever spiegelt
        return 2 if dith(0.45, x, y) else 3
    return None


for m in range(16):
    add(f'PAD{m}', edge_tile(path_base, path_edge, m, 100 + m), True, False)
WATER_NAMES = [(f'WATER{m}', m, 200 + m) for m in range(16)] + \
              [(f'WATER15{c}', 15, 260 + i) for i, c in enumerate('BCD')]   # open water: vier varianten
WATER_ANIM = []                                                  # tweede beeld voor de golfjes
for name, m, seed in WATER_NAMES:
    add(name, edge_tile(water_base_fn(seed, 0), water_edge, m, seed), False, False)
    WATER_ANIM.append(edge_tile(water_base_fn(seed, 1), water_edge, m, seed))


def drawn(cw, ch, rows, tex=True, seed=None):
    """canvas uit een tekening: . grond (krijgt grassprieten)  g groen (deel van het ding)  l lichtgroen
    o donkerbruin  d blauw (kleur-RAM)"""
    cv = Canvas(cw, ch)
    assert len(rows) == cv.h and all(len(r) == cv.w for r in rows), (len(rows), [len(r) for r in rows])
    for y, row in enumerate(rows):
        for x, c in enumerate(row):
            cv.p[y][x] = {'.': 0, 'g': 0, 'l': 1, 'o': 2, 'd': 3}[c]
    if tex:
        texture(cv, sum(map(ord, ''.join(rows))) & 0xffff if seed is None else seed,
                mask=[[c == '.' for c in row] for row in rows])
    return cv


# ---------------------------------------------------------------- brug (over water, van onder naar boven)
BRUG = {'BRUG_L': ['llol', 'lloo', 'looo', 'looo', 'lolo', 'looo', 'looo', 'looo'],   # leuning met paal, planken
        'BRUG_M': ['ollo', 'oooo', 'oooo', 'oooo', 'lolo', 'oooo', 'oooo', 'oooo'],   # plank: licht randje
        'BRUG_R': ['olll', 'ollo', 'oolo', 'oolo', 'lolo', 'oolo', 'oolo', 'oolo']}
for name, rows in BRUG.items():
    add(name, drawn(1, 1, rows, tex=False).char(0, 0), True, False)


# ---------------------------------------------------------------- bomen, struiken (licht van linksboven)
def shade3(light, x, y):
    if light > 0.62: return 1
    if light > 0.38: return 1 if dith(0.5, x, y) else 0
    if light > 0.16: return 1 if dith(0.25, x, y) else 0
    if light > -0.12: return 0
    if light > -0.36: return 2 if dith(0.5, x, y) else 0
    return 2


def lobe_tree(cw, ch, lobes, trunk, shadow, seed, bright=0.0):
    """Een kruin van overlappende bladtrossen. lobes: (cx, cy, r): midden in multicolor-pixels / rijen, straal in
    echte pixels (dus rx = r / 2). Achterste trossen (hoger) eerst; elke tros heeft licht linksboven en een donkere
    rand rechtsonder, zo zie je de trossen los van elkaar. trunk: (x, y0, y1), shadow: (cx, cy, rx, ry) of None."""
    r = random.Random(seed)
    cv = Canvas(cw, ch)
    obj = set()
    if shadow:
        scx, scy, srx, sry = shadow
        for y in range(cv.h):
            for x in range(cv.w):
                if ((x + 0.5 - scx) / srx) ** 2 + ((y + 0.5 - scy) / sry) ** 2 <= 1 and dith(0.5, x, y):
                    cv.p[y][x] = 2
    if trunk:
        tx, ty0, ty1 = trunk
        for y in range(ty0, ty1):
            cv.set(tx - 1, y, 2)
            cv.set(tx, y, 2)
            obj.add((tx - 1, y)); obj.add((tx, y))
        cv.set(tx - 2, ty1 - 1, 2)
        cv.set(tx + 1, ty1 - 1, 2)
    lobes = sorted(lobes, key=lambda l: l[1])
    owner = [[-1] * cv.w for _ in range(cv.h)]
    for i, (cx, cy, rad) in enumerate(lobes):
        for y in range(cv.h):
            for x in range(cv.w):
                if ((x + 0.5 - cx) / (rad / 2)) ** 2 + ((y + 0.5 - cy) / rad) ** 2 <= 1:
                    owner[y][x] = i
    noise = {}
    for y in range(cv.h):
        for x in range(cv.w):
            i = owner[y][x]
            if i < 0:
                continue
            cx, cy, rad = lobes[i]
            nx, ny = (x + 0.5 - cx) / (rad / 2), (y + 0.5 - cy) / rad
            nz = math.sqrt(max(0.0, 1 - nx * nx - ny * ny))
            key = (x, y // 2)
            if key not in noise:
                noise[key] = r.random() - 0.5
            light = -0.6 * nx - 0.75 * ny + 0.3 * nz - 0.22 + bright + noise[key] * 0.6
            v = shade3(light, x, y)
            obj.add((x, y))
            below = owner[y + 1][x] if y + 1 < cv.h else -1
            right = owner[y][x + 1] if x + 1 < cv.w else -1
            if below < i and below != i and ny > -0.2:
                v = 2
            elif right < i and right != i and nx > 0.1:
                v = 2
            cv.p[y][x] = v
    texture(cv, seed + 7, mask=[[(x, y) not in obj for x in range(cv.w)] for y in range(cv.h)])
    return cv


big = lobe_tree(3, 4, [(6, 12, 12), (3.4, 9, 8), (8.6, 8.5, 8), (6, 5, 8), (3.2, 15, 7), (8.8, 15, 7), (6, 17.5, 7)],
                (6, 19, 29), (7.6, 27.6, 4.8, 3.0), 11)
add_canvas('BOOM', big, False, True, walkmask=[[False] * 3, [False] * 3, [False] * 3, [True, False, True]])
wide = lobe_tree(3, 3, [(6, 9.5, 10), (3, 8.5, 7), (9, 8.5, 7), (4.5, 5, 7), (7.5, 5, 7), (2.6, 12.5, 6),
                        (9.4, 12.5, 6), (6, 14.5, 7)], (6, 17, 21), (7.8, 20.6, 5.0, 2.2), 17)
add_canvas('BOOM2', wide, False, True, walkmask=[[False] * 3, [False] * 3, [True, False, True]])


def pine(seed):
    """den: lagen naaldtakken, licht links, donker rechts en onder elke laag; rafelige punten"""
    r = random.Random(seed)
    cv = Canvas(2, 3)
    obj = [[False] * cv.w for _ in range(cv.h)]
    for y in range(20, 23):                                      # slagschaduw rechtsonder
        for x in range(3, 8):
            if ((x - 5.4) / 2.6) ** 2 + ((y - 21.4) / 1.5) ** 2 <= 1 and dith(0.55, x, y):
                cv.p[y][x] = 2
    for y in range(18, 22):                                      # stam
        cv.p[y][3] = 2
        cv.p[y][4] = 2
        obj[y][3] = obj[y][4] = True
    for yt, yb, hw in ((0, 5, 1.4), (3, 9, 2.3), (6, 13, 3.1), (10, 18, 3.9)):
        for y in range(yt, yb + 1):
            t = (y - yt + 1) / (yb - yt + 1)
            w = hw * t
            for x in range(8):
                dx = x + 0.5 - 4
                jag = 0.6 if (y == yb and r.random() < 0.5) else 0
                if abs(dx) <= w + 0.01 - jag:
                    rel = dx / max(w, 0.5)
                    light = -0.8 * rel - 0.6 * t + 0.35 + (r.random() - 0.5) * 0.5
                    v = shade3(light, x, y)
                    if y == yb or (y == yb - 1 and dith(0.5, x, y)):
                        v = 2
                    cv.p[y][x] = v
                    obj[y][x] = True
    texture(cv, seed + 7, mask=[[not obj[y][x] for x in range(cv.w)] for y in range(cv.h)])
    return cv


add_canvas('DEN', pine(3), False, True)
small = lobe_tree(2, 3, [(4, 8, 8), (2.5, 6.5, 5.5), (5.5, 6, 5.5), (4, 3.5, 5), (2.7, 11, 5), (5.3, 11, 5)],
                  (4, 13, 22), (5.2, 20.6, 3.0, 2.2), 23)
add_canvas('BOOMPJE', small, False, True, walkmask=[[False] * 2, [False] * 2, [True, True]])
palm = drawn(2, 3, ['..l...l.',                                  # palm: waaier van bladeren, gebogen stam
                    '.llg.llg',
                    'lgllgllo',
                    'llogllgo',
                    'lgoloogo',
                    'l.gooool',
                    'g.loogol',
                    'o.ogoo.o',
                    '..o.og.o',
                    '....og..',
                    '...og...',
                    '...oo...',
                    '...og...',
                    '....oo..',
                    '....og..',
                    '....oo..',
                    '....og..',
                    '....oo..',
                    '....ooo.',
                    '....oo.o',
                    '.....o.o',
                    '......o.',
                    '........',
                    '........'])
add_canvas('PALM', palm, False, True, walkmask=[[False, False], [False, False], [True, False]])
PALM_PREVIEW = palm
bush = drawn(2, 1, ['...lll..',                             # struik: rond, licht linksboven, schaduw rechts
                    '.llglglo',
                    'llglgggo',
                    'lglggogo',
                    'gggoggoo',
                    '.oggoooo',
                    '..ooooo.',
                    '....o.o.'])
add_canvas('STRUIK', bush, False, False)

# ---------------------------------------------------------------- rotsen: verweerde, bemoste keien
add_canvas('ROTS', drawn(2, 2, ['........',                    # kei: licht op de bovenkant, verder donker
                                '...ll...',
                                '..llllo.',
                                '.lllgloo',
                                '.llgoooo',
                                'llgoolgo',
                                'lgoooloo',
                                'goooooo.',
                                'ooooogoo',
                                'oooooooo',
                                '.ooooooo',
                                '..ooo.o.',
                                '...o.o.o',
                                '........',
                                '........',
                                '........']), False, True)
add_canvas('STEEN', drawn(1, 1, ['....', '....', '.ll.', 'lloo', 'looo', '.oo.', '..o.', '....']), False, True)


# ---------------------------------------------------------------- hut (4 x 3), zandzakken, hek, krat
add_canvas('HUT', drawn(4, 3, ['................',               # dak van riet: licht van boven, nok, dakrand
                               '....llllllll....',
                               '...llglllglllo..',
                               '..llglglgllglgo.',
                               '.lllglllglllglgo',
                               '.llglgllglglgogo',
                               'lllglllglllglgoo',
                               'llglglglglglgogo',
                               'lglglglglglgogoo',
                               'glglglglglgogooo',
                               'ogogogogogogoooo',
                               'oooooooooooooooo',               # schaduw van de dakrand op de muur
                               'glgoooooooogglgo',
                               'glgogoooogogglgo',               # muur van bamboe (groen-licht), deur en ramen donker
                               'glgogoooogogglgo',
                               'glgglgooooglglgo',
                               'glgglgooooglglgo',
                               'glgglgooooglglgo',
                               'glgglgooooglglgo',
                               'oooooooooooooooo',
                               '.ooooooooooooooo',               # slagschaduw rechtsonder
                               '...o.o.o.o.o.o.o',
                               '................',
                               '................']), False, True)

ZAK = {'ZAK_L': ['.ll.', 'lllg', 'gggo', 'oooo', '.lll', 'lggo', 'ggoo', 'oooo'],    # zakken in verband, in de zon
       'ZAK_M': ['.ll.', 'lllg', 'gggo', 'oooo', 'llll', 'lggo', 'ggoo', 'oooo'],
       'ZAK_R': ['.ll.', 'lllg', 'gggo', 'oooo', 'lll.', 'ggo.', 'goo.', 'ooo.']}
for name, rows in ZAK.items():
    add(name, drawn(1, 1, rows).char(0, 0), False, True)
add('HEK', drawn(1, 1, ['....', 'l...', 'o...', 'llll', 'o...', 'llll', 'o...', 'oo..']).char(0, 0), False, False)
add('HEKV', drawn(1, 1, ['.l..', '.l..', '.lo.', '.l..', 'llo.', 'ooo.', '.l..', '.lo.']).char(0, 0), False, False)
add('KRAT', drawn(1, 1, ['llll', 'lglo', 'lllo', 'oooo', 'gogo', 'gogo', 'oooo', '.o.o']).char(0, 0), False, True)


# ---------------------------------------------------------------- dingen voor de missies 4-8
# vlaggen (2 x 1 boven een voet; rechts naast de voet gewoon gras), kooi met gevangenen en de open kooi (de onderste
# rij wordt vervangen), vliegtuig en brandstoftank (doelwitten), schroot (wat ervan overblijft), kraters en verbrande
# stronken (de heuvel), boortoren (de oliebron)

def _toren():
    W, H = 12, 24
    g = [['.'] * W for _ in range(H)]
    def put(x, y, c):
        if 0 <= x < W and 0 <= y < H: g[y][x] = c
    top, base = 1, 17
    def lx(y): return round(5 - (y - top) * 4 / (base - top))
    def rx(y): return round(6 + (y - top) * 4 / (base - top))
    for y in range(top, base + 1):
        put(lx(y), y, 'l'); put(rx(y), y, 'o')
    for y in (top, 5, 9, 13, base):                        # dwarsbalken
        for x in range(lx(y), rx(y) + 1): put(x, y, 'o')
        put(lx(y), y, 'l')
    seg = [(top, 5), (5, 9), (9, 13), (13, base)]
    for a, b in seg:                                       # kruisverbanden
        for y in range(a + 1, b):
            t = (y - a) / (b - a)
            put(round(lx(y) + (rx(y) - lx(y)) * t), y, 'o')
            put(round(rx(y) - (rx(y) - lx(y)) * t), y, 'l')
    put(5, 0, 'o'); put(6, 0, 'o')                          # kroonblok
    for x in range(0, 12): put(x, 18, 'o')                  # vloer
    for x in range(1, 11): put(x, 19, 'l')
    for x in range(0, 12): put(x, 20, 'o')
    for x in range(2, 12, 2): put(x, 21, 'o')              # schaduw
    for x in range(8, 12): put(x, 19, 'o')
    put(0, 22, 'd'); put(1, 22, 'd'); put(2, 21, 'd'); put(1, 21, 'd')   # olieplas
    return [''.join(r) for r in g]
BOORTOREN = _toren()
# nieuwe objecten voor de missies: . grond  g achtergrondkleur (deel van het ding)  l licht  o donker  d blauw
KUNST = {
 'VLAGV': ['.ol.....', '.lodddd.', '.lodlddd', '.loddddd', '.lodldd.', '.lodddd.', '.lo.....', '.lo.....'],
 'VLAGE': ['.ol.....', '.lollll.', '.lolllll', '.looooo.', '.lollll.', '.lolllo.', '.lo.....', '.lo.....'],
 'MAST':  ['.ol.', '.lo.', '.lo.', '.lo.', '.lo.', '.lo.', '.lo.', '.lo.'],
 'MASTVOET': ['.lo.', '.lo.', '.lo.', '.lo.', '.lo.', 'oloo', '.ooo', '..o.'],
 'KOOI': ['............',
          '.oooooooooo.',
          'ollllllllllo',
          'lglglglglgoo',
          'oooooooooooo',
          'olololololoo',
          'olololololoo',
          'olololololoo',
          'olddlolddloo',     # onderste rij: twee gevangenen (blauw) achter de tralies
          'oddddoddddoo',
          'olddlolddloo',
          'olddlolddloo',
          'olololololoo',
          'oooooooooooo',
          '.ooooooooooo',
          '..o.o.o.o.o.'],
 'KOOIOPEN': ['ololllllolo' + 'o',   # deur open, leeg
              'ollllllllloo',
              'ollllllllloo',
              'ololllllolo' + 'o',
              'oooooooooooo',
              '.oooo....ooo',
              '..o.o.o.o.o.',
              '............'],
 'VLIEGTUIG': ['.......lo.......',
               '......lldo......',
               '......lddo......',
               '......lllo......',
               '......lllo......',
               '..llllllllllllo.',
               '.lllllllllllllo.',
               'llldlllllllldllo',
               'lllllllllllllloo',
               'oooooolllooooooo',
               '.oooooolllo.oooo',
               '......lllo..oo..',
               '......lllo......',
               '......lllo......',
               '......lllo......',
               '......lllo......',
               '.....llllloo....',
               '...llllllllloo..',
               '...ooolllloooo..',
               '....oooolloooo..',
               '.......oooo.....',
               '........oo......',
               '................',
               '................'],
 'TANK': ['..llll..',
          '.llllllo',
          'lllllloo',
          '.llllooo',
          'llddddoo',
          'llllllo' + 'o',
          'llllllo' + 'o',
          'llllllo' + 'o',
          'llddddoo',
          'llllllo' + 'o',
          'llllllo' + 'o',
          'llllloo' + 'o',
          '.oooooooo'[:8],
          '..oooooo',
          '...o.o.o',
          '........'],
 'SCHROOT': ['.o..o..oo.o.....',
             'ooloo.oolo..o...',
             '.oolooooolo.oo..',
             '..oooolooooolo..',
             '.ooolooooloooo..',
             'oolooooooooolo.o',
             '.ooooloooolooo..',
             '..o.oooloooo.o..'],
 'KRATER': ['....', '.oo.', 'oool', 'o..l', 'o..l', '.lll', '....', '....'],
 'KRATER2': ['....', '..o.', '.ooo', 'oo.l', '.oll', '..l.', '....', '....'],
 'STOMP': ['....', '.lo.', '.lo.', 'llo.', '.lo.', 'oloo', '.ooo', '....'],
 'BOORTOREN': BOORTOREN,

}

add('MAST', drawn(1, 1, KUNST['MAST']).char(0, 0), False, False)
add('MASTVOET', drawn(1, 1, KUNST['MASTVOET']).char(0, 0), False, False)
add_canvas('KOOI', drawn(3, 2, KUNST['KOOI']), False, True)
add_canvas('KOOIOPEN', drawn(3, 1, KUNST['KOOIOPEN']), False, True)
add_canvas('VLIEGTUIG', drawn(4, 3, KUNST['VLIEGTUIG']), False, True, target=True)
add_canvas('TANK', drawn(2, 2, KUNST['TANK']), False, True, target=True)
add('KRATER', drawn(1, 1, KUNST['KRATER']).char(0, 0), True, False)
add('KRATER2', drawn(1, 1, KUNST['KRATER2']).char(0, 0), True, False)
add('STOMP', drawn(1, 1, KUNST['STOMP']).char(0, 0), False, True)
add_canvas('BOORTOREN', drawn(3, 3, KUNST['BOORTOREN']), False, True)



# ---------------------------------------------------------------- meer detail, missies 9-10, animaties
# Tekenraster in code: Grid(w, h) met put/line/rect/ellipse, .rows() geeft de regels voor drawn().
class Grid:
    def __init__(self, w, h, fill='.'):
        self.w, self.h = w, h
        self.g = [[fill] * w for _ in range(h)]

    def put(self, x, y, c):
        x, y = int(round(x)), int(round(y))
        if 0 <= x < self.w and 0 <= y < self.h:
            self.g[y][x] = c

    def get(self, x, y):
        return self.g[y][x] if 0 <= x < self.w and 0 <= y < self.h else None

    def line(self, x0, y0, x1, y1, c):
        n = int(max(abs(x1 - x0), abs(y1 - y0))) + 1
        for i in range(n + 1):
            t = i / n
            self.put(x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, c)

    def rect(self, x0, y0, x1, y1, c):
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                self.put(x, y, c)

    def rows(self):
        return [''.join(r) for r in self.g]


def frames_of(name, cw, ch, frames, walk, stop, walkmask=None, target=False, shift=3, tex=False):
    """een ding met meerdere beelden: het eerste wordt het teken, de andere gaan naar ANIMS (alleen tekens die
    echt veranderen worden geanimeerd)"""
    cvs = [drawn(cw, ch, f, tex=tex, seed=sum(map(ord, name)) * 7) for f in frames]
    add_canvas(name, cvs[0], walk, stop, walkmask=walkmask, target=target)
    for cy in range(ch):
        for cx in range(cw):
            seq = [tuple(cv.char(cx, cy)) for cv in cvs]
            if len(set(seq)) > 1:
                ANIMS_PENDING[f'{name}_{cx}_{cy}'] = (seq[1:], shift)


ANIMS_PENDING = {}

# -- wachttoren (2 x 3): hut op palen met kruisverbanden
TOREN = ['..llll..',
         '.llllllo',
         'llllllll',
         'lllllloo',
         'oooooooo',
         'lggoogoo',
         'lgoooogo',
         'oooooooo',
         'lo....lo',
         'lol..olo',
         'lo.oo.lo',
         'lo.oo.lo',
         'lol..olo',
         'lo....lo',
         'lol..olo',
         'lo.oo.lo',
         'lo.oo.lo',
         'lol..olo',
         'lo....lo',
         'lo....lo',
         'oo....oo',
         '.o.o.o.o',
         '........',
         '........']
add_canvas('TOREN', drawn(2, 3, TOREN), False, True,
           walkmask=[[False, False], [False, False], [False, False]])


# -- tent (3 x 2): licht linkerdoek, donkere naad, ingang
def _tent():
    g = Grid(12, 16)
    for y in range(1, 13):
        hw = (y - 0.5) * 0.52
        for x in range(12):
            d = x - 5.5
            if abs(d) <= hw:
                g.put(x, y, 'l' if d < 0 else 'g')
        g.put(5.5 + hw, y, 'o')
    g.line(5.5, 1, 5.5, 12, 'o')                                  # nok
    for y in range(7, 13):                                       # ingang
        hw = (y - 6) * 0.45
        for x in range(12):
            if abs(x - 5.5) <= hw:
                g.put(x, y, 'o')
    for x in range(1, 12):
        g.put(x, 13, 'o' if x > 5 else g.get(x, 13))
    for x in range(3, 12, 2):
        g.put(x, 14, 'o')
    g.put(0, 12, 'o'); g.put(11, 12, 'o')                         # haringen
    return g.rows()
add_canvas('TENT', drawn(3, 2, _tent()), False, True)

# -- kampvuur (1 x 1, 4 beelden): vlammen in de vierde kleur, houtblokken
VUUR = [['....', '..d.', '.dd.', '.ddd', 'dddd', '.dd.', 'oloo', 'o..o'],
        ['.d..', '..d.', '.ddd', 'ddd.', 'dddd', '.dd.', 'oloo', 'o..o'],
        ['...d', '.d..', '.dd.', 'ddd.', '.ddd', 'ddd.', 'oloo', 'o..o'],
        ['....', '.d.d', 'ddd.', '.dd.', 'dddd', '.dd.', 'oloo', 'o..o']]
frames_of('VUUR', 1, 1, VUUR, False, False, shift=2)

# -- vaten (1 x 1): twee olievaten met banden in de vierde kleur
add('VATEN', drawn(1, 1, ['.ll.', 'lgdo', 'lgdo', 'oooo', '.ll.', 'lgdo', 'lgdo', '.oo.']).char(0, 0), False, True)

# -- riet (1 x 1) aan de waterkant
add('RIET', drawn(1, 1, ['.l..', 'l.l.', 'l.lo', 'lolo', 'lolo', 'olol', 'oooo', '....']).char(0, 0), True, False)


# -- roeiboot (3 x 1) op open water
def _boot():
    g = Grid(12, 8, 'd')
    for y in range(1, 7):
        hw = 5.6 * math.sqrt(max(0, 1 - ((y - 3.5) / 3.1) ** 2))
        for x in range(12):
            if abs(x - 5.5) <= hw:
                g.put(x, y, 'o')
    for y in range(2, 6):
        hw = 4.4 * math.sqrt(max(0, 1 - ((y - 3.5) / 2.2) ** 2))
        for x in range(12):
            if abs(x - 5.5) <= hw - 0.5:
                g.put(x, y, 'l')
    for x in (4, 7):                                             # banken
        for y in range(2, 6):
            g.put(x, y, 'o')
    g.line(1, 3, 3, 3, 'l')                                      # riemen
    g.line(8, 4, 10, 4, 'l')
    return g.rows()
add_canvas('BOOT', drawn(3, 1, _boot(), tex=False), False, False)

# -- de landingsbaan: asfalt, middenstreep, randen met lampjes (knipperen), drempel
BAAN = ['oooo', 'oooo', 'oogo', 'oooo', 'oooo', 'oooo', 'gooo', 'oooo']
add('BAAN', drawn(1, 1, BAAN, tex=False).char(0, 0), True, False)
add('BAAN_STREEP', drawn(1, 1, ['oooo', 'oooo', 'oooo', 'llll', 'llll', 'oooo', 'oooo', 'oooo'], tex=False).char(0, 0),
    True, False)
add('BAAN_KOP', drawn(1, 1, ['lolo', 'lolo', 'lolo', 'lolo', 'lolo', 'lolo', 'lolo', 'oooo'], tex=False).char(0, 0),
    True, False)
frames_of('BAANN', 1, 1, [['oooo', 'odoo', 'oooo', 'llll', 'oooo', 'oooo', 'oooo', 'oooo'],
                          ['oooo', 'oooo', 'oooo', 'llll', 'oooo', 'oooo', 'oooo', 'oooo']], True, False, shift=4)
frames_of('BAANZ', 1, 1, [['oooo', 'oooo', 'oooo', 'oooo', 'llll', 'oooo', 'oodo', 'oooo'],
                          ['oooo', 'oooo', 'oooo', 'oooo', 'llll', 'oooo', 'oooo', 'oooo']], True, False, shift=4)


# -- hangaar (4 x 3): halfrond golfplaten dak met ribben, grote donkere deur, schaduw
def _hangar():
    g = Grid(16, 24)
    for y in range(1, 15):
        for x in range(0, 16):
            t = x / 15.0
            hgt = math.sin(math.pi * t)                           # dwarsdoorsnede van het dak
            if y >= 1:
                c = 'l' if hgt > 0.75 and x < 9 else ('g' if hgt > 0.35 else 'o')
                if x == 15: c = 'o'
                g.put(x, y, c)
        if y % 3 == 0:
            g.line(1, y, 14, y, 'o')                              # ribben
    g.line(0, 0, 15, 0, '.')
    for x in range(1, 15):
        g.put(x, 1, 'l' if x < 12 else 'g')
    g.rect(0, 15, 15, 15, 'o')
    for y in range(16, 22):                                      # voorgevel
        for x in range(16):
            g.put(x, y, 'l' if x in (0, 1) else ('o' if 2 <= x <= 13 else 'g'))
    for y in range(16, 22):
        g.put(7, y, 'g')                                         # naad tussen de deuren
    g.put(15, 16, 'o'); g.put(15, 21, 'o')
    g.rect(0, 22, 15, 22, 'o')
    for x in range(1, 16, 2):
        g.put(x, 23, 'o')
    return g.rows()
add_canvas('HANGAAR', drawn(4, 3, _hangar()), False, True)

# -- windzak (1 x 1, 4 beelden)
_paal = ['o...', 'o...', 'o...', 'oo..', '.o..']
frames_of('WINDZAK', 1, 1, [['oddl', 'odld', 'o..d'] + _paal, ['oddl', 'oldd', 'o...'] + _paal,
                            ['oddd', 'olld', 'o...'] + _paal, ['odd.', 'oldl', 'o..d'] + _paal], False, False, shift=3)

# -- loopgraaf (horizontaal, met begin en eind), prikkeldraad
add('GRAAF', drawn(1, 1, ['....', 'llll', 'oooo', 'oooo', 'oolo', 'oooo', 'gggg', '....']).char(0, 0), True, False)
add('GRAAF_L', drawn(1, 1, ['....', '.lll', 'looo', 'looo', 'lolo', '.ooo', '.ggg', '....']).char(0, 0), True, False)
add('GRAAF_R', drawn(1, 1, ['....', 'll..', 'ooo.', 'oooo', 'oloo', 'ooo.', 'gg..', '....']).char(0, 0), True, False)
add('DRAAD', drawn(1, 1, ['....', '.l.l', 'l.lo', 'olo.', '.olo', 'o.o.', '....', '....']).char(0, 0), False, False)


# -- bunker (3 x 2): betonnen koepel, schietgleuf, schaduw
def _bunker():
    g = Grid(12, 16)
    for y in range(16):
        for x in range(12):
            dx, dy = (x - 5.5) / 5.8, (y - 6.5) / 6.0
            r = dx * dx + dy * dy
            if r <= 1:
                light = -dx * 0.6 - dy * 0.8
                g.put(x, y, 'l' if light > 0.25 else ('g' if light > -0.35 else 'o'))
    g.line(2, 9, 9, 9, 'o')                                       # schietgleuf
    g.line(3, 10, 8, 10, 'o')
    for x in range(3, 12):
        g.put(x, 13, 'o')
    for x in range(4, 12, 2):
        g.put(x, 14, 'o')
    return g.rows()
add_canvas('BUNKER', drawn(3, 2, _bunker()), False, True)


# -- grote krater (2 x 2): rand licht linksboven, binnenkant omgekeerd
def _krater():
    g = Grid(8, 16)
    for y in range(16):
        for x in range(8):
            dx, dy = (x - 3.5) / 3.9, (y - 7.5) / 7.2
            r = math.hypot(dx, dy)
            if r <= 1:
                if r > 0.72:
                    g.put(x, y, 'l' if (dx + dy) < 0 else 'o')
                else:
                    g.put(x, y, 'o' if (dx + dy) < 0.2 else ('g' if (dx + dy) < 0.7 else 'l'))
    return g.rows()
add_canvas('KRATERG', drawn(2, 2, _krater()), True, False)

# -- dode, verbrande boom (2 x 3)
DOODBOOM = ['..o.....',
            '..o...o.',
            'o.o..o..',
            '.oo.o...',
            '..olo..o',
            '..lo..o.',
            'o.lo.o..',
            '.olooo..',
            '..lo....',
            '..lo....',
            '..lo....',
            '..lo....',
            '..lo....',
            '..lo....',
            '..loo...',
            '.lloo...',
            'oloooo..',
            '..oooo.o',
            '........',
            '........',
            '........',
            '........',
            '........',
            '........']
add_canvas('DOODBOOM', drawn(2, 3, DOODBOOM), False, True,
           walkmask=[[True, True], [False, True], [True, True]])
# -- helm op een geweer (1 x 1)
add('HELMKRUIS', drawn(1, 1, ['.ll.', 'llgo', 'oooo', '.lo.', '.lo.', '.lo.', 'olo.', '.oo.']).char(0, 0), False, False)


# -- jaknikker (3 x 2, 4 beelden): bok, balk die op en neer gaat, paardenhoofd, contragewicht
def _jak(a):
    g = Grid(12, 16)
    g.rect(0, 13, 11, 13, 'o')                                    # fundament
    g.rect(1, 12, 10, 12, 'l')
    for x in range(1, 12, 2):
        g.put(x, 14, 'o')
    px, py = 6.5, 3.5                                             # draaipunt op de bok
    g.line(4, 11, px, py, 'l'); g.line(9, 11, px, py, 'o')       # bok
    g.line(5, 8, 8, 8, 'o')
    ang = a
    dx, dy = math.cos(ang), math.sin(ang)
    hx, hy = px - 5.5 * dx, py - 5.5 * dy                         # paardenhoofd links
    cx, cy = px + 4.0 * dx, py + 4.0 * dy                         # contragewicht rechts
    g.line(hx, hy, cx, cy, 'o')
    g.line(hx, hy - 1, px, py - 1, 'l')
    for ex in (-0.5, 0.5):
        g.line(hx - 0.5, hy - 1.5 + ex * 2, hx - 0.5, hy + 1.5 + ex * 2, 'l')
    g.rect(int(round(cx)) - 1, int(round(cy)), int(round(cx)) + 1, int(round(cy)) + 2, 'o')
    g.line(hx - 0.5, hy + 2, 0.5, 11, 'g')                        # stang naar de put
    g.put(0, 11, 'o'); g.put(1, 11, 'o')
    return g.rows()
frames_of('JAKNIKKER', 3, 2, [_jak(a) for a in (-0.32, 0.0, 0.32, 0.0)], False, True, shift=3)

# -- fakkel (1 x 2): pijp met een vlam erboven (4 beelden), wit vuur en donkere rook
_pijp = ['.lo.', '.lo.', '.lo.', '.lo.', '.lo.', 'llo.', 'oooo', '.o.o']
frames_of('FAKKEL', 1, 2, [['o...', '.oo.', '.l..', 'll..', '.ll.', 'lll.', '.l..', '.lo.'] + _pijp,
                           ['.o..', 'o...', '..l.', '.ll.', 'lll.', '.ll.', '.l..', '.lo.'] + _pijp,
                           ['..o.', '.o..', '.l..', '.ll.', 'll..', 'lll.', '.l..', '.lo.'] + _pijp,
                           ['....', '..oo', '.o..', '.l..', '.ll.', 'lll.', '.l..', '.lo.'] + _pijp],
          False, True, shift=2)

# -- pijpleiding (horizontaal, met flens; verticaal)
add('PIJP', drawn(1, 1, ['....', '....', 'llll', 'gggg', 'oooo', '.o.o', '....', '....'], tex=False).char(0, 0), True, False)
add('PIJPF', drawn(1, 1, ['....', '.lo.', 'llol', 'ggog', 'oooo', '.ooo', '....', '....'], tex=False).char(0, 0), True, False)
add('PIJPV', drawn(1, 1, ['.lgo', '.lgo', '.lgo', '.lgo', '.lgo', '.lgo', '.lgo', '.lgo'], tex=False).char(0, 0), True, False)
# -- zandribbels (woestijn) en een uitgebrande jeep (2 x 1)
add('DUIN', drawn(1, 1, ['....', '..ll', '.l.o', 'lo..', 'o...', '....', '....', '....']).char(0, 0), True, False)
add('DUIN2', drawn(1, 1, ['....', '....', 'll..', '..lo', '...o', '..l.', '.lo.', '.o..']).char(0, 0), True, False)
add_canvas('JEEP', drawn(2, 1, ['.oooooo.', 'olllgloo', 'olooooo.', 'ooolooo.', 'olooooo.', 'oolllloo',
                                '.o.oo.o.', '........']), False, True)


# -- radarschotel (3 x 3, doelwit): schuine schotel, hoorn in het midden, voet
def _radar():
    g = Grid(12, 24)
    for y in range(24):
        for x in range(12):
            dx, dy = (x - 5.5) / 5.6, (y - 7.5) / 7.0
            if dx * dx + dy * dy <= 1:
                inner = (dx + 0.15) ** 2 + (dy + 0.1) ** 2 <= 0.55
                rim = dx * dx + dy * dy > 0.8
                if rim:
                    g.put(x, y, 'l' if dx + dy < 0 else 'o')
                elif inner:
                    g.put(x, y, 'g' if dx + dy < 0.3 else 'l')
                else:
                    g.put(x, y, 'o' if dx + dy < 0 else 'l')
    g.line(5.5, 7.5, 2.5, 3.5, 'o'); g.line(5.5, 7.5, 8.5, 3.5, 'o')
    g.rect(5, 6, 6, 8, 'o')                                       # hoorn
    g.rect(4, 15, 7, 18, 'o')                                     # voet
    g.rect(4, 15, 4, 18, 'l')
    g.rect(2, 19, 9, 20, 'o')
    g.rect(2, 19, 9, 19, 'l')
    for x in range(3, 12, 2):
        g.put(x, 21, 'o')
    return g.rows()
add_canvas('RADAR', drawn(3, 3, _radar()), False, True, target=True)
# -- antennemast (1 x 3)
add_canvas('ANTENNE', drawn(1, 3, ['.l..', 'lol.', '.l..', '.lo.', 'lolo', '.lo.', '.ol.', '.lo.',
                                   'l.lo', '.lo.', 'oolo', '.lo.', 'l.lo', '.lo.', 'oolo', '.lo.',
                                   'l..o', 'l..o', 'lolo', 'oooo', '.ooo', '..o.', '....', '....']), False, True)


# -- barak in de sneeuw (4 x 3): wit dak met nok, houten wand, deur en ramen
def _barak():
    g = Grid(16, 24)
    for y in range(1, 11):
        for x in range(16):
            g.put(x, y, 'l' if y < 6 else 'g')
    g.line(0, 5, 15, 5, 'o')                                      # nok
    for x in range(0, 16, 5):
        g.put(x, 3, 'g'); g.put(x + 2, 8, 'l')
    g.rect(15, 1, 15, 10, 'o')
    g.rect(0, 11, 15, 11, 'o')                                    # dakrand
    for y in range(12, 19):
        for x in range(16):
            g.put(x, y, 'o' if x % 3 == 2 else 'g')               # planken
    g.rect(6, 13, 9, 18, 'o')                                     # deur
    g.rect(2, 13, 3, 15, 'l'); g.rect(12, 13, 13, 15, 'l')        # ramen (licht)
    g.rect(0, 19, 15, 19, 'o')
    for x in range(1, 16, 2):
        g.put(x, 20, 'o')
    return g.rows()
add_canvas('BARAK', drawn(4, 3, _barak()), False, True)
# -- sneeuwhoop (2 x 1)
add_canvas('HOOP', drawn(2, 1, ['........', '..llll..', '.lllgggo', 'llgggggo', 'lggggooo', '.ooooo..', '........',
                                '........']), True, False)
# -- smeulend schroot (4 x 1, 4 beelden): de wrakken in de sneeuw roken (licht), zonder vuur


def _rook(base, seed, fire):
    r = random.Random(seed)
    out = [list(row) for row in base]
    for _ in range(7):
        x, y = r.randrange(16), r.randrange(0, 6)
        if out[y][x] == '.':
            out[y][x] = 'd' if fire and r.random() < 0.7 else 'l'
    return [''.join(row) for row in out]


SCHROOT_ROWS = KUNST['SCHROOT']


def _wapper(rows, ph):
    """het doek (kolom 3-7, rij 1-5) golft: per kolom een halve of hele pixel op of neer, meer naar het eind"""
    out = [list(r) for r in rows]
    for x in range(3, 8):
        dy = int(round(math.sin(ph + (x - 3) * 1.2) * (x - 2) / 3.5))
        for y in range(0, 7):
            src = y - dy
            c = rows[src][x] if 0 <= src < 8 and 1 <= src <= 5 else '.'
            out[y][x] = c
    return [''.join(r) for r in out]


for n in ('VLAGV', 'VLAGE'):                                     # de stok staat in de weg, het doek wappert erboven
    frames_of(n, 2, 1, [_wapper(KUNST[n], k * math.pi / 2) for k in range(4)], False, False,
              walkmask=[[False, True]], shift=3, tex=True)
frames_of('SCHROOTS', 4, 1, [_rook(SCHROOT_ROWS, 50 + k, False) for k in range(4)], False, False, shift=3)
# -- brandend schroot (het vliegveld): vuur in de vierde kleur en rook
frames_of('SCHROOTB', 4, 1, [_rook(SCHROOT_ROWS, 70 + k, True) for k in range(4)], False, False, shift=2)


# -- de stad: muren van baksteen, 16 varianten naar de buren (zoals het pad), met kapotte stukken
def _muur(mask, seed):
    """mask: 1 boven, 2 rechts, 4 onder, 8 links is ook muur"""
    r = random.Random(seed)
    g = Grid(4, 8)
    up, rt, dn, lf = mask & 1, mask & 2, mask & 4, mask & 8
    cells = set()
    for y in range(2, 6):                                         # het midden
        for x in range(1, 3):
            cells.add((x, y))
    if up:
        cells |= {(x, y) for y in range(0, 2) for x in range(1, 3)}
    if dn:
        cells |= {(x, y) for y in range(6, 8) for x in range(1, 3)}
    if lf:
        cells |= {(x, y) for y in range(2, 6) for x in range(0, 1)}
    if rt:
        cells |= {(x, y) for y in range(2, 6) for x in range(3, 4)}
    for (x, y) in cells:
        top = (x, y - 1) not in cells
        right = (x + 1, y) not in cells
        c = 'd'
        if top:
            c = 'l'
        elif right:
            c = 'o'
        elif (x + y * 3) % 5 == 0:
            c = 'o'                                               # voegen
        g.put(x, y, c)
    for (x, y) in cells:                                          # slagschaduw rechtsonder
        if (x + 1, y + 1) not in cells and g.get(x + 1, y + 1) == '.':
            g.put(x + 1, y + 1, 'o')
    if mask not in (0, 5, 10) and r.random() < 0.5:               # een kapotte steen
        x, y = r.choice(sorted(cells))
        g.put(x, y, 'o')
    return g.rows()


for m in range(16):
    add(f'MUUR{m}', drawn(1, 1, _muur(m, 300 + m)).char(0, 0), False, True)
# -- puin (2 x 1 en 1 x 1): stenen, brokken, licht en schaduw
add_canvas('PUIN', drawn(2, 1, ['........', '..ld.l..', '.ldoldo.', 'lddolddo', 'ldolddoo', '.ooodoo.', '..o.o.o.',
                                '........']), True, False)
add('PUIN1', drawn(1, 1, ['....', '.l..', 'ldo.', 'ddol', '.old', '..oo', '....', '....']).char(0, 0), True, False)


# -- uitgebrande auto (3 x 2)
def _auto():
    g = Grid(12, 16)
    for y in range(2, 12):
        for x in range(1, 11):
            g.put(x, y, 'o')
    g.rect(2, 4, 9, 9, 'g')                                      # het dak is weg: verkoold binnenwerk
    g.rect(3, 5, 8, 8, 'o')
    g.line(1, 2, 10, 2, 'l'); g.line(1, 2, 1, 11, 'l')
    for (x, y) in ((2, 1), (8, 1), (2, 12), (8, 12)):             # wielen
        g.rect(x, y, x + 1, y, 'o')
    g.put(4, 6, 'd'); g.put(6, 7, 'd')                            # roest
    for x in range(2, 12, 2):
        g.put(x, 13, 'o')
    return g.rows()
add_canvas('AUTO', drawn(3, 2, _auto()), False, True)


# -- sluipschuttersnest (2 x 2, doelwit): zandzakken in een kring, donker gat, loop, een glinsterend vizier
def _nest(glint):
    g = Grid(8, 16)
    for y in range(16):
        for x in range(8):
            dx, dy = (x - 3.5) / 3.9, (y - 7.0) / 6.6
            r = math.hypot(dx, dy)
            if r <= 1:
                if r > 0.55:
                    g.put(x, y, 'l' if (y % 3 == 0) else ('d' if dx + dy < 0.3 else 'o'))
                else:
                    g.put(x, y, 'o')
    g.line(3.5, 7, 0, 12, 'l')                                    # de loop
    g.put(3, 6, 'l' if glint else 'o')
    g.put(4, 6, 'l' if glint else 'o')
    return g.rows()
frames_of('NEST', 2, 2, [_nest(False), _nest(False), _nest(True), _nest(False)], False, True, target=True, shift=4,
          tex=True)



# ---------------------------------------------------------------- missies 11-16
def _heli():
    """transporthelikopter van bovenaf (4 x 3), neus naar rechts, rotorbladen als donkere strepen"""
    g = Grid(16, 24)
    for y in range(8, 17):                                        # romp: een lange ovaal
        for x in range(1, 14):
            dx, dy = (x - 7) / 6.5, (y - 12) / 4.2
            if dx * dx + dy * dy <= 1:
                g.put(x, y, 'l' if dy < -0.2 else 'g')
    g.rect(11, 10, 13, 13, 'd')                                   # cockpitraam (kleur-RAM)
    g.line(0, 12, -1, 12, 'o')
    for x in range(0, 3):                                         # staart naar links
        g.put(x, 11, 'o'); g.put(x, 12, 'l')
    g.rect(0, 9, 0, 14, 'o')                                      # staartrotor
    for y in range(8, 17):
        g.put(14 if y in (11, 12, 13) else 15, y, '.')
    for t in range(-11, 12):                                      # twee rotorbladen in een X over de romp
        g.put(7 + t * 0.6, 12 + t, 'o')
        g.put(7 - t * 0.6, 12 + t, 'o')
    g.rect(6, 11, 8, 13, 'o')                                     # rotornaaf
    for x in range(2, 14, 3):                                     # schaduw onder de romp
        g.put(x, 17, 'o')
    return g.rows()
add_canvas('HELI', drawn(4, 3, _heli()), False, True)


def _munitie():
    """munitiedepot (2 x 2): opgestapelde kisten onder een net"""
    g = Grid(8, 16)
    for y in range(1, 15):
        for x in range(0, 8):
            g.put(x, y, 'l' if (y % 5 == 1 or x % 4 == 0) else 'g')
    for y in range(1, 15, 5):
        g.line(0, y, 7, y, 'o')
    for x in range(0, 8, 4):
        g.line(x, 1, x, 14, 'o')
    for y in range(2, 15, 2):                                     # het net: een ruit van donkere stippen
        for x in range(1 + (y // 2) % 2, 8, 2):
            if g.get(x, y) != 'o':
                g.put(x, y, 'o')
    g.rect(2, 6, 5, 8, 'd')                                       # gevarenteken
    g.line(0, 15, 7, 15, 'o')
    return g.rows()
add_canvas('MUNITIE', drawn(2, 2, _munitie()), False, True, target=True)

# rails (horizontaal), perron, goederenwagon, locomotief, trap naar buiten, lamp
add('SPOOR', drawn(1, 1, ['o.o.', 'llll', 'o.o.', 'o.o.', 'o.o.', 'llll', 'o.o.', '....'], tex=False).char(0, 0),
    True, False)
add('PERRON', drawn(1, 1, ['llll', 'lllo', 'llll', 'llll', 'llll', 'lllo', 'llll', 'oooo'], tex=False).char(0, 0),
    True, False)


def _wagon(loc=False):
    g = Grid(16, 16)
    g.rect(0, 2, 15, 13, 'o')
    for y in range(3, 13):
        for x in range(1, 15):
            g.put(x, y, 'd' if not loc else ('l' if y < 8 else 'g'))
    if loc:
        g.rect(10, 4, 14, 11, 'o')                                # cabine
        g.rect(11, 5, 13, 7, 'd')                                 # raampje
        g.rect(3, 6, 4, 9, 'o')                                   # schoorsteen
        g.put(3, 6, 'l')
        for x in range(1, 9, 2):
            g.put(x, 12, 'o')
    else:
        for x in range(2, 15, 3):                                 # dakribben
            g.line(x, 3, x, 12, 'o')
        g.line(1, 7, 14, 7, 'l')
    g.line(0, 14, 15, 14, '.')
    for x in (2, 3, 12, 13):                                      # wielen onder de bak
        g.put(x, 14, 'o'); g.put(x, 1, 'o')
    return g.rows()
add_canvas('WAGON', drawn(4, 2, _wagon()), False, True)
add_canvas('LOC', drawn(4, 2, _wagon(True)), False, True)


def _trap():
    g = Grid(8, 16)
    g.rect(0, 0, 7, 15, 'o')
    for y in range(1, 15):
        for x in range(1, 7):
            g.put(x, y, 'l' if y % 3 == 1 else 'g')               # treden, naar boven lichter
    g.rect(2, 0, 5, 0, 'l')
    return g.rows()
add_canvas('TRAP', drawn(2, 2, _trap(), tex=False), True, False)
frames_of('LAMP', 1, 1, [['....', '.oo.', 'oddo', 'oddo', '.oo.', '....', '....', '....'],
                         ['....', '.oo.', 'oggo', 'oggo', '.oo.', '....', '....', '....']],
          False, False, shift=4)

# -- Mars: basiskoepel (4 x 3), landingsmodule (3 x 3), zonnepaneel (2 x 1)
def _koepel():
    """koepel van bovenaf: gevuld lichtrood, naar rechtsonder gearceerd bruin, donkere rand, een ring van ramen
    (kleur-RAM), naden en een sluis naar beneden"""
    g = Grid(16, 24)
    cx, cy = 7.5, 10.5
    for y in range(24):
        for x in range(16):
            dx, dy = (x - cx) / 7.6, (y - cy) / 10.2
            r = dx * dx + dy * dy
            if r <= 1:
                s = dx + dy                                       # licht van linksboven
                if r > 0.82:
                    c = 'o'
                elif s > 0.75:
                    c = 'o' if (x + y) % 2 else 'l'               # schaduwkant: gearceerd
                elif (dx + 0.35) ** 2 + (dy + 0.4) ** 2 < 0.05:
                    c = 'g'                                       # glimlicht: een gaatje achtergrondkleur
                else:
                    c = 'l'
                g.put(x, y, c)
    for k in range(12):                                           # ramen in een ring
        a = k * math.pi / 6
        g.put(cx + math.cos(a) * 4.4, cy + math.sin(a) * 6.0, 'd')
    for k in range(6):                                            # naden van het midden naar de rand
        a = k * math.pi / 3 + 0.5
        for s in range(3, 8):
            x, y = cx + math.cos(a) * s * 0.95, cy + math.sin(a) * s * 1.3
            if g.get(int(round(x)), int(round(y))) == 'l':
                g.put(x, y, 'o')
    g.rect(6, 20, 9, 23, 'o')                                     # sluis naar beneden
    g.rect(7, 21, 8, 22, 'd')
    g.rect(6, 20, 6, 22, 'l')
    return g.rows()
add_canvas('KOEPEL', drawn(4, 3, _koepel()), False, True)


def _lander():
    """landingsmodule: een gevulde achthoekige romp met raam en luik, vier poten met voetjes"""
    g = Grid(12, 24)
    for (fx, fy) in ((1, 2), (10, 2), (1, 21), (10, 21)):        # poten
        g.line(5.5 + (fx - 5.5) * 0.3, 11.5 + (fy - 11.5) * 0.3, fx, fy, 'o')
        g.rect(fx - 1, fy, fx, fy + 1, 'l')
        g.put(fx, fy + 1, 'o')
    for y in range(4, 20):
        for x in range(1, 11):
            dx, dy = abs(x - 5.5), abs(y - 11.5)
            if dx / 4.5 + dy / 7.5 <= 1.25 and dx <= 4 and dy <= 7:
                edge = dx / 4.5 + dy / 7.5 > 1.05 or dx > 3.4 or dy > 6.4
                shade = (x - 5.5) / 4 + (y - 11.5) / 7 > 0.55
                g.put(x, y, 'o' if edge else (('o' if (x + y) % 2 else 'l') if shade else 'l'))
    g.rect(4, 7, 7, 9, 'd')                                       # raam
    g.rect(4, 6, 7, 6, 'o')
    g.rect(5, 13, 6, 15, 'o')                                     # luik
    return g.rows()
add_canvas('LANDER', drawn(3, 3, _lander()), False, True)


def _zonnepaneel():
    g = Grid(8, 8)
    for y in range(6):
        for x in range(7):
            g.put(x, y, 'o' if x % 3 == 0 or y % 3 == 0 else 'd')
    g.line(1, 6, 7, 6, 'o')                                       # schaduw
    g.line(7, 1, 7, 6, 'o')
    return g.rows()
add_canvas('ZONPANEEL', drawn(2, 1, _zonnepaneel()), False, False)


# hires-tekens voor de statusbalk (kleur-RAM < 8 = hires)
HIRES = {'LIJN': [0, 0, 0, 0, 0, 0, 0, 0xff], 'BLOK': [0xff] * 8, 'HART': [0, 0x66, 0xff, 0xff, 0x7e, 0x3c, 0x18, 0]}
for n, d in HIRES.items():
    add(n, d, True, False)
for n, d in font.ICONS.items():                                  # iconen voor de statusbalk
    HIRES['ICON_' + n] = d
    add('ICON_' + n, d, True, False)

# ---------------------------------------------------------------- tekenbanken per missie
# Het veld heeft maar 183 tekens. Wat in alle missies kan voorkomen (gras, pad, water, bomen, hutten, ...) staat vast
# in de tekenset; de eigen dingen van een missie staan in een tekenbank die het spel bij de start van de missie in de
# tekenset kopieert (codes BANK0 .. 239). BANKS: per missie de namen (zonder _x_y) van de dingen in de bank.
BANKS = [
    [],                                                                          # 1 oefenterrein
    ['BOOT', 'RIET'],                                                            # 2 de rivier
    ['TOREN', 'TENT', 'VATEN'],                                                  # 3 het kamp
    ['KOOI', 'KOOIOPEN', 'TOREN', 'TENT', 'VUUR', 'VATEN'],                      # 4 de gijzelaars
    ['BOOT', 'RIET', 'TOREN', 'TENT', 'VATEN'],                                  # 5 verover de vlag
    ['VLIEGTUIG', 'TANK', 'SCHROOTB', 'BAAN', 'BAAN_STREEP', 'BAAN_KOP', 'BAANN', 'BAANZ', 'HANGAAR', 'WINDZAK',
     'VATEN'],                                                                   # 6 het vliegveld
    ['KRATER', 'KRATER2', 'STOMP', 'GRAAF', 'GRAAF_L', 'GRAAF_R', 'DRAAD', 'BUNKER', 'KRATERG', 'DOODBOOM',
     'HELMKRUIS', 'VUUR'],                                                       # 7 de heuvel
    ['BOORTOREN', 'TANK', 'JAKNIKKER', 'FAKKEL', 'PIJP', 'PIJPF', 'PIJPV', 'DUIN', 'DUIN2', 'JEEP', 'VATEN'],  # 8 olie
    ['RADAR', 'ANTENNE', 'BARAK', 'HOOP', 'SCHROOTS', 'TANK', 'VATEN', 'TOREN'],          # 9 de sneeuw
    [f'MUUR{m}' for m in range(16)] + ['PUIN', 'PUIN1', 'AUTO', 'NEST', 'KRATER', 'KRATER2', 'VUUR', 'STOMP',
                                       'VATEN'],                                 # 10 de stad
    ['HELI', 'KOOI', 'KOOIOPEN', 'BAAN', 'BAAN_STREEP', 'BAAN_KOP', 'BAANN', 'BAANZ', 'HANGAAR', 'WINDZAK'],  # 11
    ['MUNITIE', 'KRATERG', 'TOREN', 'TENT', 'VUUR', 'BOOT', 'RIET'],              # 12 groene hel
    [f'MUUR{m}' for m in range(16)] + ['BOOT', 'TOREN', 'VUUR', 'RIET'],          # 13 het eiland
    ['GRAAF', 'GRAAF_L', 'GRAAF_R', 'DRAAD', 'NEST', 'KRATER', 'KRATER2', 'KRATERG', 'DOODBOOM', 'HELMKRUIS',
     'STOMP', 'PUIN', 'PUIN1', 'BUNKER'],                                         # 14 de loopgraven
    [f'MUUR{m}' for m in range(16)] + ['KOOI', 'KOOIOPEN', 'TRAP', 'LAMP', 'VATEN'],   # 15 de bunker
    ['SPOOR', 'PERRON', 'WAGON', 'LOC', 'BARAK', 'TOREN', 'VATEN', 'HOOP'],        # 16 het rangeerterrein
    ['RADAR', 'SCHROOTS', 'KOEPEL', 'LANDER', 'ZONPANEEL', 'KRATERG', 'KRATER', 'KRATER2', 'VATEN'],  # 17 Mars
]
# geanimeerde tekens: naam -> (beelden na het eerste, snelheid: een nieuw beeld om de 2**shift beelden)
ANIMS = dict(ANIMS_PENDING)


def group(n):
    return re.sub(r'(_\d+)+$', '', n)


BANKED = {g for b in BANKS for g in b}
for n in ORDER:
    if n in ANIMS:
        assert len(ANIMS[n][0]) + 1 in (2, 4, 8), (n, 'aantal beelden: 2, 4 of 8')


def key_of(n):
    return (TILES[n], n) if n in ANIMS else TILES[n]          # geanimeerd: een eigen teken, nooit gedeeld


CH_GRANAAT = BULLET0 - 1                                       # icoon granaat (statusbalk), net onder de kogels
TOP_NAMES = ['HART'] + ['ICON_' + k for k in font.ICONS]       # vaste plek bovenin: 248-254
codes, seen = {}, {}
for n, c in zip(TOP_NAMES, range(BULLET0 + 8, LAST + 1)):
    codes[n] = seen.setdefault(key_of(n), c)
assert len(TOP_NAMES) == LAST - BULLET0 - 7
nxt = FIRST
for n in ORDER:
    if n in codes or group(n) in BANKED:
        continue
    key = key_of(n)
    if key not in seen:
        seen[key] = nxt
        nxt += 1
    codes[n] = seen[key]
BANK0 = nxt
assert BANK0 < BULLET0, f'te veel vaste tekens: {BANK0 - FIRST}'
bank_codes, bank_seen = [], []                                   # per missie: naam -> code (vast + bank); data -> code
for i, b in enumerate(BANKS):
    bc, bs, k = dict(codes), {}, BANK0
    for n in ORDER:
        if group(n) not in b:
            continue
        key = key_of(n)
        if key in seen:
            bc[n] = seen[key]
            continue
        if key not in bs:
            bs[key] = k
            k += 1
        bc[n] = bs[key]
    assert k <= CH_GRANAAT, f'missie {i + 1}: te veel tekens in de bank: {k - BANK0} (max {CH_GRANAAT - BANK0})'
    n_anim = sum(1 for n in ORDER if n in ANIMS and n in bc)
    assert n_anim <= 16, f'missie {i + 1}: {n_anim} geanimeerde tekens (max 16, spel.asm MAX_ANIM)'
    bank_codes.append(bc)
    bank_seen.append(bs)
charset = bytearray(2048)
charset[0:512] = bytes(b for g in font.FONT for b in g)
flags = [FLAG_WALK] * 256
for key, c in seen.items():
    data, fl = key[0] if isinstance(key[1], str) else key
    charset[c * 8:c * 8 + 8] = bytes(data)
    flags[c] = fl
for c in range(BULLET0, BULLET0 + 8):
    flags[c] = FLAG_WALK
charset[CH_GRANAAT * 8:CH_GRANAAT * 8 + 8] = bytes(font.hires(
    ['..##....', '.####...', '..##.##.', '.####...', '######..', '######..', '######..', '.####...']))
assert charset[2047] == 0
assert [codes['GRAS0'], codes['GRASD0'], codes['GRASL0']] == [FIRST, FIRST + 1, FIRST + 2], 'merktekens gras'


def bank_bytes(i):
    """tekens en vlaggen van de bank van missie i (alleen wat gebruikt wordt)"""
    n = len(bank_seen[i])
    chars, fls = bytearray(8 * n), [0] * n
    for key, c in bank_seen[i].items():
        data, fl = key[0] if isinstance(key[1], str) else key
        chars[(c - BANK0) * 8:(c - BANK0) * 8 + 8] = bytes(data)
        fls[c - BANK0] = fl
    return chars, fls


# ---------------------------------------------------------------- sprites (multicolor 12 x 21, zie soldaten.py)
#  .  doorzichtig   s  $d025 (huid)   u  eigen kleur (uniform)   k  $d026 (zwart)
import soldaten
SPR_MC1, SPR_MC2 = 10, 0
SQUAD_COL, ENEMY_COL = 8, 12


def crosshair(gap):
    rows = []
    for y in range(21):
        row = ''
        for x in range(24):
            dx, dy = x - 11, y - 10
            d = math.hypot(dx, dy)
            on = abs(d - 8) < 0.6 and min(abs(dx), abs(dy)) > 2
            on = on or (dx == 0 and gap <= abs(dy) <= 10) or (dy == 0 and gap <= abs(dx) <= 10)
            on = on or (dx == 0 and dy == 0)
            row += 'X' if on else '.'
        rows.append(row)
    return rows


def grenade(tilt):
    """granaat in de lucht (hires, midden op pixel (11, 10)): een eitje met een beugel, twee standen"""
    g = [[False] * 24 for _ in range(21)]
    body = (['.###.', '#####', '##.##', '#####', '#####', '.###.'] if not tilt else
            ['..##..', '.####.', '######', '##.###', '.####.', '..##..'])
    for y, row in enumerate(body):
        for x, ch in enumerate(row):
            g[8 + y][9 + x] = ch == '#'
    if tilt:
        g[7][14] = g[6][15] = True
    else:
        g[7][10] = g[7][11] = g[6][12] = True
    return [''.join('X' if c else '.' for c in row) for row in g]


def blast(stage):
    """ontploffing (hires, wordt dubbel groot getoond): 0 flits, 1-2 vuurbal, 3 openscheurend, 4 rookwolkjes"""
    rnd = random.Random(40 + stage)
    g = [[False] * 24 for _ in range(21)]

    def disc(cx, cy, r, keep=1.0):
        for y in range(21):
            for x in range(24):
                if (x - cx) ** 2 + (y - cy) ** 2 <= r * r and rnd.random() < keep:
                    g[y][x] = True
    if stage == 0:
        disc(11, 10, 3.2)
        for a in range(8):                       # stralen
            dx, dy = math.cos(a * math.pi / 4), math.sin(a * math.pi / 4)
            for k in range(4, 8):
                g[round(10 + dy * k)][round(11 + dx * k)] = True
    elif stage in (1, 2):
        r = 6.5 if stage == 1 else 9
        for a in range(14):                      # gerafelde rand
            ang = a * 2 * math.pi / 14 + rnd.random() * 0.3
            disc(11 + math.cos(ang) * r * 0.75, 10 + math.sin(ang) * r * 0.7, 2.6 + rnd.random() * 1.2)
        disc(11, 10, r * 0.8, 0.92 if stage == 1 else 0.75)
        for _ in range(4 + stage * 2):           # gaten erin
            cx, cy = rnd.randint(5, 17), rnd.randint(4, 16)
            for y, x in ((cy, cx), (cy, cx + 1), (cy + 1, cx)):
                g[y][x] = False
    elif stage == 3:
        for a in range(7):                       # de bal scheurt open in wolkjes
            ang = a * 2 * math.pi / 7 + 0.3
            disc(11 + math.cos(ang) * 7, 10 + math.sin(ang) * 6.5, 2.8, 0.85)
        disc(11, 10, 3, 0.35)
    else:
        for a in range(6):                       # rookwolkjes drijven uiteen
            ang = a * 2 * math.pi / 6 + 0.6
            disc(11 + math.cos(ang) * 8.5, 9 + math.sin(ang) * 7.5, 2, 0.6)
    return [''.join('X' if c else '.' for c in row) for row in g]


SPRITES = [('VIZIER', crosshair(4), 'hires'), ('VIZIER_VUUR', crosshair(2), 'hires')]
for prefix, frames in (('T', soldaten.SQUAD), ('V', soldaten.ENEMY)):
    for name, fr in zip(soldaten.NAMES, frames):
        SPRITES.append((f'{prefix}_{name}', fr, 'mc'))
SPRITES += [('GRANAAT0', grenade(False), 'hires'), ('GRANAAT1', grenade(True), 'hires')]
SPRITES += [(f'BOEM{i}', blast(i), 'hires') for i in range(5)]
assert len(SPRITES) <= 64, 'sprites $2000-$2fff; op $3000 begint de menutekenset'
assert len(SPRITES) <= 64

SPIX = {'.': 0, 's': 1, 'u': 2, 'k': 3}
sprites = bytearray()
for name, rows, kind in SPRITES:
    for row in rows:
        if kind == 'hires':
            bits = int(''.join('1' if ch == 'X' else '0' for ch in row), 2)
        else:
            bits = 0
            for ch in row:
                bits = (bits << 2) | SPIX[ch]
        sprites += bits.to_bytes(3, 'big')
    sprites.append(0)

# ---------------------------------------------------------------- uitvoer
os.makedirs(OUT, exist_ok=True)
open(os.path.join(OUT, 'charset.bin'), 'wb').write(charset)
open(os.path.join(OUT, 'sprites.bin'), 'wb').write(sprites)
json.dump({'bank0': BANK0, 'missions': len(BANKS), 'codes': bank_codes,
           'bankdata': [list(bank_bytes(i)[0]) for i in range(len(BANKS))]},
          open(os.path.join(OUT, 'tiles.json'), 'w'), separators=(',', ':'))


def anim_frames(n):
    return [list(TILES[n][0])] + [list(f) for f in ANIMS[n][0]]


with open(os.path.join(OUT, 'banks.inc'), 'w') as f:
    f.write('// gemaakt door tools/gfx.py — niet met de hand wijzigen\n')
    f.write('// per missie: de tekens en vlaggen van de bank (naar CHARSET + BANK0 * 8 en charFlags + BANK0), en de\n')
    f.write('// geanimeerde tekens: code, shift (een nieuw beeld om de 2^shift beelden), aantal beelden - 1, beelden\n')
    for i in range(len(BANKS)):
        chars, fls = bank_bytes(i)
        f.write(f'bankChars{i}:\n')
        for k in range(0, len(chars), 16):
            f.write('        .byte ' + ', '.join(str(v) for v in chars[k:k + 16]) + '\n')
        f.write(f'bankFlags{i}: .byte ' + (', '.join(str(v) for v in fls) if fls else '0') + '\n')
        f.write(f'animList{i}:\n')
        for n in ORDER:
            if n in ANIMS and n in bank_codes[i]:
                f.write(f'        .byte {bank_codes[i][n]}, {ANIMS[n][1]}, {len(ANIMS[n][0])}, <anim_{n}, >anim_{n}\n')
        f.write('        .byte 0\n')
    for n in ORDER:
        if n in ANIMS:
            f.write(f'anim_{n}: .byte ' + ', '.join(str(v) for fr in anim_frames(n) for v in fr) + '\n')
    for k, fmt in (('bankCLo', '<bankChars{}'), ('bankCHi', '>bankChars{}'), ('bankFLo', '<bankFlags{}'),
                   ('bankFHi', '>bankFlags{}'), ('animLo', '<animList{}'), ('animHi', '>animList{}')):
        f.write(f'{k}: .byte ' + ', '.join(fmt.format(i) for i in range(len(BANKS))) + '\n')
    f.write('bankCount: .byte ' + ', '.join(str(len(bank_seen[i])) for i in range(len(BANKS))) + '\n')
water_codes = [codes[n] for n, _, _ in WATER_NAMES]
with open(os.path.join(OUT, 'gfxconst.inc'), 'w') as f:
    f.write('// gemaakt door tools/gfx.py — niet met de hand wijzigen\n')
    for n in ['GRAS0', 'GRASD0', 'GRASL0', 'LIJN', 'BLOK', 'HART'] + ['ICON_' + k for k in font.ICONS]:
        f.write(f'.const CH_{n} = {codes[n]}\n')
    f.write(f'.const CH_GRANAAT = {CH_GRANAAT}\n.const CH_KOGEL0 = {BULLET0}\n.const BANK0 = {BANK0}\n.const BANK_MISSIONS = {len(BANKS)}\n')
    f.write(f'.const CH_WATER0 = {min(water_codes)}\n.const WATER_COUNT = {len(set(water_codes))}\n')
    for i, (name, _, _) in enumerate(SPRITES):
        f.write(f'.const SPR_{name} = {i}\n')
    f.write(f'.const SPR_COUNT = {len(SPRITES)}\n')
    f.write(f'.const COL_BG = {BG}\n.const COL_MC1 = {MC1}\n.const COL_MC2 = {MC2}\n.const COL_CRAM = {CRAM}\n')
    f.write(f'.const COL_SPR_MC1 = {SPR_MC1}\n.const COL_SPR_MC2 = {SPR_MC2}\n')
    f.write(f'.const COL_SQUAD = {SQUAD_COL}\n.const COL_ENEMY = {ENEMY_COL}\n')
    f.write(f'.const FLAG_WALK = {FLAG_WALK}\n.const FLAG_STOP = {FLAG_STOP}\n.const FLAG_TARGET = {FLAG_TARGET}\n')
assert sorted(set(water_codes)) == list(range(min(water_codes), min(water_codes) + len(set(water_codes)))), \
    'watertekens moeten aaneengesloten zijn (animatie)'
with open(os.path.join(OUT, 'gfxtab.inc'), 'w') as f:
    f.write('// gemaakt door tools/gfx.py\ncharFlags:\n')
    for i in range(0, 256, 16):
        f.write('        .byte ' + ', '.join(str(v) for v in flags[i:i + 16]) + '\n')
    f.write('// tweede beeld van de watertekens (golfjes), in dezelfde volgorde als de tekencodes\nwaterAnim:\n')
    for c in sorted(set(water_codes)):
        m = water_codes.index(c)
        f.write('        .byte ' + ', '.join(str(v) for v in WATER_ANIM[m]) + '\n')


# ---------------------------------------------------------------- voorbeeldplaatje
def write_png(path, w, h, px):
    raw = bytearray()
    for y in range(h):
        raw.append(0)
        for x in range(w):
            raw += bytes(px[y][x])
    def chunk(t, d):
        c = struct.pack('>I', len(d)) + t + d
        return c + struct.pack('>I', zlib.crc32(t + d) & 0xffffffff)
    png = b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 2, 0, 0, 0))
    png += chunk(b'IDAT', zlib.compress(bytes(raw), 9)) + chunk(b'IEND', b'')
    open(path, 'wb').write(png)


if __name__ == '__main__':
    Z = 3
    cols = 24
    pos, items = 0, []
    for key, c in sorted(seen.items(), key=lambda kv: kv[1]):
        items.append((pos, key[0] if isinstance(key[1], str) else key)); pos += 1
    for i in range(len(BANKS)):                                  # elke bank op een nieuwe regel
        pos = (pos + cols - 1) // cols * cols
        for key, c in sorted(bank_seen[i].items(), key=lambda kv: kv[1]):
            items.append((pos, key[0] if isinstance(key[1], str) else key)); pos += 1
    ncodes = len(seen)
    rows_t = (pos + cols - 1) // cols
    W = cols * 8 * Z
    H = rows_t * 8 * Z + 8 + 3 * 22 * Z + 8
    img = [[(30, 30, 30)] * W for _ in range(H)]
    for i, (data, fl) in items:
        ox, oy = (i % cols) * 8 * Z, (i // cols) * 8 * Z
        hires = data in [tuple(d) for d in HIRES.values()]
        for r in range(8):
            for p in range(8 if hires else 4):
                if hires:
                    col = PAL[1] if (data[r] >> (7 - p)) & 1 else PAL[0]
                    w = 1
                else:
                    col = PAL[TCOL[(data[r] >> (6 - 2 * p)) & 3]]
                    w = 2
                for zy in range(Z):
                    for zx in range(w * Z):
                        img[oy + r * Z + zy][ox + p * w * Z + zx] = col
    oy0 = rows_t * 8 * Z + 8
    for i, (name, rows, kind) in enumerate(SPRITES):
        ox = (i % 15) * 26 * Z // 2 * 2
        oy = oy0 + (i // 15) * 22 * Z
        if oy + 21 * Z > H or ox + 24 * Z > W:
            continue
        col = SQUAD_COL if name.startswith('T_') else ENEMY_COL
        for r, row in enumerate(rows):
            for p in range(24 if kind == 'hires' else 12):
                ch = row[p]
                if ch in '.':
                    continue
                rgb = PAL[1] if kind == 'hires' else {'s': PAL[SPR_MC1], 'u': PAL[col], 'k': PAL[SPR_MC2]}[ch]
                w = 1 if kind == 'hires' else 2
                for zy in range(Z):
                    for zx in range(w * Z):
                        y, x = oy + r * Z + zy, ox + p * w * Z + zx
                        if y < H and x < W:
                            img[y][x] = rgb
    write_png(os.path.join(OUT, 'preview.png'), W, H, img)
    print(f'{ncodes} vaste tekens ({FIRST}-{BANK0 - 1} en {BULLET0 + 8}-{LAST}), bank {BANK0}-{BULLET0 - 1}: '
          + ', '.join(str(len(b)) for b in bank_seen) + f'; {len(SPRITES)} sprites ({len(sprites)} bytes)')
