"""Generate src/main.s - labelled, re-assemblable disassembly of the game
image (data/main_0600.bin, org $600) - from the code map built by
trace_main.py and the annotations in tools/main_ann.py.

Usage: gen_main.py <main_0600.bin> <trace.json> <main_ann.py> <out.s>

With SECTIONS in main_ann.py, <out.s> holds the header and one include per
section, and each section is written to src/game/<file>; BINARIES are written
to data/bin/<file> and pulled in with incbin.
"""
import sys, re, json, struct, runpy, capstone, os
BASE = 0x600
img = open(sys.argv[1], 'rb').read(); END = BASE + len(img)
tr = json.load(open(sys.argv[2]))
code = {int(k, 16): v for k, v in tr['code'].items()}
tables = {int(k, 16): v for k, v in tr['tables'].items()}
ann = runpy.run_path(sys.argv[3]) if os.path.exists(sys.argv[3]) else {}
NAMES = ann.get('NAMES', {}); BLOCK = ann.get('BLOCK', {}); LINE = ann.get('LINE', {})
_dup = sorted({n for n in NAMES.values() if list(NAMES.values()).count(n) > 1})
if _dup: sys.exit('duplicate names in annotations: ' + ', '.join(_dup))
HEADER = ann.get('HEADER', ''); EQUS = ann.get('EQUS', {})
SECTIONS = ann.get('SECTIONS', [(0x600, None, '')]); BINARIES = ann.get('BINARIES', [])
INCBIN = {a: (f'data/bin/{f}', e - a) for a, e, f in BINARIES}
LONGTABLES = dict(tables); LONGTABLES.update(ann.get('LONGTABLES', {}))
# PTRTABLES: data tables of longword addresses, {start: count}; each entry
# is written as dc.l Label (or as a number when it is outside the image)
_ptab = dict(ann.get('PTRTABLES', {}))
if ann.get('MUSIC_POINTERS'):           # the song's pointers, found by walking it
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import ikmusic
    _ptab.update(ikmusic.pointer_fields(ikmusic.Img(sys.argv[1])))
for _t, _n in _ptab.items():
    LONGTABLES[_t] = [struct.unpack_from('>I', img, _t - BASE + 4*i)[0] for i in range(_n)]
# hardware register names (tools/hwregs.py): absolute accesses become
# (CUSTOM+REG).l, base-register accesses REG(an) inside HWBASE ranges, and
# copper lists (COPPER) are written as dc.w MOVE / WAIT pairs
HW = runpy.run_path(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'hwregs.py'))
HWBASE = ann.get('HWBASE', [])        # (start, end, 'aN', 'custom' | 'audio')
COPPER = ann.get('COPPER', {})        # {start: comment for the end}
STRUCTS = ann.get('STRUCTS', {})      # {kind: {offset: (FIELD, comment)}}, for HWBASE ranges
OPERANDS = ann.get('OPERANDS', {})    # {instruction: operand text}, for disguised addresses
md = capstone.Cs(capstone.CS_ARCH_M68K, capstone.CS_MODE_M68K_000)

# ---- instruction boundaries & label targets --------------------------------
inst_start = set(code)
owner = {}                       # byte addr -> containing instruction start
for a, (s, _, _) in code.items():
    for x in range(a, a + s): owner[x] = a
