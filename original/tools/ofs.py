"""Walk an OFS AmigaDOS ADF, extract files, and report data blocks whose OFS
header is not intact (i.e. overwritten by raw, non-filesystem data).
Usage: ofs.py <adf> <outdir>"""
import sys, struct, os
d = open(sys.argv[1],'rb').read(); outdir = sys.argv[2]
blk = lambda n: d[n*512:(n+1)*512]
L = lambda b,o: struct.unpack_from('>I', b, o)[0]
Ls = lambda b,o: struct.unpack_from('>i', b, o)[0]
name = lambda b: b[433:433+b[432]].decode('latin1')
def chk(b):
    return (-sum(L(b,i*4) for i in range(128) if i != 5)) & 0xffffffff
def datablocks(h):
    e = blk(h); ptrs = [L(e,308-4*i) for i in range(L(e,8))]; x = L(e,504)
    while x:
        b = blk(x); ptrs += [L(b,308-4*i) for i in range(L(b,8))]; x = L(b,504)
    return ptrs
def walk(n, path):
    b = blk(n)
    for i in range(72):
        h = L(b, 24+i*4)
        while h:
            e = blk(h); nm = name(e); st = Ls(e, 508); rel = os.path.join(path, nm)
            if st == 2:
                os.makedirs(os.path.join(outdir, rel), exist_ok=True)
                print(f"DIR   {rel}"); walk(h, rel)
            elif st == -3:
                size = L(e,324); ptrs = datablocks(h); out = bytearray(size); bad = []
                for seq, db in enumerate(ptrs, 1):
                    x = blk(db)
                    if L(x,0) == 8 and L(x,4) == h and L(x,8) == seq and chk(x) == L(x,20):
                        n_ = L(x,12); out[(seq-1)*488:(seq-1)*488+n_] = x[24:24+n_]
                    else: bad.append(db)
                open(os.path.join(outdir, rel), 'wb').write(out)
                note = f"  ** {len(bad)} of {len(ptrs)} data blocks overwritten (zero-filled)" if bad else ""
                print(f"FILE  {rel:<16} {size:7d} bytes  header blk {h}{note}")
            h = L(e, 496)
os.makedirs(outdir, exist_ok=True)
print('Volume:', name(blk(880)))
walk(880, '')
