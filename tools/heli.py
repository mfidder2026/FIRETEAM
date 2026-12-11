#!/usr/bin/env python3
"""heli.py — de helikopterscène aan het begin van de intro van FIRETEAM (eigen ontwerp en tekenwerk).

Een transporthelikopter van bovenaf vliegt over oerwoud en een rivier naar een landingsplaats, landt, zet het team
af en vertrekt weer. Dit script maakt:
  intro/heli_kaart.bin     de kaart, 40 x KAART_H tekens uit de speltekenset (gras al als variant ingevuld)
  intro/heli_sprites.bin   de sprites (64 bytes per stuk), volgorde: zie SPRITES hieronder
  intro/heli_const.inc     constanten voor heli.asm
  intro/heli_kaart.png, heli.png, heli_rotor.png   voorbeelden: de kaart, de helikopter vergroot, de rotorstanden

Sprites van de helikopter (het naafpunt van de rotor = (hx, hy) op het scherm):
  rotor   hires, X+Y vergroot (48 x 42), zwart, zes standen van 30 graden: links-boven op (hx-24, hy-21)
  romp    multicolor 12 x 42 in twee sprites onder elkaar: links-boven op (hx-12, hy-19)
          .  doorzichtig   b  eigen kleur (donkergrijs)   k  $d026 (zwart)   s  $d025 (huid; niet gebruikt)
  glans   hires 24 x 21 over de bovenste rompsprite: lichte randen en het glas van de cockpit
  schaduw hires, X+Y vergroot, bruin en gerasterd zoals de schaduwen in de tekenset; ligt (hoogte) naar rechtsonder
Het licht komt van linksboven, net als in het spel.
"""
import os, sys, math, random, struct, zlib
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import maps

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, 'intro')
KAART_W, KAART_H = 40, 98

# ---------------------------------------------------------------- de kaart
maps.W, maps.H = KAART_W, KAART_H
m = maps.Map(11)
m.keepout(4, 2, 35, 22)                                  # de open plek met de landingsplaats
m.path([(19, 97), (19, 84), (16, 74), (17, 64), (19, 58)], 2)
m.path([(19, 46), (21, 36), (21, 28), (19, 22), (19, 17)], 2)
for y in range(11, 17):                                  # kale aarde onder de rotor (rond)
    for x in range(17, 23):
        if (x in (17, 22)) and (y in (11, 16)):
            continue
        m.kind[y][x] = 'p'
m.river(52, 2.0, 5.5, 4)
nat = [y for y in range(KAART_H) for x in (18, 19, 20) if m.kind[y][x] == 'w']
m.bridge(18, min(nat) - 1, max(nat) + 1)
m.pond(31, 78, 3, 2.5)
m.sandbags(7, 6, 5); m.sandbags(28, 6, 5)                # dekking voor het team
m.sandbags(9, 17, 3)
m.put('HUT', 31, 11, True)
for (kx, ky) in ((30, 15), (31, 15), (30, 16), (8, 11)):
    m.put('KRAT', kx, ky, True)
m.tallgrass(12, 12, 3); m.tallgrass(27, 19, 3); m.tallgrass(8, 30, 4); m.tallgrass(31, 40, 4); m.tallgrass(10, 88, 4)
for x0, y0, x1, y1, dense in ((0, 23, 39, 97, 1.0), (0, 0, 39, 3, 1.4), (0, 0, 4, 22, 1.4), (35, 0, 39, 22, 1.4)):
    a = (x1 - x0 + 1) * (y1 - y0 + 1) / 1000 * dense
    m.scatter('BOOM', int(28 * a), x0, y0, x1, y1, spacing=0)
    m.scatter('BOOM2', int(24 * a), x0, y0, x1, y1, spacing=0)
    m.scatter('PALM', int(20 * a), x0, y0, x1, y1, spacing=0)
    m.scatter('DEN', int(10 * a), x0, y0, x1, y1, spacing=0)
    m.scatter('BOOMPJE', int(16 * a), x0, y0, x1, y1, spacing=0)
    m.scatter('STRUIK', int(40 * a), x0, y0, x1, y1, spacing=0)
    m.scatter('ROTS', int(4 * a), x0, y0, x1, y1, spacing=1)
