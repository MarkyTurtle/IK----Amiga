"""Run the game in tools/ikemu.py and check every word and longword data access
the CPU makes through an address register (d16(An), (An), (An)+, -(An),
d8(An,Xn)) for an odd address. Absolute accesses are checked statically by
the generator's data. Usage: check_align.py <frames> [image]   (needs machine68k; image defaults to
data/main_0600.bin, e.g. ../enhanced/build/main.bin for the enhanced game)
Plays tools/scenario.py: the title, the demo, a one-player game with both bonus rounds,
pause mode and FREZ; reports each
instruction that touched an odd address. On a 68000 that would be an address
error, so the original game should report none.
"""
import sys, runpy, capstone
from capstone import m68k as M
sys.path.insert(0,'tools')
from ikemu import Amiga
from scenario import play
img=open(sys.argv[2] if len(sys.argv)>2 else 'data/main_0600.bin','rb').read()
md=capstone.Cs(capstone.CS_ARCH_M68K, capstone.CS_MODE_BIG_ENDIAN|capstone.CS_MODE_M68K_000); md.detail=True
NM=runpy.run_path('tools/main_ann.py')['NAMES']
cache={}
def dec(pc):
    if pc in cache: return cache[pc]
    r=None
    if 0x600<=pc<0x600+len(img):
        for i in md.disasm(img[pc-0x600:pc-0x600+12],pc):
            if i.id==0: break        # not a 68000 instruction (the enhanced game's movecs)
            mn=i.mnemonic; sz=mn.split('.')[-1] if '.' in mn else ''
            if sz in ('w','l') and not mn.startswith(('lea','pea','jmp','jsr','b','db','movea' if False else 'zz')):
                ops=[]
                for op in i.operands:
                    if op.address_mode in (M.M68K_AM_REGI_ADDR,M.M68K_AM_REGI_ADDR_POST_INC,M.M68K_AM_REGI_ADDR_PRE_DEC,M.M68K_AM_REGI_ADDR_DISP,M.M68K_AM_AREGI_INDEX_8_BIT_DISP):
                        ops.append((op.address_mode,op.mem.base_reg,op.mem.index_reg,op.mem.index_size,op.mem.disp))
                if ops: r=(mn,sz,ops,i.op_str)
            break
    cache[pc]=r; return r
a=Amiga(img); a.start()
cpu=a.cpu
def reg(r):
    # capstone reg ids: D0..D7, A0..A7
    from capstone.m68k_const import M68K_REG_D0,M68K_REG_A0,M68K_REG_A7
    import machine68k as mm
    if M68K_REG_D0<=r<M68K_REG_D0+8: return cpu.r_reg(getattr(mm.Register,f'D{r-M68K_REG_D0}'))
    if M68K_REG_A0<=r<=M68K_REG_A7: return cpu.r_reg(getattr(mm.Register,f'A{r-M68K_REG_A0}'))
    return 0
bad={}
chk=[0]
states=set()
def hook(pc):
    d=dec(pc)
    if not d: return
    mn,sz,ops,ostr=d
    for mode,base,idx,isz,disp in ops:
        chk[0]+=1
        b=reg(base)
        if mode==M.M68K_AM_REGI_ADDR_PRE_DEC: ea=b-(2 if sz=='w' else 4)
        elif mode==M.M68K_AM_AREGI_INDEX_8_BIT_DISP:
            x=reg(idx)
            if isz==0: x=((x&0xffff)^0x8000)-0x8000
            ea=b+disp+x
        else: ea=b+disp
        if ea&1: bad.setdefault(pc,(mn,ostr,hex(ea&0xffffff)))
cpu.set_instr_hook_callback(hook)
for f in range(int(sys.argv[1])):
    play(a, f)
    a.run_frame(); states.add(a.mem.r8(0x678))
print('frames',sys.argv[1],'checks',chk[0],'states',sorted(states),'instr seen',sum(1 for v in cache.values() if v),'misaligned:',len(bad))
lab=lambda x: max(k for k in NM if k<=x)
for pc,v in sorted(bad.items()): print(hex(pc),NM[lab(pc)],v)
sys.exit(1 if bad else 0)
