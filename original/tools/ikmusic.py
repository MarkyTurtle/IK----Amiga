"""IK+ music: parse and render the in-game tune by emulating the 68000 player.

The player (src/main.s, L_0d284 .. $d5d2) runs once per PAL frame (50 Hz)
from the VBL. Each of the four channels has a $3e-byte state block
($d5d4/$d612/$d650/$d68e) and a word stream:

  word > $64          note: period, then duration in frames
  word <= $64         command = byte offset into the jump table at $d4ee:
     $00 stop             (channel stalls on this word)
     $04 instr  <ptr.l>   instrument: if (ptr).w == 0  -> one sample (ptr.l, len.w)
                                       else type, attack (ptr.l,len.w), loop (ptr.l,len.w)
     $08 nextpat          next pattern from this channel's order list
                          (a 0 entry wraps back to the list start)
     $0c env    <ptr.l>   volume envelope: words 0-64, $ff = hold last
     $10 slide  <dir.w,step.w,target.w,delay.w>   pitch slide (1=up/else down)
     $14 vib    <delay.w,reload.w,up.w,down.w,x.l> vibrato
     $18 slide off   $1c vibrato off
     $20 rest   <dur.w>   silence for dur frames
     $24 filter on (LED bit clear)   $28 filter off

Usage:
  ikmusic.py <main_0600.bin> --list                 print order lists/patterns
  ikmusic.py <main_0600.bin> --instruments <dir>    export instrument WAVs
  ikmusic.py <main_0600.bin> --render <out.wav> [--seconds N] [--rate R]
"""
import sys, struct, wave, os, array

BASE = 0x600
PAULA = 3546895          # PAL colour clock / 1 (Paula period units)
CHANNELS = (0xd5d4, 0xd612, 0xd650, 0xd68e)
CMDNAME = {0: 'stop', 4: 'instr', 8: 'nextpat', 0xc: 'env', 0x10: 'slide', 0x14: 'vib',
           0x18: 'slideoff', 0x1c: 'viboff', 0x20: 'rest', 0x24: 'filter_on', 0x28: 'filter_off'}
INSTR_TABLE = (0xf886, 0xf964)   # MusicInstruments: 8- or 14-byte records
ZERO_ENV = 0xd4c2        # envelope used by 'rest' (all zero)

class Img:
    def __init__(s, path): s.b = open(path, 'rb').read()
    def w(s, a): return struct.unpack_from('>H', s.b, a - BASE)[0]
    def ws(s, a): return struct.unpack_from('>h', s.b, a - BASE)[0]
    def l(s, a): return struct.unpack_from('>I', s.b, a - BASE)[0]
    def bytes(s, a, n): return s.b[a - BASE:a - BASE + n]

def order_list(m, ch):
    p = m.l(ch + 0x1e); out = []
    while m.l(p): out.append(m.l(p)); p += 4
    return out

def walk_pattern(m, p):
    """Yield (addr, kind, args) for one pattern until nextpat/stop."""
    while True:
        a = p; w = m.w(p); p += 2
        if w > 0x64:
            yield a, 'note', (w, m.w(p)); p += 2; continue
        n = {4: 1, 0xc: 1, 0x10: 2, 0x14: 3}.get(w, 0)
        args = tuple(m.l(p + 4*i) for i in range(n)); p += 4*n
        if w == 0x20: args = (m.w(p),); p += 2
        yield a, CMDNAME.get(w, '?%x' % w), args
        if w in (0, 8): return

def pointer_fields(m):
    """{address: count} of every longword in the music data that holds an
    address: order lists (with their 0 end), channel set-up pointers,
    instrument samples and the instr/env arguments in the patterns."""
    out = {}
    pats = set()
    for ch in CHANNELS:
        out[m.l(ch + 0x1e)] = len(order_list(m, ch)) + 1
        pats |= set(order_list(m, ch)) | {m.l(ch + 0x16)}
        for f in (0x12, 0x16, 0x1a, 0x1e, 0x22, 0x26, 0x2c):
            if m.l(ch + f): out[ch + f] = 1
    for p in pats:
        for a, kind, args in walk_pattern(m, p):
            if kind in ('instr', 'env'): out[a + 2] = 1
    a = INSTR_TABLE[0]                  # every record, used or not
    while a < INSTR_TABLE[1]:
        out[a + 2] = 1
        if m.w(a): out[a + 8] = 1
        a += 8 if m.w(a) == 0 else 14
    return out

