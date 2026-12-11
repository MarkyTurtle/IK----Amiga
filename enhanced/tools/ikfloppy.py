"""A floppy drive for original/tools/ikemu.py, enough for the 4489_byteloader (src/byteloader.i):
the drive lines on the CIAs, disk DMA and the DSKBLK interrupt request. The MFM track
encoding and the drive's behaviour are the Ghosts'n Goblins / New Zealand Story projects'
tools/floppy.py (written for Unicorn), on ikemu's chip-register hooks instead.

  CIA-B PRB ($BFD100), written: /MTR (bit 7, latched when the drive's /SELn goes low), /SEL0-3
      (bits 3-6: the drive answers to its own; the other drives are empty), /SIDE (bit 2:
      0 = upper head), DIR (bit 1: 1 = out, towards cylinder 0), /STEP (bit 0: a step when it
      goes low)
  CIA-A PRA ($BFE001), read: /RDY (bit 5: the motor is on), /TRK0 (bit 4), /WPRO (bit 3),
      /CHNG (bit 2), for the selected drive; the fire buttons as ikemu has them
  DSKLEN ($DFF024): two writes with bit 15 start the DMA: the track's MFM words, from the word
      after a $4489, to DSKPT ($DFF020); then DSKBLK (bit 1) in INTREQR. With bit 14 as well,
      a write (R-Type's WritingFloppy): the words from DSKPT are decoded, every sector after
      a $4489 sync checked (no two 1 bits in a row, header and data checksums, sector info)
      and put into the ADF; writes lists them. Not on a write-protected disk (/WPRO low).
  VHPOSR: ikemu's (the line moves on between the slices of a frame), so the byteloader's
      waits take about as long as on a real machine

The track is written as a disk is: sectors 0-10 after the gap (each: $AAAA $AAAA $4489 $4489,
info and label, header and data checksums, 512 data bytes; odd bits then even bits, with the
MFM clock bits). The DMA starts at sector 0, or (random_start) at a random sector, as a real
drive would."""
import os, random, struct, sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'original', 'tools'))
from ikemu import Amiga                                 # noqa: E402

SECTOR_WORDS, GAP_WORDS = 544, 400


def _longs_oddeven(longs):
    """data longs -> words: all odd halves, then all even halves (data bits only)"""
    odd = [(v >> 1) & 0x55555555 for v in longs]
    even = [v & 0x55555555 for v in longs]
    w = []
    for v in odd + even: w += [v >> 16, v & 0xFFFF]
    return w


def _clock_from(words, prev):
    """MFM: a clock bit (odd positions) between two zero data bits"""
    out = []
    for w in words:
        d = w & 0x5555
        v = d
        for b in range(15, -1, -2):
            left = prev if b == 15 else (d >> (b + 1)) & 1
            right = (d >> (b - 1)) & 1
            if not left and not right: v |= 1 << b
        out.append(v); prev = v & 1
    return out


def sector_words(track, sector, data):
    info = 0xFF000000 | track << 16 | sector << 8 | (11 - sector)
    info_w = _longs_oddeven([info])
    label_w = _longs_oddeven([0, 0, 0, 0])
    data_w = _longs_oddeven(list(struct.unpack('>128L', data)))
    def xor(ws):
        x = 0
        for i in range(0, len(ws), 2): x ^= ws[i] << 16 | ws[i + 1]
        return x & 0x55555555
    hsum, dsum = xor(info_w + label_w), xor(data_w)
    body = info_w + label_w + _longs_oddeven([hsum]) + _longs_oddeven([dsum]) + data_w
    return [0xAAAA, 0xAAAA, 0x4489, 0x4489] + _clock_from(body, 1)