m.scatter('STRUIK', 6, 5, 3, 34, 21)
m.scatter('STEEN', 8, 5, 3, 34, 21)
grid = m.render()
flat = maps.grassify(bytes(v for row in grid for v in row))
open(os.path.join(OUT, 'heli_kaart.bin'), 'wb').write(flat)

# ---------------------------------------------------------------- romp (12 x 42, rij 19 = naaf)
def maak_romp():
    """bovenaanzicht: neus boven, cabine 6 pixels breed, sleden opzij, lange staartboom; rechts de schaduwkant"""
    g = [['.'] * 12 for _ in range(42)]
    def fill(r, c0, c1, ch):
        for c in range(c0, c1 + 1):
            g[r][c] = ch
    for r in range(9, 25):                     # sleden (onder de romp, steken opzij uit) met dwarsbuizen
        g[r][1] = g[r][10] = 'k'
    for r in (11, 22):
        g[r][2] = g[r][9] = 'k'
    prof = {5: (5, 6), 6: (4, 7), 7: (3, 8), 24: (4, 7), 25: (4, 7), 26: (5, 6)}
    for r in range(5, 27):
        c0, c1 = prof.get(r, (3, 8))
        fill(r, c0, c1, 'b')
        g[r][c1] = 'k'                         # schaduwkant
    fill(8, 4, 7, 'k'); fill(9, 4, 7, 'k')     # voorruit
    g[10][4] = g[10][7] = 'k'                  # dakramen
    for r in range(13, 24):                    # motorkap: verhoogd, met een schaduwstreep rechts
        g[r][7] = 'k'; g[r][8] = 'b'
    g[24][6] = g[25][6] = 'k'                  # uitlaat
    for r in range(27, 41):                    # staartboom
        g[r][5], g[r][6] = 'b', 'k'
    fill(31, 3, 8, 'b'); g[31][8] = 'k'        # stabilisator
    fill(32, 3, 8, 'k')
    g[41][5] = g[41][6] = 'k'
    return [''.join(r) for r in g]


ROMP = maak_romp()
assert len(ROMP) == 42 and all(len(r) == 12 for r in ROMP)


def tail_frames():
    """de staartrotor (kolom 8) van opzij gezien: een streep die langer en korter wordt"""
    out = []
    for half in (3, 2, 1):
        rows = [list(r) for r in ROMP]
        for y in range(38 - half, 38 + half + 1):
            if 0 <= y < 42:
                rows[y][7] = 'k'
        out.append([''.join(r) for r in rows])
    return out


# glans (hires 24 x 21 over romprij 0-20): lichte linkerrand, de rug van de motorkap en glimlicht op de voorruit
GLANS = ['.' * 24 for _ in range(21)]
def glans_set(x, y):
    GLANS[y] = GLANS[y][:x] + 'X' + GLANS[y][x + 1:]
for y in range(5, 21):
    c = min(c for c in range(12) if ROMP[y][c] == 'b' or (c > 2 and ROMP[y][c] == 'k'))
    if ROMP[y][c] == 'b':
        glans_set(2 * c, y)                            # lichte linkerrand van de romp
for y in range(13, 21):
    glans_set(10, y)                                   # motorkap
for (x, y) in ((9, 8), (10, 8), (9, 9), (11, 5), (10, 6)):
    glans_set(x, y)                                    # glimlicht op de ruit en de neus


