"""Generate src/music/ik_music.s: the IK+ music player and song as structured,
relocatable, commented source, from src/main.s (player code and comments) and
the game image (data).

One source, two builds:
  vasmm68k_mot -Fbin -no-opt -DORIGINAL -o build/music.bin src/music/ik_music.s
      -> must equal game image bytes $d284-$187c7 (org $d284)
  vasmm68k_mot -Fhunkexe -kick1hunks -nosym -no-opt -o build/dl.IK+ src/music/ik_music.s
      -> an AmigaDOS hunk file in Wanted Team's "Dave Lowe" (dl.) module format,
         playable with EaglePlayer / UADE

Usage: gen_music.py <main_0600.bin> <main.s> <out.s>
"""
import sys, os, re, struct, math
from collections import defaultdict
sys.path.insert(0, os.path.dirname(__file__))
import ikmusic as M

B = 0x600; START = 0xd284; CODE_END = 0xd5d4; END = 0x187c8
INSTR_TABLE = (0xf886, 0xf964); UNUSED_WAVE = (0xf964, 0xf9d6)
SILENCE = (0xf9d6, 0xfa06); ENVELOPES = (0xfa06, 0xfaf4); DUMMY = (0xfaf4, 0xfb74)
img = open(sys.argv[1], 'rb').read()
def read_source(path):
    """main.s with its include lines expanded (paths are relative to the repo root)"""
    root = os.path.dirname(os.path.dirname(os.path.abspath(path)))
    lines = []
    for ln in open(path).read().splitlines():
        q = re.match(r'\s+include\s+"([^"]+)"', ln)
        if q: lines += read_source_file(os.path.join(root, q.group(1)))
        else: lines.append(ln)
    return lines
def read_source_file(path): return open(path).read().splitlines()[5:]   # skip the section banner
src = read_source(sys.argv[2])
m = M.Img(sys.argv[1])
W = lambda a: struct.unpack_from('>H', img, a - B)[0]
L = lambda a: struct.unpack_from('>I', img, a - B)[0]
inreg = lambda a: START <= a < END

NOTE = ['C-', 'C#', 'D-', 'D#', 'E-', 'F-', 'F#', 'G-', 'G#', 'A-', 'A#', 'B-']
def note_name(period):
    """ProTracker-style name: period 856 = C-1, 428 = C-2, 214 = C-3"""
    s = 12 * math.log2(856 / period); n = round(s); cents = round((s - n) * 100)
    name = f'{NOTE[n % 12]}{1 + n // 12}'
    return name + (f' {cents:+d}c' if abs(cents) >= 15 else '')

# ---------------------------------------------------------------- code part
def addr_of(line):
    q = re.search(r'; \$([0-9a-f]{5})', line); return int(q.group(1), 16) if q else None
names = {}; code_out = []; buf = []
for ln in src:
    a = addr_of(ln)
    lab = re.match(r'^([A-Za-z_]\w*):$', ln)
    if a is None:
        buf.append(ln)
        continue
    for b in buf:
        q = re.match(r'^([A-Za-z_]\w*):$', b)
        if q: names[q.group(1)] = a
    if START <= a < CODE_END:
        code_out.extend(buf); code_out.append(ln)
    buf = []
label_at = defaultdict(list)
for n, a in names.items(): label_at[a].append(n)

# ---------------------------------------------------------------- data model
CH = M.CHANNELS
orders = {i: (m.l(ch + 0x1e), M.order_list(m, ch)) for i, ch in enumerate(CH)}
patterns = sorted({p for _, ol in orders.values() for p in ol} | {m.l(ch + 0x16) for ch in CH})
pname = {p: f'Pat_{i:02d}' for i, p in enumerate(patterns)}
for p in M.startup_streams(m): pname[p] = 'MusicStartup'
users = defaultdict(list)
for i, (_, ol) in orders.items():
    for pos, p in enumerate(ol): users[p].append((i, pos))

# instrument records, walked in order (8 bytes if type 0, else 14)
records = []; a = INSTR_TABLE[0]
while a < INSTR_TABLE[1]:
    size = 8 if W(a) == 0 else 14; records.append((a, size)); a += size
assert a == INSTR_TABLE[1], hex(a)
used_instr = M.instruments(m)
iname = {}; n_used = n_unused = 0
for a, size in records:
    if a in used_instr: iname[a] = f'Instr_{n_used:02d}'; n_used += 1
    else: iname[a] = f'Instr_Unused{n_unused}'; n_unused += 1

