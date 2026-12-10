"""Capture the title-sequence graphics effects for docs/TITLE_GFX.md.

Runs the game image in tools/ikemu.py and writes docs/images/title_gfx.png:
the copper-band wipe, the sparkles, the tile puzzle being scrambled and
solved, the panel splitting, and two things never shown on screen: the
hidden screen at $78000 (fighters, mirrored echoes) and the outline mask.
Usage: capture_title_gfx.py <main_0600.bin> <outdir>     (needs machine68k)
"""
import sys, os, runpy
here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, here)
from ikemu import Amiga
from PIL import Image, ImageDraw

img, out = open(sys.argv[1], 'rb').read(), sys.argv[2]
N = {v: k for k, v in runpy.run_path(os.path.join(here, 'main_ann.py'))['NAMES'].items()}
a = Amiga(img); a.start()
BOX = (80, 40, 240, 161)                     # the 160x121 title box on screen

def planes(base, w=320, h=200, pal=None, nplanes=4, stride=160, pstride=40):
    """Render interleaved planar memory (as in the game's screens)."""
    im = Image.new('RGB', (w, h)); px = im.load()
    for y in range(h):
        for xb in range(w // 8):
            bs = [a.mem.r8(base + y * stride + p * pstride + xb) for p in range(nplanes)]
            for b in range(8):
                c = sum(((bs[p] >> (7 - b)) & 1) << p for p in range(nplanes))
                px[xb * 8 + b, y] = pal[c]
    return im

def amiga_rgb(w): return (((w >> 8) & 15) * 17, ((w >> 4) & 15) * 17, (w & 15) * 17)

shots = []
def want(step, frame, label, crop=True):
    return dict(step=step, frame=frame, label=label, crop=crop)
PLAN = [want(2, 60, 'step 2: copper-band wipe'),
        want(2, 420, 'step 2: sparkles leave trails'),
        want(23, 59, 'step 23: tiles placed, scrambled'),
        want(24, 70, 'step 24: solving (effect 4)'),
        want(24, 140, 'step 24: solving (effect 9)'),
        want(25, 5, 'step 25: solved'),
        want(27, 40, 'step 27: plane 0/1 halves apart'),
        want(27, 120, 'step 27: plane 2/3 halves inwards')]
todo = list(PLAN); hidden = None
for f in range(3000):
    a.run_frame()
    if a.mem.r8(N['GameState']) != 8: continue
    st, sf = a.mem.r16(N['TitleStep']), a.mem.r16(N['TitleStepFrames'])
    for w in list(todo):
        if st == w['step'] and sf == w['frame']:
            g = a.grab(scale=1)
            shots.append((w['label'], g.crop(BOX).resize((320, 242), Image.NEAREST) if w['crop'] else g))
            todo.remove(w)
    if st == 14 and sf == 200 and hidden is None:
        regs = a.snap[0]
        pal = [amiga_rgb(regs.get(0x180 + 2 * i, 0)) for i in range(16)]
        pal = [p if p != (0, 0, 0) or i == 0 else (90, 90, 90) for i, p in enumerate(pal)]
        hidden = planes(0x78000, pal=pal)
        mask = planes(0x66e20, pal=[(0, 0, 0), (255, 255, 255)], nplanes=1, stride=40)
    if not todo and hidden is not None: break

W, H = 320, 256
cols = 4
rows = (len(shots) + cols - 1) // cols + 1
sheet = Image.new('RGB', (cols * W, rows * H), (40, 40, 40))
d = ImageDraw.Draw(sheet)
for i, (t, s) in enumerate(shots):
    x, y = (i % cols) * W, (i // cols) * H
    sheet.paste(s, (x, y + 14)); d.text((x + 2, y + 1), t, fill=(255, 255, 0))
y = (rows - 1) * H
sheet.paste(hidden.resize((320, 200)), (0, y + 14))
d.text((2, y + 1), 'hidden screen $78000 (step 14)', fill=(255, 255, 0))
sheet.paste(mask, (W, y + 14))
d.text((W + 2, y + 1), 'outline mask $66E20 (step 14)', fill=(255, 255, 0))
os.makedirs(out, exist_ok=True)
sheet.save(os.path.join(out, 'title_gfx.png'))
print('wrote', os.path.join(out, 'title_gfx.png'))