def rotor(theta, R=20.5):
    """hires 24 x 21, vergroot: pixel (i, j) ligt op (2i-23, 2j-20) t.o.v. de naaf. Twee bladen; bij de tippen
    (die gaan het snelst) een gerasterde veeg voor het blad uit."""
    rows = []
    for j in range(21):
        row = ''
        for i in range(24):
            x, y = 2 * i - 23, 2 * j - 20
            r = math.hypot(x, y)
            on = False
            if 3 < r <= R:
                for d, rmin, pat in ((0, 0, 1), (13, 10, 2), (25, 15, 4)):
                    a = math.radians(theta + d)
                    along = x * math.cos(a) + y * math.sin(a)
                    across = -x * math.sin(a) + y * math.cos(a)
                    if abs(across) <= 1.05 and r > rmin and (i * 3 + j) % pat == 0:
                        on = True
            if abs(x) <= 1 and abs(y) <= 0:
                on = True                                    # naaf
            row += 'X' if on else '.'
        rows.append(row)
    return rows


ROTOR = [rotor(t) for t in range(0, 180, 30)]


def schaduw():
    """hires 24 x 21, vergroot; pixel (i, j) bedekt romppixel (i-6, 2j-2 .. 2j-1). Gerasterd, plus de rotorschijf."""
    rows = []
    for j in range(21):
        row = ''
        for i in range(24):
            c = i - 6
            body = 0 <= c < 12 and any(0 <= r < 42 and ROMP[r][c] != '.' for r in (2 * j - 2, 2 * j - 1))
            x, y = 2 * i - 23, 2 * j - 20
            r = math.hypot(x, y)
            disc = abs(r - 19) < 1.3 and (i + 3 * j) % 4 == 0
            row += 'X' if ((body and (i + j) % 2 == 0) or disc) else '.'
        rows.append(row)
    return rows


SPIX = {'.': 0, 's': 1, 'b': 2, 'u': 2, 'k': 3}


def enc_mc(rows):
    b = bytearray()
    for row in rows:
        bits = 0
        for ch in row:
            bits = (bits << 2) | SPIX[ch]
        b += bits.to_bytes(3, 'big')
    return b + b'\0'


def enc_hires(rows):
    b = bytearray()
    for row in rows:
        b += int(''.join('1' if ch == 'X' else '0' for ch in row), 2).to_bytes(3, 'big')
    return b + b'\0'


game_sprites = open(os.path.join(ROOT, 'game', 'gfx', 'sprites.bin'), 'rb').read()
SOLDAAT = ['OMLAAG0', 'OMLAAG1', 'OMLAAG2', 'OMHOOG0', 'OMHOOG1', 'OMHOOG2', 'LINKS0', 'LINKS1', 'LINKS2',
           'RECHTS0', 'RECHTS1', 'RECHTS2', 'VALT', 'DOOD', 'RAAK', 'SCHIET0', 'SCHIET1', 'SCHIET2', 'SCHIET3']
SPRITES = [(f'ROTOR{i}', enc_hires(r)) for i, r in enumerate(ROTOR)]
SPRITES.append(('ROMP_BOVEN', enc_mc(ROMP[:21])))
SPRITES += [(f'ROMP_ONDER{i}', enc_mc(f[21:])) for i, f in enumerate(tail_frames())]
SPRITES.append(('GLANS', enc_hires(GLANS)))
SPRITES.append(('SCHADUW', enc_hires(schaduw())))
for i, n in enumerate(SOLDAAT):                         # het team uit de sprites van het spel (T_OMLAAG0 = 2)
    SPRITES.append((f'T_{n}', game_sprites[(2 + i) * 64:(3 + i) * 64]))
assert len(SPRITES) <= 32
open(os.path.join(OUT, 'heli_sprites.bin'), 'wb').write(b''.join(d for _, d in SPRITES))

# ---------------------------------------------------------------- landingsplaats en doelen voor heli.asm
LZ_X, LZ_Y = 160, 108                                   # naaf na de landing, in kaartpixels (= schermpixels)
with open(os.path.join(OUT, 'heli_const.inc'), 'w') as f:
    f.write('// gemaakt door tools/heli.py — niet met de hand wijzigen\n')
    f.write(f'.const KAART_W = {KAART_W}\n.const KAART_H = {KAART_H}\n')
    f.write(f'.const LZ_X = {LZ_X}\n.const LZ_Y = {LZ_Y}\n')
    for i, (n, _) in enumerate(SPRITES):
        f.write(f'.const HS_{n} = {i}\n')
    f.write(f'.const HS_COUNT = {len(SPRITES)}\n')