IMM_NUMBERS = set(ann.get('IMM_NUMBERS', ()))   # instructions whose immediates are numbers, not addresses
BR = re.compile(r'^(b[a-z]{2,3}|bra|bsr|db[a-z]{1,3})(\.[bwl])?$')
targets = set(NAMES)
def in_img(v): return BASE <= v < END
for a, (s, m, ops) in code.items():
    if BR.match(m) or m.startswith('jmp') or m.startswith('jsr'):
        mm = re.search(r'\$([0-9a-f]+)(\.[wl])?$', ops)
        if mm and '(' not in ops.split(',')[-1]: targets.add(int(mm.group(1), 16))
    for mm in re.finditer(r'(?<![#\w])\$([0-9a-f]+)\.([wl])', ops):      # absolute
        v = int(mm.group(1), 16)
        if a in IMM_NUMBERS: continue
        if in_img(v) and not (mm.group(2) == 'w' and v >= 0x8000): targets.add(v)
    for mm in re.finditer(r'\$([0-9a-f]+)\(pc', ops): targets.add(int(mm.group(1), 16))
    if m.split('.')[0] in ('move', 'movea', 'lea', 'pea', 'cmpa', 'adda', 'suba') and a not in IMM_NUMBERS:
        for mm in re.finditer(r'#\$([0-9a-f]+)', ops):
            v = int(mm.group(1), 16)
            if in_img(v) and m.startswith(('move.l', 'movea.l', 'cmpa.l', 'adda.l', 'suba.l')) and v >= 0x608:
                targets.add(v)
for t, ents in LONGTABLES.items():
    if t not in _ptab: targets.add(t)     # a data pointer table needs no label of its own
    targets.update(e for e in ents if in_img(e))
targets = {t for t in targets if in_img(t)}

def lab(v):
    if v in NAMES: return NAMES[v]
    return ('L_' if v in inst_start else 'D_') + f'{v:05x}'
# a target inside an instruction is expressed relative to that instruction
REFEXPR = ann.get('REFEXPR', {})
    # address -> expression, for bases that lie inside code
def ref(v):
    if v in REFEXPR: return REFEXPR[v]
    if v in owner and owner[v] != v:
        targets.add(owner[v]); return f'{lab(owner[v])}+{v-owner[v]}'
    return lab(v)
# an unnamed address inside an incbin blob is written as Blob+offset where it is
# used; a named one keeps an equ with its name
for _a, (_p, _n) in INCBIN.items():
    for t in [x for x in targets if _a < x < _a + _n and x not in NAMES]:
        REFEXPR.setdefault(t, f'{lab(_a)}+${t - _a:x}')
for t in list(targets):
    if t in REFEXPR: targets.discard(t)
    elif t in owner and owner[t] != t: targets.discard(t); targets.add(owner[t])

# ---- emit -------------------------------------------------------------------
def fix_ops(m, ops, a, size):
    if a in OPERANDS: return OPERANDS[a]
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
        h = HW['absolute'](v)
        if h: return f'({h}).{q.group(2)}'
        if q.group(2) == 'w' and v >= 0x8000: return f'${0xffff0000 | v:08x}.w'  # sign-extended short address
        if a in IMM_NUMBERS: return f'(${v:x}).{q.group(2)}'
        return f'({ref(v)}).{q.group(2)}' if in_img(v) and (v in targets or v in owner or v in REFEXPR) else q.group(0)
    ops = re.sub(r'(?<![#\w])\$([0-9a-f]+)\.([wl])', absr, ops)
    # displacements from a register that holds a hardware base address
    for st, en, reg, kind in HWBASE:
        if st <= a < en:
            if kind == 'custom': names = HW['CUSTOM_NAME']
            elif kind == 'audio': names = {o: n for o, (n, _) in HW['AUDIO'].items()}
            else: names = {o: n for o, (n, _) in STRUCTS[kind].items()}
            def field(q, names=names, reg=reg):
                o = int(q.group(1), 16)
                if o in names: return f'{names[o]}({reg})'
                if o - 2 in names: return f'{names[o-2]}+2({reg})'
                return q.group(0)
            ops = re.sub(r'(?<![\w$])\$([0-9a-f]+)\(' + reg + r'\)', field, ops)
    # immediate pointers
    if m.startswith(('move.l', 'movea.l', 'cmpa.l', 'adda.l', 'suba.l')) and a not in IMM_NUMBERS:
        def immr(q):
            v = int(q.group(1), 16)
            return f'#{ref(v)}' if in_img(v) and v >= 0x608 and (v in targets or v in owner or v in REFEXPR) else q.group(0)
        ops = re.sub(r'#\$([0-9a-f]+)', immr, ops)
    return ops
