"""Run the game image in tools/ikemu.py and capture the attract sequence.

Writes docs/images/attract_overview.png (key moments) and
docs/images/title_steps.png (each title step, 20 frames after it starts).
Usage: capture_attract.py <main_0600.bin> <outdir>     (needs machine68k)
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ikemu import Amiga
from PIL import Image, ImageDraw

img, out = open(sys.argv[1], 'rb').read(), sys.argv[2]
os.makedirs(out, exist_ok=True)
a = Amiga(img); a.start()
KEY = {300: 'Step 2: logo revealed by copper bands, sparkles',
       450: 'Step 2: the IK+ logo',
       690: 'Steps 4-5: logo dissolves into sparkles',
       1000: 'Steps 13-16: credits, fighter echoes start',
       1500: 'Steps 23-25: Software Studios panel',
       1830: 'Step 27: the panel splits apart',
       2400: 'Step 31: help page (colour-cycled)',
       3500: 'Demo game (state 1)',
       5000: 'Top 50 scores (state 4, HofDemo)'}
keys, steps, start, prev = [], [], {}, None
for f in range(max(KEY) + 1):
    a.run_frame()
    st = a.mem.r16(0x960)
    if a.mem.r8(0x678) == 8 and f < 3200:
        if st != prev: start[st] = f; prev = st
        if f - start.get(st, -99) == 20: steps.append((f'step {st} (frame {f})', a.grab(scale=1)))
    if f in KEY: keys.append((f'{KEY[f]} - frame {f}', a.grab(scale=1)))

def sheet(shots, cols, path):
    W, H = 320, 214
    im = Image.new('RGB', (cols * W, ((len(shots) + cols - 1) // cols) * H), (40, 40, 40))
    d = ImageDraw.Draw(im)
    for i, (t, s) in enumerate(shots):
        x, y = (i % cols) * W, (i // cols) * H
        im.paste(s, (x, y + 14)); d.text((x + 2, y + 1), t, fill=(255, 255, 0))
    im.save(path)
sheet(keys, 3, os.path.join(out, 'attract_overview.png'))
sheet(steps, 5, os.path.join(out, 'title_steps.png'))
print('title steps start at frames:', start)
