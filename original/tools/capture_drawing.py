"""Capture how a frame of a bout is drawn, for docs/DRAWING.md.

Runs the demo bout in tools/ikemu.py and writes docs/images/drawing.png:
 - the screen with last frame's erase list drawn over it (each entry is a
   32-pixel-wide run of lines that EraseListed copies back from the arena);
 - the shadow strip (plane 0, lines 192-199) just before and just after
   SlantShadows, zoomed.
Usage: capture_drawing.py <main_0600.bin> <outdir>     (needs machine68k)
"""
import sys, os, runpy
here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, here)
from ikemu import Amiga
from PIL import Image, ImageDraw

img, out = open(sys.argv[1], 'rb').read(), sys.argv[2]
N = {v: k for k, v in runpy.run_path(os.path.join(here, 'main_ann.py'))['NAMES'].items()}
a = Amiga(img); a.start()

def strip(base):
    """plane 0 of lines 192-199 at base, as a 320x8 image."""
    im = Image.new('L', (320, 8))
    px = im.load()
    for y in range(8):
        for xb in range(40):
            b = a.mem.r8(base + (192 + y) * 160 + xb)
            for k in range(8): px[xb * 8 + k, y] = 255 if b >> (7 - k) & 1 else 0
    return im

fight_frames = 0
for f in range(20000):
    a.run_frame()
    if a.mem.r8(N['GameState']) == 1: fight_frames += 1
    if fight_frames == 400: break

# one more frame, watching EraseListed and SlantShadows
grabbed = {}
SLANT, SLANT_RTS, ERASE = N['SlantShadows'], 0x0b704, N['EraseListed']
def hook(pc):
    if pc == ERASE and 'erase' not in grabbed:
        lst, p = [], a.mem.r32(N['EraseList'])
        for _ in range(60):
            adr, n = a.mem.r32(p), a.mem.r16(p + 4) & 0x7f
            if adr == 0 or n == 0: break
            lst.append((adr, n)); p += 6
        grabbed['erase'] = (a.mem.r32(N['ScreenBack']), lst)
    if pc == SLANT and 'before' not in grabbed:
        grabbed['back'] = a.mem.r32(N['ScreenBack'])
        grabbed['before'] = strip(grabbed['back'])
    if pc == SLANT_RTS and 'before' in grabbed and 'after' not in grabbed:
        grabbed['after'] = strip(grabbed['back'])
a.cpu.set_instr_hook_callback(hook)
while 'after' not in grabbed: a.run_frame()
a.cpu.set_instr_hook_callback(None)
a.run_frame(); a.run_frame()
screen = a.grab(scale=1).convert('RGB')

# the erase list belongs to the screen it was drawn on; show it over the current picture
back, lst = grabbed['erase']
d = ImageDraw.Draw(screen)
for adr, n in lst:
    off = (adr - back) & 0x7ffe
    y, xb = divmod(off, 160)
    x = xb * 8
    d.rectangle([x, y, x + 31, y + n - 1], outline=(255, 0, 255))

W = 640
sheet = Image.new('RGB', (W, 600), (40, 40, 40))
dd = ImageDraw.Draw(sheet)
y = 0
dd.text((2, y + 1), f'screen, with the {len(lst)} erase-list runs of the frame (magenta)', fill=(255, 255, 0))
sheet.paste(screen.resize((640, 400), Image.NEAREST), (0, y + 14)); y += 414
for key, label in (('before', 'shadow strip, lines 192-199, before SlantShadows'),
                   ('after', 'the same strip after SlantShadows (left half out to the left, right half to the right)')):
    dd.text((2, y + 1), label, fill=(255, 255, 0))
    sheet.paste(grabbed[key].resize((640, 48), Image.NEAREST).convert('RGB'), (0, y + 14)); y += 66
os.makedirs(out, exist_ok=True)
sheet = sheet.crop((0, 0, W, y))
sheet.save(os.path.join(out, 'drawing.png'))
print('erase runs', len(lst), '-> wrote drawing.png')