# samples: every distinct start address an instrument record points at
smp_refs = defaultdict(list)
for a, size in records:
    if size == 8: smp_refs[L(a + 2)].append((iname[a], W(a + 6)))
    else:
        smp_refs[L(a + 2)].append((iname[a], W(a + 6)))
        smp_refs[L(a + 8)].append((iname[a] + ' loop', W(a + 12)))
sname = {}
k = 0
for s in sorted(smp_refs):
    if SILENCE[0] <= s < SILENCE[1]: sname[s] = 'SilentLoop'
    else: sname[s] = f'Smp_{k:02d}'; k += 1

# envelopes: word lists ending in $ff
env_used = set()
for p in patterns:
    for _, kind, args in M.walk_pattern(m, p):
        if kind == 'env': env_used.add(args[0])
for ch in CH: env_used |= {m.l(ch + 0x12), m.l(ch + 0x22)}
env_used.discard(0)
env_lists = []; a = ENVELOPES[0]
while a < ENVELOPES[1]:
    st = a
    while W(a) != 0xff: a += 2
    a += 2; env_lists.append((st, a))
ename = {}
for st, en in env_lists: ename[st] = f'Env_{st:05x}'
for e in env_used:
    if e not in ename: ename[e] = f'Env_{e:05x}'

AUTO = {}
def sym(v):
    if v == 0: return '0'
    for tab in (pname, iname, ename, sname):
        if v in tab: return tab[v]
    if v in label_at: return label_at[v][0]
    if inreg(v): return AUTO.setdefault(v, 'MusicEmptyOrder' if v == 0xd6cc else f'D_{v:05x}')
    raise KeyError(hex(v))

# ---------------------------------------------------------------- items
items = {}; pre = defaultdict(list); labels = defaultdict(list)
def put(a, size, lines): items[a] = (size, lines)

FIELDS = [(0x00, 'w', 'active: 0 = playing'), (0x02, 'w', 'frames left of the note'),
          (0x04, 'w', 'instrument type: 0 looped sample, 1 sampled, 3 = attack started'),
          (0x06, 'w', 'current period'), (0x08, 'w', 'slide direction (0 = off, 1 = pitch down)'),
          (0x0a, 'w', 'slide step'), (0x0c, 'w', 'slide target period'), (0x0e, 'w', 'slide start delay'),
          (0x10, 'w', 'vibrato state (0 = off, 1-4)'), (0x12, 'l', 'envelope position'),
          (0x16, 'l', 'stream position'), (0x1a, 'l', 'order list position'),
          (0x1e, 'l', 'order list start'), (0x22, 'l', 'envelope for new notes'),
          (0x26, 'l', 'attack sample'), (0x2a, 'w', 'attack length (words)'),
          (0x2c, 'l', 'loop sample'), (0x30, 'w', 'loop length (words)'),
          (0x32, 'w', 'vibrato delay counter'), (0x34, 'w', 'vibrato delay reload'),
          (0x36, 'w', 'vibrato up amount'), (0x38, 'w', 'vibrato down amount'),
          (0x3a, 'w', 'vibrato extra (unused)'), (0x3c, 'w', '(unused; set from +$3e each note)')]
for i, ch in enumerate(CH):
    lines = []
    for off, sz, why in FIELDS:
        v = W(ch + off) if sz == 'w' else L(ch + off)
        val = f'${v:04x}' if sz == 'w' else (sym(v) if v else '0')
        lines.append(f'\t\tdc.{sz}\t{val:<18}; +${off:02x} {why}')
    put(ch, 0x3e, lines)
pre[CH[0]] += [';-----------------------------------------------------------------------------',
               '; Channel blocks - the player\'s state for each voice, preset for the start',
               '; of the song: no note playing, stream at MusicStartup (a "next pattern"',
               '; command), order list exhausted so the first nextpat wraps to the start.',
               ';-----------------------------------------------------------------------------']
for i, ch in enumerate(CH): pre[ch].append(f'; voice {i}')

pre[0xd6cc] += ['; MusicEmptyOrder: an empty order list ($d6cc), and MusicStartup: a stream',
                '; holding one "next pattern" command ($d6d4), so every voice starts at the',
                '; top of its own order list.']

for i, (st, ol) in orders.items():
    pre[st] += [';-----------------------------------------------------------------------------',
                f'; Voice {i} order list: {len(ol)} entries, {len(set(ol))} different patterns.',
                '; 0 ends the list; the player then loops to the start.',
                ';-----------------------------------------------------------------------------']
    lines = []
    for k in range(0, len(ol), 4):
        lines.append('\t\tdc.l\t' + ','.join(pname[p] for p in ol[k:k+4]) + f'\t; {k}-{min(k+3, len(ol)-1)}')
    lines.append('\t\tdc.l\t0')
    put(st, 4 * len(ol) + 4, lines)

