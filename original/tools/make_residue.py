"""Derive data/disk/residue.{bin,map}: the sectors of the original ADF that
build_adf.py cannot generate from source/data. Run once from the original.
Usage: make_residue.py <original.adf> <bootblock.bin> <loader.bin> <main.bin>

Residue = file-system metadata blocks (root, file/dir headers, extension
blocks, bitmap - needed to know where generated data blocks go) plus every
other sector the generator does not reproduce exactly."""
import sys, os, subprocess, tempfile, struct
T = os.path.dirname(__file__); D = os.path.join(T, '..', 'data', 'disk')
orig = open(sys.argv[1],'rb').read()
RAW = set(range(0, 7)) | set(range(100, 808))          # raw overlay areas
def valid(s):
    b = orig[s*512:(s+1)*512]
    return (sum(struct.unpack('>128I', b)) & 0xffffffff) == 0
meta = {s for s in range(1760) if s not in RAW and valid(s)
        and struct.unpack_from('>I', orig, s*512)[0] in (2, 16)}       # T_HEADER / T_LIST
meta.add(struct.unpack_from('>I', orig, 880*512+316)[0])               # bitmap
def write(secs):
    os.makedirs(D, exist_ok=True)
    open(os.path.join(D,'residue.bin'),'wb').write(b''.join(orig[s*512:(s+1)*512] for s in secs))
    open(os.path.join(D,'residue.map'),'w').write('\n'.join(map(str,secs))+'\n')
write(sorted(meta))
tmp = tempfile.mktemp(suffix='.adf')
subprocess.run([sys.executable,'-I',os.path.join(T,'build_adf.py'),sys.argv[2],sys.argv[3],sys.argv[4],tmp],check=True)
built = open(tmp,'rb').read(); os.remove(tmp)
need = sorted(meta | {s for s in range(1760) if built[s*512:(s+1)*512] != orig[s*512:(s+1)*512]})
write(need)
print(f'residue: {len(need)} sectors ({len(need)*512} bytes) - metadata {len(meta)}, other {len(need)-len(meta)}; '
      f'{1760-len(need)} of 1760 sectors generated from source/data')