def fix_mn(m, ops, size):
    if m[:4] in ('btst', 'bset', 'bclr', 'bchg'):
        return m[:4] + ('.l' if re.fullmatch(r'd[0-7]', ops.split(',')[-1].strip()) else '.b')
    if re.match(r'^(b[a-z]{2,3}|bra|bsr)$', m): return m + ('.b' if size == 2 else '.w')
    return m

# ---- callers of each routine, for the automatic routine headers --------------
callers = {}
for a, (sz, m, ops) in code.items():
    if m.startswith(('jsr', 'bsr')):
        q = re.search(r'\$([0-9a-f]+)(\.[wl])?$', ops)
        if q and '(' not in ops: callers.setdefault(int(q.group(1), 16), set()).add(a)
import bisect
# routine entry points: called, in a table, or with a comment block. Names of
# places inside a routine (loops, exits, sub-steps) don't count.
_tab_entries = {e for ents in LONGTABLES.values() for e in ents}
entries = sorted((set(callers) | _tab_entries | (set(BLOCK) & set(NAMES))) & set(code))
def owner_name(x):
    k = bisect.bisect_right(entries, x) - 1
    best = entries[k] if k >= 0 else None
    return lab(best) if best is not None else f'${x:05x}'
def routine_header(a):
    if a not in callers: return None
    who = sorted({owner_name(c) for c in callers[a]})
    more = f' (+{len(who) - 6} more)' if len(who) > 6 else ''
    if a in BLOCK: return f'; Called from {", ".join(who[:6])}{more}'   # under the comment box
    return f'; --- {lab(a)}: called from {", ".join(who[:6])}{more}'

# ---- output: one file per section -----------------------------------------------
files = {}                                     # file -> lines
sec_at = {a: (f, d) for a, f, d in SECTIONS}
cur = None
RAMEXPR = ann.get('RAMEXPR', [])     # (lo, hi, name): addresses in RAM outside the image, as name+offset
_ram_re = re.compile(r'(?<![\w$])\$0*([0-9a-f]{5,6})\b')
def _ramexpr(x):
    if not RAMEXPR or x.lstrip().startswith(';'): return x
    code, sep, com = x.partition(';')
    def sub(mm):
        v = int(mm.group(1), 16)
        for lo, hi, name in RAMEXPR:
            if lo <= v < hi:
                e = name if v == lo else f'{name}+${v - lo:x}'
                return f'({e})' if code[mm.end():mm.end() + 2] in ('.l', '.w') else e
        return mm.group(0)
    code2 = _ram_re.sub(sub, code)
    if code2 == code: return x
    if sep and len(code2) > len(code):       # keep the comment's column where there's room
        code2 = code2.rstrip() + ' ' * max(1, len(code) - len(code2.rstrip()))
    return code2 + sep + com
def out_line(x): files[cur].append(_ramexpr(x))
def start_section(a):
    global cur
    f, d = sec_at[a]
    cur = f
    files[f] = [f';{"=" * 77}', f'; {d}', f'; ${a:05x}-  (generated by tools/gen_main.py: edit tools/main_ann.py)',
                f';{"=" * 77}', '']