ENVELOPES = (0xfa06, 0xfaf4)     # envelope lists: words ending in $ff
SILENCE = (0xf9d6, 0xfa06)       # SilentLoop: zeros

def startup_streams(m):
    """the streams the channels start on that no order list plays: the one
    "next pattern" command at $D6D4"""
    played = {p for ch in CHANNELS for p in order_list(m, ch)}
    return {m.l(ch + 0x16) for ch in CHANNELS} - played

def music_names(m):
    """{address: name} for the song's patterns, instruments, envelopes and
    samples - the names src/music/ik_music.s uses (gen_music.py) and that
    src/main.s uses too (main_ann.py)."""
    pats = sorted({p for ch in CHANNELS for p in order_list(m, ch)} | {m.l(ch + 0x16) for ch in CHANNELS})
    out = {p: f'Pat_{i:02d}' for i, p in enumerate(pats)}
    for p in startup_streams(m): out[p] = 'MusicStartup'
    used = instruments(m); recs = []; a = INSTR_TABLE[0]
    while a < INSTR_TABLE[1]:
        recs.append(a); a += 8 if m.w(a) == 0 else 14
    nu = nn = 0; smps = set()
    for a in recs:
        if a in used: out[a] = f'Instr_{nu:02d}'; nu += 1
        else: out[a] = f'Instr_Unused{nn}'; nn += 1
        smps.add(m.l(a + 2))
        if m.w(a): smps.add(m.l(a + 8))
    k = 0
    for sm in sorted(smps):
        if SILENCE[0] <= sm < SILENCE[1]: out[sm] = 'SilentLoop'
        else: out[sm] = f'Smp_{k:02d}'; k += 1
    envs = set()
    for p in pats:
        for _, kind, args in walk_pattern(m, p):
            if kind == 'env': envs.add(args[0])
    for ch in CHANNELS: envs |= {m.l(ch + 0x12), m.l(ch + 0x22)}
    a = ENVELOPES[0]
    while a < ENVELOPES[1]:
        envs.add(a)
        while m.w(a) != 0xff: a += 2
        a += 2
    envs.discard(0)
    for e in envs: out.setdefault(e, f'Env_{e:05x}')
    return out

def instruments(m):
    found = {}
    for ch in CHANNELS:
        for pat in order_list(m, ch) + [m.l(ch + 0x16)]:
            for _, k, a in walk_pattern(m, pat):
                if k == 'instr': found[a[0]] = None
    out = {}
    for ip in sorted(found):
        if m.w(ip) == 0:
            out[ip] = dict(type=0, ptr=m.l(ip+2), len=m.w(ip+6))
        else:
            out[ip] = dict(type=m.w(ip), ptr=m.l(ip+2), len=m.w(ip+6), lptr=m.l(ip+8), llen=m.w(ip+12))
    return out

# ---------------------------------------------------------------- Paula ----
class Voice:
    def __init__(s, m): s.m = m; s.dma = False; s.lc = 0; s.len = 1; s.per = 1; s.vol = 0
    def set_dma(s, on):
        s.lc &= ~1                                   # Paula ignores address bit 0
        if on and not s.dma: s.pos = s.lc; s.rem = (s.len or 0x10000) * 2; s.frac = 0.0
        s.dma = on
    def render(s, n, rate, out):
        if not s.dma or s.per < 1: return
        step = PAULA / max(s.per, 124) / rate
        b = s.m.b; v = s.vol
        for i in range(n):
            out[i] += ((b[s.pos - BASE] ^ 0x80) - 0x80) * v if BASE <= s.pos < BASE + len(b) else 0
            s.frac += step
            while s.frac >= 1.0:
                s.frac -= 1.0; s.pos += 1; s.rem -= 1
                if s.rem <= 0: s.pos = s.lc & ~1; s.rem = (s.len or 0x10000) * 2

