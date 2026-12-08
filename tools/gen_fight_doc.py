"""Build docs/FIGHT.md from tools/fight_doc.md.in and the game tables.

Usage: gen_fight_doc.py <main_0600.bin> tools/fight_doc.md.in > docs/FIGHT.md
"""
import sys
d=open(sys.argv[1],'rb').read(); B=0x600
def t(a,n): return list(d[a-B:a-B+n])
N=['Stance','Tuck (jump up)','Punch','WalkFwd','LowKick','Sweep','LowPunch','WalkBack',
'BackPunch','FlyingKick','HeadButt','MidKick','HighKick','BackSweep','Roundhouse','BackFlip',
'Splits','FallBack','FallKnocked','HitSit','Block','Turn','TurnPunch','DoubleKick','Stance2',
'TurnShort','WalkFwdLoop','WalkBackLoop','Bow','Step (?)','Step2 (?)','Fall','TrousersDown',
'TuckReturn','SweepCombo','GetUpFromSit','GetUpFromBack','GetUpFromFront','FallA','FallB',
'FlyingKick2','Stance3']
nm=lambda m:f'{m} {N[m]}' if m<len(N) else str(m)
st=t(0x9e0a,42); fr=t(0x9e34,0xf4); fl=t(0xa01c,0xf4)
dx=[x-256 if x>127 else x for x in t(0x9f28,0xf4)]
o=[]
o.append('| # | Move | Steps | Frames (`*` = hold step) | dx per step |\n|---|---|---|---|---|')
for m in range(42):
    a=st[m]; b=st[m+1] if m<41 else 0xf4
    o.append(f'| {m} | {N[m]} | {a}-{b-1} | '+' '.join(f'{fr[s]}{"*" if fl[s]&8 else ""}' for s in range(a,b))+' | '+' '.join(map(str,dx[a:b]))+' |')
moves='\n'.join(o)
dirs={15:'-',14:'U',13:'D',11:'L',7:'R',10:'UL',6:'UR',9:'DL',5:'DR'}
def joy(a):
    tb=t(a,32); r=[]
    for v,dn in dirs.items():
        r.append((dn,tb[v],tb[v|16]))
    return r
jr,jl,br,bl=[joy(a) for a in (0x6e6c,0x6e8c,0x6eac,0x6ecc)]
o=['| Stick | Facing right | Facing right + fire | Facing left | Facing left + fire | Block table (right) | Block table (right) + fire |','|---|---|---|---|---|---|---|']
for i in range(len(jr)):
    f=lambda m: nm(m) if m else '-'
    o.append(f'| {jr[i][0]} | {f(jr[i][1])} | {f(jr[i][2])} | {f(jl[i][1])} | {f(jl[i][2])} | {f(br[i][1])} | {f(br[i][2])} |')
joyt='\n'.join(o)
ah=t(0x72d2,36)
heights=', '.join(f'{nm(m)} = {"high" if v==0 else "low"}' for m,v in enumerate(ah) if v<128)
def lst(a,n): return ', '.join(nm(m) for m in t(a,n))
cm=t(0x7327,64); rows=[]
for rel in range(4):
    for h in range(2):
        rows.append(f'| {rel} | {"high" if h==0 else "low"} | '+', '.join(nm(m) for m in cm[(rel*2+h)*8:(rel*2+h)*8+8])+' |')
counter='| Relation | Attack | Choices (first 4 = counters) |\n|---|---|---|\n'+'\n'.join(rows)
mr=t(0x7367,108); rr=t(0x73d3,11); rows=[]
for r in range(9):
    ranges=[str(i) for i in range(11) if rr[i]==r*12]
    rows.append(f'| {", ".join(ranges)} | '+', '.join(nm(m) for m in mr[r*12:r*12+12])+' |')