labels_done = set()
# ---- structural names for branch targets (AUTO_BRANCH_NAMES) ---------------
# Inside a named routine, a target reached by a backward branch is Routine_Loop
# (Loop2, ...) and one that only returns (rts/rte, or a register restore then
# rts) is Routine_Exit. Other targets keep L_xxxxx.
if ann.get('AUTO_BRANCH_NAMES'):
    # routines: named entry points (called, in a table, or with a comment
    # block); other names inside them don't split them
    _calls = set()
    for _a, (_s, _m, _o) in code.items():
        if _m.startswith(('jsr', 'bsr')):
            _q = re.search(r'\$([0-9a-f]+)(\.[wl])?$', _o)
            if _q: _calls.add(int(_q.group(1), 16))
    _tabent = {e for ents in LONGTABLES.values() for e in ents}
    _named_code = sorted(x for x in NAMES if x in inst_start and (x in _calls or x in _tabent or x in BLOCK))
    _src = {}
    for _a, (_s, _m, _o) in code.items():
        if BR.match(_m) or _m.startswith(('jmp', 'jsr')):
            _q = re.search(r'\$([0-9a-f]+)(\.[wl])?$', _o)
            if _q and '(' not in _o.split(',')[-1]: _src.setdefault(int(_q.group(1), 16), []).append(_a)
    def _returns(x):
        m = code[x][1]
        if m in ('rts', 'rte'): return True
        if m.startswith('movem') and code[x][2].startswith('(a7)+'):
            y = x + code[x][0]
            return y in code and code[y][1] in ('rts', 'rte')
        return False
    def _falls_to(t, src):
        # straight-line code from t reaches the branch at src without an
        # unconditional jump or a return on the way: a real loop
        x = t
        while x < src and x in code:
            m = code[x][1]
            if m in ('rts', 'rte') or m.startswith(('bra', 'jmp')): return False
            x += code[x][0]
        return x == src
    import bisect as _bi
    _count = {}
    for t in sorted(targets):
        if t in NAMES or t not in inst_start: continue
        i = _bi.bisect_right(_named_code, t) - 1
        if i < 0: continue
        r = NAMES[_named_code[i]]
        nxt = _named_code[i + 1] if i + 1 < len(_named_code) else END
        srcs = _src.get(t, [])
        if not srcs or any(not (_named_code[i] <= s_ < nxt) for s_ in srcs): continue   # only from its own routine
        if _returns(t): kind = 'Exit'
        elif any(s_ > t and _falls_to(t, s_) for s_ in srcs): kind = 'Loop'
        else: continue
        n = _count[(r, kind)] = _count.get((r, kind), 0) + 1
        nm = f'{r}_{kind}' + (str(n) if n > 1 else '')
        if nm in NAMES.values(): sys.exit(f'generated name {nm} is already in use')
        NAMES[t] = nm

def labels_here(a):
    if a in BLOCK: out_line(BLOCK[a].rstrip('\n'))
    h = routine_header(a)
    if h: out_line(h)
    if a in targets: out_line(f'{lab(a)}:'); labels_done.add(a)

def copper_comment(w1, w2):
    if w1 & 1 == 0:
        r = w1 & 0x1fe
        if r == 0x09c and w2 & 0x8010 == 0x8010: return 'raise a copper interrupt (COPER)'
        if r == 0x096: return ('set ' if w2 & 0x8000 else 'clear ') + f'${w2 & 0x7fff:x}'
        return ''
    if (w1, w2) == (0xffff, 0xfffe): return 'end of the list (wait for a line that never comes)'
    v, h = w1 >> 8, w1 & 0xfe
    vm, hm = (w2 >> 8) & 0x7f, w2 & 0xfe
    what = 'skip the next move if past' if w2 & 1 else 'wait for'
    if (vm, hm) == (0x7f, 0): t = f'{what} line ${v:02x} ({v})'
    elif (vm, hm) == (0x7f, 0xfe): t = f'{what} line ${v:02x} ({v}), x ${h:02x}'
    else: t = f'{what} line ${v:02x}, x ${h:02x}, mask ${w2:04x}'
    return t + ('' if w2 & 0x8000 else ', ignoring the blitter')

