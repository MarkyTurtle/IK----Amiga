"""Generate src/main.s - labelled, re-assemblable disassembly of the game
image (data/main_0600.bin, org $600) - from the code map built by
trace_main.py and the annotations in tools/main_ann.py.

Usage: gen_main.py <main_0600.bin> <trace.json> <main_ann.py> <out.s>
"""
import sys, re, json, struct, runpy, capstone, os
BASE = 0x600
img = open(sys.argv[1], 'rb').read(); END = BASE + len(img)
tr = json.load(open(sys.argv[2]))
code = {int(k, 16): v for k, v in tr['code'].items()}
tables = {int(k, 16): v for k, v in tr['tables'].items()}
ann = runpy.run_path(sys.argv[3]) if os.path.exists(sys.argv[3]) else {}
NAMES = ann.get('NAMES', {}); BLOCK = ann.get('BLOCK', {}); LINE = ann.get('LINE', {})
HEADER = ann.get('HEADER', ''); INCBIN = ann.get('INCBIN', {}); EQUS = ann.get('EQUS', {})
LONGTABLES = dict(tables); LONGTABLES.update(ann.get('LONGTABLES', {}))
md = capstone.Cs(capstone.CS_ARCH_M68K, capstone.CS_MODE_M68K_000)

# ---- instruction boundaries & label targets --------------------------------
inst_start = set(code)
owner = {}                       # byte addr -> containing instruction start
for a, (s, _, _) in code.items():
    for x in range(a, a + s): owner[x] = a
BR = re.compile(r'^(b[a-z]{2,3}|bra|bsr|db[a-z]{1,3})(\.[bwl])?$')
targets = set(NAMES)
def in_img(v): return BASE <= v < END
for a, (s, m, ops) in code.items():
    if BR.match(m) or m.startswith('jmp') or m.startswith('jsr'):
        mm = re.search(r'\$([0-9a-f]+)(\.[wl])?$', ops)
        if mm and '(' not in ops.split(',')[-1]: targets.add(int(mm.group(1), 16))
    for mm in re.finditer(r'(?<![#\w])\$([0-9a-f]+)\.([wl])', ops):      # absolute
        v = int(mm.group(1), 16)
        if in_img(v) and not (mm.group(2) == 'w' and v >= 0x8000): targets.add(v)
    for mm in re.finditer(r'\$([0-9a-f]+)\(pc', ops): targets.add(int(mm.group(1), 16))
    if m.split('.')[0] in ('move', 'movea', 'lea', 'pea', 'cmpa', 'adda', 'suba') :
        for mm in re.finditer(r'#\$([0-9a-f]+)', ops):
            v = int(mm.group(1), 16)
            if in_img(v) and m.startswith(('move.l', 'movea.l', 'cmpa.l', 'adda.l', 'suba.l')) and v >= 0x608:
                targets.add(v)
for t, ents in LONGTABLES.items():
    targets.add(t); targets.update(e for e in ents if in_img(e))
targets = {t for t in targets if in_img(t)}

def lab(v):
    if v in NAMES: return NAMES[v]
    return ('L_' if v in inst_start else 'D_') + f'{v:05x}'
# a target inside an instruction is expressed relative to that instruction
def ref(v):
    if v in owner and owner[v] != v:
        targets.add(owner[v]); return f'{lab(owner[v])}+{v-owner[v]}'
    return lab(v)
for t in list(targets):
    if t in owner and owner[t] != t: targets.discard(t); targets.add(owner[t])

