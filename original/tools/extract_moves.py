"""Render every fighter move as a strip of its animation frames.

Moves (src/game/fighters.s): MoveStartStep ($9e0a) gives each move's first
step; a move runs to the next move's first step - 1. For each step:
MoveStepFrame ($9e34) = fighter frame, MoveStepDX ($9f28) = horizontal move
(2-pixel units, in the facing direction), MoveStepFlags ($a01c).

Usage: extract_moves.py <main_0600.bin> <gfxdir>   (needs extract_gfx's frames)
"""
import sys, os
from PIL import Image, ImageDraw
img = open(sys.argv[1], 'rb').read(); B = 0x600; out = sys.argv[2]
starts = list(img[0x9e0a - B:0x9e34 - B]); frames = list(img[0x9e34 - B:0x9f28 - B])
dxs = [x - 256 if x > 127 else x for x in img[0x9f28 - B:0xa01c - B]]
flags = list(img[0xa01c - B:0xa110 - B])
fdir = os.path.join(out, 'fighters', 'white')
cache = {}
def frame(n):
    if n not in cache:
        p = os.path.join(fdir, f'frame{n:02d}.png')
        cache[n] = Image.open(p).convert('RGB') if os.path.exists(p) else None
    return cache[n]
fw, fh = Image.open(os.path.join(fdir, 'frame00.png')).size
os.makedirs(os.path.join(out, 'moves'), exist_ok=True)
rows = []
for m in range(len(starts)):
    a = starts[m]; b = starts[m + 1] if m + 1 < len(starts) else len(frames)
    steps = list(range(a, b))
    strip = Image.new('RGB', (max(1, len(steps)) * (fw + 2), fh + 12), (24, 24, 24))
    d = ImageDraw.Draw(strip)
    for i, s in enumerate(steps):
        f = frame(min(frames[s], 0x57))
        if f: strip.paste(f, (i * (fw + 2), 12))
        d.text((i * (fw + 2) + 1, 0), f'{frames[s]}{"*" if flags[s] & 8 else ""}', fill=(200, 200, 80))
    strip.save(os.path.join(out, 'moves', f'move{m:02d}.png'))
    rows.append((m, strip))
W = max(s.size[0] for _, s in rows) + 40
sheet = Image.new('RGB', (W, sum(s.size[1] + 4 for _, s in rows)), (0, 0, 0))
y = 0; d = ImageDraw.Draw(sheet)
for m, s in rows:
    d.text((2, y + 30), f'{m:02d}', fill=(255, 255, 255)); sheet.paste(s, (40, y)); y += s.size[1] + 4
sheet.save(os.path.join(out, 'moves_sheet.png'))
print(f'{len(rows)} moves -> {out}/moves/, {out}/moves_sheet.png')