class DiskAmiga(Amiga):
    """ikemu's Amiga with a drive (unit 0-3) holding adf. Other drives are empty."""
    def __init__(self, adf, unit=0, random_start=False, seed=1, cpu='68000', protected=False,
                 bad_tracks=()):
        super().__init__(b'', cpu=cpu)
        self.adf, self.unit = bytearray(adf), unit
        self.protected = protected
        self.bad_tracks = set(bad_tracks)       # tracks whose data checksums are wrong
        self.writes = []                        # (track, [sectors]) for each write
        self.cyl, self.side, self.sel, self.motor, self.prb = 0, 0, False, False, 0xFF
        self.random_start, self.rnd = random_start, random.Random(seed)
        self.armed = False
        self.reads = 0                          # DMA reads done (tracks)
        self.selected_units = set()             # every unit selected with the motor on
        self.cache = {}

    def track(self, t):
        if t not in self.cache:
            w = []
            for s in range(11):
                off = (t * 11 + s) * 512
                w += sector_words(t, s, self.adf[off:off + 512])
            if t in self.bad_tracks:
                for k in range(11):                         # spoil each data checksum
                    w[k * SECTOR_WORDS + 4 + 24] ^= 0x1111
            self.cache[t] = w + [0xAAAA] * GAP_WORDS
        return self.cache[t]

    def cw8(self, addr, v):
        if addr == 0xbfd100:
            for n in range(4):
                if not v & (0x08 << n) and not v & 0x80: self.selected_units.add(n)
            sel = not v & (0x08 << self.unit)
            if sel and not self.sel: self.motor = not v & 0x80      # latched as the drive is selected
            if sel and self.prb & 0x01 and not v & 0x01:           # /STEP goes low
                self.cyl = max(0, self.cyl - 1) if v & 0x02 else min(79, self.cyl + 1)
            self.sel, self.side, self.prb = sel, 0 if v & 0x04 else 1, v
        super().cw8(addr, v)

    def cr8(self, addr):
        v = super().cr8(addr)
        if addr == 0xbfe001:
            st = 0x3C
            if self.sel and self.motor: st &= ~0x20
            if self.sel and self.cyl == 0: st &= ~0x10
            if self.sel and self.protected: st &= ~0x08
            v = (v & 0xC3) | st
        return v

    def w16(self, addr, v):
        super().w16(addr, v)
        if addr & 0x1fe != 0x024:
            return
        if not v & 0x8000: self.armed = False; return
        if not self.armed: self.armed = True; return
        self.armed = False
        if not (self.sel and self.motor):                        # another drive (empty), or ours
            return                                               # not spinning: no data
        n = v & 0x3FFF
        ptr = (self.reg.get(0x020, 0) << 16 | self.reg.get(0x022, 0)) & 0x1FFFFE
        if v & 0x4000:                                           # a write
            if self.protected:
                return
            t = self.cyl * 2 + self.side
            got = self.decode(struct.unpack('>%dH' % n, self.mem.r_block(ptr, n * 2)), t)
            self.writes.append((t, sorted(got)))
            for sec, data in got.items():
                off = (t * 11 + sec) * 512
                self.adf[off:off + 512] = data
            self.cache.pop(t, None)
            self.bad_tracks.discard(t)
            self.intreq |= 0x0002
            return
        w = self.track(self.cyl * 2 + self.side)
        s = self.rnd.randrange(11) if self.random_start else 0
        start = s * SECTOR_WORDS + 3                             # after the first $4489
        out = [w[(start + i) % len(w)] for i in range(n)]
        self.mem.w_block(ptr, struct.pack(f'>{n}H', *out))
        self.intreq |= 0x0002                                    # DSKBLK
        self.reads += 1

    @staticmethod
    def decode(words, track):
        """a written track's MFM words -> {sector: 512 bytes}; asserts it is well formed"""
        M = 0x55555555
        longs = lambda i, k: [(words[i + 2 * j] << 16 | words[i + 2 * j + 1]) for j in range(k)]
        assert all(not (w & (w << 1) & 0xFFFF) for w in words), 'the written MFM has adjacent 1 bits'
        out, i = {}, 0
        while i < len(words) - 540:
            if words[i] == 0x4489 and words[i + 1] == 0x4489:
                b = i + 2
                info = longs(b, 2)
                inf = ((info[0] & M) << 1) | (info[1] & M)
                fmt, trk, sec, gap = inf >> 24, inf >> 16 & 0xFF, inf >> 8 & 0xFF, inf & 0xFF
                hck = 0
                for x in longs(b, 10): hck ^= x & M
                hc = longs(b + 20, 2)
                assert ((hc[0] & M) << 1 | (hc[1] & M)) == hck, 'header checksum'
                dc = longs(b + 24, 2)
                odd, even = longs(b + 28, 128), longs(b + 28 + 256, 128)
                dck = 0
                for x in odd + even: dck ^= x & M
                assert ((dc[0] & M) << 1 | (dc[1] & M)) == dck, 'data checksum'
                assert fmt == 0xFF and trk == track and gap == 11 - sec, 'sector info'
                out[sec] = b''.join(struct.pack('>L', ((o & M) << 1) | (e & M)) for o, e in zip(odd, even))
                i += 544
            else:
                i += 1
        return out
