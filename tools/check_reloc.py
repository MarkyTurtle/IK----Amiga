"""Check that the data tables' pointers are labels, not numbers.

build.sh assembles src/main.s a second time at $500 instead of $600. Every
pointer listed in tools/main_ann.py (PTRTABLES) and every pointer in the
music data (tools/ikmusic.py) must then be $100 lower than in the original.
(The game can't be moved up: it reaches its first 32 KB with absolute short
addresses, which would go past $7fff.)

Usage: check_reloc.py <main_0600.bin> <main assembled at $500>
"""
import sys, os, struct, runpy
here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, here)
import ikmusic

B, SHIFT = 0x600, -0x100
a = open(sys.argv[1], 'rb').read(); b = open(sys.argv[2], 'rb').read()
ann = runpy.run_path(os.path.join(here, 'main_ann.py'))
tabs = dict(ann.get('PTRTABLES', {}))
if ann.get('MUSIC_POINTERS'): tabs.update(ikmusic.pointer_fields(ikmusic.Img(sys.argv[1])))
ok, bad = 0, []
for t, n in sorted(tabs.items()):
    for i in range(n):
        o = t - B + 4 * i
        va, vb = struct.unpack_from('>I', a, o)[0], struct.unpack_from('>I', b, o)[0]
        if B <= va < B + len(a):
            if vb == va + SHIFT: ok += 1
            else: bad.append(f'${t + 4*i:05x}: ${va:05x} -> ${vb:05x}')
if bad: sys.exit('pointers that did not move:\n  ' + '\n  '.join(bad))
print(f'relocate  : {ok} table pointers move with the code')
