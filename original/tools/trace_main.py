"""Recursive-descent code tracer for the IK+ game image (org $600).
Usage: trace_main.py <main_0600.bin> <trace.json>
Follows branches/calls from the entry points below, resolves lea+indexed
jump tables, and writes the instruction map used by gen_main.py."""
import capstone, re, json, struct, sys
BASE=0x600
img=open(sys.argv[1],'rb').read(); END=BASE+len(img)
md=capstone.Cs(capstone.CS_ARCH_M68K, capstone.CS_MODE_M68K_000)
L=lambda a: struct.unpack_from('>I',img,a-BASE)[0]
def ins_at(a):
    if not (BASE<=a<END) or a&1: return None
    return next(md.disasm(img[a-BASE:a-BASE+10], a), None)
STOP={'rts','rte','rtr','jmp','bra','illegal','stop'}
code={}; indirect={}; refs={}; bad=[]
def trace(starts):
    work=list(starts)
    while work:
        a=work.pop()
        while BASE<=a<END and a not in code:
            i=ins_at(a)
            if i is None: bad.append(a); break
            code[a]=(i.size,i.mnemonic,i.op_str)
            m=i.mnemonic.split('.')[0]; ops=i.op_str; last=ops.split(',')[-1].strip(); tgt=None
            if re.match(r'^(b[a-z]{2,3}|bra|bsr|db[a-z]{1,3})$',m):
                mm=re.fullmatch(r'\$([0-9a-f]+)',last); tgt=int(mm.group(1),16) if mm else None
            elif m in('jmp','jsr'):
                mm=re.fullmatch(r'\$([0-9a-f]+)(\.l|\.w)?',ops)
                if mm: tgt=int(mm.group(1),16)
                else: indirect[a]=(m,ops)
            if tgt is not None:
                refs.setdefault(tgt,set()).add(a)
                if BASE<=tgt<END: work.append(tgt)
            if m in STOP: break
            a+=i.size
seeds=[0x600,0xad4,0x12cc,0x1984,0x19b8,  # entry, restart, audio int, VBL, catch-all
       0xf8a,                                 # return address forced by exception handler
       0x1bca8,0x1bafe,                       # routines passed in a6 to $a5cc
       0x286a,0x2e9c,0x6530,0x973e,0x9764,0x1bfa8,0xc538,
       0x1c18e,                               # dev fix-up for FighterFrameTable, never called
       0x2475c, 0x24850, 0x24890,
       0x1bdce]                               # DrawSpriteHit's unused whole-pixel entry             # the unused disk check, its interrupt, an unused head step  # unreferenced (dead) routines found by gap scan                       # routines passed in a6 to $a5cc
MANUAL={0xd4ee:11, 0x191f4:8}                 # jump tables: jmp (a4) at $d4ec, jmp (a0) at $1922a
for t,n in MANUAL.items(): seeds+= [L(t+4*i) for i in range(n)]
tables={}
def find_tables():
    """lea $T,aN ... movea.l (aN,dX),aM ... jsr/jmp (aM)  within a short window"""
    new=[]
    addrs=sorted(code)
    pos={a:k for k,a in enumerate(addrs)}
    for ja in list(indirect):
        k=pos[ja]; reg=re.search(r'\((a\d)',indirect[ja][1]).group(1)
        tab=None
        for back in range(1,12):
            if k-back<0: break
            _,m,ops=code[addrs[k-back]]
            mm=re.fullmatch(r'\(a(\d),\s*d\d\.[wl]\),\s*'+reg,ops)
            if m.startswith('movea.l') and mm:
                src='a'+mm.group(1)
                for b2 in range(back+1,back+12):
                    if k-b2<0: break
                    _,m2,o2=code[addrs[k-b2]]
                    m3=re.fullmatch(r'\$([0-9a-f]+)(\.l|\.w)?,\s*'+src,o2)
                    if m2.startswith('lea') and m3: tab=int(m3.group(1),16); break
                break
        if tab and tab not in tables:
            ents=[]; t=tab
            while BASE<=t<END-3:
                v=L(t)
                if not (BASE<=v<END) or v&1: break
                ents.append(v); t+=4
                if t in code: break
            tables[tab]=ents; new+=ents
    return new
trace(seeds)
for it in range(10):
    n=find_tables()
    if not n: break
    trace(n)
cov=sum(v[0] for v in code.values())
print('instructions',len(code),'bytes',cov,'bad',[hex(b) for b in bad[:10]])
for t,e in tables.items(): print('table',hex(t),len(e),[hex(x) for x in e[:8]])
unres=[ (hex(a),v) for a,v in indirect.items() if not any(a in []for _ in [0])]
print('indirect',len(indirect))
for t,n in MANUAL.items(): tables[t]=[L(t+4*i) for i in range(n)]
json.dump({'code':{hex(k):v for k,v in code.items()},'tables':{hex(k):v for k,v in tables.items()}},open(sys.argv[2],'w'))
# code extents
addrs=sorted(code); runs=[]; s=addrs[0]; e=s+code[s][0]
for a in addrs[1:]:
    if a<=e+8: e=max(e,a+code[a][0])
    else: runs.append((s,e)); s=a; e=a+code[a][0]
runs.append((s,e)); print('code runs',len(runs))