def emit_copper(p):
    """one copper list from p to its $FFFF,$FFFE; returns the address after it"""
    names = HW['CUSTOM_NAME']
    while True:
        if p in BLOCK and p != COPPER_START[0]: out_line(BLOCK[p].rstrip('\n'))
        if p in targets and p not in labels_done: out_line(f'{lab(p)}:'); labels_done.add(p)
        w1, w2 = struct.unpack_from('>HH', img, p - BASE)
        f1 = names.get(w1 & 0x1fe, f'${w1:03x}') if w1 & 1 == 0 and w1 < 0x200 else f'${w1:04x}'
        if w1 & 1 == 0 and w1 >= 0x200: f1 = f'${w1:04x}'
        f2 = f'${w2:04x}'
        c = LINE.get(p, '') or copper_comment(w1, w2)
        if p + 2 in targets or p + 2 in BLOCK or p + 2 in LINE:
            ln = f'\t\tdc.w\t{f1}'
            out_line(f'{ln:<52}; ${p:05x}')
            if p + 2 in targets: out_line(f'{lab(p+2)}:'); labels_done.add(p + 2)
            c2 = LINE.get(p + 2, '') or c
            ln = f'\t\tdc.w\t{f2}'
            out_line(f'{ln:<52}; ${p+2:05x}' + (f'  {c2}' if c2 else ''))
        else:
            ln = f'\t\tdc.w\t{f1},{f2}'
            out_line(f'{ln:<52}; ${p:05x}' + (f'  {c}' if c else ''))
        p += 4
        if (w1, w2) == (0xffff, 0xfffe): return p
COPPER_START = [None]


# ---- data layout: DATA[addr] = spec for the data item starting there
#   'bN' / 'wN' / 'lN'   N bytes / words / longwords a line (hex)
#   'wsN' / 'bsN'        signed decimal
#   'text'               printable bytes as strings, others as $xx; a new line
#                        after $00, $9B, $9C and $FF
#   'bits'               one byte a line as %binary (fonts, masks)
#   (spec, [comments])   the same, with a comment per line
#   ('split', [n, ...], [comments])  byte rows of the given lengths
DATA = ann.get('DATA', {})
DATA_NUMBERS = ann.get('DATA_NUMBERS', set())   # longwords that look like addresses but are numbers
_sizes = {}
for _a, (_n, _m, _o) in code.items():
    _sz = _m.split('.')[-1] if '.' in _m else None
    if _sz not in ('b', 'w', 'l') or _m.startswith(('lea', 'pea', 'movem', 'jmp', 'jsr')): continue
    for _t in re.findall(r'\$([0-9a-f]+)\.[wl]', _o):
        _sizes.setdefault(int(_t, 16), set()).add(_sz)

def auto_spec(p, n):
    """a variable read and written with one size: dc.w / dc.l"""
    sz = _sizes.get(p)
    if not sz or len(sz) != 1 or p & 1: return None
    sz = next(iter(sz))
    if sz == 'w' and n == 2: return 'w1'
    if sz == 'l' and n == 4: return 'l1'
    return None

def _txt(bs):
    out, cur = [], ''
    for x in bs:
        ch = chr(x)
        if 0x20 <= x < 0x7f and ch not in '"\\\'':
            cur += ch
        else:
            if cur: out.append(f'"{cur}"'); cur = ''
            out.append(f'${x:02x}')
    if cur: out.append(f'"{cur}"')
    return ','.join(out)