CMD = {v: k for k, v in M.CMDNAME.items()}
for p in patterns:
    frames = nnotes = 0
    for at, kind, args in M.walk_pattern(m, p):
        if kind == 'note':
            frames += args[1]; nnotes += 1
            put(at, 4, [f'\t\tdc.w\t${args[0]:04x},{args[1]:<6}\t\t; {note_name(args[0]):<10} {args[1]} frames'])
            continue
        c = f'\t\tdc.w\t${CMD[kind]:02x}'
        if kind in ('instr', 'env'):
            put(at, 6, [c + f'\t\t\t; {kind}', f'\t\tdc.l\t{sym(args[0])}'])
        elif kind == 'slide':
            d, st, tg, dl = (W(at + 2 + 2*j) for j in range(4))
            way = 'down' if d == 1 else 'up'
            put(at, 10, [c + f'\t\t\t; slide pitch {way}, step {st}, to {note_name(tg)} ({tg}), after {dl} frames',
                         f'\t\tdc.w\t${d:04x},${st:04x},${tg:04x},${dl:04x}'])
        elif kind == 'vib':
            v = [W(at + 2 + 2*j) for j in range(6)]
            put(at, 14, [c + f'\t\t\t; vibrato: every {v[1]+1} frames (first after {v[0]}), +{v[2]}/-{v[3]} period',
                         '\t\tdc.w\t' + ','.join('$%04x' % x for x in v)])
        elif kind == 'rest':
            frames += args[0]
            put(at, 4, [c + f',{args[0]:<6}\t\t; rest {args[0]} frames'])
        else:
            put(at, 2, [c + f'\t\t\t; {kind}'])
    u = users.get(p, [])
    who = ', '.join(sorted({f'voice {v}' for v, _ in u})) or 'start-up only'
    pre[p] += [f'; {pname[p]}: {nnotes} notes, {frames} frames - used {len(u)}x ({who})']
pre[patterns[0]][:0] = [';-----------------------------------------------------------------------------',
                        '; Patterns. Notes: period.w, frames.w (names: ProTracker periods, C-2 = 428;',
                        '; +/-c = cents off). Commands: offset.w into MusicCommandTable, then args.',
                        '; Some patterns start inside another one and share its ending.',
                        ';-----------------------------------------------------------------------------']

pre[INSTR_TABLE[0]] += [';-----------------------------------------------------------------------------',
                        '; Instruments (MusicInstruments). Type 0: 0.w, sample.l, length.w (words) -',
                        '; the whole sample loops. Other types: type.w, attack.l, length.w, loop.l,',
                        '; length.w. Every sampled instrument here loops SilentLoop, so in effect they',
                        '; play once. Unused records are left as they are.',
                        ';-----------------------------------------------------------------------------',
                        'MusicInstruments:']
for a, size in records:
    if size == 8:
        put(a, 8, [f'\t\tdc.w\t0\t\t\t; {iname[a]}: looped sample',
                   f'\t\tdc.l\t{sym(L(a+2))}', f'\t\tdc.w\t${W(a+6):04x}\t\t; {W(a+6)*2} bytes'])
    else:
        put(a, 14, [f'\t\tdc.w\t${W(a):04x}\t\t; {iname[a]}: attack, then loop',
                    f'\t\tdc.l\t{sym(L(a+2))}', f'\t\tdc.w\t${W(a+6):04x}\t\t; {W(a+6)*2} bytes',
                    f'\t\tdc.l\t{sym(L(a+8))}', f'\t\tdc.w\t${W(a+12):04x}\t\t; {W(a+12)*2} bytes'])
pre[UNUSED_WAVE[0]] += ['; Unused: a short synthetic waveform (repeating 00 5a 7f a6 81 a6)', 'UnusedWaveform:']
pre[SILENCE[0]] += ['; SilentLoop: zeros - the loop part of every sampled instrument']
pre[ENVELOPES[0]] += [';-----------------------------------------------------------------------------',
                      '; Volume envelopes: one word per frame, 0-64; $ff holds the last value.',
                      ';-----------------------------------------------------------------------------']
for st, en in env_lists:
    vals = [W(x) for x in range(st, en - 2, 2)]
    used = '' if st in env_used else ' (unused)'
    put(st, en - st, [f'\t\tdc.w\t' + ','.join(str(v) for v in vals) + ',$ff' + f'\t; {len(vals)} step(s){used}'])
