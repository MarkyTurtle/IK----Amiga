"""Boot test for the enhanced game image, in original/tools/ikemu.py (needs machine68k).

Usage: python3 enhanced/tools/test_boot.py [main.bin]      (default enhanced/build/main.bin)

For a 68000, a 68010, a 68EC020 (A1200) and a 68030 it runs the image from its entry and checks that:
  - the title sequence starts (GameState 8);
  - the demo bout starts by itself (GameState 1, no human player);
  - F1 starts a one-player game (HumanControlled set) and the bout runs (the round clock
    counts down);
  - the VBR is put back at 0 on a 68010+ (the test moves it first), and a 68000 skips the
    movec through its illegal-instruction vector; a 68020/030's instruction cache is on
    (the test turns it off first);
  - the mirrored fighter frames are not written over in a bout (MaskRam follows them);
  - nothing is read or written outside the first 1 MB and the chip registers (on the 68030,
    which uses all 32 address bits, that also shows no pointer keeps flags in its top byte);
  - FMODE, BPLCON3 and BPLCON4 are set to OCS values (the test sets them to junk first);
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
import machine68k as m68k

image = open(sys.argv[1] if len(sys.argv) > 1 else os.path.join(ENH, 'build', 'main.bin'), 'rb').read()
if len(sys.argv) > 1:       # another image: the original's names
    N = {v: k for k, v in runpy.run_path(os.path.join(ORIG, 'tools', 'main_ann.py'))['NAMES'].items()}
else:                       # the enhanced build: its own symbols (build/main.lst)
    sys.path.insert(0, HERE)
    from symbols import symbols
    N = symbols()
# the movec d0,vbr in Init (found by its bytes, with the moveq #0,d0 before it)
MOVEC = 0x600 + image.find(bytes.fromhex('70004e7b0801')) + 2
assert MOVEC > 0x600
F1 = 0x50                                   # Amiga raw key code of F1

failed = 0
def check(ok, what):
    global failed
    print(f"  {'ok  ' if ok else 'FAIL'} {what}")
    failed += not ok

for cpu in ('68000', '68010', '68EC020', '68030'):
    print(f'{cpu}:')
    a = Amiga(image, cpu=cpu)
    outside = []        # accesses outside the emulator's 1 MB of RAM and the chip registers
    a.mem.set_invalid_func(lambda mode, width, addr: len(outside) < 5 and outside.append(hex(addr)))
    a.start()
    if cpu != '68000':
        a.cpu.w_reg(m68k.Register.VBR, 0x00c00000)    # as if something moved it to slow/fast RAM
        if cpu != '68010':
            a.cpu.w_reg(m68k.Register.CACR, 0)         # and turned the instruction cache off
    a.reg.update({0x1fc: 0x0003, 0x106: 0x0020, 0x10c: 0x00ff})   # AGA registers left set by something
    after = []          # the next instruction after the movec: movec+4, or the vector
    def hook(pc, last=[0]):
        if last[0] == MOVEC and len(after) < 1: after.append(pc)
        last[0] = pc
    a.cpu.set_instr_hook_callback(hook)
    seen = {}
    for f in range(3900):
        if f == 20: a.cpu.set_instr_hook_callback(None)        # (Init is long done)
        if f == 300 and 'MaskRam' in N:     # the mirrored fighter frames, once built
            mlo, mhi = N['FighterFrameTableMirrored'], N['MIRRORED_END']
            mirrored = a.mem.r_block(mlo, mhi - mlo)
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
    if cpu == '68000':
        check(bool(after) and after[0] != MOVEC + 4,
              'the movec to VBR is skipped through the illegal-instruction vector')
    else:
        check(a.cpu.r_reg(m68k.Register.VBR) == 0 and after == [MOVEC + 4],
              'VBR set back to 0 (it was $C00000)')
        if cpu != '68010':
            check(a.cpu.r_reg(m68k.Register.CACR) & 1 == 1,
                  f"instruction cache on (CACR ${a.cpu.r_reg(m68k.Register.CACR):x}; it was off)")
    if 'MaskRam' in N:
        check(a.mem.r_block(mlo, mhi - mlo) == mirrored and N['MaskRam'] >= mhi,
              f'the mirrored fighter frames (${mlo:x}-${mhi - 1:x}) untouched by the bout, '
              f'MaskRam after them (${N["MaskRam"]:x})')
    check(not outside, f'no access outside the first 1 MB and the chip registers{" " + str(outside) if outside else ""}'
          + (' (a 68030 sees all 32 address bits: no flags kept in the top byte of a pointer)'
             if cpu == '68030' else ''))
    check((a.reg[0x1fc], a.reg[0x106], a.reg[0x10c]) == (0, 0x0c00, 0x0011),
          'FMODE, BPLCON3 and BPLCON4 set to their OCS values (they were left set)')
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
