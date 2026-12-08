"""Run the attract demo in tools/ikemu.py and capture each background gag.

The frame numbers are where each gag shows in this (deterministic) run.
Writes <outdir>/gags.png.  Usage: capture_gags.py <main_0600.bin> <outdir>
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ikemu import Amiga
from PIL import Image, ImageDraw

SHOTS = [  # frame, crop box, caption
    (4918, (80, 10, 180, 70), '2 spider on a thread from the gate'),
    (5470, (10, 92, 90, 124), '3 caterpillar on the path'),
    (3052, (0, 60, 120, 100), '4 fish jumping'),
    (3380, (220, 60, 320, 125), '5 leaves falling from the tree'),
    (3600, (110, 60, 210, 110), '7 periscope in the sun\'s reflection'),
]
img, out = open(sys.argv[1], 'rb').read(), sys.argv[2]
a = Amiga(img); a.start()
want = {f: (b, t) for f, b, t in SHOTS}; got = []
for f in range(max(want) + 1):
    a.run_frame()
    if f in want:
        b, t = want[f]; got.append((t, f, a.grab(scale=1).crop(b)))
W, H = 400, 230
sheet = Image.new('RGB', (2 * W, 3 * H), (30, 30, 30)); d = ImageDraw.Draw(sheet)
for i, (t, f, im) in enumerate(got):
    x, y = (i % 2) * W, (i // 2) * H
    w, h = im.size; k = min(W // w, (H - 14) // h)
    sheet.paste(im.resize((w * k, h * k), Image.NEAREST), (x, y + 14))
    d.text((x + 2, y + 1), f'{t} - frame {f}', fill=(255, 255, 0))
os.makedirs(out, exist_ok=True); sheet.save(os.path.join(out, 'gags.png'))
