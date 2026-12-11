#!/usr/bin/env python3
"""maps.py — de missies van FIRETEAM: kaarten van 64 x 48 tekens -> game/maps.asm (ingepakt) en een voorbeeld.

Een kaart wordt opgebouwd met een paar opdrachten (pad, rivier, vijver, hek, objecten op een vaste plek, en
verspreide bomen en struiken met een vaste toevalsreeks). Paden en water krijgen hun randen automatisch.
De kaart is zo groot als anderhalf bij twee schermen; het spel scrolt mee met het team.

Inpakken (RLE): $ff, aantal, teken = 'aantal' keer dat teken; elke andere byte is zichzelf. Tekens zijn < $ff.
Coördinaten in het spel: eenheden van 2 pixels; een teken is 4 eenheden. Midden van teken (k, r) = (4k+2, 4r+2).
"""
import os, re, json, math, random, struct, zlib
from font import TALL_CHARS

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GFX = os.path.join(ROOT, 'game', 'gfx')
codes = json.load(open(os.path.join(GFX, 'tiles.json')))
W, H = 64, 48
OBJ = {'BOOM': (3, 4), 'BOOMPJE': (2, 3), 'PALM': (2, 3), 'STRUIK': (2, 1), 'ROTS': (2, 2), 'STEEN': (1, 1),
       'HUT': (4, 3), 'KRAT': (1, 1), 'BOOM2': (3, 3), 'DEN': (2, 3),
       'KOOI': (3, 2), 'VLIEGTUIG': (4, 3), 'TANK': (2, 2), 'BOORTOREN': (3, 3), 'KRATER': (1, 1), 'KRATER2': (1, 1),
       'STOMP': (1, 1)}
# soorten opdracht (het spel: doel.asm)
DOEL = {'VERNIETIG_ALLES': 0, 'BEVRIJD': 1, 'VLAG': 2, 'VERNIETIG': 3, 'HOUD': 4, 'VEROVER': 5}
PAL_GROEN = (5, 13, 9, 7)          # $d021, $d022, $d023, kleur van de kogels van het team
PAL_WOESTIJN = (7, 1, 9, 0)        # zand, licht (zon), donker (schaduw, sporen); zwarte kogels (geel valt weg)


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


def wreck_plane(x, y):
    """een kapot vliegtuig (4 x 3): schroot in een kruis, gras eromheen"""
    rows = [('GRAS0', 'SCHROOT_1_0', 'SCHROOT_2_0', 'GRAS0'),
            ('SCHROOT_0_0', 'SCHROOT_1_0', 'SCHROOT_2_0', 'SCHROOT_3_0'),
            ('GRAS0', 'SCHROOT_3_0', 'SCHROOT_0_0', 'GRAS0')]
    return [(x + i, y + j, t) for j, row in enumerate(rows) for i, t in enumerate(row)]


