"""Draw the hit-detection data over the fighter frames.

HitCheck (src/game/gamelogic.s) works in FighterX units (2 pixels), measured
from the fighter's X, forward for a fighter facing right:
  - attacks: AttackFrames ($74b0) = the striking frame of each AttackType,
    AttackReach ($74bb) = strike point, AttackWidth ($74cf) = tolerance,
    AttackBands ($74c5) = which of 6 target points it can hit (bit 5 = 0);
  - bodies: BodyShape ($7544) gives each frame a shape, BodyEdge ($758d)
    gives 6 target points ($80 = none): two high (head), two middle (body,
    back and front), two low (back foot, front foot), going by the values.
The data has no heights, so the points are drawn as six rows of ticks under
each frame (row 0 first), with a faint line up through the picture. Red line
= strike point, orange bar = +/- tolerance. Fighters face right here.

Writes <gfxdir>/hits_attacks.png and <gfxdir>/hits_bodies.png.
Usage: extract_hits.py <main_0600.bin> <gfxdir>   (needs extract_gfx's frames)
"""
import sys, os, struct
from PIL import Image, ImageDraw
img = open(sys.argv[1], 'rb').read(); B = 0x600; out = sys.argv[2]
t = lambda a, n: list(img[a - B:a - B + n])
W = lambda a: struct.unpack_from('>H', img, a - B)[0]
L = lambda a: struct.unpack_from('>I', img, a - B)[0]

# frame box origin, as extract_gfx.py works it out (min x over all frames)
def xs_of(n):
    off = L(0x48220 + 4*n)
    if not off: return []
    a = 0x48220 + off; xs = []
    while True:
        o, cnt = W(a), W(a + 2); a += 4
        if cnt & 0x7f == 0: return xs
        col = (o % 160) // 4
        xs += [col * 8, col * 8 + 15]; a += 6 * (cnt & 0x7f)
x0 = min(x for n in range(96) for x in xs_of(n))

ATTACK = ['MidKick', 'HighKick', 'LowPunch', 'Punch', 'LowKick', 'HeadButt',
          'Sweep', 'Splits', 'FlyingKick', 'Splits']
frames, reach, bands, width = t(0x74b0, 10), t(0x74bb, 10), t(0x74c5, 10), t(0x74cf, 10)
shape = t(0x7544, 73); edge = t(0x758d, 36 * 6)
fdir = os.path.join(out, 'fighters', 'white')
def frame(n): return Image.open(os.path.join(fdir, f'frame{n:02d}.png')).convert('RGB')
fw, fh = frame(0).size; S = 2; BR = 5   # band row height under a frame
def px(u): return (2 * u - x0) * S

def sheet(cells, cols, path):
    rows = (len(cells) + cols - 1) // cols
    cw, ch = fw * S + 8, fh * S + 16 + 6 * BR + 4
    im = Image.new('RGB', (cols * cw, rows * ch), (20, 20, 20))
    for i, (label, fr, draw) in enumerate(cells):
        x, y = (i % cols) * cw, (i // cols) * ch
        im.paste(fr.resize((fw * S, fh * S), Image.NEAREST), (x, y + 14))
        d = ImageDraw.Draw(im); d.text((x + 2, y + 1), label, fill=(230, 230, 120))
        draw(d, x, y + 14)
    im.save(path)

def attack(i):
    def draw(d, x, y):
        sx = x + px(reach[i]); by = y + fh * S + 2
        d.line((sx, y, sx, y + fh * S), fill=(255, 60, 60), width=2)
        for b in range(6):
            if bands[i] & (32 >> b):
                d.rectangle((x, by + b * BR, x + fw * S - 1, by + b * BR + BR - 2), fill=(70, 70, 160))
        d.line((sx - 2 * width[i] * S, y + 3, sx + 2 * width[i] * S, y + 3), fill=(255, 160, 60), width=2)
    return (f'{i} {ATTACK[i]} f{frames[i]}', frame(frames[i]), draw)

def body(s):
    f = shape.index(s) if s in shape else None
    def draw(d, x, y):
        for b in range(6):
            e = edge[s * 6 + b]
            if e & 0x80: continue
            ex = x + px(e); yy = y + fh * S + 2 + b * BR
            d.line((ex, y, ex, y + fh * S), fill=(40, 90, 110))
            d.rectangle((ex - 1, yy, ex + 1, yy + BR - 2), fill=(60, 220, 255))
    fs = [n for n in range(73) if shape[n] == s]
    return (f'shape {s}: f{",".join(map(str, fs))}', frame(f), draw)

sheet([attack(i) for i in range(10)], 5, os.path.join(out, 'hits_attacks.png'))
sheet([body(s) for s in range(35)], 7, os.path.join(out, 'hits_bodies.png'))
print(f'hit tables -> {out}/hits_attacks.png, hits_bodies.png (frame origin x0 = {x0})')