# ---------------------------------------------------------------- player ---
class Chan:
    """Mirror of the 68000 channel block; offsets noted against the source."""
    def __init__(s, m, base):
        s.m = m; s.active = m.w(base); s.dur = m.w(base+2); s.type = m.w(base+4); s.per = m.w(base+6)
        s.sdir = s.sstep = s.starget = s.sdelay = 0           # $8 $a $c $e
        s.vib = 0; s.vcnt = s.vrel = s.vup = s.vdn = 0         # $10 $32 $34 $36 $38
        s.env = m.l(base+0x12); s.notes = m.l(base+0x16); s.seq = m.l(base+0x1a)
        s.seqstart = m.l(base+0x1e); s.envstart = m.l(base+0x22)
        s.p1 = s.l1 = s.p2 = s.l2 = 0                           # $26 $2a $2c $30
        s.wraps = -1          # the first nextpat hits the empty list at $d6cc and wraps to the start

def tick(m, c, v, vol_master=15):
    if c.active: return
    if c.dur == 0: return note_start(m, c, v, vol_master)
    if c.dur == 1:
        if c.type: v.set_dma(False)
        c.dur -= 1; return effects(m, c, v, vol_master)
    if c.type == 3:                                           # attack done -> loop part
        v.lc, v.len = c.p2, c.l2; c.dur -= 1; c.type = 1
        return effects(m, c, v, vol_master)
    c.dur -= 1; effects(m, c, v, vol_master)

def effects(m, c, v, vm):
    changed = False; d2 = c.per
    if c.sdir:
        if c.sdelay: c.sdelay -= 1
        else:
            changed = True
            if c.sdir == 1:
                d2 = (d2 + c.sstep) & 0xffff
                if d2 > c.starget: d2 = c.starget; c.sdir = 0
            else:
                d2 = (d2 - c.sstep) & 0xffff
                if c.starget >= d2: d2 = c.starget; c.sdir = 0
    if c.vib:
        if c.vcnt: c.vcnt -= 1
        else:
            c.vcnt = c.vrel; changed = True
            if c.vib < 3: d2 = (d2 - c.vdn) & 0xffff; c.vib += 1
            else:
                d2 = (d2 + c.vup) & 0xffff; c.vib += 1
                if c.vib == 5: c.vib = 1
    if changed: c.per = d2; v.per = d2
    envelope(m, c, v, vm)

def envelope(m, c, v, vm):
    a = c.env; d0 = m.w(a - 2)
    if m.w(a) != 0xff: d0 = m.w(a); a += 2
    v.vol = ((d0 * vm) >> 4) & 0x7f; c.env = a

def note_start(m, c, v, vm):
    a = c.notes
    while True:
        w = m.w(a); a += 2
        if w > 0x64:
            c.per = v.per = w; c.dur = (m.w(a) - 1) & 0xffff; a += 2
            c.notes = a; c.env = c.envstart
            if c.vib: c.vib = 1
            if c.type:
                c.type = 3; v.lc, v.len = c.p1, c.l1
            v.set_dma(True); return envelope(m, c, v, vm)
        if w == 0: return                                     # stop: stall
        if w == 4:
            ip = m.l(a); a += 4
            if m.w(ip) == 0: c.type = 0; v.lc, v.len = m.l(ip+2), m.w(ip+6)
            else: c.type = m.w(ip); c.p1, c.l1 = m.l(ip+2), m.w(ip+6); c.p2, c.l2 = m.l(ip+8), m.w(ip+12)
        elif w == 8:
            if m.l(c.seq) == 0: c.seq = c.seqstart; c.wraps += 1
            a = m.l(c.seq); c.seq += 4
        elif w == 0xc: c.envstart = m.l(a); a += 4
        elif w == 0x10:
            c.sdir, c.sstep, c.starget, c.sdelay = m.w(a), m.w(a+2), m.w(a+4), m.w(a+6); a += 8
        elif w == 0x14:
            c.vib = 1; c.vcnt, c.vrel, c.vup, c.vdn = m.w(a), m.w(a+2), m.w(a+4), m.w(a+6); a += 12
        elif w == 0x18: c.sdir = 0
        elif w == 0x1c: c.vib = 0
        elif w == 0x20:
            c.dur = (m.w(a) - 1) & 0xffff; a += 2; c.notes = a; c.env = ZERO_ENV
            v.vol = 0; return
        elif w in (0x24, 0x28): pass                          # audio filter (LED) - not modelled
        else: raise ValueError(f'unknown music command {w:#x} at {a-2:#x}')