pre[DUMMY[0]] += ['; MusicDummyRegs: voice 3 writes here while a sound effect has channel 3']
first_sample = min(s for s in smp_refs if s >= DUMMY[1])
pre[first_sample][:0] = [';-----------------------------------------------------------------------------',
                         '; Instrument samples: signed 8-bit. MusicSamples marks the start.',
                         ';-----------------------------------------------------------------------------',
                         'MusicSamples:']
for s, refs in smp_refs.items():
    if sname[s] != 'SilentLoop':
        pre[s].append(f'; {sname[s]}: ' + ', '.join(f'{n} {ln*2} bytes' for n, ln in refs))

for d in (pname, iname, ename, sname):
    for a, n in d.items(): labels[a].append(n)
for a, n in AUTO.items(): labels[a].append(n)
for a in list(labels):
    if not (CODE_END <= a < END): del labels[a]
for a, ns in label_at.items():
    if CODE_END <= a < END:
        for n in ns:
            if n not in labels[a]: labels[a].append(n)

# ---------------------------------------------------------------- write
out = []; emit = out.append
emit(open(os.path.join(os.path.dirname(__file__), 'gen_music_header.s')).read().rstrip('\n'))
import hwregs
_hw = hwregs.needed_equates('\n'.join(l.split(';')[0] for l in code_out))
if _hw:
    emit('\n; hardware registers used by the player (names as in src/hardware.i)')
    for l in _hw: emit(l)
_used = set(re.findall(r'\b[A-Z][A-Z0-9_]+\b', '\n'.join(l.split(';')[0] for l in code_out)))
_sp = os.path.join(os.path.dirname(os.path.abspath(sys.argv[2])), 'structs.i')
if os.path.exists(_sp):
    _sl = [l for l in open(_sp) if re.match(r'[A-Z]\w*\s+equ', l) and l.split()[0] in _used]
    if _sl:
        emit('\n; channel block fields used by the player (as in src/structs.i)')
        for l in _sl: emit(l.rstrip('\n'))
emit("""
;=============================================================================
; Player code ($d284-$d5d3), from src/main.s
;=============================================================================""")
for ln in code_out:
    if '(MusicVolume).w' in ln or '(SfxBusy).w' in ln:
        emit('\t\tifd\tORIGINAL'); emit(ln)
        emit('\t\telse'); emit(ln.replace(').w', ').l').split(';')[0].rstrip() + '\t; .l in the module')
        emit('\t\tendif')
    else:
        emit(ln)
emit("""
;=============================================================================
; Song data ($d5d4-$187c7)
;=============================================================================""")
cuts = sorted(set(items) | set(labels) | set(pre))
a = CODE_END
while a < END:
    out.extend(pre.get(a, []))
    for n in labels.get(a, []):
        if n not in ('MusicInstruments', 'MusicSamples'): emit(f'{n}:')
    if a in items:
        size, lines = items[a]; out.extend(lines); a += size; continue
    nxt = min([c for c in cuts if c > a] + [END])
    chunk = img[a - B:nxt - B]
    for i in range(0, len(chunk), 16):
        emit('\t\tdc.b\t' + ','.join('$%02x' % x for x in chunk[i:i+16]))
    a = nxt
emit('\t\tifnd\tORIGINAL\nDL_End_Of_Module:\n\t\tendif')
smps = sorted({(L(r + 2), W(r + 6)) for r, size in records if r in used_instr})
def si_rec(k, a, n):
    users = ', '.join(sorted({nm for nm, ln in smp_refs[a] if ln == n and ' loop' not in nm}))
    return (f'\t\tdc.w\t0\t\t\t; sample {k}: {sym(a)}, {n*2} bytes ({users})\n'
            f'\t\tdc.l\t{sym(a)}\t\t; +$02 start\n'
            f'\t\tdc.w\t${n:04x}\t\t; +$06 length (words)\n'
            f'\t\tdc.l\t0\t\t\t; +$08 loop start (not read)\n'
            f'\t\tdc.w\t0\t\t\t; +$0c loop length (not read)')
si = '\n'.join(si_rec(k, a, n) for k, (a, n) in enumerate(smps))
text = '\n'.join(out).replace('SAMPLEINFO_HERE', si)
open(sys.argv[3], 'w').write(text + '\n')
print(f'{len(patterns)} patterns, {n_used} instruments (+{n_unused} unused), '
      f'{len(env_lists)} envelopes, {len(sname)} samples -> {sys.argv[3]}')
