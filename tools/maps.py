#!/usr/bin/env python3
"""maps.py — de missies van FIRETEAM: kaarten van 64 x 48 tekens -> game/maps.asm (ingepakt) en een voorbeeld.

Een kaart wordt opgebouwd met een paar opdrachten (pad, rivier, vijver, hek, objecten op een vaste plek, en
verspreide bomen en struiken met een vaste toevalsreeks). Paden en water krijgen hun randen automatisch.
De kaart is zo groot als anderhalf bij twee schermen; het spel scrolt mee met het team.

Inpakken (LZ): c < $80: c+1 letterlijke tekens volgen; c >= $80: kopieer ((c >> 4) & 7) + 3 tekens van positie
((c & 15) << 8 | volgende byte) in de al uitgepakte kaart (zie pack en unpackMap in spel.asm).
Coördinaten in het spel: eenheden van 2 pixels; een teken is 4 eenheden. Midden van teken (k, r) = (4k+2, 4r+2).
"""
import os, re, json, math, random, struct, zlib
from font import TALL_CHARS

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GFX = os.path.join(ROOT, 'game', 'gfx')
TILES = json.load(open(os.path.join(GFX, 'tiles.json')))      # gfx.py: per missie naam -> tekencode (vast + bank)
codes = TILES['codes'][0]                                       # wordt per missie gezet (main)
W, H = 64, 48
OBJ = {'BOOM': (3, 4), 'BOOMPJE': (2, 3), 'PALM': (2, 3), 'STRUIK': (2, 1), 'ROTS': (2, 2), 'STEEN': (1, 1),
       'HUT': (4, 3), 'KRAT': (1, 1), 'BOOM2': (3, 3), 'DEN': (2, 3),
       'KOOI': (3, 2), 'VLIEGTUIG': (4, 3), 'TANK': (2, 2), 'BOORTOREN': (3, 3), 'KRATER': (1, 1), 'KRATER2': (1, 1),
       'STOMP': (1, 1), 'TOREN': (2, 3), 'TENT': (3, 2), 'VUUR': (1, 1), 'VATEN': (1, 1), 'RIET': (1, 1),
       'BOOT': (3, 1), 'HANGAAR': (4, 3), 'WINDZAK': (1, 1), 'DRAAD': (1, 1), 'BUNKER': (3, 2), 'KRATERG': (2, 2),
       'DOODBOOM': (2, 3), 'HELMKRUIS': (1, 1), 'JAKNIKKER': (3, 2), 'FAKKEL': (1, 2), 'DUIN': (1, 1), 'DUIN2': (1, 1),
       'JEEP': (2, 1), 'RADAR': (3, 3), 'ANTENNE': (1, 3), 'BARAK': (4, 3), 'HOOP': (2, 1), 'PUIN': (2, 1),
       'PUIN1': (1, 1), 'AUTO': (3, 2), 'NEST': (2, 2), 'HELI': (4, 3), 'MUNITIE': (2, 2), 'WAGON': (4, 2),
       'LOC': (4, 2), 'TRAP': (2, 2), 'LAMP': (1, 1), 'KOEPEL': (4, 3), 'LANDER': (3, 3),
       'ZONPANEEL': (2, 1)}
DOELWIT = ('VLIEGTUIG', 'TANK', 'RADAR', 'NEST', 'MUNITIE')    # tekens met FLAG_TARGET (gfx.py)
# soorten opdracht (het spel: doel.asm)
DOEL = {'VERNIETIG_ALLES': 0, 'BEVRIJD': 1, 'VLAG': 2, 'VERNIETIG': 3, 'HOUD': 4, 'VEROVER': 5}
PAL_GROEN = (5, 13, 9, 7)          # $d021, $d022, $d023, kleur van de kogels van het team
PAL_WOESTIJN = (7, 1, 9, 0)        # zand, licht (zon), donker (schaduw, sporen); zwarte kogels (geel valt weg)
PAL_SNEEUW = (15, 1, 11, 0)        # sneeuw (lichtgrijs), wit in de zon, donkergrijs (schaduw, sporen)
PAL_STAD = (12, 15, 11, 7)         # grijs puin, lichtgrijs stof, donkergrijs (schaduw, asfalt); gele kogels
PAL_EILAND = (7, 13, 9, 0)         # zandstrand, lichtgroen (palmen in de zon), donkerbruin; zwarte kogels
PAL_MODDER = (9, 8, 11, 7)         # modder, oranjebruin, donkergrijs (schaduw, het pad)
PAL_BUNKER = (12, 15, 11, 7)       # beton grijs, lichtgrijs, donkergrijs (de gangen)
PAL_SPOOR = (12, 15, 9, 7)         # grind, lichtgrijs, donkerbruin (bielzen)
PAL_MARS = (2, 10, 9, 3)           # rood stof, lichtrood (zon), bruin (schaduw, sporen); cyaan lasers
# per missie ook: 'cram' (vierde kleur, 0-7: water, vuur, bakstenen; standaard blauw) en 'kleding' (uniform team,
# uniform vijand, $d026: schaduw/laarzen/geweer van alle soldaten)
KLEDING = (8, 12, 0)


