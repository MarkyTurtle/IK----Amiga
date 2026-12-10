"""Extract IK+ graphics from the game image to PNG.

Formats (see docs/FORMATS.md):
  pictures   320x200x4, Atari ST layout (per line: 20 x [plane0..plane3 word]);
             converted in place to Amiga interleaved bitplanes by L_01bca
  fighters   96-slot offset table at $48220 (88 used); each frame is a list of
             runs: [offset.w][count.w] then count x (w0,w1,w2) = one 16-pixel
             column line in 3 bits; offset = row*160 + column_bytes*4 (raw form,
             converted by L_01e2a at start-up); count 0 ends the frame.
             Each fighter routes w0/w1/w2 to different bitplanes (L_093c8 etc).
  shadows    $483a0: 96 frames x 8 lines x 80 pixels, 1 bitplane (L_0af7e)
  font       $909e: 48 chars x 5 lines, 8 pixels, 1 bitplane, codes $30-$5f

Usage: extract_gfx.py <main_0600.bin> <outdir>
"""
import sys, os, struct
import numpy as np
from PIL import Image

B = 0x600
img = open(sys.argv[1], 'rb').read(); out = sys.argv[2]
W = lambda a: struct.unpack_from('>H', img, a - B)[0]
L = lambda a: struct.unpack_from('>I', img, a - B)[0]
rgb = lambda c: (((c >> 8) & 15) * 17, ((c >> 4) & 15) * 17, (c & 15) * 17)
def palette(a): return [W(a + 2*i) for i in range(16)]

ARENA = 0x2c5ca; SHEET = 0x1ca5c; TITLE = 0x248ca
COPPER_GAME = 0xbf0; DIW_V = 0x34
TITLE_PAL = 0x5116                         # final palette of the title sequence

def st_picture(a, lines=200):
    """indices[y][x] from an ST-layout 4-plane picture"""
    raw = np.frombuffer(img[a - B:a - B + lines * 160], '>u2').reshape(lines, 20, 4)
    idx = np.zeros((lines, 320), np.uint8)
    for p in range(4):
        bits = np.unpackbits(raw[:, :, p].astype('>u2').view(np.uint8).reshape(lines, 40), axis=1)
        idx |= (bits << p).astype(np.uint8)
    return idx

