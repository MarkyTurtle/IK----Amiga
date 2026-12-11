"""Run the game assembled at $600 and at $500 side by side and check they do the same.

check_reloc.py only checks the pointers in the tables it is told about. A number in
the code that is really an address (say `addi.l #$48220,d0` for FighterFrameTable)
is invisible to it, and breaks as soon as code is added or removed in front of it:
the enhanced game's first change found one. This test finds them by running both
builds:

  - each frame's trace of instruction addresses is hashed, with the $500 build's
    addresses moved up by $100 (inside the image), and so are the two screens;
  - the first frame where the traces differ is run again, and the first
    instruction that differs is printed with the instructions before it.

RandomWord's numbers depend on the memory around it (see run), so both runs get
the same numbers from one generator instead. With RELOC_OWN_RANDOM=1 they keep their
own: the enhanced game's RandomWord no longer reads memory, so it passes that way too. The two builds run in separate processes (machine68k has one CPU core per
process). Inputs: tools/scenario.py (a one-player game, both bonus rounds, pause mode,
FREZ).

Usage: check_reloc_run.py <main at $600> <main at $500> [frames]
"""
import sys, os, struct, hashlib, subprocess

HERE = os.path.dirname(os.path.abspath(__file__))
SHIFT = 0x100
RANDOM_TAIL = bytes.fromhex('02800000ffff4cdf01084e75')   # RandomWord: andi.l #$ffff,d0; movem.l (a7)+,d3/a0; rts


def run(path, load, frames, dump=-1, out=None):
    # dump >= 0: stop at that frame and return its trace, or (out == 'screens') its screens
    sys.path.insert(0, HERE)
    from ikemu import Amiga
    from scenario import play
    import machine68k as m
    img = open(path, 'rb').read()
    end = load + len(img)
    a = Amiga(img, load=load)
    a.start(pc=0xac0 - (0x600 - load))
    tr = []
    up = 0x600 - load
    # RandomWord reads up to 32 KB either side of Random, vectors and all, so its
    # numbers depend on where everything is. Both runs get the same numbers instead:
    # at its movem.l (after andi.l #$ffff,d0), d0 is replaced from one LCG.
    i = img.find(RANDOM_TAIL)
    assert i >= 0 and img.find(RANDOM_TAIL, i + 1) < 0, 'RandomWord not found'
    rnd_pc, seed = load + i + 6, [12345]
    if os.environ.get('RELOC_OWN_RANDOM'):    # the game's own numbers (the enhanced game's
        rnd_pc = -1                           # don't depend on the layout)
    D0 = m.Register.D0
    def hook(pc):
        tr.append(pc + up if load <= pc < end else pc)
        if pc == rnd_pc:
            seed[0] = (seed[0] * 1103515245 + 12345) & 0x7fffffff
            a.cpu.w_reg(D0, seed[0] >> 15 & 0xffff)
    a.cpu.set_instr_hook_callback(hook)
    lines = []
    for f in range(frames):
        play(a, f, up)
        tr.clear()
        a.run_frame()
        if f == dump:
            return tr if out != 'screens' else ['%02x' % b for b in
                a.mem.r_block(0x70000, 0x7d00) + a.mem.r_block(0x78000, 0x7000)]
        h = hashlib.sha1(struct.pack('>%dI' % len(tr), *tr)).hexdigest()[:12]
        scr = a.mem.r_block(0x70000, 0x7d00) + a.mem.r_block(0x78000, 0x7000)   # (the stack is above)
        lines.append(h + ':' + hashlib.sha1(scr).hexdigest()[:12])
    return lines


def child():
    path, load, frames, dump, out = sys.argv[2], int(sys.argv[3], 16), int(sys.argv[4]), int(sys.argv[5]), sys.argv[6]
    r = run(path, load, frames, dump, 'screens' if out.endswith('.scr') else None)
    open(out, 'w').write('\n'.join(('%x' % p) if isinstance(p, int) else p for p in r))


def both(a, b, frames, dump=-1, screens=False):
    outs = ['/tmp/_reloc_a' + ('.scr' if screens else '.txt'), '/tmp/_reloc_b' + ('.scr' if screens else '.txt')]
    ps = [subprocess.Popen([sys.executable, __file__, '--child', p, l, str(frames), str(dump), o])
          for p, l, o in ((a, '600', outs[0]), (b, '500', outs[1]))]
    for p in ps:
        if p.wait(): sys.exit('a run failed')
    return [open(o).read().split() for o in outs]


def main():
    a, b = sys.argv[1], sys.argv[2]
    frames = int(sys.argv[3]) if len(sys.argv) > 3 else 4000
    ha, hb = both(a, b, frames)
    for f, (x, y) in enumerate(zip(ha, hb)):
        if x != y and x.split(':')[0] == y.split(':')[0]:
            sa, sb = both(a, b, f + 1, f, screens=True)
            d = [i for i in range(len(sa)) if sa[i] != sb[i]]
            at = lambda i: 0x70000 + i if i < 0x7d00 else 0x78000 + i - 0x7d00
            sys.exit(f'frame {f}: the same code ran, but the screens differ (data that should '
                     f'be a label, or a label that should be a number): {len(d)} bytes, '
                     f'from ${at(d[0]):x} to ${at(d[-1]):x}')
        if x != y:
            ta, tb = both(a, b, f + 1, f)
            for i, (p, q) in enumerate(zip(ta, tb)):
                if p != q:
                    print(f'frame {f}: the traces part after {i} instructions')
                    print('  $600 build:', ' '.join(ta[max(0, i - 10):i + 3]))
                    print('  $500 build:', ' '.join(tb[max(0, i - 10):i + 3]), '(moved up by $100)')
                    break
            sys.exit(1)
    print(f'relocate  : the $600 and $500 builds run the same for {frames} frames')


if __name__ == '__main__':
    child() if sys.argv[1] == '--child' else main()