# ---------------------------------------------------------------- voorbeeld
PAL = [(0, 0, 0), (255, 255, 255), (104, 55, 43), (112, 164, 178), (111, 61, 134), (88, 141, 67), (53, 40, 121),
       (184, 199, 111), (111, 79, 37), (67, 57, 0), (154, 103, 89), (68, 68, 68), (108, 108, 108), (154, 210, 132),
       (108, 94, 181), (149, 149, 149)]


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
    maps.preview([list(flat[r * KAART_W:(r + 1) * KAART_W]) for r in range(KAART_H)],
                 os.path.join(OUT, 'heli_kaart.png'))
    # de helikopter op de landingsplaats, met schaduw (hoogte 0 en 24), vier keer vergroot
    cs = open(os.path.join(ROOT, 'game', 'gfx', 'charset.bin'), 'rb').read()
    bgcols = [PAL[5], PAL[13], PAL[9], PAL[6]]
    W, H = 160, 64
    out = []
    for panel, (alt, bodycol) in enumerate(((0, 11), (24, 12))):
        img = [[None] * W for _ in range(H)]
        for y in range(H):
            for x in range(W // 2):
                gx, gy = x + 120, y + 76
                ch = flat[(gy // 8) * KAART_W + gx // 8]
                v = (cs[ch * 8 + gy % 8] >> (6 - 2 * ((gx % 8) // 2))) & 3
                img[y][x] = bgcols[v]
        hx, hy = 40, 26
        def put(x, y, c):
            if 0 <= x < W // 2 and 0 <= y < H:
                img[y][x] = c
        sh = schaduw()
        sdx, sdy = alt, alt * 3 // 4
        for j in range(21):
            for i in range(24):
                if sh[j][i] == 'X':
                    for a in range(2):
                        for b in range(2):
                            put(hx - 24 + sdx + 2 * i + a, hy - 21 + sdy + 2 * j + b, PAL[9])
        rom = tail_frames()[0]
        for r in range(42):
            for c in range(12):
                ch = rom[r][c]
                if ch != '.':
                    col = PAL[bodycol] if ch == 'b' else PAL[0]
                    put(hx - 12 + 2 * c, hy - 19 + r, col); put(hx - 11 + 2 * c, hy - 19 + r, col)
        for r in range(21):
            for c in range(24):
                if GLANS[r][c] == 'X':
                    put(hx - 12 + c, hy - 19 + r, PAL[15])
        ro = ROTOR[1]
        for j in range(21):
            for i in range(24):
                if ro[j][i] == 'X':
                    for a in range(2):
                        for b in range(2):
                            put(hx - 24 + 2 * i + a, hy - 21 + 2 * j + b, PAL[0])
        out.append(img)
    big = []
    for y in range(H * 4):
        row = []
        for p in out:
            for x in range(W // 2 * 4):
                row.append(p[y // 4][x // 4])
        big.append(row)
    write_png(os.path.join(OUT, 'heli.png'), W * 4, H * 4, big)
    # de zes rotorstanden naast elkaar
    rot = []
    for y in range(42 * 3):
        row = []
        for k in range(6):
            for x in range(48 * 3):
                i, j = x // 6, y // 6
                row.append(PAL[0] if ROTOR[k][j][i] == 'X' else PAL[5])
            row += [PAL[11]] * 6
        rot.append(row)
    write_png(os.path.join(OUT, 'heli_rotor.png'), len(rot[0]), len(rot), rot)
    print(f'heli: kaart {KAART_W}x{KAART_H}, {len(SPRITES)} sprites; voorbeeld in intro/heli*.png')