def copper_palettes(cl, lines=200, start=None):
    """Per-display-line palettes from a copper list (waits + COLORxx moves)."""
    pal = list(start or [0] * 16); per_line = []; p = cl; wait = 0; events = []
    while True:
        a, b = W(p), W(p + 2); p += 4
        if a == 0xffff and b == 0xfffe: break
        if a & 1: wait = a >> 8; continue
        if 0x180 <= a < 0x1a0: events.append((wait, (a - 0x180) // 2, b))
    k = 0
    for y in range(lines):
        while k < len(events) and events[k][0] <= DIW_V + y:
            pal[events[k][1]] = events[k][2]; k += 1
        per_line.append(list(pal))
    return per_line

def save_indexed(path, idx, pal):
    im = Image.fromarray(idx, 'P'); flat = []
    for c in pal: flat += rgb(c)
    im.putpalette(flat + [0] * (768 - len(flat)))
    im.save(path)

def save_lines(path, idx, per_line):
    a = np.zeros(idx.shape + (3,), np.uint8)
    for y in range(idx.shape[0]):
        lut = np.array([rgb(c) for c in per_line[y]], np.uint8); a[y] = lut[idx[y]]
    Image.fromarray(a).save(path)

def fighter_frame(n, table=0x48220):
    off = L(table + 4*n)
    if not off: return None
    a = table + off; px = {}
    while True:
        o, cnt = W(a), W(a + 2); a += 4
        if cnt & 0x7f == 0: break
        row, col = o // 160, (o % 160) // 4
        for i in range(cnt & 0x7f):
            w0, w1, w2 = W(a), W(a + 2), W(a + 4); a += 6
            for b in range(16):
                v = ((w0 >> (15 - b)) & 1) | (((w1 >> (15 - b)) & 1) << 1) | (((w2 >> (15 - b)) & 1) << 2)
                if v: px[(row + i, col * 8 + b)] = v
    return px

# fighter colour routing: data bit -> bitplanes (L_093c8 white, L_094c8 red, L_095ce blue)
ROUTE = {'white': lambda w0, w1, w2: (w0 << 1) | (w1 << 2) | (w2 << 3),
         'red':   lambda w0, w1, w2: w1 | (w0 << 1) | (w1 << 2) | (w2 << 3),
         'blue':  lambda w0, w1, w2: w1 | (w0 << 1) | (w2 << 3)}

def main():
    os.makedirs(out, exist_ok=True)
    game_lines = copper_palettes(COPPER_GAME)
    sky_pal = game_lines[60]                              # upper screen (scenery)
    game_pal = game_lines[160]                            # copper palette where the fighters stand
    # --- pictures
    save_lines(os.path.join(out, 'arena.png'), st_picture(ARENA), game_lines)
    save_indexed(os.path.join(out, 'arena_indexed.png'), st_picture(ARENA), sky_pal)
    save_indexed(os.path.join(out, 'sprite_sheet.png'), st_picture(SHEET), game_pal)
    save_indexed(os.path.join(out, 'title.png'), st_picture(TITLE), palette(TITLE_PAL))
    # --- fighters
    frames = {n: fighter_frame(n) for n in range(96)}
    used = {n: f for n, f in frames.items() if f}
    ys = [y for f in used.values() for y, _ in f]; xs = [x for f in used.values() for _, x in f]
    y0, y1, x0, x1 = min(ys), max(ys) + 1, min(xs), max(xs) + 1
    h, w = y1 - y0, x1 - x0
    for name, route in ROUTE.items():
        d = os.path.join(out, 'fighters', name); os.makedirs(d, exist_ok=True)
        sheet = np.zeros((12 * (h + 2), 8 * (w + 2)), np.uint8)
        for n, f in used.items():
            fr = np.zeros((h, w), np.uint8)
            for (y, x), v in f.items():
                fr[y - y0, x - x0] = route(v & 1, (v >> 1) & 1, (v >> 2) & 1)
            save_indexed(os.path.join(d, f'frame{n:02d}.png'), fr, game_pal)
            r, c = divmod(n, 8); sheet[r*(h+2)+1:r*(h+2)+1+h, c*(w+2)+1:c*(w+2)+1+w] = fr
        save_indexed(os.path.join(out, 'fighters', f'{name}_sheet.png'), sheet, game_pal)
    # --- shadows (96 x 8 lines x 80 px)
    sh = np.unpackbits(np.frombuffer(img[0x483a0 - B:0x483a0 - B + 96*80], np.uint8)).reshape(96*8, 80)
    sheet = np.zeros((12 * 10, 8 * 82), np.uint8)
    for n in range(96):
        r, c = divmod(n, 8); sheet[r*10+1:r*10+9, c*82+1:c*82+81] = sh[n*8:n*8+8]
    save_indexed(os.path.join(out, 'shadows_sheet.png'), sheet, [0x000, 0xccc] + [0]*14)
    # --- font
    chars = [np.unpackbits(np.frombuffer(img[0x909e - B + 5*i:0x909e - B + 5*i + 5], np.uint8)).reshape(5, 8) for i in range(48)]
    row = np.concatenate([np.pad(c, 1) for c in chars], 1)
    save_indexed(os.path.join(out, 'font.png'), row, [0x000, 0xeee] + [0]*14)
    print(f'pictures 3, fighter frames {len(used)} x 3 colours (frame box {w}x{h}), shadows 96, font 48 chars -> {out}')

if __name__ == '__main__':
    main()
