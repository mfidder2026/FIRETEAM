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
       'HUT': (4, 3), 'KRAT': (1, 1), 'BOOM2': (3, 3), 'DEN': (2, 3)}


class Map:
    def __init__(self, seed):
        self.kind = [['g'] * W for _ in range(H)]       # g gras, p pad, w water, b brug, o object, h hek, t hoog gras
        self.tile = [[None] * W for _ in range(H)]
        self.keep = [[False] * W for _ in range(H)]     # hier geen verspreide objecten
        self.rng = random.Random(seed)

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
    return m, dict(naam='OEFENTERREIN', start=(13, 44), vijanden=8, vuur=90,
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
    return m, dict(naam='DE RIVIER', start=(36, 44), vijanden=10, vuur=75,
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
    return m, dict(naam='HET KAMP', start=(36, 44), vijanden=14, vuur=60,
                   spawns=[(20, 9), (30, 8), (42, 9), (36, 14), (24, 15), (8, 20), (56, 26)],
                   brief=['ONS DOEL: HET VIJANDELIJKE KAMP.', 'ZE ZIJN MET VELEN. BLIJF IN',
                          'BEWEGING EN BLIJF BIJ ELKAAR.'],
                   en=('THE CAMP', ['OUR TARGET: THE ENEMY CAMP.', 'THEY ARE MANY. KEEP MOVING',
                                  'AND STAY TOGETHER.']))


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


def preview(grid, path):
    pal = [(0, 0, 0), (255, 255, 255), (129, 51, 56), (117, 206, 200), (142, 60, 151), (86, 172, 77),
           (46, 44, 155), (237, 241, 113), (142, 80, 41), (85, 56, 0), (196, 108, 113), (74, 74, 74),
           (123, 123, 123), (169, 255, 159), (112, 109, 235), (178, 178, 178)]
    const = dict(re.findall(r'\.const (COL_\w+) = (\d+)', open(os.path.join(GFX, 'gfxconst.inc')).read()))
    cols = [pal[int(const[k])] for k in ('COL_BG', 'COL_MC1', 'COL_MC2', 'COL_CRAM')]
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
    MISSIONS = [m_oefen, m_rivier, m_kamp]
    out = ['// gemaakt door tools/maps.py — niet met de hand wijzigen']
    tabs = {k: [] for k in ('mapLo', 'mapHi', 'nameLo', 'nameHi', 'briefLo', 'briefHi', 'startX', 'startY',
                            'enemyTotal', 'enemyFire', 'spawnCount', 'spawnBase')}
    spawnX, spawnY, body, total = [], [], [], 0
    for i, fn in enumerate(MISSIONS):
        m, info = fn()
        grid = m.render()
        sx, sy = info['start']
        assert codes['GRAS0'] <= grid[sy][sx] and m.kind[sy][sx] == 'g', (info['naam'], 'start niet op gras')  # niet op het pad: daar valt het kaki weg
        for (x, y) in info['spawns']:
            assert m.kind[y][x] in 'gtp', (info['naam'], 'vijand start in', m.kind[y][x], x, y)
        flat = bytes(v for row in grid for v in row)
        packed = pack(flat)
        assert unpack(packed) == flat
        total += len(packed)
        g = grassify(flat)
        preview([list(g[r * W:(r + 1) * W]) for r in range(H)], os.path.join(ROOT, 'game', 'gfx', f'kaart{i + 1}.png'))
        tabs['mapLo'].append(f'<map{i}'); tabs['mapHi'].append(f'>map{i}')
        tabs['nameLo'].append(f'<name{i}'); tabs['nameHi'].append(f'>name{i}')
        tabs['briefLo'].append(f'<brief{i}'); tabs['briefHi'].append(f'>brief{i}')
        tabs['startX'].append(str(unit(sx))); tabs['startY'].append(str(unit(sy)))
        tabs['enemyTotal'].append(str(info['vijanden'])); tabs['enemyFire'].append(str(info['vuur']))
        tabs['spawnCount'].append(str(len(info['spawns']))); tabs['spawnBase'].append(str(len(spawnX)))
        for (x, y) in info['spawns']:
            spawnX.append(str(unit(x))); spawnY.append(str(unit(y)))
        en_name, en_brief = info['en']
        for line in [info['naam'], en_name] + info['brief'] + en_brief:
            assert len(line) <= 36 and all(c in 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 .,:!?\'-' for c in line), line
        for name in (info['naam'], en_name):          # de naam komt in hoge letters op de briefing
            assert all(c in TALL_CHARS + ' ' for c in name), name
        body.append('#if ENGLISH')                    # -define ENGLISH: de Engelse versie
        for (naam, brief) in ((en_name, en_brief), (info['naam'], info['brief'])):
            body.append(f'name{i}: .text "{naam}"\n        .byte 0')
            body.append(f'brief{i}:')
            for line in brief:
                body.append(f'        .text "{line}"\n        .byte 0')
            body.append('#else' if naam == en_name else '#endif')
        body.append(f'map{i}:     // {len(packed)} bytes ingepakt (3072 uitgepakt)')
        for k in range(0, len(packed), 24):
            body.append('        .byte ' + ', '.join(str(v) for v in packed[k:k + 24]))
    for k, v in tabs.items():
        out.append(f'{k}: .byte ' + ', '.join(v))
    out.append('grassTab: .byte ' + ', '.join(str(codes[n]) for n in GRASS_TAB))
    out.append('spawnX: .byte ' + ', '.join(spawnX))
    out.append('spawnY: .byte ' + ', '.join(spawnY))
    out += body
    open(os.path.join(ROOT, 'game', 'maps.asm'), 'w').write('\n'.join(out) + '\n')
    open(os.path.join(ROOT, 'game', 'mapconst.inc'), 'w').write(
        f'// gemaakt door tools/maps.py\n.const MISSION_COUNT = {len(MISSIONS)}\n.const MAP_W = {W}\n.const MAP_H = {H}\n')
    print(f'{len(MISSIONS)} missies, samen {total} bytes ingepakt; voorbeelden in game/gfx/kaart*.png')


if __name__ == '__main__':
    main()
