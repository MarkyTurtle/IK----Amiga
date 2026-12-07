"""Minimal IPF (CAPS/SPS) parser -> per-track MFM bitstreams."""
import struct, sys

def records(buf):
    p = 0
    while p < len(buf):
        typ, ln, crc = struct.unpack_from('>4sII', buf, p)
        yield typ.decode('latin1'), p, ln
        if typ == b'DATA':
            size = struct.unpack_from('>I', buf, p+12)[0]
            p += ln + size
        else:
            p += ln

def parse(buf):
    info = None; imges = {}; datas = {}
    for typ, p, ln in records(buf):
        if typ == 'INFO':
            f = struct.unpack_from('>' + 'I'*13, buf, p+12)
            info = dict(zip(['mediatype','encoder','encrev','release','revision','origin',
                             'mincyl','maxcyl','minhead','maxhead','date','time','platform0'], f))
        elif typ == 'IMGE':
            f = struct.unpack_from('>' + 'I'*14, buf, p+12)
            d = dict(zip(['cyl','head','dens','sig','trackbytes','startbytepos','startbitpos',
                          'databits','gapbits','trackbits','blockcount','encoder','flags','key'], f))
            imges[d['key']] = d
        elif typ == 'DATA':
            size, bitsize, dcrc, key = struct.unpack_from('>IIII', buf, p+12)
            datas[key] = buf[p+28:p+28+size]
    return info, imges, datas

class Bits:
    def __init__(s): s.b = []; s.prev = 0
    def raw(s, data, nbits):
        for i in range(nbits):
            bit = (data[i>>3] >> (7-(i&7))) & 1
            s.b.append(bit)
        if nbits: s.prev = s.b[-1]
    def mfm(s, data, nbits):
        for i in range(nbits):
            d = (data[i>>3] >> (7-(i&7))) & 1
            c = 1 if (d == 0 and s.prev == 0) else 0
            s.b.append(c); s.b.append(d); s.prev = d

def build_track(img, data):
    """Return list of bits for one track (data area only; gaps filled with MFM 0xAA-ish)."""
    out = Bits()
    n = img['blockcount']; enc = img['encoder']
    for bi in range(n):
        bb, gb, x1, x2, enctype, flag, gapval, doff = struct.unpack_from('>IIIIIIII', data, bi*32)
        bitmode = bool(flag & 4)
        p = doff
        while True:
            h = data[p]; p += 1
            t = h & 0x1f; sw = h >> 5
            if t == 0: break
            size = int.from_bytes(data[p:p+sw], 'big'); p += sw
            nbits = size if bitmode else size*8
            nbytes = (nbits+7)//8
            chunk = data[p:p+nbytes]; p += nbytes
            if t == 1:   out.raw(chunk, nbits)      # sync: already MFM
            elif t == 2: out.mfm(chunk, nbits)      # data
            elif t == 3: out.mfm(chunk, nbits)
            elif t == 4: out.raw(chunk, nbits)
            elif t == 5: out.mfm(bytes(nbytes), nbits)  # fuzzy
        # gap: emit gap bits as MFM of gapvalue (approximate, fine for decoding)
        g = (gb or 0)
        for i in range(g//16):
            out.mfm(bytes([gapval & 0xff]), 8)
    return out.b

def bits_to_bytes(bits):
    out = bytearray((len(bits)+7)//8)
    for i, b in enumerate(bits):
        if b: out[i>>3] |= 0x80 >> (i&7)
    return bytes(out), len(bits)

if __name__ == '__main__':
    buf = open(sys.argv[1],'rb').read()
    info, imges, datas = parse(buf)
    print(info)
    for k in sorted(imges, key=lambda k:(imges[k]['cyl'],imges[k]['head'])):
        d = imges[k]
        print(f"c{d['cyl']:02d}h{d['head']} dens={d['dens']} enc={d['encoder']} blocks={d['blockcount']} trackbits={d['trackbits']} databits={d['databits']} flags={d['flags']}")
