#!/usr/bin/env python3
"""logo.py — het titellogo FIRETEAM als multicolor-tekens (eigen ontwerp, letters uit het lettertype Impact).

Kleuren in de tekens:  %11 kleur-RAM (geel, alleen kleuren 0-7 kunnen hier)  %01 $d022 (oranje)  %10 $d023 (diepte)
De letters lopen van geel (boven) naar oranje (onder), met een uitstekende rand (3D) naar rechtsonder.

Titel en menu's hebben een eigen tekenset (MENU_CHARSET in main.asm, menuset.bin): 0-63 de eigen letters, vanaf
LOGO_BASE het logo, daarna de hoge letters voor koppen (font.tall), de kaderstukken en de iconen.
Het titelscherm staat in multicolor-tekenmodus: tekst met kleur-RAM 0-7 blijft gewoon hires.
Uitvoer (game/gfx/): menuset.bin, logoconst.inc (constanten), logo.inc (logoMap, bigTop/bigBot: hoge letter per
schermcode), logo.png (voorbeeld).
"""
import os, sys
import font
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, 'game', 'gfx')
TEXT = 'FIRETEAM'
COLS, ROWS = 38, 5                       # tekens
W, H = COLS * 4, ROWS * 8                # multicolor-pixels
FACE, MID, DEPTH = 7, 8, 9               # kleur-RAM (0-7), $d022, $d023
LOGO_BASE = 64                           # eigen titeltekenset op $3000: 0-63 letters (uit de speltekenset)
BAYER = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
FONT_PADEN = ['/System/Library/Fonts/Supplemental/Impact.ttf',                     # macOS
              os.path.join(os.environ.get('WINDIR', r'C:\Windows'), 'Fonts', 'impact.ttf'),  # Windows
              '/usr/share/fonts/truetype/msttcorefonts/Impact.ttf']                # Linux (ttf-mscorefonts)
FONT = os.environ.get('LOGO_FONT') or next((p for p in FONT_PADEN if os.path.isfile(p)), FONT_PADEN[0])


def render_mask():
    """tekst groot renderen, bijsnijden en uitrekken tot de volle breedte (echte pixels), dan naar multicolor"""
    f = ImageFont.truetype(FONT, 160)
    box = f.getbbox(TEXT)
    big = Image.new('L', (box[2] + 20, box[3] + 20), 0)
    ImageDraw.Draw(big).text((10 - box[0], 10 - box[1]), TEXT, font=f, fill=255)
    big = big.crop(big.getbbox())
    tw, th = W * 2 - 12, H - 4                           # ruimte voor de diepte rechtsonder
    small = big.resize((tw, th), Image.LANCZOS)
    img = Image.new('L', (W * 2, H), 0)
    img.paste(small, (4, 0))
    mask = [[(img.getpixel((2 * x, y)) + img.getpixel((2 * x + 1, y))) >= 230 for x in range(W)] for y in range(H)]
    rows = [y for y in range(H) if any(mask[y])]
    return mask, rows[0], rows[-1]


def build():
    mask, top, bot = render_mask()
    pix = [[0] * W for _ in range(H)]
    for y in range(H):                                   # diepte: de letter 1 pixel naar rechts en 1-3 omlaag
        for x in range(W):
            if any(0 <= y - dy < H and 0 <= x - dx < W and mask[y - dy][x - dx]
                   for dx, dy in ((1, 1), (1, 2), (1, 3), (0, 1), (0, 2))):
                pix[y][x] = 2
    for y in range(H):
        t = (y - top) / max(1, bot - top)
        for x in range(W):
            if mask[y][x]:
                v = 16 * (t - 0.35) / 0.35          # 0..16: kans op oranje
                pix[y][x] = 1 if v > BAYER[y % 4][x % 4] else 3
                if not (y > 0 and mask[y - 1][x]):  # bovenrand altijd geel
                    pix[y][x] = 3
    # naar tekens
    chars, seen, screen = [], {}, []
    for cy in range(ROWS):
        row = []
        for cx in range(COLS):
            data = []
            for r in range(8):
                v = 0
                for c in range(4):
                    v = (v << 2) | pix[cy * 8 + r][cx * 4 + c]
                data.append(v)
            data = tuple(data)
            if data not in seen:
                seen[data] = LOGO_BASE + len(chars) if any(data) else 32
                if any(data):
                    chars.append(data)
            row.append(seen[data])
        screen.append(row)
    assert LOGO_BASE + len(chars) <= 256, len(chars)
    return pix, chars, screen