def wreck_tank(x, y):
    return [(x, y, 'SCHROOT_1_0'), (x + 1, y, 'SCHROOT_2_0'), (x, y + 1, 'SCHROOT_3_0'), (x + 1, y + 1, 'SCHROOT_0_0')]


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
    m.tallgrass(10, 32, 6); m.tallgrass(54, 34, 5)
    jungle(m)
    return m, dict(naam='DE GIJZELAARS', start=(36, 44), vijanden=12, vuur=70, doel='BEVRIJD', A=(31, 11), B=(37, 43),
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
    m.keepout(36, 1, 60, 13)
    m.tallgrass(8, 40, 5); m.tallgrass(56, 40, 5)
    m.scatter('PALM', 10, 0, 0, 63, 22, spacing=1)
    jungle(m)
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
    return m, dict(naam='HET VLIEGVELD', start=(32, 44), vijanden=14, vuur=70, doel='VERNIETIG', doelen=tg,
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
    m.scatter_near('KRATER', 16, 32, 16, 12)
    m.scatter_near('KRATER2', 14, 32, 16, 12)
    m.scatter_near('STOMP', 16, 32, 16, 12, spacing=1)
    m.scatter_near('STRUIK', 6, 32, 16, 12)
    m.tallgrass(8, 36, 6); m.tallgrass(56, 38, 6)
    jungle(m, bomen=10, palmen=6, dennen=6)
    return m, dict(naam='HAMBURGER HILL', start=(32, 44), vijanden=40, vuur=65, doel='HOUD', A=(32, 16), houd=30,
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
    m.scatter('PALM', 6, 2, 28, 20, 44, spacing=1)
    m.scatter('ROTS', 12, spacing=2)
    m.scatter('STEEN', 24)
    m.scatter('STRUIK', 8)
    return m, dict(naam='OPERATIE WOESTIJNSTORM', start=(37, 44), vijanden=14, vuur=60, doel='VEROVER', A=(31, 10),
                   pal=PAL_WOESTIJN,
                   spawns=[(20, 4), (46, 8), (14, 14), (50, 14), (8, 22), (56, 24), (24, 26), (44, 30)],
                   brief=['DE VIJAND HEEFT DE OLIEBRON IN DE', 'WOESTIJN BEZET. SCHAKEL DE BEWAKING',
                          'UIT EN NEEM DE OLIEBRON IN.'],
                   msg=('BEWAKING UIT! NAAR DE OLIEBRON!', 'GUARDS DOWN! TAKE THE OIL WELL!'),
                   won=('DE OLIEBRON IS IN ONZE HANDEN.', 'THE OIL WELL IS OURS.'),
                   en=('OPERATION DESERT STORM', ['THE ENEMY HAS SEIZED THE OIL WELL', 'IN THE DESERT. TAKE OUT THE',
                                        'GUARDS AND CAPTURE THE WELL.']))


def pack(data):
    out, i = bytearray(), 0
    while i < len(data):
        j = i
        while j < len(data) and data[j] == data[i] and j - i < 255:
            j += 1
        n = j - i
        if n >= 4:
            out += bytes([0xff, n, data[i]])
        else:
            out += bytes(data[i:j])
        i = j
    return out


def unpack(p):
    out, i = bytearray(), 0
    while i < len(p):
        if p[i] == 0xff:
            out += bytes([p[i + 2]]) * p[i + 1]
            i += 3
        else:
            out.append(p[i])
            i += 1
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


def preview(grid, path, pal_m=None):
    pal = [(0, 0, 0), (255, 255, 255), (129, 51, 56), (117, 206, 200), (142, 60, 151), (86, 172, 77),
           (46, 44, 155), (237, 241, 113), (142, 80, 41), (85, 56, 0), (196, 108, 113), (74, 74, 74),
           (123, 123, 123), (169, 255, 159), (112, 109, 235), (178, 178, 178)]
    const = dict(re.findall(r'\.const (COL_\w+) = (\d+)', open(os.path.join(GFX, 'gfxconst.inc')).read()))
    cols = [pal[int(const[k])] for k in ('COL_BG', 'COL_MC1', 'COL_MC2', 'COL_CRAM')]
    if pal_m:
        cols[:3] = [pal[c] for c in pal_m[:3]]
    cs = open(os.path.join(GFX, 'charset.bin'), 'rb').read()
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


def main():
    MISSIONS = [m_oefen, m_rivier, m_kamp, m_gijzelaars, m_vlag, m_vliegveld, m_heuvel, m_olie]
    ok_chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 .,:!?\'-'
    out = ['// gemaakt door tools/maps.py — niet met de hand wijzigen']
    keys = ('mapLo', 'mapHi', 'nameLo', 'nameHi', 'briefLo', 'briefHi', 'startX', 'startY', 'enemyTotal', 'enemyFire',
            'spawnCount', 'spawnBase', 'objType', 'objAX', 'objAY', 'objBX', 'objBY', 'objHold', 'patchALo', 'patchAHi',
            'patchBLo', 'patchBHi', 'msgLo', 'msgHi', 'wonLo', 'wonHi', 'palBg', 'palMc1', 'palMc2', 'palBullet',
            'tgtCount', 'tgtBase')
    tabs = {k: [] for k in keys}
    tg = {k: [] for k in ('tgtX0', 'tgtX1', 'tgtY0', 'tgtY1', 'tgtHpInit', 'tgtPatchLo', 'tgtPatchHi')}
    spawnX, spawnY, body, total = [], [], [], 0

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
                info.get('pal', PAL_GROEN))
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
        doelen = info.get('doelen', [])
        tabs['tgtCount'].append(str(len(doelen))); tabs['tgtBase'].append(str(len(tg['tgtX0'])))
        for n, (x, y, w, h, hp, wreck) in enumerate(doelen):
            assert x + w < W and y + h < H
            assert all(m.tile[y + j][x + i2] and m.tile[y + j][x + i2].startswith(('VLIEGTUIG', 'TANK'))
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
        body.append(f'map{i}:     // {len(packed)} bytes ingepakt (3072 uitgepakt)')
        for k in range(0, len(packed), 24):
            body.append('        .byte ' + ', '.join(str(v) for v in packed[k:k + 24]))
    for k, v in list(tabs.items()) + list(tg.items()):
        out.append(f'{k}: .byte ' + (', '.join(v) if v else '0'))
    out.append('noPatch: .byte 255')
    out.append('grassTab: .byte ' + ', '.join(str(codes[n]) for n in GRASS_TAB))
    out.append('spawnX: .byte ' + ', '.join(spawnX))
    out.append('spawnY: .byte ' + ', '.join(spawnY))
    out += body
    open(os.path.join(ROOT, 'game', 'maps.asm'), 'w').write('\n'.join(out) + '\n')
    open(os.path.join(ROOT, 'game', 'mapconst.inc'), 'w').write(
        f'// gemaakt door tools/maps.py\n.const MISSION_COUNT = {len(MISSIONS)}\n.const MAP_W = {W}\n.const MAP_H = {H}\n'
        + ''.join(f'.const OBJ_{k} = {v}\n' for k, v in DOEL.items())
        + f'.const MAX_TGT = {max(int(c) for c in tabs["tgtCount"])}\n')
    print(f'{len(MISSIONS)} missies, samen {total} bytes ingepakt; voorbeelden in game/gfx/kaart*.png')


if __name__ == '__main__':
    main()
