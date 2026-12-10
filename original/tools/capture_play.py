"""Capture a one-player game in tools/ikemu.py: the fight, pause mode and
both bonus rounds. To reach a bonus round quickly it pokes the game's own
variables: BoutsToBonus ($84D) = 2 and FighterPoints ($7D2) = 6, so the
player wins the bout at once and the next round is a bonus round;
BonusToggle ($6A4) picks balls (0) or bombs (1). Nobody moves the joystick,
so the player's fighter just stands there.

Writes <outdir>/play.png.   Usage: capture_play.py <main_0600.bin> <outdir>
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ikemu import Amiga, RAW
from PIL import Image, ImageDraw

img, out = open(sys.argv[1], 'rb').read(), sys.argv[2]
shots = []

def game():
    a = Amiga(img); a.start()
    for f in range(900): a.run_frame()
    a.type_keys([RAW['F1']])
    for f in range(300): a.run_frame()
    return a

a = game()
for f in range(120): a.run_frame()
shots.append(('One-player fight (state 1)', a.grab(scale=1)))
a.type_keys([RAW['SPACE']])
for f in range(221): a.run_frame()
shots.append(('Pause mode: the kata (state 6)', a.grab(scale=1)))

for toggle, name, at in ((0, 'Bonus round: balls (state 5)', 330), (1, 'Bonus round: bombs (state 7)', 330)):
    a = game()
    a.mem.w8(0x84d, 2); a.mem.w8(0x7d2, 6); a.mem.w8(0x6a4, toggle)
    start = None
    for f in range(2000):
        a.run_frame()
        if a.mem.r8(0x678) in (5, 7) and start is None: start = f
        if start is not None and f - start == at:
            shots.append((name, a.grab(scale=1))); break

W, H = 320, 214
sheet = Image.new('RGB', (2 * W, 2 * H), (40, 40, 40)); d = ImageDraw.Draw(sheet)
for i, (t, s) in enumerate(shots):
    x, y = (i % 2) * W, (i // 2) * H
    sheet.paste(s, (x, y + 14)); d.text((x + 2, y + 1), t, fill=(255, 255, 0))
os.makedirs(out, exist_ok=True); sheet.save(os.path.join(out, 'play.png'))