if __name__ == '__main__':
    pix, chars, screen = build()
    # menutekenset: letters, logo, hoge letters, kader, iconen (dubbele tekens maar één keer)
    cs = bytearray(2048)
    cs[0:512] = bytes(b for g in font.FONT for b in g)
    for i, d in enumerate(chars):
        cs[(LOGO_BASE + i) * 8:(LOGO_BASE + i) * 8 + 8] = bytes(d)
    nxt = LOGO_BASE + len(chars)
    seen = {}
    def put(data):
        global nxt
        data = tuple(data)
        if not any(data):
            return 32
        if data not in seen:
            assert nxt < 256, 'menutekenset vol'
            seen[data] = nxt
            cs[nxt * 8:nxt * 8 + 8] = bytes(data)
            nxt += 1
        return seen[data]
    big_top, big_bot = [32] * 64, [32] * 64
    for ch in font.TALL_CHARS:
        c = font.code_of(ch)
        t, b = font.tall(c)
        big_top[c], big_bot[c] = put(t), put(b)
    frame = {k: put(v) for k, v in font.FRAME.items()}
    icons = {k: put(v) for k, v in font.ICONS.items()}
    open(os.path.join(OUT, 'menuset.bin'), 'wb').write(cs)
    with open(os.path.join(OUT, 'logoconst.inc'), 'w') as f:
        f.write('// gemaakt door tools/logo.py\n')
        f.write(f'.const LOGO_BASE = {LOGO_BASE}\n.const LOGO_N = {len(chars)}\n')
        f.write(f'.const LOGO_W = {COLS}\n.const LOGO_H = {ROWS}\n')
        f.write(f'.const LOGO_FACE = {FACE}\n.const LOGO_MID = {MID}\n.const LOGO_DEPTH = {DEPTH}\n')
        for k, v in frame.items():
            f.write(f'.const CH_KADER_{k} = {v}\n')
        for k, v in icons.items():
            f.write(f'.const CH_MICON_{k} = {v}\n')
    with open(os.path.join(OUT, 'logo.inc'), 'w') as f:
        f.write('// gemaakt door tools/logo.py\nlogoMap:\n')
        for row in screen:
            f.write('        .byte ' + ', '.join(str(v) for v in row) + '\n')
        f.write('bigTop: .byte ' + ', '.join(map(str, big_top)) + '\n')
        f.write('bigBot: .byte ' + ', '.join(map(str, big_bot)) + '\n')
    print(f'menutekenset: {nxt} van 256 tekens gebruikt')
    PAL = [(0, 0, 0), (255, 255, 255), (129, 51, 56), (117, 206, 200), (142, 60, 151), (86, 172, 77),
           (46, 44, 155), (237, 241, 113), (142, 80, 41), (85, 56, 0), (196, 108, 113), (74, 74, 74),
           (123, 123, 123), (169, 255, 159), (112, 109, 235), (178, 178, 178)]
    cols = [PAL[0], PAL[MID], PAL[DEPTH], PAL[FACE]]
    img = Image.new('RGB', (W * 2, H))
    for y in range(H):
        for x in range(W):
            img.putpixel((2 * x, y), cols[pix[y][x]])
            img.putpixel((2 * x + 1, y), cols[pix[y][x]])
    img.resize((W * 8, H * 4), Image.NEAREST).save(os.path.join(OUT, 'logo.png'))
    print(f'logo: {len(chars)} tekens, {COLS} x {ROWS}')
