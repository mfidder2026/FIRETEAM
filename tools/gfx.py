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
import os, struct, zlib, math, random, json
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


def drawn(cw, ch, rows, tex=True):
    """canvas uit een tekening: . grond (krijgt grassprieten)  g groen (deel van het ding)  l lichtgroen
    o donkerbruin  d blauw (kleur-RAM)"""
    cv = Canvas(cw, ch)
    assert len(rows) == cv.h and all(len(r) == cv.w for r in rows), (len(rows), [len(r) for r in rows])
    for y, row in enumerate(rows):
        for x, c in enumerate(row):
            cv.p[y][x] = {'.': 0, 'g': 0, 'l': 1, 'o': 2, 'd': 3}[c]
    if tex:
        texture(cv, sum(map(ord, ''.join(rows))) & 0xffff, mask=[[c == '.' for c in row] for row in rows])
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

for n in ('VLAGV', 'VLAGE'):                                     # de stok staat in de weg, het doek wappert erboven
    add_canvas(n, drawn(2, 1, KUNST[n]), False, False, walkmask=[[False, True]])
add('MAST', drawn(1, 1, KUNST['MAST']).char(0, 0), False, False)
add('MASTVOET', drawn(1, 1, KUNST['MASTVOET']).char(0, 0), False, False)
add_canvas('KOOI', drawn(3, 2, KUNST['KOOI']), False, True)
add_canvas('KOOIOPEN', drawn(3, 1, KUNST['KOOIOPEN']), False, True)
add_canvas('VLIEGTUIG', drawn(4, 3, KUNST['VLIEGTUIG']), False, True, target=True)
add_canvas('TANK', drawn(2, 2, KUNST['TANK']), False, True, target=True)
add_canvas('SCHROOT', drawn(4, 1, KUNST['SCHROOT']), False, False)
add('KRATER', drawn(1, 1, KUNST['KRATER']).char(0, 0), True, False)
add('KRATER2', drawn(1, 1, KUNST['KRATER2']).char(0, 0), True, False)
add('STOMP', drawn(1, 1, KUNST['STOMP']).char(0, 0), False, True)
add_canvas('BOORTOREN', drawn(3, 3, KUNST['BOORTOREN']), False, True)


# hires-tekens voor de statusbalk (kleur-RAM < 8 = hires)
HIRES = {'LIJN': [0, 0, 0, 0, 0, 0, 0, 0xff], 'BLOK': [0xff] * 8, 'HART': [0, 0x66, 0xff, 0xff, 0x7e, 0x3c, 0x18, 0]}
for n, d in HIRES.items():
    add(n, d, True, False)
for n, d in font.ICONS.items():                                  # iconen voor de statusbalk
    HIRES['ICON_' + n] = d
    add('ICON_' + n, d, True, False)

# ---------------------------------------------------------------- tekencodes, met ontdubbeling
codes, seen = {}, {}
nxt = FIRST
for n in ORDER:
    key = TILES[n]
    if key not in seen:
        if nxt == BULLET0:                                       # de kogeltekens overslaan
            nxt = BULLET0 + 8
        seen[key] = nxt
        nxt += 1
    codes[n] = seen[key]
assert nxt - 1 <= LAST, f'te veel tekens: {nxt - FIRST} (max {LAST - FIRST + 1})'
charset = bytearray(2048)
charset[0:512] = bytes(b for g in font.FONT for b in g)
flags = [FLAG_WALK] * 256
for (data, fl), c in seen.items():
    charset[c * 8:c * 8 + 8] = bytes(data)
    flags[c] = fl
for c in range(BULLET0, BULLET0 + 8):
    flags[c] = FLAG_WALK
assert charset[2047] == 0
assert [codes['GRAS0'], codes['GRASD0'], codes['GRASL0']] == [FIRST, FIRST + 1, FIRST + 2], 'merktekens gras'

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


SPRITES = [('VIZIER', crosshair(4), 'hires'), ('VIZIER_VUUR', crosshair(2), 'hires')]
for prefix, frames in (('T', soldaten.SQUAD), ('V', soldaten.ENEMY)):
    for name, fr in zip(soldaten.NAMES, frames):
        SPRITES.append((f'{prefix}_{name}', fr, 'mc'))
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
json.dump(codes, open(os.path.join(OUT, 'tiles.json'), 'w'), indent=0)
water_codes = [codes[n] for n, _, _ in WATER_NAMES]
with open(os.path.join(OUT, 'gfxconst.inc'), 'w') as f:
    f.write('// gemaakt door tools/gfx.py — niet met de hand wijzigen\n')
    for n in ['GRAS0', 'GRASD0', 'GRASL0', 'LIJN', 'BLOK', 'HART'] + ['ICON_' + k for k in font.ICONS]:
        f.write(f'.const CH_{n} = {codes[n]}\n')
    f.write(f'.const CH_KOGEL0 = {BULLET0}\n')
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
    ncodes = nxt - FIRST
    cols = 24
    rows_t = (ncodes + cols - 1) // cols
    W = cols * 8 * Z
    H = rows_t * 8 * Z + 8 + 2 * 21 * Z + 8
    img = [[(30, 30, 30)] * W for _ in range(H)]
    for (data, fl), c in seen.items():
        i = c - FIRST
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
    print(f'{ncodes} tekens ({FIRST}-{nxt - 1}), {len(SPRITES)} sprites ({len(sprites)} bytes)')