class Map:
    def __init__(self, seed):
        self.kind = [['g'] * W for _ in range(H)]       # g gras, p pad, w water, b brug, o object, h hek, t hoog gras
        self.tile = [[None] * W for _ in range(H)]
        self.keep = [[False] * W for _ in range(H)]     # hier geen verspreide objecten
        self.rng = random.Random(seed)
        self.hill = None                                 # (cx, cy, r): een heuvel, licht van linksboven

    def inside(self, x, y):
        return 0 <= x < W and 0 <= y < H

    def keepout(self, x0, y0, x1, y1):
        for y in range(max(0, y0), min(H, y1 + 1)):
            for x in range(max(0, x0), min(W, x1 + 1)):
                self.keep[y][x] = True

    def path(self, pts, width=2):
        for (ax, ay), (bx, by) in zip(pts, pts[1:]):
            n = max(abs(bx - ax), abs(by - ay)) * 2 + 1
            for i in range(n + 1):
                x = ax + (bx - ax) * i / n
                y = ay + (by - ay) * i / n
                for dy in range(width):
                    for dx in range(width):
                        xx, yy = int(round(x)) + dx, int(round(y)) + dy
                        if self.inside(xx, yy) and self.kind[yy][xx] in 'gt':
                            self.kind[yy][xx] = 'p'
                        self.keepout(xx - 1, yy - 1, xx + 1, yy + 1)

    def river(self, yc, amp, period, width):
        for x in range(W):
            c = yc + amp * math.sin(x / period)
            for y in range(int(round(c - width / 2)), int(round(c + width / 2))):
                if self.inside(x, y):
                    self.kind[y][x] = 'w'
                    self.keepout(x - 1, y - 2, x + 1, y + 1)

    def pond(self, cx, cy, rx, ry):
        for y in range(H):
            for x in range(W):
                if ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1:
                    self.kind[y][x] = 'w'
        self.keepout(int(cx - rx - 1), int(cy - ry - 2), int(cx + rx + 1), int(cy + ry + 1))

    def bridge(self, x0, y0, y1):
        for y in range(y0, y1 + 1):
            for i, part in enumerate(('BRUG_L', 'BRUG_M', 'BRUG_R')):
                self.kind[y][x0 + i] = 'b'
                self.tile[y][x0 + i] = part

    def free(self, x, y, w, h):
        return all(self.inside(x + i, y + j) and self.kind[y + j][x + i] in 'gt' and self.tile[y + j][x + i] is None
                   for j in range(h) for i in range(w))

    def put(self, name, x, y, force=False):
        w, h = OBJ[name]
        if not force and not self.free(x, y, w, h):
            return False
        for j in range(h):
            for i in range(w):
                self.kind[y + j][x + i] = 'o'
                self.tile[y + j][x + i] = f'{name}_{i}_{j}' if f'{name}_{i}_{j}' in codes else name
        return True

    def sandbags(self, x, y, n):
        for i in range(n):
            self.kind[y][x + i] = 'o'
            self.tile[y][x + i] = 'ZAK_L' if i == 0 else ('ZAK_R' if i == n - 1 else 'ZAK_M')

    def wall(self, pts, gaps=(), broken=0.0):
        """muur (de stad) langs rechte stukken; de tekens volgen de buren (MUUR0-15). broken: kans op een gat
        (hoeken en de stukken ernaast blijven staan; nooit twee gaten naast elkaar)"""
        keep = set()
        for (px, py) in pts:
            keep |= {(px + dx, py + dy) for dx in (-1, 0, 1) for dy in (-1, 0, 1)}
        prev_gap = False
        for (ax, ay), (bx, by) in zip(pts, pts[1:]):
            for i in range(max(abs(bx - ax), abs(by - ay)) + 1):
                x = ax + (0 if bx == ax else (1 if bx > ax else -1)) * i
                y = ay + (0 if by == ay else (1 if by > ay else -1)) * i
                gap = (x, y) not in keep and not prev_gap and self.rng.random() < broken
                prev_gap = gap
                if (x, y) not in gaps and not gap and self.inside(x, y):
                    self.kind[y][x], self.tile[y][x] = 'm', None
        xs, ys = [p[0] for p in pts], [p[1] for p in pts]
        self.keepout(min(xs) - 1, min(ys) - 1, max(xs) + 1, max(ys) + 1)

    def runway(self, y0, x0, x1):
        """landingsbaan van 5 rijen over een pad: randen met lampjes, middenstreep, drempels"""
        for x in range(x0, x1 + 1):
            for j, n in enumerate(('BAANN_0_0', 'BAAN', 'BAAN_STREEP' if x % 2 else 'BAAN', 'BAAN', 'BAANZ_0_0')):
                if j == 0 and self.kind[y0 - 1][x] == 'p' or j == 4 and self.kind[y0 + 5][x] == 'p':
                    n = 'BAAN'                                   # waar een taxibaan aansluit
                if x in (x0 + 2, x1 - 2) and j in (1, 2, 3):
                    n = 'BAAN_KOP'
                self.tile[y0 + j][x] = n

    def pipe(self, pts):
        """pijpleiding langs rechte stukken (horizontaal met flenzen, verticaal); niet over een pad"""
        for (ax, ay), (bx, by) in zip(pts, pts[1:]):
            for i in range(max(abs(bx - ax), abs(by - ay)) + 1):
                x = ax + (0 if bx == ax else (1 if bx > ax else -1)) * i
                y = ay + (0 if by == ay else (1 if by > ay else -1)) * i
                if self.inside(x, y) and self.kind[y][x] in 'gt' and self.tile[y][x] is None:
                    self.kind[y][x] = 'o'
                    self.tile[y][x] = 'PIJPV' if ax == bx else ('PIJPF' if x % 5 == 0 else 'PIJP')

    def reeds(self, chance):
        """riet op vrij gras naast het water"""
        for y in range(H):
            for x in range(W):
                if self.kind[y][x] == 'g' and self.tile[y][x] is None and \
                        any(self.inside(x + dx, y + dy) and self.kind[y + dy][x + dx] == 'w'
                            for dx, dy in ((0, -1), (1, 0), (0, 1), (-1, 0))) and self.rng.random() < chance:
                    self.kind[y][x], self.tile[y][x] = 'o', 'RIET'

    def boat(self, x0, x1):
        """een roeiboot op open water (de buren blijven water, dus geen oevers om de boot)"""
        for x in range(x0, x1):
            for y in range(H):
                if all(self.inside(x + i, y + j) and self.kind[y + j][x + i] == 'w' and self.tile[y + j][x + i] is None
                       for i in range(-1, 4) for j in (-1, 0, 1)):
                    for i in range(3):
                        self.tile[y][x + i] = f'BOOT_{i}_0'
                    return x, y
        raise AssertionError('geen plek voor een boot')

    def fence(self, x0, y0, x1, y1, gaps=()):
        for x in range(x0, x1 + 1):
            for y in (y0, y1):
                if (x, y) not in gaps:
                    self.kind[y][x] = 'h'
                    self.tile[y][x] = 'HEK'
        for y in range(y0 + 1, y1):
            for x in (x0, x1):
                if (x, y) not in gaps:
                    self.kind[y][x] = 'h'
                    self.tile[y][x] = 'HEKV'

    def scatter(self, name, count, x0=0, y0=0, x1=W - 1, y1=H - 1, spacing=1):
        w, h = OBJ[name]
        placed, tries = 0, 0
        while placed < count and tries < count * 200:
            tries += 1
            x, y = self.rng.randint(x0, x1 - w + 1), self.rng.randint(y0, y1 - h + 1)
            if any(self.keep[y + j][x + i] for j in range(h) for i in range(w)):
                continue
            if not self.free(x, y, w, h):
                continue
            around = [(x + i, y + j) for j in range(-spacing, h + spacing) for i in range(-spacing, w + spacing)]
            if any(self.inside(a, b) and self.kind[b][a] == 'o' for a, b in around):
                continue
            self.put(name, x, y)
            placed += 1
        return placed

    def flag(self, x, y, kind):
        """vlaggenmast: kind V vijand, E eigen, M lege mast. (x, y) is de top van de stok, de voet staat eronder;
        rechts naast de top wappert het doek (daar kun je onderdoor lopen)"""
        top = {'V': ('VLAGV_0_0', 'VLAGV_1_0'), 'E': ('VLAGE_0_0', 'VLAGE_1_0'), 'M': ('MAST', None)}[kind]
        self.kind[y][x], self.tile[y][x] = 'o', top[0]
        if top[1]:
            self.kind[y][x + 1], self.tile[y][x + 1] = 'f', top[1]
        self.kind[y + 1][x], self.tile[y + 1][x] = 'o', 'MASTVOET'
        self.keepout(x - 1, y - 1, x + 2, y + 2)

    def clearing(self, cx, cy, r):
        """kale aarde (zoals een pad) in een ovaal"""
        for y in range(H):
            for x in range(W):
                if math.hypot((x - cx) / 1.4, y - cy) <= r and self.kind[y][x] in 'gt':
                    self.kind[y][x] = 'p'
        self.keepout(int(cx - r * 1.4 - 1), int(cy - r - 1), int(cx + r * 1.4 + 1), int(cy + r + 1))

    def scatter_near(self, name, count, cx, cy, r, spacing=1):
        """verspreid binnen een ovaal rond (cx, cy), ook waar keepout staat (wel alleen op vrij gras)"""
        w, h = OBJ[name]
        placed, tries = 0, 0
        while placed < count and tries < count * 300:
            tries += 1
            x, y = self.rng.randint(int(cx - r * 1.4), int(cx + r * 1.4)), self.rng.randint(cy - r, cy + r)
            if math.hypot((x - cx) / 1.4, y - cy) > r or not self.free(x, y, w, h):
                continue
            around = [(x + i, y + j) for j in range(-spacing, h + spacing) for i in range(-spacing, w + spacing)]
            if any(self.inside(a, b) and self.kind[b][a] in 'opf' for a, b in around):
                continue
            self.put(name, x, y)
            placed += 1
        return placed

    def tallgrass(self, cx, cy, r):
        for y in range(H):
            for x in range(W):
                if math.hypot((x - cx) / 1.5, y - cy) <= r and self.kind[y][x] == 'g' and self.rng.random() < 0.8:
                    self.kind[y][x] = 't'

    def grass_level(self):
        """vlekken gras op grotere schaal: 0 gewoon, 1 donker (dik, in de schaduw), 2 licht (droog, in de zon).
        Ruis op twee schalen; rond bomen en struiken is het gras donkerder."""
        r = random.Random(self.rng.random())
        def octave(step):
            gw, gh = W // step + 2, H // step + 2
            g = [[r.random() for _ in range(gw)] for _ in range(gh)]
            def f(x, y):
                fx, fy = x / step, y / step
                ix, iy = int(fx), int(fy)
                tx, ty = fx - ix, fy - iy
                tx, ty = tx * tx * (3 - 2 * tx), ty * ty * (3 - 2 * ty)
                a = g[iy][ix] * (1 - tx) + g[iy][ix + 1] * tx
                b = g[iy + 1][ix] * (1 - tx) + g[iy + 1][ix + 1] * tx
                return a * (1 - ty) + b * ty
            return f
        o1, o2 = octave(9), octave(4)
        shade = [[0.0] * W for _ in range(H)]
        for y in range(H):
            for x in range(W):
                t = self.tile[y][x] or ''
                if t.startswith(('BOOM', 'DEN', 'STRUIK', 'PALM')):
                    for dy in range(-1, 3):
                        for dx in range(-1, 3):
                            if self.inside(x + dx, y + dy):
                                shade[y + dy][x + dx] = 0.22
        lvl = [[0] * W for _ in range(H)]
        for y in range(H):
            for x in range(W):
                n = o1(x, y) * 0.7 + o2(x, y) * 0.3 + shade[y][x]
                lvl[y][x] = 1 if n > 0.64 else (2 if n < 0.36 else 0)
                if self.hill:                       # heuvel: de helling naar linksboven in de zon, rechtsonder schaduw
                    hx, hy, hr = self.hill
                    dx, dy = (x - hx) / 1.4, y - hy
                    d = math.hypot(dx, dy)
                    if 0.3 * hr < d <= hr:
                        lit = -(dx + dy) / (d * 1.414)
                        lvl[y][x] = 2 if lit > 0.25 else (1 if lit < -0.25 else lvl[y][x])
        return lvl

    def render(self):
        def same(x, y, kinds):
            return not self.inside(x, y) or self.kind[y][x] in kinds
        lvl = self.grass_level()
        out = [[0] * W for _ in range(H)]
        for y in range(H):
            for x in range(W):
                k = self.kind[y][x]
                if self.tile[y][x]:
                    name = self.tile[y][x]
                elif k == 'p':
                    m = sum(b for b, (dx, dy) in ((1, (0, -1)), (2, (1, 0)), (4, (0, 1)), (8, (-1, 0)))
                            if same(x + dx, y + dy, 'pb'))
                    name = f'PAD{m}'
                elif k == 'w':
                    m = sum(b for b, (dx, dy) in ((1, (0, -1)), (2, (1, 0)), (4, (0, 1)), (8, (-1, 0)))
                            if same(x + dx, y + dy, 'wb'))
                    name = f'WATER{m}'
                    if m == 15:                     # open water: een van vier varianten, vast per plek
                        name += ('', 'B', 'C', 'D')[(x * 7 + y * 13 + (x * y) % 5) % 4]
                elif k == 'm':
                    m = sum(b for b, (dx, dy) in ((1, (0, -1)), (2, (1, 0)), (4, (0, 1)), (8, (-1, 0)))
                            if self.inside(x + dx, y + dy) and self.kind[y + dy][x + dx] == 'm')
                    name = f'MUUR{m}'
                elif k == 'f':
                    name = self.tile[y][x]
                elif k == 't':
                    name = f'HOOGGRAS{(x + y) & 1}'
                else:                       # merkteken; de variant kiest het spel bij het uitpakken (grassify)
                    name = ('GRAS0', 'GRASD0', 'GRASL0')[lvl[y][x]]
                out[y][x] = codes[name]
        return out


def m_oefen():
    m = Map(1)
    m.keepout(2, 40, 16, 47)
    m.path([(7, 47), (10, 40), (20, 34), (27, 26), (38, 20), (46, 12), (50, 4), (51, 0)])
    m.pond(46, 34, 6, 3.2)
    m.sandbags(22, 12, 6)
    m.put('KRAT', 30, 9, True); m.put('KRAT', 31, 9, True); m.put('KRAT', 30, 10, True)
    m.put('HUT', 12, 4, True)
    m.keepout(10, 2, 18, 9)
    m.tallgrass(26, 40, 5); m.tallgrass(54, 22, 4)
    m.scatter('BOOM', 10, spacing=2)
    m.scatter('BOOM2', 5, spacing=2)
    m.scatter('DEN', 9, spacing=1)
    m.scatter('BOOMPJE', 8, spacing=1)
    m.scatter('STRUIK', 18)
    m.scatter('ROTS', 6, spacing=1)
    m.scatter('STEEN', 12)
    return m, dict(naam='OEFENTERREIN', won=('HET GEBIED IS VRIJ. GOED GEDAAN.', 'THE AREA IS CLEAR. WELL DONE.'), start=(13, 44), vijanden=8, vuur=90,
                   spawns=[(40, 6), (20, 8), (56, 18), (8, 20), (32, 16), (58, 40)],
                   brief=['VIJANDELIJKE VERKENNERS ZIJN OP', 'ONS OEFENTERREIN GEZIEN.',
                          'ZOEK ZE OP EN SCHAKEL ZE UIT.'],
                   en=('TRAINING GROUND', ['ENEMY SCOUTS HAVE BEEN SPOTTED ON', 'OUR TRAINING GROUND.',
                                         'TRACK THEM DOWN AND TAKE THEM OUT.']))