byrange='| RangeCoarse | Choices (in order) |\n|---|---|\n'+'\n'.join(rows)
rs=t(0x6eec,24)
sk=lambda v:'always' if v==0x80 else ('-' if v==0 else str(v))
rst='| RoundNumber & 7 | '+' | '.join(map(str,range(8)))+' |\n|---|'+'---|'*8+'\n'
rst+='| AiReactSkill | '+' | '.join(sk(v) for v in rs[0:8])+' |\n'
rst+='| AiAggression | '+' | '.join(('never' if v==0x80 else ('-' if v==0 else str(v))) for v in rs[8:16])+' |\n'
rst+='| AiTargetMode | '+' | '.join(map(str,rs[16:24]))+' |'
pct=lambda a:', '.join(f'{round((256-v)*100/256)}%' for v in t(a,6))

# ---- hits
AT=['MidKick','HighKick','LowPunch','Punch','LowKick','HeadButt','Sweep','Splits','FlyingKick','Splits']
af=t(0x74b0,10); ar=t(0x74bb,10); ab=t(0x74c5,10); aw=t(0x74cf,10)
sf=t(0x74d9,10); sh=t(0x74e3,10); pf=t(0x74ed,10); ph=t(0x74f7,10); df=t(0x7501,10); dh=t(0x750b,10)
POP=[100,200,400,500,800,1000]
bcd=lambda v:((v>>4)*10+(v&15))*100
PT=['upper A','upper B','body back','body front','back foot','front foot']
def users(f):
    ms=sorted({m for m in range(42) for s_ in range(st[m], st[m+1] if m<41 else 0xf4) if fr[s_]==f})
    return ', '.join(N[m] for m in ms)
o=['| Type | Frame | Moves | Reach | Width | Target points | Full: score / tag / down | Half: score / tag / down |','|---|---|---|---|---|---|---|---|']
odd=[]
for i in range(10):
    pts=', '.join(PT[b] for b in range(6) if ab[i]&(32>>b))
    o.append(f'| {i} {AT[i]} | {af[i]} | {users(af[i])} | {ar[i]} | {aw[i]} | {pts} | {bcd(sf[i])} / {POP[pf[i]]} / {df[i]} | {bcd(sh[i])} / {POP[ph[i]]} / {dh[i]} |')
    if bcd(sf[i])!=POP[pf[i]] or bcd(sh[i])!=POP[ph[i]]: odd.append(f'{AT[i]} (type {i})')
attacks='\n'.join(o)
oddity=' and '.join(odd)
hr=t(0x751c,40); FN=['victim faces right','victim faces left']
o=['| Type | Attacker faces right, victim right | right, left | left, right | left, left |','|---|---|---|---|---|']
for i in range(10):
    o.append(f'| {i} {AT[i]} | '+' | '.join(nm(v&127)+(' + flash' if v&128 else '') for v in hr[i*4:i*4+4])+' |')
reactions='\n'.join(o)
rec=t(0x78cc,6); cpu=t(0x98f2,6)
recover='| Difficulty | '+' | '.join(map(str,range(6)))+' |\n|---|'+'---|'*6+'\n'
recover+='| RecoverTimer start | '+' | '.join(map(str,rec))+' |\n'
recover+='| Computer gets up at | '+' | '.join(map(str,cpu))+' |\n'
recover+='| Computer stays down (frames after DownTimer) | '+' | '.join(str(a-b) for a,b in zip(rec,cpu))+' |'
tpl=open(sys.argv[2]).read()
for k,v in dict(MOVES=moves,JOY=joyt,HEIGHTS=heights,COUNTER=counter,BYRANGE=byrange,ROUNDSKILL=rst,
  DOWN=lst(0x72f6,12),BACKFAR=lst(0x7303,12),BACKNEAR=lst(0x730f,12),FAR=lst(0x731b,12),
  ATTACKS=attacks,REACTIONS=reactions,RECOVER=recover,ODDITY=oddity,
  WIDTH=', '.join(map(str,t(0x72b4,6))),PCOUNTER=pct(0x72a2),PREACT=pct(0x72a8),PATTACK=pct(0x72ae)).items():
    tpl=tpl.replace('{{'+k+'}}',v)
print(tpl)
