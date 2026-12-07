"""Labelled, re-assemblable 68000 disassembly (vasm mot syntax) for a byte region.
Usage: m68kdis.py <bin> <start> <end> <org> <data-ranges "a-b,c-d"> <annotations.py> <out.s>
"""
import sys, re, capstone, runpy
md = capstone.Cs(capstone.CS_ARCH_M68K, capstone.CS_MODE_M68K_000)
binf, start, end, org = sys.argv[1], int(sys.argv[2],0), int(sys.argv[3],0), int(sys.argv[4],0)
dranges = [tuple(int(x,0) for x in r.split('-')) for r in sys.argv[5].split(',') if r]
ann = runpy.run_path(sys.argv[6]) if sys.argv[6] != '-' else {}
NAMES = ann.get('NAMES', {}); BLOCK = ann.get('BLOCK', {}); LINE = ann.get('LINE', {}); HEADER = ann.get('HEADER', '')
raw = open(binf,'rb').read()[start:end]
size = len(raw)
isdata = lambda a: any(s <= a < e for s, e in dranges)
BRANCH = re.compile(r'^(b[a-z]{2,3}|bra|bsr|db[a-z]{1,3}|jmp|jsr)$')
items = []; targets = set()
a = 0
while a < size:
    if isdata(a):
        e = min(e for s, e in dranges if s <= a < e); items.append(('data', a, raw[a:e])); a = e; continue
    ins = next(md.disasm(raw[a:a+10], a), None)
    if ins is None: items.append(('data', a, raw[a:a+2])); a += 2; continue
    ops = ins.op_str
    if BRANCH.match(ins.mnemonic):
        m = re.search(r'\$([0-9a-f]+)$', ops.split(',')[-1].strip())
        if m and '(' not in ops.split(',')[-1]: targets.add(int(m.group(1),16))
    for m in re.finditer(r'\$([0-9a-f]+)\(pc', ops): targets.add(int(m.group(1),16))
    items.append(('ins', a, ins)); a += ins.size
for t in NAMES: targets.add(t)
lab = lambda t: NAMES.get(t, f'L_{t+org:04x}')
out = [HEADER.rstrip('\n'), '']
for kind, a, x in items:
    if a in BLOCK: out.append(BLOCK[a].rstrip('\n'))
    if a in targets: out.append(f'{lab(a)}:')
    if kind == 'data':
        for i in range(0, len(x), 16):
            ch = x[i:i+16]
            if len(ch) % 2 == 0: out.append('\t\tdc.w\t' + ','.join('$%04x' % int.from_bytes(ch[j:j+2],'big') for j in range(0,len(ch),2)) + f'\t; ${a+i+org:04x}')
            else: out.append('\t\tdc.b\t' + ','.join('$%02x' % b for b in ch))
        continue
    mn, ops = x.mnemonic, x.op_str
    if BRANCH.match(mn):
        parts = ops.rsplit(',', 1)
        m = re.fullmatch(r'\s*\$([0-9a-f]+)', parts[-1])
        if m: parts[-1] = (' ' if len(parts) > 1 else '') + lab(int(m.group(1),16)); ops = ','.join(parts)
        if mn.endswith('.b') or mn.endswith('.w') or mn in ('bra','bsr') : pass
    ops = re.sub(r'\$([0-9a-f]+)\(pc', lambda m: f'{lab(int(m.group(1),16))}(pc', ops)
    ops = ops.replace(', ', ',')
    if mn == 'moveq':
        ops = re.sub(r'#\$([0-9a-f]+)', lambda m: '#%d' % (int(m.group(1),16) - (256 if int(m.group(1),16) > 127 else 0)), ops)
    if mn[:4] in ('btst','bset','bclr','bchg'):
        mn = mn[:4] + ('.l' if re.fullmatch(r'd[0-7]', ops.split(',')[-1]) else '.b')
    # keep explicit sizes so vasm emits identical encodings
    if re.match(r'^(b[a-z]{2,3}|bra|bsr)$', mn): mn += '.b' if x.size == 2 else '.w'
    c = LINE.get(a, '')
    line = f'\t\t{mn:<8}{ops}'
    out.append(f'{line:<44}; ${a+org:04x}' + (f'  {c}' if c else ''))
open(sys.argv[7],'w').write('\n'.join(out) + '\n')
