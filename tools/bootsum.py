"""Recalculate the Amiga boot block checksum in place. Usage: bootsum.py <file>"""
import sys, struct
p = sys.argv[1]; b = bytearray(open(p,'rb').read()); b[4:8] = bytes(4); s = 0
for i in range(256):
    s += struct.unpack_from('>I', b, i*4)[0]
    if s > 0xffffffff: s = (s & 0xffffffff) + 1
struct.pack_into('>I', b, 4, (~s) & 0xffffffff); open(p,'wb').write(b)
print('checksum %08x' % struct.unpack_from('>I', b, 4))