def render(m, path, seconds=None, rate=44100):
    chans = [Chan(m, b) for b in CHANNELS]; voices = [Voice(m) for _ in CHANNELS]
    spf = rate // 50; frames = 0; L = []; R = []
    limit = int((seconds or 600) * 50)
    while frames < limit:
        for c, v in zip(chans, voices): tick(m, c, v)
        if seconds is None and all(c.wraps >= 1 for c in chans): break
        mix = [[0.0] * spf for _ in range(4)]
        for i, v in enumerate(voices): v.render(spf, rate, mix[i])
        # Amiga panning: channels 0,3 left; 1,2 right
        for i in range(spf):
            L.append(mix[0][i] + mix[3][i]); R.append(mix[1][i] + mix[2][i])
        frames += 1
    peak = max(1.0, max(map(abs, L + R)))
    g = 30000 / peak
    pcm = array.array('h', (int(x * g) for pair in zip(L, R) for x in pair))
    if sys.byteorder == 'big': pcm.byteswap()
    with wave.open(path, 'wb') as w:
        w.setnchannels(2); w.setsampwidth(2); w.setframerate(rate); w.writeframes(pcm.tobytes())
    return frames / 50

def write_wav8(path, data, rate):
    with wave.open(path, 'wb') as w:
        w.setnchannels(1); w.setsampwidth(1); w.setframerate(rate)
        w.writeframes(bytes((b + 0x80) & 0xff for b in data))   # signed -> unsigned

if __name__ == '__main__':
    m = Img(sys.argv[1]); arg = sys.argv[2]
    if arg == '--list':
        for i, ch in enumerate(CHANNELS):
            ol = order_list(m, ch)
            print(f'channel {i}: order list ${m.l(ch+0x1e):05x}, {len(ol)} entries, {len(set(ol))} distinct patterns')
        pats = sorted({p for ch in CHANNELS for p in order_list(m, ch)})
        print(f'{len(pats)} patterns: ${pats[0]:05x}-${pats[-1]:05x}')
        for ip, d in instruments(m).items(): print(f'instrument ${ip:05x}: {d}')
    elif arg == '--instruments':
        os.makedirs(sys.argv[3], exist_ok=True)
        for n, (ip, d) in enumerate(instruments(m).items()):
            rate = PAULA // 428                                  # play at C-3 (period 428)
            if d['type'] == 0:
                write_wav8(os.path.join(sys.argv[3], f'instr{n:02d}_{ip:05x}.wav'), m.bytes(d['ptr'] & ~1, d['len']*2), rate)
            else:
                data = m.bytes(d['ptr'] & ~1, d['len']*2) + m.bytes(d['lptr'] & ~1, d['llen']*2)
                write_wav8(os.path.join(sys.argv[3], f'instr{n:02d}_{ip:05x}.wav'), data, rate)
            print(f'instr{n:02d} ${ip:05x} {d}')
    elif arg == '--render':
        secs = float(sys.argv[sys.argv.index('--seconds')+1]) if '--seconds' in sys.argv else None
        rate = int(sys.argv[sys.argv.index('--rate')+1]) if '--rate' in sys.argv else 44100
        t = render(m, sys.argv[3], secs, rate)
        print(f'rendered {t:.1f}s to {sys.argv[3]}')
