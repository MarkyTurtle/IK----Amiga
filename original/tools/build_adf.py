"""Rebuild the IK+ ADF from source and extracted data, in mastering order.

  1. residue sectors   - file-system metadata and stale/free blocks that are
                         not derived from any source (data/disk/residue.bin,
                         sector list in data/disk/residue.map)
  2. OFS data blocks   - (except any kept verbatim in the residue) regenerated for every file from data/dos/* using the
                         block lists in the file header/extension blocks
                         (ik.bin's content is the game image itself)
  3. raw overlay       - boot block, stage-2 loader and game image (all
                         assembled from src/) at sectors 100-807, written over the
                         top exactly as the mastering did

Usage: build_adf.py <bootblock.bin> <loader.bin> <main.bin> <out.adf> [--no-residue]
"""
import sys, struct, os
ROOT = os.path.join(os.path.dirname(__file__), '..')
P = lambda *a: os.path.join(ROOT, *a)
bootf, loaderf, mainf, outf = sys.argv[1:5]; use_res = '--no-residue' not in sys.argv
adf = bytearray(1760*512)
L = lambda o: struct.unpack_from('>I', adf, o)[0]
blk = lambda n: n*512

# 1. residue
if use_res:
    res = open(P('data','disk','residue.bin'),'rb').read()
    secs = [int(x) for x in open(P('data','disk','residue.map')).read().split()]
else:
    secs = []
RESIDUE = set(secs)
if use_res:
    for i, s in enumerate(secs): adf[blk(s):blk(s+1)] = res[i*512:(i+1)*512]

# 2. OFS data blocks for each file in the root directory
main = open(mainf,'rb').read()           # assembled from src/main.s
CONTENT = {'ik.bin': main,                                    # ik.bin == game image
           'ik.s': open(P('data','dos','ik.s'),'rb').read(),
           'Trashcan.info': open(P('data','dos','Trashcan.info'),'rb').read()}
def data_ptrs(h):
    o = blk(h); ptrs = [L(o+308-4*i) for i in range(L(o+8))]; x = L(o+504)
    while x:
        ptrs += [L(blk(x)+308-4*i) for i in range(L(blk(x)+8))]; x = L(blk(x)+504)
    return ptrs
if use_res:
    root = blk(880)
    for i in range(72):
        h = L(root+24+i*4)
        while h:
            o = blk(h); nm = adf[o+433:o+433+adf[o+432]].decode('latin1')
            if struct.unpack_from('>i', adf, o+508)[0] == -3:
                data = CONTENT[nm]; ptrs = data_ptrs(h)
                for seq, db in enumerate(ptrs, 1):
                    if db in RESIDUE: continue   # kept verbatim (e.g. stale bytes after a file's last payload)
                    chunk = data[(seq-1)*488:seq*488]
                    b = bytearray(512)
                    struct.pack_into('>IIIII', b, 0, 8, h, seq, len(chunk), ptrs[seq] if seq < len(ptrs) else 0)
                    b[24:24+len(chunk)] = chunk
                    struct.pack_into('>I', b, 20, (-sum(struct.unpack('>128I', b))) & 0xffffffff)
                    adf[blk(db):blk(db+1)] = b
            h = L(o+496)

# 3. raw overlay
adf[0:0x400] = open(bootf,'rb').read()
adf[0x400:0xe00] = open(loaderf,'rb').read()
adf[blk(100):blk(808)] = main
open(outf,'wb').write(adf)