def emit_formatted(p, chunk, spec):
    comments = []
    if isinstance(spec, tuple):
        if spec[0] == 'split':
            rows, comments = list(spec[1]), list(spec[2]) if len(spec) > 2 else []
            if sum(rows) != len(chunk): raise SystemExit(f'DATA split at ${p:05x}: {sum(rows)} != {len(chunk)}')
            off = 0
            for k, n in enumerate(rows):
                c = comments[k] if k < len(comments) else ''
                ln = '\t\tdc.b\t' + ','.join('$%02x' % x for x in chunk[off:off+n])
                out_line(f'{ln:<52}; ${p+off:05x}' + (f'  {c}' if c else '')); off += n
            return True
        if spec[0] == 'font':
            h, first = spec[1], spec[2]
            for i, x in enumerate(chunk):
                c = ''
                if i % h == 0:
                    code_ = first + i // h
                    c = f'char ${code_:02x}' + (f" '{chr(code_)}'" if 0x20 < code_ < 0x7f else '')
                ln = f'\t\tdc.b\t%{x:08b}'
                out_line(f'{ln:<52}; ${p+i:05x}' + (f'  {c}' if c else ''))
            return True
        spec, comments = spec
    lines = []                                  # (offset, text)
    m = re.fullmatch(r'([bwl])(s?)(\d+)', spec)
    if m:
        k, signed, per = m.group(1), m.group(2), int(m.group(3))
        size = {'b': 1, 'w': 2, 'l': 4}[k]
        if (size > 1 and p & 1) or len(chunk) % size:
            if p in DATA: print(f'warning: DATA {spec} at ${p:05x} does not fit ({len(chunk)} bytes)', file=sys.stderr)
            return False
        vals = [int.from_bytes(chunk[i:i+size], 'big', signed=bool(signed)) for i in range(0, len(chunk), size)]
        for i in range(0, len(vals), per):
            v = vals[i:i+per]
            if signed: body = ','.join(str(x) for x in v)
            else:
                body = ','.join(ref(x) if size == 4 and in_img(x) and x in targets and p + (i + j) * 4 not in DATA_NUMBERS
                                else f'${x:0{2*size}x}' for j, x in enumerate(v))
            lines.append((i * size, f'dc.{k}\t{body}'))
    elif spec.startswith('text'):
        start, width = 0, int(spec[4:] or 48)
        for i, x in enumerate(chunk):
            printable = any(0x20 <= y < 0x7f for y in chunk[start:i+1])
            nxt_ctrl = i + 1 < len(chunk) and chunk[i + 1] in (0x00, 0x9b, 0x9c, 0xff)
            if (x in (0x00, 0x9b, 0x9c, 0xff) and spec == 'text' and (printable or not nxt_ctrl)) \
                    or i - start >= width - 1 or i == len(chunk) - 1:
                lines.append((start, 'dc.b\t' + _txt(chunk[start:i+1]))); start = i + 1
    elif spec == 'bits':
        for i, x in enumerate(chunk):
            lines.append((i, f'dc.b\t%{x:08b}'))
    elif spec == 'bitsw':
        if p & 1 or len(chunk) % 2: return False
        for i in range(0, len(chunk), 2):
            lines.append((i, f'dc.w\t%{int.from_bytes(chunk[i:i+2], "big"):016b}'))
    else:
        raise SystemExit(f'bad DATA spec {spec!r} at ${p:05x}')
    for k, (off, body) in enumerate(lines):
        c = comments[k] if k < len(comments) else LINE.get(p + off, '')
        ln = f'\t\t{body}'
        out_line(f'{ln:<51} ; ${p+off:05x}' + (f'  {c}' if c else ''))
    return True

def emit_data(a, b):
    p = a
    while p < b:
        if p != a:
            if p in sec_at: start_section(p)
            if p in BLOCK: out_line(BLOCK[p].rstrip('\n'))
            if p in targets and p not in labels_done: out_line(f'{lab(p)}:'); labels_done.add(p)
        if p in COPPER:
            COPPER_START[0] = p
            p = emit_copper(p)
            if p > b: raise SystemExit(f'copper list at ${COPPER_START[0]:05x} runs past ${b:05x}')
            continue
        if p in LONGTABLES and p not in code:
            n = len(LONGTABLES[p])
            for i in range(n):
                v = struct.unpack_from('>I', img, p - BASE + 4*i)[0]
                out_line(f'\t\tdc.l\t{ref(v) if in_img(v) else "$%08x" % v}\t\t; ${p+4*i:05x}')
            p += 4*n; continue
        nxt = min([t for t in targets if p < t < b] + [b] + [t for t in LONGTABLES if p < t < b] + [t for t in COPPER if p < t < b]
                  + [t for t in BLOCK if p < t < b] + [t for t in sec_at if p < t < b])
        chunk = img[p - BASE:nxt - BASE]
        spec = DATA.get(p) or auto_spec(p, len(chunk))
        if spec and emit_formatted(p, chunk, spec):
            p = nxt; continue
        i = 0
        while i < len(chunk):
            z = 0
            while i + z < len(chunk) and chunk[i + z] == 0: z += 1
            if z >= 32:
                out_line(f'\t\tdcb.b\t{z},0\t\t\t; ${p+i:05x}-${p+i+z-1:05x}'); i += z; continue
            c = chunk[i:i+16]
            out_line('\t\tdc.b\t' + ','.join('$%02x' % x for x in c) + f'\t; ${p+i:05x}' + (f'  {LINE[p+i]}' if p+i in LINE else ''))
            i += 16
        p = nxt