# ---- emit -------------------------------------------------------------------
out = [HEADER.rstrip('\n'), '', '\t\tsection\tgame,code_c', '\t\torg\t$600', '']
for k, v in EQUS.items(): out.append(f'{k}\t\tequ\t{v}')
def fix_ops(m, ops, a, size):
    ops = ops.replace(', ', ',')
    if m == 'moveq' or m.startswith('moveq'):
        ops = re.sub(r'#\$([0-9a-f]+)', lambda q: '#%d' % (int(q.group(1),16) - (256 if int(q.group(1),16) > 127 else 0)), ops)
    # branch / jump targets
    if BR.match(m):
        parts = ops.rsplit(',', 1)
        q = re.fullmatch(r'\$([0-9a-f]+)', parts[-1])
        if q: parts[-1] = ref(int(q.group(1), 16)); ops = ','.join(parts)
    # pc-relative
    ops = re.sub(r'\$([0-9a-f]+)\(pc', lambda q: f'{ref(int(q.group(1),16))}(pc', ops)
    # absolute addresses inside the image
    def absr(q):
        v = int(q.group(1), 16)
        if q.group(2) == 'w' and v >= 0x8000: return f'${0xffff0000 | v:08x}.w'  # sign-extended short address
        return f'({ref(v)}).{q.group(2)}' if in_img(v) and (v in targets or v in owner) else q.group(0)
    ops = re.sub(r'(?<![#\w])\$([0-9a-f]+)\.([wl])', absr, ops)
    # immediate pointers
    if m.startswith(('move.l', 'movea.l', 'cmpa.l', 'adda.l', 'suba.l')):
        def immr(q):
            v = int(q.group(1), 16)
            return f'#{ref(v)}' if in_img(v) and v >= 0x608 and (v in targets or v in owner) else q.group(0)
        ops = re.sub(r'#\$([0-9a-f]+)', immr, ops)
    return ops
def fix_mn(m, ops, size):
    if m[:4] in ('btst', 'bset', 'bclr', 'bchg'):
        return m[:4] + ('.l' if re.fullmatch(r'd[0-7]', ops.split(',')[-1].strip()) else '.b')
    if re.match(r'^(b[a-z]{2,3}|bra|bsr)$', m): return m + ('.b' if size == 2 else '.w')
    return m

def emit_data(a, b):
    p = a
    while p < b:
        if p in BLOCK and p != a: out.append(BLOCK[p].rstrip('\n'))
        if p in targets and p != a: out.append(f'{lab(p)}:')
        if p in LONGTABLES and p not in code:
            n = len(LONGTABLES[p])
            for i in range(n):
                v = struct.unpack_from('>I', img, p - BASE + 4*i)[0]
                out.append(f'\t\tdc.l\t{ref(v) if in_img(v) else "$%08x" % v}\t\t; ${p+4*i:05x}')
            p += 4*n; continue
        nxt = min([t for t in targets if p < t < b] + [b] + [t for t in LONGTABLES if p < t < b] + [t for t in BLOCK if p < t < b])
        chunk = img[p - BASE:nxt - BASE]
        for i in range(0, len(chunk), 16):
            c = chunk[i:i+16]
            out.append('\t\tdc.b\t' + ','.join('$%02x' % x for x in c) + f'\t; ${p+i:05x}')
        p = nxt

a = BASE
order = sorted(code)
while a < END:
    if a in INCBIN:
        path, n = INCBIN[a]
        if a in BLOCK: out.append(BLOCK[a].rstrip('\n'))
        if a in targets: out.append(f'{lab(a)}:')
        out.append(f'\t\tincbin\t"{path}"\t\t; ${a:05x}-${a+n-1:05x} ({n} bytes)')
        a += n; continue
    if a in code:
        if a in BLOCK: out.append(BLOCK[a].rstrip('\n'))
        if a in targets: out.append(f'{lab(a)}:')
        s, m, ops = code[a]
        m2 = fix_mn(m, ops, s); o2 = fix_ops(m, ops, a, s)
        line = f'\t\t{m2:<8}{o2}'
        c = LINE.get(a, '')
        out.append(f'{line:<52}; ${a:05x}' + (f'  {c}' if c else ''))
        a += s; continue
    # data run until next code / incbin
    b = min([x for x in order if x > a][:1] + [END] + [x for x in INCBIN if x > a])
    if a in BLOCK: out.append(BLOCK[a].rstrip('\n'))
    if a in targets: out.append(f'{lab(a)}:')
    emit_data(a, b); a = b
open(sys.argv[4], 'w').write('\n'.join(out) + '\n')
print('lines', len(out), 'labels', len(targets))
