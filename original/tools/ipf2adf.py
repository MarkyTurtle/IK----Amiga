"""Decode IPF -> ADF using standard Amiga trackdisk MFM sector format. Reports bad/missing sectors."""
import sys, struct
sys.path.insert(0, __import__('os').path.dirname(__file__))
from ipf import parse, build_track

def bits_to_words(bits, start):
    pass

def decode_long(odd, even):
    return ((odd & 0x55555555) << 1) | (even & 0x55555555)

def find_sectors(bits):
    # convert bits to string for sync search
    s = ''.join('1' if b else '0' for b in bits)
    sync = '0100010010001001' * 2
    out = {}
    pos = s.find(sync)
    while pos != -1:
        p = pos + 32
        def rd(n):  # read n 32-bit raw longs starting at p
            return [int(s[p+i*32:p+i*32+32], 2) for i in range(n)]
        if p + (2+8+2+2+256)*32 > len(s): break
        raw = rd(2+8+2+2)
        info = decode_long(raw[0], raw[1])
        fmt, trk, sec, togo = info >> 24, (info>>16)&0xff, (info>>8)&0xff, info&0xff
        hchk = decode_long(raw[10], raw[11]); dchk = decode_long(raw[12], raw[13])
        hc = 0
        for v in raw[0:10]: hc ^= v
        hc &= 0x55555555
        p2 = p + 14*32
        dr = [int(s[p2+i*32:p2+i*32+32], 2) for i in range(256)]
        dc = 0
        for v in dr: dc ^= v
        dc &= 0x55555555
        data = b''.join(struct.pack('>I', decode_long(dr[i], dr[i+128])) for i in range(128))
        out.setdefault(sec, (fmt, trk, sec, togo, hc == hchk, dc == dchk, data))
        pos = s.find(sync, pos + 32)
    return out

buf = open(sys.argv[1], 'rb').read()
info, imges, datas = parse(buf)
adf = bytearray(80*2*11*512)
report = []
for k, img in imges.items():
    if img['cyl'] >= 80 or not img['blockcount']: continue
    tn = img['cyl']*2 + img['head']
    bits = build_track(img, datas[k])
    secs = find_sectors(bits + bits[:20000])
    bad = []
    for sn in range(11):
        if sn not in secs: bad.append(f's{sn}:missing'); continue
        fmt, trk, sec, togo, hok, dok, data = secs[sn]
        if not (hok and dok) or trk != tn or fmt != 0xff: bad.append(f's{sn}:fmt{fmt:02x} trk{trk} h{hok} d{dok}')
        adf[(tn*11+sn)*512:(tn*11+sn+1)*512] = data
    report.append((tn, bad))
for tn, bad in sorted(report):
    if bad: print('track', tn, bad)
print('tracks decoded:', len(report))
open(sys.argv[2], 'wb').write(adf)