def m_rivier():
    m = Map(2)
    m.keepout(24, 40, 40, 47)
    m.river(23, 2.2, 8, 4)
    m.bridge(30, 18, 28)
    m.path([(31, 47), (31, 29)], 2)
    m.path([(31, 17), (30, 10), (24, 4), (20, 0)], 2)
    m.path([(32, 12), (44, 8), (56, 6), (63, 6)], 2)
    m.sandbags(23, 14, 6); m.sandbags(35, 14, 6)
    m.put('KRAT', 26, 12, True); m.put('KRAT', 37, 12, True)
    m.tallgrass(12, 36, 6); m.tallgrass(50, 38, 5)
    m.scatter('PALM', 14, 0, 0, 63, 16, spacing=1)
    m.scatter('BOOM', 7, spacing=2)
    m.scatter('BOOM2', 4, spacing=2)
    m.scatter('BOOMPJE', 10, spacing=1)
    m.scatter('STRUIK', 20)
    m.scatter('ROTS', 5, spacing=1)
    m.scatter('STEEN', 10)
    m.boat(6, 20); m.boat(44, 60)
    m.reeds(0.22)
    return m, dict(naam='DE RIVIER', won=('HET GEBIED IS VRIJ. GOED GEDAAN.', 'THE AREA IS CLEAR. WELL DONE.'), start=(36, 44), vijanden=10, vuur=75,
                   spawns=[(10, 6), (28, 4), (50, 10), (58, 15), (16, 14), (44, 15), (56, 34)],
                   brief=['DE VIJAND HOUDT DE BRUG BEZET.', 'STEEK DE RIVIER OVER EN MAAK',
                          'DE NOORDOEVER VRIJ.'],
                   en=('THE RIVER', ['THE ENEMY HOLDS THE BRIDGE.', 'CROSS THE RIVER AND CLEAR',
                                   'THE NORTH BANK.']))


def m_kamp():
    m = Map(3)
    m.keepout(24, 38, 40, 47)
    m.keepout(13, 2, 51, 19)
    m.fence(14, 2, 50, 19, gaps=[(x, 19) for x in range(30, 34)])
    m.path([(32, 47), (31, 30), (31, 16)], 2)
    m.path([(18, 12), (46, 12)], 2)
    for (hx, hy) in ((17, 4), (25, 4), (39, 4), (45, 4), (18, 14)):
        m.put('HUT', hx, hy, True)
    m.sandbags(36, 16, 5); m.sandbags(23, 16, 4)
    for (kx, ky) in ((34, 6), (35, 6), (34, 7), (44, 15), (45, 15)):
        m.put('KRAT', kx, ky, True)
    m.pond(7, 30, 4, 6)
    m.put('TOREN', 25, 20, True); m.put('TOREN', 37, 20, True)          # aan weerszijden van de poort
    m.put('TENT', 21, 8, True); m.put('TENT', 39, 8, True)
    m.put('VATEN', 47, 8, True); m.put('VATEN', 16, 9, True)
    m.keepout(24, 19, 39, 24)
    m.tallgrass(52, 30, 6)
    m.scatter('PALM', 12, 0, 0, 63, 47, spacing=1)
    m.scatter('BOOM', 8, spacing=2)
    m.scatter('DEN', 8, spacing=1)
    m.scatter('BOOMPJE', 6, spacing=1)
    m.scatter('STRUIK', 16)
    m.scatter('ROTS', 6, spacing=1)
    m.scatter('STEEN', 8)
    return m, dict(naam='HET KAMP', won=('HET GEBIED IS VRIJ. GOED GEDAAN.', 'THE AREA IS CLEAR. WELL DONE.'), start=(36, 44), vijanden=14, vuur=60,
                   spawns=[(20, 9), (30, 8), (42, 9), (36, 14), (24, 15), (8, 20), (56, 26)],
                   brief=['ONS DOEL: HET VIJANDELIJKE KAMP.', 'ZE ZIJN MET VELEN. BLIJF IN',
                          'BEWEGING EN BLIJF BIJ ELKAAR.'],
                   en=('THE CAMP', ['OUR TARGET: THE ENEMY CAMP.', 'THEY ARE MANY. KEEP MOVING',
                                  'AND STAY TOGETHER.']))


def wreck_plane(x, y, s='SCHROOTB'):
    """een kapot vliegtuig (4 x 3): schroot in een kruis, gras eromheen; SCHROOTB brandt, SCHROOTS rookt"""
    rows = [('GRAS0', f'{s}_1_0', f'{s}_2_0', 'GRAS0'),
            (f'{s}_0_0', f'{s}_1_0', f'{s}_2_0', f'{s}_3_0'),
            ('GRAS0', f'{s}_3_0', f'{s}_0_0', 'GRAS0')]
    return [(x + i, y + j, t) for j, row in enumerate(rows) for i, t in enumerate(row)]


def wreck_tank(x, y, s='SCHROOTB'):
    return [(x, y, f'{s}_1_0'), (x + 1, y, f'{s}_2_0'), (x, y + 1, f'{s}_3_0'), (x + 1, y + 1, f'{s}_0_0')]


def wreck_radar(x, y):
    return [(x + i, y + j, t) for j, row in enumerate((('GRAS0', 'SCHROOTS_3_0', 'GRAS0'),
                                                         ('SCHROOTS_0_0', 'SCHROOTS_1_0', 'SCHROOTS_2_0'),
                                                         ('GRAS0', 'SCHROOTS_3_0', 'GRAS0')))
            for i, t in enumerate(row)]


def wreck_nest(x, y):
    return [(x, y, 'PUIN_0_0'), (x + 1, y, 'PUIN_1_0'), (x, y + 1, 'PUIN1'), (x + 1, y + 1, 'KRATER')]


