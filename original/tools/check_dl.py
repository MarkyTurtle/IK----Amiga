"""Check a built dl.IK+ module against the game image.

Loads the hunk file the way LoadSeg would (one code hunk, HUNK_RELOC32 applied
at base 0), then checks:
  - the header the EaglePlayer "Dave Lowe" replayer tests (EP_Check3)
  - every DL_SampleInfo record (14 bytes: +$02 start.l, +$06 length.w) points at
    sample bytes that match an instrument's sample in the game image

Usage: check_dl.py <dl.IK+> <main_0600.bin>
"""
import sys, struct
sys.path.insert(0, __import__('os').path.dirname(__file__))
import ikmusic as M

f = open(sys.argv[1], 'rb').read()
L = lambda b, o: struct.unpack_from('>I', b, o)[0]
W = lambda b, o: struct.unpack_from('>H', b, o)[0]
fail = []

assert L(f, 0) == 0x3f3 and L(f, 8) == 1, 'expected a single-hunk executable'
assert L(f, 24) == 0x3e9, 'expected HUNK_CODE'
n = L(f, 28); code = bytearray(f[32:32 + 4*n]); p = 32 + 4*n
relocs = []
if L(f, p) == 0x3ec:
    p += 4
    while True:
        c = L(f, p); p += 4
        if c == 0: break
        p += 4                                   # target hunk (0)
        relocs += [L(f, p + 4*i) for i in range(c)]; p += 4*c
# Check3 (as in Dave Lowe_v3.asm)
if not (f[20] and L(code, 0) == 0x70FF4E75 and code[4:12] == b'UNCLEART'
        and L(code, 12) and L(code, 16) and L(code, 24)):
    fail.append('header fails the replayer\'s Check3')
# sample table
m = M.Img(sys.argv[2]); img = m.b; B = 0x600
si, si_end = L(code, 28), L(code, 32)
if (si_end - si) % 14: fail.append('sample table size is not a multiple of 14')
inst_samples = {}
for d in M.instruments(m).values():
    inst_samples[img[d['ptr'] - B:d['ptr'] - B + d['len']*2]] = d['ptr']
count = (si_end - si) // 14
for k in range(count):
    r = si + 14*k; start, ln = L(code, r + 2), W(code, r + 6)
    data = bytes(code[start:start + ln*2])
    if data not in inst_samples:
        fail.append(f'sample record {k}: {ln*2} bytes at module offset ${start:x} match no instrument sample')
print(f'{sys.argv[1]}: {len(f)} bytes, {len(relocs)} relocations, {count} sample records')
for x in fail: print('FAIL:', x)
sys.exit(1 if fail else 0)
