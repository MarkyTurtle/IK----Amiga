"""Boot test for the enhanced game image, in original/tools/ikemu.py (needs machine68k).

Usage: python3 enhanced/tools/test_boot.py [main.bin]      (default enhanced/build/main.bin)

For a 68000 and a 68EC020 (A1200) it runs the image from its entry and checks that:
  - the title sequence starts (GameState 8);
  - the demo bout starts by itself (GameState 1, no human player);
  - F1 starts a one-player game (HumanControlled set) and the bout runs (the round clock
    counts down);
  - each keyboard handshake waits for CIA-A timer B, loaded with at least 61 E clock
    ticks (86 us, what the keyboard needs);
and saves a screenshot of each run in enhanced/build/. Exit status 1 if a check fails.
"""
import os, sys, runpy

HERE = os.path.dirname(os.path.abspath(__file__))
ENH = os.path.dirname(HERE)
ORIG = os.path.join(os.path.dirname(ENH), 'original')
sys.path.insert(0, os.path.join(ORIG, 'tools'))
from ikemu import Amiga

image = open(sys.argv[1] if len(sys.argv) > 1 else os.path.join(ENH, 'build', 'main.bin'), 'rb').read()
N = {v: k for k, v in runpy.run_path(os.path.join(ORIG, 'tools', 'main_ann.py'))['NAMES'].items()}
F1 = 0x50                                   # Amiga raw key code of F1

failed = 0
def check(ok, what):
    global failed
    print(f"  {'ok  ' if ok else 'FAIL'} {what}")
    failed += not ok

for cpu in ('68000', '68EC020'):
    print(f'{cpu}:')
    a = Amiga(image, cpu=cpu); a.start()
    seen = {}
    for f in range(3900):
        if f == 3400: a.type_keys([F1])
        a.run_frame()
        gs = a.mem.r8(N['GameState'])
        seen.setdefault(gs, f)
        if f == 3300:
            demo = gs == 1 and a.mem.r8(N['HumanControlled']) == 0 and a.mem.r8(N['HumanControlled'] + 1) == 0
        if f == 3600:
            clock0 = a.mem.r8(N['RoundClock'])
    check(8 in seen, f'title sequence (state 8 from frame {seen.get(8)})')
    check(demo, 'the demo bout runs by itself (state 1, no human player)')
    check(a.mem.r8(N['HumanControlled']) == 1, 'F1 starts a one-player game')
    check(a.mem.r8(N['GameState']) == 1 and a.mem.r8(N['RoundClock']) < clock0,
          f"the bout runs (clock {clock0:x} -> {a.mem.r8(N['RoundClock']):x}, BCD)")
    # the keyboard handshake: KDAT held low until CIA-A timer B (one-shot) runs out
    t = a.tb_starts
    check(len(t) >= 3500 and min(t) >= 61 and a.tb_left <= 0,
          f'keyboard handshake timed by CIA-A timer B ({len(t)} times, {min(t, default=0)} E clock ticks, at least 61 = 86 us)')
    shot = os.path.join(ENH, 'build', f'test_boot_{cpu}.png')
    os.makedirs(os.path.dirname(shot), exist_ok=True)
    a.grab(shot)
    print(f'  screenshot: {os.path.relpath(shot)}')

sys.exit(1 if failed else 0)