def jungle(m, bomen=8, palmen=8, dennen=4, struiken=16):
    m.scatter('BOOM', bomen, spacing=2)
    m.scatter('BOOM2', bomen // 2, spacing=2)
    m.scatter('PALM', palmen, spacing=1)
    m.scatter('DEN', dennen, spacing=1)
    m.scatter('BOOMPJE', 6, spacing=1)
    m.scatter('STRUIK', struiken)
    m.scatter('ROTS', 4, spacing=1)
    m.scatter('STEEN', 8)


def m_gijzelaars():
    m = Map(4)
    m.keepout(26, 38, 44, 47)
    m.flag(41, 41, 'E')                                  # de landingsplaats (LZ): onze vlag
    m.keepout(13, 1, 51, 20)
    m.fence(14, 2, 50, 19, gaps=[(x, 19) for x in range(30, 34)])
    m.path([(32, 47), (31, 30), (31, 11)], 2)
    m.put('KOOI', 30, 8, True)
    for (hx, hy) in ((17, 4), (43, 4), (17, 13), (43, 13)):
        m.put('HUT', hx, hy, True)
    m.sandbags(24, 15, 4); m.sandbags(36, 15, 4)
    for (kx, ky) in ((25, 5), (26, 5), (37, 6), (38, 6)):
        m.put('KRAT', kx, ky, True)
    m.put('TOREN', 25, 20, True); m.put('TOREN', 37, 20, True)          # aan weerszijden van de poort
    m.put('TENT', 21, 9, True); m.put('TENT', 38, 9, True)
    m.put('VUUR', 35, 11, True); m.put('VUUR', 26, 13, True)            # kampvuren (geel: geen water hier)
    m.put('VATEN', 21, 5, True); m.put('VATEN', 42, 8, True)
    m.keepout(24, 19, 39, 24)
    m.tallgrass(10, 32, 6); m.tallgrass(54, 34, 5)
    jungle(m)
    return m, dict(naam='DE GIJZELAARS', start=(36, 44), vijanden=12, vuur=70, doel='BEVRIJD', A=(31, 11), B=(37, 43),
                   cram=7,
                   patchA=[(30 + i, 9, f'KOOIOPEN_{i}_0') for i in range(3)],
                   spawns=[(20, 9), (40, 9), (25, 17), (39, 17), (8, 24), (56, 24), (18, 34), (48, 31)],
                   brief=['TWEE PILOTEN ZITTEN GEVANGEN IN EEN', 'KOOI IN HET KAMP IN HET NOORDEN.',
                          'BEVRIJD ZE EN BRENG ZE NAAR DE LZ.'],
                   msg=('GIJZELAARS VRIJ! TERUG NAAR DE LZ!', 'HOSTAGES FREED! BACK TO THE LZ!'),
                   won=('DE GIJZELAARS ZIJN IN VEILIGHEID.', 'THE HOSTAGES ARE SAFE. GOOD WORK.'),
                   en=('THE HOSTAGES', ['TWO PILOTS ARE HELD IN A CAGE IN', 'THE ENEMY CAMP TO THE NORTH.',
                                        'FREE THEM AND BRING THEM TO THE LZ.']))


def m_vlag():
    m = Map(5)
    m.keepout(26, 38, 44, 47)
    m.flag(40, 41, 'E')                                  # onze basis
    m.river(27, 1.8, 7, 4)
    m.bridge(14, 23, 31)
    m.bridge(46, 22, 31)
    m.path([(36, 47), (36, 37), (15, 35), (15, 32)], 2)
    m.path([(15, 22), (17, 14), (30, 10), (42, 8)], 2)
    m.path([(36, 37), (47, 34), (47, 32)], 2)
    m.path([(47, 21), (47, 11)], 2)
    m.flag(46, 5, 'V')                                   # hun vlag, achter zandzakken
    m.sandbags(41, 3, 3); m.sandbags(51, 3, 3); m.sandbags(41, 9, 3); m.sandbags(51, 9, 3)
    m.put('HUT', 55, 2, True); m.put('HUT', 34, 2, True)
    for (kx, ky) in ((44, 3), (49, 3), (39, 7)):
        m.put('KRAT', kx, ky, True)
    m.put('TOREN', 57, 7, True); m.put('TOREN', 35, 9, True)
    m.put('TENT', 52, 11, True)
    m.put('VATEN', 50, 6, True); m.put('VATEN', 38, 5, True)
    m.keepout(36, 1, 60, 13)
    m.tallgrass(8, 40, 5); m.tallgrass(56, 40, 5)
    m.scatter('PALM', 10, 0, 0, 63, 22, spacing=1)
    jungle(m)
    m.boat(22, 40)
    m.reeds(0.18)
    return m, dict(naam='VEROVER DE VLAG', start=(33, 44), vijanden=12, vuur=70, doel='VLAG', A=(47, 8), B=(38, 43),
                   patchA=[(46, 5, 'MAST'), (47, 5, 'GRAS0')],
                   spawns=[(38, 6), (56, 8), (24, 12), (8, 14), (58, 18), (30, 20), (6, 36), (56, 36)],
                   brief=['DE VIJANDELIJKE VLAG WAPPERT IN', 'HUN BASIS AAN DE OVERKANT. PAK DE',
                          'VLAG EN BRENG HEM NAAR ONZE BASIS.'],
                   msg=('VLAG BUIT! TERUG NAAR DE BASIS!', 'FLAG TAKEN! BACK TO BASE!'),
                   won=('DE VIJANDELIJKE VLAG IS VAN ONS.', 'THE ENEMY FLAG IS OURS.'),
                   en=('CAPTURE THE FLAG', ['THE ENEMY FLAG FLIES OVER THEIR', 'BASE ACROSS THE RIVER. GRAB IT',
                                            'AND BRING IT BACK TO OUR BASE.']))


def m_vliegveld():
    m = Map(6)
    m.keepout(26, 38, 44, 47)
    m.path([(2, 20), (61, 20)], 5)                       # de landingsbaan
    m.path([(36, 47), (36, 25)], 2)
    m.path([(30, 19), (30, 11)], 2)
    m.runway(20, 2, 63)
    m.put('HANGAAR', 20, 5, True); m.put('HANGAAR', 36, 5, True)
    m.put('WINDZAK', 58, 18, True)
    m.put('VATEN', 58, 11, True); m.put('VATEN', 43, 9, True); m.put('VATEN', 25, 9, True)    # niet tussen baan en doelwit
    m.keepout(4, 10, 60, 19)                             # het platform: vrij schootsveld
    planes = [(10, 14), (19, 14), (39, 14)]
    tanks = [(50, 13), (54, 13)]
    for (x, y) in planes:
        m.put('VLIEGTUIG', x, y, True)
    for (x, y) in tanks:
        m.put('TANK', x, y, True)
    m.put('HUT', 6, 5, True); m.put('HUT', 12, 5, True); m.put('HUT', 28, 6, True); m.put('HUT', 46, 5, True)
    m.sandbags(14, 27, 4); m.sandbags(46, 27, 4); m.sandbags(27, 27, 3)
    for (kx, ky) in ((49, 11), (50, 11), (57, 14)):
        m.put('KRAT', kx, ky, True)
    m.tallgrass(10, 36, 6); m.tallgrass(54, 36, 5)
    jungle(m, bomen=10, palmen=10)
    tg = [(x, y, 4, 3, 10, wreck_plane(x, y)) for (x, y) in planes] + \
         [(x, y, 2, 2, 6, wreck_tank(x, y)) for (x, y) in tanks]
    return m, dict(naam='HET VLIEGVELD', start=(32, 44), vijanden=14, vuur=70, doel='VERNIETIG', doelen=tg, cram=7,
                   spawns=[(4, 10), (24, 10), (58, 10), (8, 29), (56, 29), (22, 30), (44, 31)],
                   brief=['VANAF DIT VLIEGVELD BESTOOKT DE', 'VIJAND ONS. VERNIETIG DE DRIE',
                          'VLIEGTUIGEN EN BEIDE BRANDSTOFTANKS.'],
                   won=('HET VLIEGVELD IS UITGESCHAKELD.', 'THE AIRFIELD IS OUT OF ACTION.'),
                   en=('THE AIRFIELD', ['THE ENEMY BOMBS US FROM THIS', 'AIRFIELD. DESTROY THE THREE PLANES',
                                        'AND BOTH FUEL TANKS.']))


def m_heuvel():
    m = Map(7)
    m.keepout(26, 38, 44, 47)
    m.hill = (32, 16, 13)
    m.clearing(32, 16, 3)                                # kale top
    m.flag(32, 10, 'M')                                  # lege mast: bij winst gaat onze vlag omhoog
    m.sandbags(25, 12, 3); m.sandbags(37, 12, 3); m.sandbags(24, 20, 3); m.sandbags(38, 20, 3)
    m.path([(36, 47), (36, 38), (29, 31), (33, 25), (32, 19)], 2)
    m.keepout(12, 1, 52, 30)                             # de heuvel: alleen kraters en stronken
    m.put('BUNKER', 31, 13, True)
    for (x0, x1, y) in ((19, 28, 23), (36, 45, 23), (22, 29, 7), (35, 42, 7)):   # loopgraven
        for x in range(x0, x1 + 1):
            if m.kind[y][x] in 'gt':
                m.kind[y][x] = 'o'
                m.tile[y][x] = 'GRAAF_L' if x == x0 else ('GRAAF_R' if x == x1 else 'GRAAF')
    for (x0, x1, y) in ((13, 24, 27), (40, 51, 27)):                            # prikkeldraad, met gaten
        for x in range(x0, x1 + 1):
            if m.kind[y][x] in 'gt' and x % 6 != 3:
                m.kind[y][x], m.tile[y][x] = 'o', 'DRAAD'
    m.scatter_near('KRATERG', 4, 32, 16, 12)
    m.scatter_near('DOODBOOM', 5, 32, 16, 13)
    m.scatter_near('HELMKRUIS', 4, 32, 18, 10)
    m.scatter_near('VUUR', 3, 32, 16, 11)
    m.scatter_near('KRATER', 16, 32, 16, 12)
    m.scatter_near('KRATER2', 14, 32, 16, 12)
    m.scatter_near('STOMP', 16, 32, 16, 12, spacing=1)
    m.scatter_near('STRUIK', 6, 32, 16, 12)
    m.tallgrass(8, 36, 6); m.tallgrass(56, 38, 6)
    jungle(m, bomen=10, palmen=6, dennen=6)
    return m, dict(naam='HAMBURGER HILL', start=(32, 44), vijanden=40, vuur=65, doel='HOUD', A=(32, 16), houd=30,
                   cram=7,
                   patchA=[(32, 10, 'VLAGE_0_0'), (33, 10, 'VLAGE_1_0')],
                   spawns=[(8, 6), (56, 6), (6, 20), (58, 20), (16, 30), (50, 30), (22, 4), (44, 4)],
                   brief=['DE VIJAND ZIT INGEGRAVEN OP DE TOP', 'VAN DE HEUVEL. VEROVER DE TOP EN',
                          'HOUD HEM 30 SECONDEN VAST.'],
                   msg=('DE TOP IS VAN ONS. HOUD VOL!', 'THE TOP IS OURS. HOLD ON!'),
                   won=('DE HEUVEL IS IN ONZE HANDEN.', 'THE HILL IS IN OUR HANDS.'),
                   en=('HAMBURGER HILL', ['THE ENEMY IS DUG IN ON TOP OF THE', 'HILL. TAKE THE HILLTOP AND HOLD',
                                          'IT FOR 30 SECONDS.']))


def m_olie():
    m = Map(8)
    m.keepout(26, 38, 44, 47)
    m.put('BOORTOREN', 30, 5, True)
    m.put('TANK', 36, 5, True); m.put('TANK', 39, 7, True); m.put('TANK', 24, 6, True)
    m.sandbags(25, 12, 4); m.sandbags(35, 12, 4); m.sandbags(19, 17, 3); m.sandbags(42, 17, 3)
    for (kx, ky) in ((36, 9), (37, 9), (23, 10), (44, 4), (45, 4)):
        m.put('KRAT', kx, ky, True)
    m.path([(34, 47), (33, 32), (31, 20), (31, 9)], 2)  # bandensporen naar de bron
    m.path([(31, 20), (12, 24), (4, 30)], 2)
    m.keepout(18, 2, 48, 20)
    m.pond(9, 36, 4, 2.5)                                # een oase
    m.put('FAKKEL', 27, 3, True)
    for (jx, jy) in ((45, 24), (52, 33), (16, 16)):
        m.put('JAKNIKKER', jx, jy, True)
        m.keepout(jx - 1, jy - 1, jx + 3, jy + 2)
    m.pipe([(40, 11), (63, 11)]); m.pipe([(46, 12), (46, 23)]); m.pipe([(53, 12), (53, 32)])
    m.pipe([(17, 18), (17, 26)])
    m.put('VATEN', 41, 6, True); m.put('VATEN', 34, 8, True); m.put('VATEN', 22, 8, True)
    m.scatter('PALM', 6, 2, 28, 20, 44, spacing=1)
    m.scatter('ROTS', 12, spacing=2)
    m.scatter('STEEN', 24)
    m.scatter('STRUIK', 8)
    m.scatter('JEEP', 2, spacing=2)
    m.scatter('DUIN', 26, spacing=1)
    m.scatter('DUIN2', 26, spacing=1)
    return m, dict(naam='OPERATIE WOESTIJNSTORM', start=(37, 44), vijanden=14, vuur=60, doel='VEROVER', A=(31, 10),
                   pal=PAL_WOESTIJN,
                   spawns=[(20, 4), (46, 8), (14, 14), (50, 14), (8, 22), (56, 24), (24, 26), (44, 30)],
                   brief=['DE VIJAND HEEFT DE OLIEBRON IN DE', 'WOESTIJN BEZET. SCHAKEL DE BEWAKING',
                          'UIT EN NEEM DE OLIEBRON IN.'],
                   msg=('BEWAKING UIT! NAAR DE OLIEBRON!', 'GUARDS DOWN! TAKE THE OIL WELL!'),
                   won=('DE OLIEBRON IS IN ONZE HANDEN.', 'THE OIL WELL IS OURS.'),
                   en=('OPERATION DESERT STORM', ['THE ENEMY HAS SEIZED THE OIL WELL', 'IN THE DESERT. TAKE OUT THE',
                                        'GUARDS AND CAPTURE THE WELL.']))


def m_sneeuw():
    m = Map(9)
    m.keepout(26, 38, 44, 47)
    m.pond(13, 27, 7, 4)                                 # bevroren meer (cyaan ijs: draagt niet)
    m.keepout(19, 1, 47, 15)
    m.fence(20, 1, 46, 14, gaps=[(x, 14) for x in range(31, 35)] + [(x, y) for x in (20, 46) for y in range(6, 10)])
    m.path([(33, 47), (33, 30), (32, 20), (32, 13)], 2)
    radars = [(22, 2), (41, 2)]
    tanks = [(29, 3), (35, 3)]
    for (x, y) in radars:
        m.put('RADAR', x, y, True)
    for (x, y) in tanks:
        m.put('TANK', x, y, True)
    m.put('ANTENNE', 32, 2, True)
    m.put('BARAK', 25, 9, True); m.put('BARAK', 37, 9, True)   # tussen de doelen: vrij schootsveld van onderen
    m.sandbags(26, 12, 3); m.sandbags(37, 12, 3)
    m.put('VATEN', 27, 6, True); m.put('VATEN', 38, 6, True)
    m.put('TOREN', 47, 15, True); m.put('TOREN', 17, 15, True)
    m.tallgrass(52, 34, 5)
    m.scatter('DEN', 24, spacing=1)
    m.scatter('BOOMPJE', 6, spacing=1)
    m.scatter('HOOP', 14, spacing=1)
    m.scatter('ROTS', 6, spacing=1)
    m.scatter('STEEN', 12)
    m.scatter('STRUIK', 8)
    tg = [(x, y, 3, 3, 10, wreck_radar(x, y)) for (x, y) in radars] + \
         [(x, y, 2, 2, 6, wreck_tank(x, y, 'SCHROOTS')) for (x, y) in tanks]
    return m, dict(naam='OPERATIE IJSBEER', start=(36, 44), vijanden=16, vuur=65, doel='VERNIETIG', doelen=tg,
                   pal=PAL_SNEEUW, cram=3, kleding=(1, 12, 11),
                   spawns=[(6, 6), (56, 6), (10, 18), (54, 20), (24, 22), (44, 24), (6, 38), (58, 38)],
                   brief=['DIEP IN DE SNEEUW LUISTERT DE', 'VIJAND ONS AF. BLAAS DE TWEE',
                          'RADARSCHOTELS EN DE TANKS OP.'],
                   won=('DE RADARPOST IS UITGESCHAKELD.', 'THE RADAR STATION IS DOWN.'),
                   en=('OPERATION POLAR BEAR', ['DEEP IN THE SNOW THE ENEMY IS', 'LISTENING IN. BLOW UP BOTH',
                                              'RADAR DISHES AND THE FUEL TANKS.']))


def m_stad():
    m = Map(10)
    m.keepout(26, 38, 44, 47)
    m.path([(0, 21), (63, 21)], 3)                       # de straten
    m.path([(31, 0), (31, 47)], 3)
    m.path([(0, 9), (30, 9)], 2)
    m.path([(34, 34), (63, 34)], 2)
    # kapotte huizenblokken (muren met gaten)
    m.wall([(3, 2), (14, 2), (14, 7)], gaps=[(9, 2)], broken=0.4)
    m.wall([(3, 2), (3, 7)], broken=0.4)
    m.wall([(3, 12), (12, 12), (12, 18), (5, 18)], gaps=[(12, 15)], broken=0.4)
    m.wall([(18, 12), (27, 12), (27, 18)], gaps=[(22, 12)], broken=0.4)
    m.wall([(18, 12), (18, 17)], broken=0.4)
    m.wall([(17, 2), (27, 2), (27, 6)], gaps=[(21, 2), (22, 2)], broken=0.4)
    m.wall([(36, 2), (48, 2), (48, 8), (44, 8)], gaps=[(42, 2)], broken=0.4)
    m.wall([(36, 2), (36, 12)], gaps=[(36, 7)], broken=0.4)
    m.wall([(52, 3), (61, 3), (61, 16), (55, 16)], gaps=[(61, 9)], broken=0.4)
    m.wall([(38, 13), (47, 13), (47, 18)], gaps=[(43, 13)], broken=0.4)
    m.wall([(36, 26), (46, 26), (46, 31)], gaps=[(40, 26)], broken=0.4)
    m.wall([(50, 26), (60, 26), (60, 31)], broken=0.4)
    m.wall([(50, 26), (50, 31)], gaps=[(50, 29)], broken=0.4)
    m.wall([(4, 26), (14, 26), (14, 33), (8, 33)], gaps=[(14, 29)], broken=0.4)
    m.wall([(4, 26), (4, 30)], broken=0.4)
    m.wall([(18, 27), (26, 27), (26, 32)], gaps=[(22, 27)], broken=0.4)
    m.wall([(5, 38), (15, 38), (15, 44)], gaps=[(10, 38)], broken=0.4)
    m.wall([(48, 38), (58, 38), (58, 45)], gaps=[(53, 38)], broken=0.4)
    snipers = [(7, 4), (55, 6), (21, 14), (52, 28), (9, 28)]
    for (x, y) in snipers:
        m.put('NEST', x, y, True)
        m.keepout(x - 1, y - 1, x + 2, y + 2)
    for (x, y) in ((24, 22), (40, 20), (5, 22), (31, 40), (57, 34)):
        m.put('AUTO', x, y, True)
    m.put('VUUR', 26, 24, True); m.put('VUUR', 43, 22, True); m.put('VUUR', 39, 5, True); m.put('VUUR', 10, 14, True)
    m.put('KRATER', 33, 15, True); m.put('KRATER', 14, 21, True); m.put('KRATER', 50, 21, True)
    m.scatter('PUIN', 26, spacing=1)
    m.scatter('PUIN1', 30, spacing=1)
    m.scatter('KRATER2', 10, spacing=1)
    m.scatter('STOMP', 8, spacing=1)
    m.scatter('VATEN', 5, spacing=1)
    m.scatter('STEEN', 16)
    tg = [(x, y, 2, 2, 4, wreck_nest(x, y), True) for (x, y) in snipers]
    return m, dict(naam='DE RUINES', start=(36, 44), vijanden=12, vuur=65, doel='VERNIETIG', doelen=tg,
                   pal=PAL_STAD, cram=2, kleding=(8, 6, 0),
                   spawns=[(8, 5), (24, 4), (44, 5), (58, 12), (8, 15), (40, 16), (56, 30), (20, 30)],
                   brief=['DE STAD LIGT IN PUIN. IN DE', 'RUINES ZITTEN SLUIPSCHUTTERS.',
                          'ZOEK DEKKING EN SCHAKEL ZE UIT.'],
                   won=('DE STAD IS VRIJ. GOED GEDAAN.', 'THE CITY IS CLEAR. WELL DONE.'),
                   en=('THE RUINS', ['THE CITY LIES IN RUINS. SNIPERS', 'ARE HIDING IN THE RUBBLE.',
                                   'STAY IN COVER AND TAKE THEM OUT.']))


def m_mars():
    m = Map(17)
    m.keepout(26, 38, 44, 47)
    m.put('LANDER', 40, 41, True)                        # onze landingsmodule, naast de start
    radars = [(8, 9), (30, 3), (52, 9)]
    for (x, y) in radars:
        m.put('RADAR', x, y, True)
        m.keepout(x - 2, y - 1, x + 4, y + 6)            # vrij schootsveld van onderen
    m.put('KOEPEL', 18, 2, True); m.put('KOEPEL', 41, 2, True)
    m.keepout(16, 1, 47, 7)
    for x in (13, 23, 37, 47):
        m.put('ZONPANEEL', x, 15, True)
    m.put('VATEN', 25, 7, True); m.put('VATEN', 38, 7, True)
    m.path([(34, 47), (33, 34), (31, 22), (32, 12)], 1)    # sporen van de rovers
    m.path([(32, 22), (12, 18)], 1)
    m.path([(32, 22), (52, 18)], 1)
    m.scatter('KRATERG', 14, spacing=2)
    m.scatter('ROTS', 10, spacing=1)
    m.scatter('KRATER', 34)
    m.scatter('KRATER2', 28)
    m.scatter('STEEN', 24)
    tg = [(x, y, 3, 3, 10, wreck_radar(x, y)) for (x, y) in radars]
    return m, dict(naam='DE RODE PLANEET', start=(36, 44), vijanden=16, vuur=60, doel='VERNIETIG', doelen=tg, alle=True,
                   pal=PAL_MARS, cram=3, kleding=(1, 5, 0), laser=True,
                   spawns=[(6, 20), (58, 20), (20, 12), (44, 12), (10, 32), (54, 32), (22, 26), (44, 26)],
                   brief=['OP MARS ROEPT DE VIJAND VERSTERKING', 'OP. BLAAS DE DRIE ZENDSCHOTELS OP',
                          'EN SCHAKEL ALLE VIJANDEN UIT.'],
                   msg=('SCHOTELS KAPOT! NU DE REST!', 'DISHES DOWN! NOW THE REST!'),
                   won=('MARS IS VAN ONS.', 'MARS IS OURS.'),
                   en=('THE RED PLANET', ['ON MARS THE ENEMY IS CALLING FOR', 'BACKUP. BLOW UP THE THREE DISHES',
                                          'AND TAKE OUT ALL ENEMIES.']))


def pack(data):
    """LZ: c < $80: c+1 letterlijke tekens volgen; c >= $80: kopieer ((c >> 4) & 7) + 3 tekens van positie
    ((c & 15) << 8 | volgende byte) in de al uitgepakte kaart. Gulzig: steeds de langste kopie (3-10)."""
    assert len(data) <= 4096
    out, lit, i = bytearray(), bytearray(), 0

    def flush():
        nonlocal lit
        while lit:
            ch, lit = lit[:128], lit[128:]
            out.append(len(ch) - 1)
            out.extend(ch)
    while i < len(data):
        best, src = 0, 0
        for s in range(i):
            n = 0
            while i + n < len(data) and n < 10 and data[s + n] == data[i + n]:
                n += 1
            if n > best:
                best, src = n, s
                if n == 10:
                    break
        if best >= 3:
            flush()
            out += bytes([0x80 | (best - 3) << 4 | src >> 8, src & 255])
            i += best
        else:
            lit.append(data[i])
            i += 1
    flush()
    return out


def unpack(p):
    out, i = bytearray(), 0
    while i < len(p):
        c = p[i]
        if c < 0x80:
            out += p[i + 1:i + 2 + c]
            i += 2 + c
        else:
            s = (c & 15) << 8 | p[i + 1]
            for k in range(((c >> 4) & 7) + 3):
                out.append(out[s + k])
            i += 2
    return out


GRASS_TAB = ([f'GRAS{i}' for i in range(7)] * 2 + ['GRAS_STEEN', 'GRAS_POL'] +       # 16 per tint: gewoon,
             [f'GRASD{i}' for i in range(7)] * 2 + ['GRASD0', 'GRAS_POL'] +          # donker
             [f'GRASL{i}' for i in range(7)] * 2 + ['GRASL1', 'GRAS_STEEN'])         # en licht
assert len(GRASS_TAB) == 48


def grassify(flat):
    """precies wat unpackMap op de C64 doet: elk GRAS0 wordt een variant, gekozen met de 8-bit-LFSR van het spel"""
    rnd, out, g0 = 0x5a, bytearray(), codes['GRAS0']
    for v in flat:
        if g0 <= v < g0 + 3:                                     # merkteken van een tint (zie gfx.py)
            rnd = ((rnd << 1) ^ 0x1d) & 0xff if rnd & 0x80 else (rnd << 1) & 0xff
            v = codes[GRASS_TAB[(v - g0) * 16 + (rnd & 15)]]
        out.append(v)
    return out


def unit(c):
    return c * 4 + 2


def preview(grid, path, pal_m=None, bank=0):
    pal = [(0, 0, 0), (255, 255, 255), (129, 51, 56), (117, 206, 200), (142, 60, 151), (86, 172, 77),
           (46, 44, 155), (237, 241, 113), (142, 80, 41), (85, 56, 0), (196, 108, 113), (74, 74, 74),
           (123, 123, 123), (169, 255, 159), (112, 109, 235), (178, 178, 178)]
    const = dict(re.findall(r'\.const (COL_\w+) = (\d+)', open(os.path.join(GFX, 'gfxconst.inc')).read()))
    cols = [pal[int(const[k])] for k in ('COL_BG', 'COL_MC1', 'COL_MC2', 'COL_CRAM')]
    if pal_m:
        cols[:len(pal_m)] = [pal[c] for c in pal_m]
    cs = bytearray(open(os.path.join(GFX, 'charset.bin'), 'rb').read())
    bd = TILES['bankdata'][bank]                                # de tekenbank van de missie, zoals het spel hem kopieert
    cs[TILES['bank0'] * 8:TILES['bank0'] * 8 + len(bd)] = bytes(bd)
    w, h = W * 8, H * 8
    raw = bytearray()
    for y in range(h):
        raw.append(0)
        for x in range(w):
            c = grid[y // 8][x // 8]
            b = cs[c * 8 + y % 8]
            v = (b >> (6 - 2 * ((x % 8) // 2))) & 3
            raw += bytes(cols[v])
    def chunk(t, d):
        cc = struct.pack('>I', len(d)) + t + d
        return cc + struct.pack('>I', zlib.crc32(t + d) & 0xffffffff)
    png = b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 2, 0, 0, 0))
    png += chunk(b'IDAT', zlib.compress(bytes(raw), 9)) + chunk(b'IEND', b'')
    open(path, 'wb').write(png)


HOOG_E = 0xfffa - 0xe000            # tot de vectoren ($fffa-$ffff zet het spel zelf)
HOOG_D = 0x1000


def wreck_munitie(x, y):
    return [(x + i, y + j, f'KRATERG_{i}_{j}') for j in range(2) for i in range(2)]


def trench(m, x0, x1, y):
    for x in range(x0, x1 + 1):
        if m.inside(x, y) and m.kind[y][x] in 'gtp':
            m.kind[y][x] = 'o'
            m.tile[y][x] = 'GRAAF_L' if x == x0 else ('GRAAF_R' if x == x1 else 'GRAAF')


def wire(m, x0, x1, y, gap=6):
    for x in range(x0, x1 + 1):
        if m.inside(x, y) and m.kind[y][x] in 'gt' and m.tile[y][x] is None and x % gap < gap - 3:   # stukken draad met gaten van 3
            m.kind[y][x], m.tile[y][x] = 'o', 'DRAAD'


def rails(m, y, x0, x1):
    for x in range(x0, x1 + 1):
        m.kind[y][x], m.tile[y][x] = 'p', 'SPOOR'
    m.keepout(x0, y - 1, x1, y + 1)


def m_wervelwind():
    m = Map(11)
    m.keepout(26, 38, 44, 47)
    m.path([(2, 22), (61, 22)], 5)                       # de landingsbaan
    m.runway(22, 2, 63)
    m.path([(35, 47), (35, 27)], 2)
    m.path([(31, 21), (31, 10)], 2)
    m.put('HANGAAR', 14, 12, True); m.put('HANGAAR', 44, 12, True)
    m.put('WINDZAK', 58, 19, True)
    m.put('KOOI', 30, 6, True)                           # de piloten
    m.sandbags(25, 4, 3); m.sandbags(36, 4, 3); m.sandbags(25, 11, 3); m.sandbags(36, 11, 3)
    m.put('HUT', 6, 3, True); m.put('HUT', 52, 3, True)
    for (kx, ky) in ((21, 8), (22, 8), (41, 8), (19, 16), (48, 17)):
        m.put('KRAT', kx, ky, True)
    m.keepout(4, 2, 60, 20)
    m.put('HELI', 48, 40, True)                          # de helikopter: daar moeten we heen
    m.keepout(45, 37, 53, 44)
    m.tallgrass(10, 34, 6); m.tallgrass(22, 42, 4)
    jungle(m, bomen=8, palmen=8)
    return m, dict(naam='OPERATIE WERVELWIND', start=(38, 44), vijanden=14, vuur=65, doel='BEVRIJD', A=(31, 9),
                   B=(46, 41), alle=True, cram=7,
                   patchA=[(30 + i, 7, f'KOOIOPEN_{i}_0') for i in range(3)],
                   spawns=[(10, 8), (54, 8), (20, 4), (44, 4), (6, 28), (58, 28), (14, 36), (56, 34)],
                   brief=['TWEE PILOTEN ZITTEN IN EEN KOOI OP', 'HET VLIEGVELD. SCHAKEL ALLE VIJANDEN',
                          'UIT EN BRENG ZE NAAR DE HELIKOPTER.'],
                   msg=('PILOTEN VRIJ! NAAR DE HELIKOPTER!', 'PILOTS FREED! TO THE HELICOPTER!'),
                   won=('DE HELIKOPTER IS VAN ONS. WEG!', 'THE HELICOPTER IS OURS. LIFT OFF!'),
                   en=('OPERATION WHIRLWIND', ['TWO PILOTS SIT CAGED AT THE AIRBASE.',
                                               'TAKE OUT ALL ENEMIES AND GET THE',
                                               'PILOTS TO THE HELICOPTER.']))


def m_groenehel():
    m = Map(12)
    m.keepout(26, 38, 44, 47)
    m.river(30, 2.0, 6, 3)
    m.bridge(30, 26, 34)                                 # drie bruggen: midden, west en oost
    m.bridge(10, 26, 34)
    m.bridge(52, 26, 34)
    m.path([(34, 47), (31, 35)], 2)
    m.path([(31, 25), (20, 18), (12, 8)], 2)
    m.path([(31, 25), (48, 18), (54, 8)], 2)
    m.path([(20, 18), (32, 12), (48, 18)], 2)
    m.path([(11, 25), (11, 10)], 2)
    m.path([(53, 25), (53, 10)], 2)
    depots = [(10, 4), (52, 4), (30, 8)]
    for (x, y) in depots:
        m.put('MUNITIE', x, y, True)
        m.clearing(x + 1, y + 5, 3)                      # open plek ervoor: vrij schootsveld
        m.keepout(x - 2, y - 2, x + 4, y + 9)
    for (hx, hy) in ((15, 12), (42, 12)):
        m.put('HUT', hx, hy, True)
    m.put('TOREN', 25, 14, True); m.put('TOREN', 39, 4, True)
    m.put('TENT', 5, 14, True); m.put('TENT', 55, 14, True)
    m.sandbags(28, 15, 3); m.sandbags(36, 15, 3)
    m.boat(4, 30)
    m.reeds(0.25)
    m.tallgrass(10, 40, 6); m.tallgrass(56, 40, 6); m.tallgrass(22, 22, 4); m.tallgrass(48, 24, 4)
    jungle(m, bomen=20, palmen=14, dennen=0, struiken=30)
    tg = [(x, y, 2, 2, 5, wreck_munitie(x, y)) for (x, y) in depots]
    return m, dict(naam='GROENE HEL', start=(38, 44), vijanden=16, vuur=60, doel='VERNIETIG', doelen=tg, alle=True,
                   spawns=[(8, 18), (56, 18), (20, 6), (44, 6), (6, 38), (58, 38), (26, 22), (40, 22)],
                   brief=['DIEP IN HET OERWOUD LIGGEN DRIE', 'MUNITIEDEPOTS. BLAAS ZE OP EN',
                          'SCHAKEL ALLE VIJANDEN UIT.'],
                   msg=('DEPOTS WEG! NU DE REST!', 'DEPOTS GONE! NOW THE REST!'),
                   won=('HET OERWOUD IS SCHOON.', 'THE JUNGLE IS CLEAR.'),
                   en=('GREEN HELL', ['DEEP IN THE JUNGLE LIE THREE',
                                      'AMMUNITION DEPOTS. BLOW THEM UP',
                                      'AND TAKE OUT ALL ENEMIES.']))


def m_eiland():
    m = Map(13)
    rnd = random.Random(13)
    wob = [rnd.uniform(-0.08, 0.08) for _ in range(8)]
    for y in range(H):                                   # de zee om het eiland
        for x in range(W):
            a = math.atan2(y - 23, x - 32)
            r = 1 + sum(w * math.sin((k + 2) * a + k) for k, w in enumerate(wob))
            if ((x - 32) / 29) ** 2 + ((y - 23) / 21.5) ** 2 > r * r:
                m.kind[y][x] = 'w'
    m.keepout(26, 36, 44, 47)
    m.flag(32, 7, 'V')                                   # hun vlag in het fort
    m.wall([(24, 4), (40, 4), (40, 13), (35, 13)])
    m.wall([(24, 4), (24, 13), (29, 13)])
    m.keepout(22, 2, 42, 15)
    m.put('TOREN', 25, 5, True); m.put('TOREN', 38, 5, True)
    m.sandbags(26, 16, 3); m.sandbags(36, 16, 3)
    m.path([(32, 45), (32, 14)], 2)
    m.path([(32, 30), (14, 24), (10, 16)], 2)
    m.path([(32, 30), (50, 24), (54, 16)], 2)
    m.put('HUT', 8, 12, True); m.put('HUT', 51, 12, True)
    for (kx, ky) in ((29, 9), (35, 9), (13, 20), (50, 20)):
        m.put('KRAT', kx, ky, True)
    m.put('VUUR', 31, 11, True)
    for x0 in (20, 40):                                  # onze landingsboten
        m.boat(x0, 46)
    m.reeds(0.10)
    m.scatter('PALM', 26, spacing=1)
    m.scatter('STRUIK', 14)
    m.scatter('ROTS', 6, spacing=2)
    m.tallgrass(14, 32, 5); m.tallgrass(50, 32, 5)
    return m, dict(naam='HET EILAND', start=(36, 41), vijanden=14, vuur=65, doel='VLAG', A=(33, 9), B=(31, 41),
                   alle=True, pal=PAL_EILAND, kleding=(8, 6, 0),
                   patchA=[(32, 7, 'MAST'), (33, 7, 'GRAS0')],
                   spawns=[(10, 20), (54, 20), (18, 10), (46, 10), (12, 30), (52, 30), (28, 22), (38, 22)],
                   brief=['OP HET EILAND STAAT EEN FORT. PAK', 'HUN VLAG, SCHAKEL ALLE VIJANDEN UIT',
                          'EN BRENG DE VLAG NAAR DE BOTEN.'],
                   msg=('VLAG BUIT! TERUG NAAR DE BOTEN!', 'FLAG TAKEN! BACK TO THE BOATS!'),
                   won=('HET EILAND IS VAN ONS.', 'THE ISLAND IS OURS.'),
                   en=('THE ISLAND', ['THERE IS A FORT ON THE ISLAND.',
                                      'GRAB THEIR FLAG, TAKE OUT ALL',
                                      'ENEMIES AND BRING IT TO THE BOATS.']))


def m_loopgraven():
    m = Map(14)
    m.keepout(26, 38, 44, 47)
    nests = [(12, 4), (31, 3), (50, 4)]
    for (x, y) in nests:
        m.put('NEST', x, y, True)
        m.keepout(x - 1, y - 1, x + 3, y + 3)
    for y, gaps in ((8, (14, 15, 31, 32, 48, 49)), (17, (6, 7, 24, 25, 40, 41, 56, 57)),
                    (26, (12, 13, 31, 32, 50, 51)), (35, (20, 21, 42, 43))):
        x0 = 2
        for gx in list(gaps) + [62]:
            if gx - 1 > x0:
                trench(m, x0, gx - 1, y)
            x0 = gx + 1
    for y in (12, 22, 31):
        wire(m, 1, 62, y, gap=8)
    m.path([(32, 47), (31, 36), (32, 27), (31, 18), (32, 9)], 2)
    m.put('BUNKER', 40, 1, True)
    m.scatter('KRATERG', 6, spacing=2)
    m.scatter('DOODBOOM', 7, spacing=2)
    m.scatter('HELMKRUIS', 5)
    m.scatter('KRATER', 30)
    m.scatter('KRATER2', 26)
    m.scatter('STOMP', 18)
    m.scatter('PUIN1', 10)
    tg = [(x, y, 2, 2, 3, wreck_nest(x, y), True) for (x, y) in nests]
    return m, dict(naam='DE LOOPGRAVEN', start=(36, 44), vijanden=10, vuur=80, doel='VERNIETIG', doelen=tg, alle=True,
                   pal=PAL_MODDER, cram=7,
                   spawns=[(6, 10), (58, 10), (18, 14), (46, 14), (8, 28), (56, 28), (24, 20), (40, 20)],
                   brief=['NIEMANDSLAND. DRIE MITRAILLEURS', 'SCHIETEN UIT HUN NESTEN. SCHAKEL',
                          'ZE UIT EN DAARNA ALLE VIJANDEN.'],
                   msg=('NESTEN STIL! NU DE REST!', 'NESTS SILENT! NOW THE REST!'),
                   won=('DE LOOPGRAVEN ZIJN VAN ONS.', 'THE TRENCHES ARE OURS.'),
                   en=('THE TRENCHES', ['NO MANS LAND. THREE MACHINE GUNS',
                                        'FIRE FROM THEIR NESTS. TAKE THEM',
                                        'OUT, THEN ALL OTHER ENEMIES.']))


def m_bunker():
    m = Map(15)
    m.keepout(26, 38, 44, 47)
    m.path([(32, 46), (32, 4)], 3)                       # de hoofdgang
    m.path([(4, 24), (60, 24)], 3)
    m.path([(10, 40), (10, 8), (54, 8), (54, 40)], 2)
    walls = [
        ([(1, 1), (62, 1)], [(32, 1)]),
        ([(1, 1), (1, 46)], []), ([(62, 1), (62, 46)], []),
        ([(1, 46), (26, 46)], []), ([(38, 46), (62, 46)], []),
        ([(14, 4), (28, 4), (28, 20), (14, 20), (14, 4)], [(28, 8), (21, 20), (14, 12)]),
        ([(36, 4), (50, 4), (50, 20), (36, 20), (36, 4)], [(36, 8), (43, 20), (50, 12)]),
        ([(14, 28), (28, 28), (28, 40), (14, 40), (14, 28)], [(21, 28), (28, 34), (14, 34)]),
        ([(36, 28), (50, 28), (50, 40), (36, 40), (36, 28)], [(43, 28), (36, 34), (50, 34)]),
        ([(5, 4), (5, 20)], [(5, 8), (5, 12)]), ([(58, 4), (58, 20)], [(58, 8), (58, 12)]),
        ([(5, 28), (5, 42)], [(5, 34)]), ([(58, 28), (58, 42)], [(58, 34)]),
    ]
    for pts, gaps in walls:                              # deuren van 3 tekens breed
        m.wall(pts, [(gx + dx, gy + dy) for (gx, gy) in gaps for (dx, dy) in ((0, 0), (-1, 0), (1, 0), (0, -1), (0, 1))])
    m.put('KOOI', 19, 9, True)                           # de cel met gevangenen
    m.put('TRAP', 40, 42, True)                          # de trap naar buiten
    for (lx, ly) in ((15, 5), (27, 5), (37, 5), (49, 5), (15, 29), (27, 29), (37, 29), (49, 29), (3, 3), (60, 3)):
        m.put('LAMP', lx, ly, True)
    for (vx, vy) in ((16, 17), (25, 17), (39, 17), (47, 17), (17, 37), (46, 37), (8, 44), (56, 44)):
        m.put('VATEN', vx, vy, True)
    for (kx, ky) in ((40, 10), (41, 10), (44, 14), (22, 32), (23, 32), (40, 32)):
        m.put('KRAT', kx, ky, True)
    return m, dict(naam='DE BUNKER', start=(37, 44), vijanden=16, vuur=60, doel='BEVRIJD', A=(20, 12), B=(41, 41),
                   alle=True, pal=PAL_BUNKER, cram=7, kleding=(8, 2, 0),
                   patchA=[(19 + i, 10, f'KOOIOPEN_{i}_0') for i in range(3)],
                   spawns=[(8, 6), (56, 6), (44, 12), (8, 30), (56, 30), (20, 34), (44, 34), (32, 14)],
                   brief=['IN HET BUNKERSTELSEL ZITTEN ONZE', 'MANNEN IN EEN CEL. SCHAKEL ALLE',
                          'VIJANDEN UIT. BRENG ZE NAAR BUITEN.'],
                   msg=('CEL OPEN! NAAR DE TRAP!', 'CELL OPEN! TO THE STAIRS!'),
                   won=('IEDEREEN IS WEER BOVEN.', 'EVERYONE IS BACK ON TOP.'),
                   en=('THE BUNKER', ['OUR MEN ARE LOCKED IN A CELL IN',
                                      'THE BUNKER COMPLEX. TAKE OUT ALL',
                                      'ENEMIES AND GET THEM OUTSIDE.']))


def m_spoor():
    m = Map(16)
    m.keepout(26, 38, 44, 47)
    for x in range(4, 60):                               # het perron voor het station
        m.kind[7][x], m.tile[7][x] = 'p', 'PERRON'
    m.put('BARAK', 22, 2, True); m.put('BARAK', 36, 2, True)   # het station
    m.put('TOREN', 6, 2, True); m.put('TOREN', 55, 2, True)
    tracks = (9, 13, 17, 21, 25, 29)
    for y in tracks:
        rails(m, y, 0, 63)
    wagons = [(4, 12), (13, 12), (40, 8), (49, 8), (20, 16), (52, 16), (8, 20), (30, 24), (44, 24), (16, 28),
              (56, 28)]
    for (x, y) in wagons:
        m.put('WAGON', x, y, True)
    m.put('LOC', 28, 20, True)                           # de locomotief
    m.path([(33, 47), (33, 31)], 2)
    m.path([(33, 8), (33, 4)], 2)
    for (vx, vy) in ((12, 5), (50, 5), (3, 33), (60, 33)):
        m.put('VATEN', vx, vy, True)
    for (kx, ky) in ((18, 6), (45, 6), (26, 33), (40, 33)):
        m.put('KRAT', kx, ky, True)
    m.keepout(0, 0, 63, 31)
    m.scatter('HOOP', 8, 0, 33, 63, 46, spacing=1)
    m.scatter('STRUIK', 10, 0, 33, 63, 46)
    m.scatter('STEEN', 20)
    return m, dict(naam='HET RANGEERTERREIN', start=(36, 44), vijanden=16, vuur=60, doel='VEROVER', A=(30, 23),
                   pal=PAL_SPOOR, cram=2, kleding=(8, 6, 0),
                   spawns=[(4, 4), (58, 4), (10, 15), (54, 15), (24, 11), (40, 19), (6, 31), (58, 31)],
                   brief=['DE VIJAND HEEFT HET STATION EN HET', 'RANGEERTERREIN. SCHAKEL ALLE',
                          'VIJANDEN UIT EN NEEM DE LOC IN.'],
                   msg=('ALLES STIL! NAAR DE LOCOMOTIEF!', 'ALL QUIET! TAKE THE ENGINE!'),
                   won=('DE TREIN IS VAN ONS. INSTAPPEN!', 'THE TRAIN IS OURS. ALL ABOARD!'),
                   en=('THE RAIL YARD', ['THE ENEMY HOLDS THE STATION AND',
                                         'THE RAIL YARD. TAKE OUT ALL',
                                         'ENEMIES AND SEIZE THE ENGINE.']))


def main():
    global codes
    MISSIONS = [m_oefen, m_rivier, m_kamp, m_gijzelaars, m_vlag, m_vliegveld, m_heuvel, m_olie, m_sneeuw, m_stad,
                m_wervelwind, m_groenehel, m_eiland, m_loopgraven, m_bunker, m_spoor, m_mars]
    assert len(MISSIONS) == TILES['missions'], 'gfx.py BANKS: een bank per missie'
    ok_chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 .,:!?\'-'
    out = ['// gemaakt door tools/maps.py — niet met de hand wijzigen']
    keys = ('mapLo', 'mapHi', 'nameLo', 'nameHi', 'briefLo', 'briefHi', 'startX', 'startY', 'enemyTotal', 'enemyFire',
            'spawnCount', 'spawnBase', 'objType', 'objAX', 'objAY', 'objBX', 'objBY', 'objHold', 'patchALo', 'patchAHi',
            'patchBLo', 'patchBHi', 'msgLo', 'msgHi', 'wonLo', 'wonHi', 'palBg', 'palMc1', 'palMc2', 'palBullet',
            'palCram', 'palSquad', 'palEnemy', 'palSprK', 'tgtCount', 'tgtBase', 'objAll')
    tabs = {k: [] for k in keys}
    tg = {k: [] for k in ('tgtX0', 'tgtX1', 'tgtY0', 'tgtY1', 'tgtHpInit', 'tgtPatchLo', 'tgtPatchHi', 'tgtSnipe')}
    spawnX, spawnY, body, total = [], [], [], 0
    laser = 255
    mapblocks = []

    def patch(label, cells):
        """(x, y, tegel) -> $ff-afgesloten lijst van (hoog, laag, teken) met het adres in de kaart"""
        data = []
        for (x, y, t) in cells:
            off = y * W + x
            data += [off >> 8, off & 255, codes[t]]
        body.append(f'{label}: .byte ' + ', '.join(str(v) for v in data + [255]))

    def walk_ok(m, pt, what):
        x, y = pt
        assert m.kind[y][x] in 'gtp', (what, 'niet op een loopbare plek', m.kind[y][x], x, y)

    for i, fn in enumerate(MISSIONS):
        codes = TILES['codes'][i]
        m, info = fn()
        grid = m.render()
        sx, sy = info['start']
        assert codes['GRAS0'] <= grid[sy][sx] and m.kind[sy][sx] == 'g', (info['naam'], 'start niet op gras')  # niet op het pad: daar valt het kaki weg
        spawns = []
        for (x, y) in info['spawns']:                 # staat er iets? dan het dichtstbijzijnde vrije vakje
            near = sorted((abs(dx) + abs(dy), x + dx, y + dy) for dy in range(-4, 5) for dx in range(-4, 5)
                          if m.inside(x + dx, y + dy) and m.kind[y + dy][x + dx] in 'gtp')
            assert near, (info['naam'], 'geen plek voor een vijand bij', x, y)
            spawns.append(near[0][1:])
        info['spawns'] = spawns
        flat = bytes(v for row in grid for v in row)
        packed = pack(flat)
        assert unpack(packed) == flat
        total += len(packed)
        g = grassify(flat)
        preview([list(g[r * W:(r + 1) * W]) for r in range(H)], os.path.join(ROOT, 'game', 'gfx', f'kaart{i + 1}.png'),
                tuple(info.get('pal', PAL_GROEN)[:3]) + (info.get('cram', 6),), i)
        tabs['mapLo'].append(f'<map{i}'); tabs['mapHi'].append(f'>map{i}')
        tabs['nameLo'].append(f'<name{i}'); tabs['nameHi'].append(f'>name{i}')
        tabs['briefLo'].append(f'<brief{i}'); tabs['briefHi'].append(f'>brief{i}')
        tabs['startX'].append(str(unit(sx))); tabs['startY'].append(str(unit(sy)))
        tabs['enemyTotal'].append(str(info['vijanden'])); tabs['enemyFire'].append(str(info['vuur']))
        tabs['spawnCount'].append(str(len(info['spawns']))); tabs['spawnBase'].append(str(len(spawnX)))
        for (x, y) in info['spawns']:
            spawnX.append(str(unit(x))); spawnY.append(str(unit(y)))
        # de opdracht
        doel = info.get('doel', 'VERNIETIG_ALLES')
        A, B = info.get('A', (0, 0)), info.get('B', info['start'])
        if 'A' in info:
            walk_ok(m, A, info['naam'] + ' A')
        walk_ok(m, B, info['naam'] + ' B')
        tabs['objType'].append(str(DOEL[doel]))
        tabs['objAX'].append(str(unit(A[0]))); tabs['objAY'].append(str(unit(A[1])))
        tabs['objBX'].append(str(unit(B[0]))); tabs['objBY'].append(str(unit(B[1])))
        tabs['objHold'].append(str(info.get('houd', 0)))
        tabs['objAll'].append('1' if info.get('alle') else '0')       # ook alle vijanden uitschakelen
        if info.get('laser'):
            laser = i
        for k in ('A', 'B'):
            if 'patch' + k in info:
                patch(f'patch{k}{i}', info['patch' + k])
                lab = f'patch{k}{i}'
            else:
                lab = 'noPatch'
            tabs[f'patch{k}Lo'].append(f'<{lab}'); tabs[f'patch{k}Hi'].append(f'>{lab}')
        if 'msg' in info:
            tabs['msgLo'].append(f'<msg{i}'); tabs['msgHi'].append(f'>msg{i}')
        else:
            tabs['msgLo'].append('0'); tabs['msgHi'].append('0')
        tabs['wonLo'].append(f'<won{i}'); tabs['wonHi'].append(f'>won{i}')
        pal = info.get('pal', PAL_GROEN)
        for k, v in zip(('palBg', 'palMc1', 'palMc2', 'palBullet'), pal):
            tabs[k].append(str(v))
        assert info.get('cram', 6) < 8, 'vierde kleur in multicolor-tekens: alleen 0-7'
        tabs['palCram'].append(str(info.get('cram', 6)))
        for k, v in zip(('palSquad', 'palEnemy', 'palSprK'), info.get('kleding', KLEDING)):
            tabs[k].append(str(v))
        doelen = info.get('doelen', [])
        tabs['tgtCount'].append(str(len(doelen))); tabs['tgtBase'].append(str(len(tg['tgtX0'])))
        for n, (x, y, w, h, hp, wreck, *snipe) in enumerate(doelen):
            tg['tgtSnipe'].append('1' if snipe and snipe[0] else '0')
            assert x + w < W and y + h < H
            assert all(m.tile[y + j][x + i2] and m.tile[y + j][x + i2].startswith(DOELWIT)
                       for j in range(h) for i2 in range(w)), (info['naam'], 'doel', x, y)
            tg['tgtX0'].append(str(4 * x)); tg['tgtX1'].append(str(4 * (x + w)))
            tg['tgtY0'].append(str(4 * y)); tg['tgtY1'].append(str(4 * (y + h)))
            tg['tgtHpInit'].append(str(hp))
            patch(f'wreck{i}_{n}', wreck)
            tg['tgtPatchLo'].append(f'<wreck{i}_{n}'); tg['tgtPatchHi'].append(f'>wreck{i}_{n}')
        # teksten
        en_name, en_brief = info['en']
        msg = info.get('msg', ('', ''))
        won = info['won']
        for line in [info['naam'], en_name] + info['brief'] + en_brief + list(msg) + list(won):
            assert len(line) <= 36 and all(c in ok_chars for c in line), line
        for name in (info['naam'], en_name):          # de naam komt in hoge letters op de briefing
            assert all(c in TALL_CHARS + ' ' for c in name), name
        body.append('#if ENGLISH')                    # -define ENGLISH: de Engelse versie
        for lang, (naam, brief) in enumerate(((en_name, en_brief), (info['naam'], info['brief']))):
            body.append(f'name{i}: .text "{naam}"\n        .byte 0')
            body.append(f'brief{i}:')
            for line in brief:
                body.append(f'        .text "{line}"\n        .byte 0')
            mtxt, wtxt = msg[1 - lang], won[1 - lang]
            if mtxt:                                  # melding op de statusbalk (rij 1), midden
                body.append(f'msg{i}: .byte 1, {(40 - len(mtxt)) // 2}, 7\n        .text "{mtxt}"\n        .byte 0')
            body.append(f'won{i}: .text "{wtxt}"\n        .byte 0')
            body.append('#else' if lang == 0 else '#endif')
        blk = [f'map{i}:     // {len(packed)} bytes ingepakt (3072 uitgepakt)']
        for k in range(0, len(packed), 24):
            blk.append('        .byte ' + ', '.join(str(v) for v in packed[k:k + 24]))
        mapblocks.append((len(packed), blk))
    for k, v in list(tabs.items()) + list(tg.items()):
        out.append(f'{k}: .byte ' + (', '.join(v) if v else '0'))
    out.append('noPatch: .byte 255')
    out.append('grassTab: .byte ' + ', '.join(str(codes[n]) for n in GRASS_TAB))
    out.append('spawnX: .byte ' + ', '.join(spawnX))
    out.append('spawnY: .byte ' + ', '.join(spawnY))
    out += body
    # de ingepakte kaarten: eerst naar het RAM onder de KERNAL ($e000-$f7ff, bestand DATA), dan onder de I/O
    # ($d000-$dfff, in het spel op $c000 en bij de start verplaatst), de rest in het gewone datablok
    room = {'hoog': HOOG_E, 'hoogd': HOOG_D}
    parts = {'hoog': [], 'hoogd': []}
    for size, blk in sorted(mapblocks, key=lambda b: -b[0]):     # grootste eerst: minder verspilling
        for k in ('hoog', 'hoogd'):
            if size <= room[k]:
                room[k] -= size
                parts[k] += blk
                break
        else:
            out.extend(blk)
    open(os.path.join(ROOT, 'game', 'maps.asm'), 'w').write('\n'.join(out) + '\n')
    for k in parts:
        open(os.path.join(ROOT, 'game', f'maps_{k}.asm'), 'w').write(
            '// gemaakt door tools/maps.py: ingepakte kaarten buiten het gewone datablok\n' + '\n'.join(parts[k]) + '\n')
    print(f'kaarten: vrij onder de KERNAL {room["hoog"]}, onder de I/O {room["hoogd"]} bytes')
    open(os.path.join(ROOT, 'game', 'mapconst.inc'), 'w').write(
        f'// gemaakt door tools/maps.py\n.const MISSION_COUNT = {len(MISSIONS)}\n.const MAP_W = {W}\n.const MAP_H = {H}\n'
        + ''.join(f'.const OBJ_{k} = {v}\n' for k, v in DOEL.items())
        + f'.const MAX_TGT = {max(int(c) for c in tabs["tgtCount"])}\n'
        + f'.const MISSIE_LASER = {laser}               // ruimtepakken en lasers (Mars)\n')
    print(f'{len(MISSIONS)} missies, samen {total} bytes ingepakt; voorbeelden in game/gfx/kaart*.png')


if __name__ == '__main__':
    main()
