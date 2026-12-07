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
tpl=open(sys.argv[2]).read()
for k,v in dict(MOVES=moves,JOY=joyt,HEIGHTS=heights,COUNTER=counter,BYRANGE=byrange,ROUNDSKILL=rst,
  DOWN=lst(0x72f6,12),BACKFAR=lst(0x7303,12),BACKNEAR=lst(0x730f,12),FAR=lst(0x731b,12),
  WIDTH=', '.join(map(str,t(0x72b4,6))),PCOUNTER=pct(0x72a2),PREACT=pct(0x72a8),PATTACK=pct(0x72ae)).items():
    tpl=tpl.replace('{{'+k+'}}',v)
print(tpl)