a = BASE
order = sorted(code)
inner_equs = []                               # labels that fall inside incbin blobs
while a < END:
    if a in sec_at: start_section(a)
    if a in INCBIN:
        path, n = INCBIN[a]
        labels_here(a)
        out_line(f'\t\tincbin\t"{path}"\t\t; ${a:05x}-${a+n-1:05x} ({n} bytes)')
        for t in sorted(x for x in targets if a < x < a + n):
            out_line(f'{lab(t)}\t\tequ\t{lab(a)}+${t - a:x}\t; ${t:05x}'); labels_done.add(t)
        if a not in targets: raise SystemExit(f'incbin at ${a:05x} needs a label')
        a += n; continue
    if a in code:
        labels_here(a)
        s_, m, ops = code[a]
        m2 = fix_mn(m, ops, s_); o2 = fix_ops(m, ops, a, s_)
        line = f'\t\t{m2:<8}{o2}'
        c = LINE.get(a, '')
        out_line(f'{line:<52}; ${a:05x}' + (f'  {c}' if c else ''))
        a += s_; continue
    b = min([x for x in order if x > a][:1] + [END] + [x for x in INCBIN if x > a] + [x for x in sec_at if x > a])
    labels_here(a)
    emit_data(a, b); a = b

missing = [t for t in targets if t not in labels_done and t not in owner]
if missing: raise SystemExit('labels not placed: ' + ', '.join(f'${t:05x}' for t in sorted(missing)[:10]))
out_path = sys.argv[4]
if len(SECTIONS) == 1 and SECTIONS[0][1] is None:
    files_order = [None]
else:
    files_order = [f for _, f, _ in SECTIONS]
main = [HEADER.rstrip('\n'), '', '\t\tinclude\t"src/hardware.i"\t\t; custom chip and CIA register names', '',
        '\t\tsection\tgame,code_c', '\t\torg\t$600', '']
open(os.path.join(os.path.dirname(out_path), 'hardware.i'), 'w').write(HW['include_text']())
if STRUCTS:
    _st = [';' + '=' * 77, '; structs.i - field offsets of the game\'s record structures',
           '; (generated by tools/gen_main.py from STRUCTS in tools/main_ann.py)', ';' + '=' * 77, '']
    for _k, _f in STRUCTS.items():
        _st.append(f'; {_k}')
        for _o in sorted(_f):
            _st.append(f'{_f[_o][0]:<16}\tequ\t${_o:02x}\t; {_f[_o][1]}')
        _st.append('')
    open(os.path.join(os.path.dirname(out_path), 'structs.i'), 'w').write('\n'.join(_st) + '\n')
    main.insert(main.index('\t\tinclude\t"src/hardware.i"\t\t; custom chip and CIA register names') + 1,
                '\t\tinclude\t"src/structs.i"\t\t; field offsets of the game\'s records')
main += [f'{k}\t\tequ\t{v}' for k, v in EQUS.items()]
if files_order == [None]:
    main += files[None]
else:
    gdir = os.path.join(os.path.dirname(out_path), 'game'); os.makedirs(gdir, exist_ok=True)
    for _, f, d in SECTIONS:
        main.append(f'\t\tinclude\t"src/game/{f}"\t\t; {d}')
        open(os.path.join(gdir, f), 'w').write('\n'.join(files[f]) + '\n')
    bdir = os.path.join(os.path.dirname(out_path), '..', 'data', 'bin'); os.makedirs(bdir, exist_ok=True)
    for st, en, f in BINARIES:
        open(os.path.join(bdir, f), 'wb').write(img[st - BASE:en - BASE])
open(out_path, 'w').write('\n'.join(main) + '\n')
total = sum(len(v) for v in files.values())
print(f'{len(files)} files, {total} lines, {len(targets)} labels, {len(BINARIES)} binaries')
