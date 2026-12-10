"""Minimal IK+ runner (needs: pip install machine68k): 68000 (Musashi via machine68k) + just enough Amiga
custom chips to run the game image and grab frames.

- RAM 0-$7FFFF, game image at $600, entry Start ($AC0).
- Custom registers: writes stored; reads give beam position, interrupt
  state, joystick/keyboard idle values.
- CIA-A timer B one-shot: a write to its high byte with RUNMODE set starts it, and
  START clears after enough reads of CRB (TB_TICKS_PER_POLL ticks a read). Only the
  enhanced game's keyboard handshake uses it; tb_starts records each count.
- One VERTB (level 3) interrupt per frame; the copper list is interpreted
  per line for colours and bitplane pointers when a frame is grabbed.
"""
import machine68k as m
from PIL import Image

RAM_KIB = 1024
CYC_FRAME = 7093790 // 50
TB_TICKS_PER_POLL = 3   # a btst/bne poll of a CIA register: about 30 cycles, 3 E clock ticks

class Amiga:
    def __init__(self, image, load=0x600, cpu='68000'):
        self.cpu_type = cpu
        self.mc = m.Machine(getattr(m.CPUType, 'M' + cpu), RAM_KIB)
        self.mem, self.cpu = self.mc.mem, self.mc.cpu
        self.mem.w_block(load, image)
        self.reg = {}
        self.intena = 0; self.intreq = 0; self.dmacon = 0
        self.frame = 0; self.line = 0
        self.joy = {0: 0, 1: 0}; self.fire = {0: False, 1: False}
        self.keys = []          # pending raw key codes (bit 7 = release), one per frame
        self.cia = {}
        self.tb_left = 0        # CIA-A timer B: E clock ticks left (one-shot)
        self.tb_starts = []     # the count loaded each time timer B was started
        self.pal_writes = {}    # direct CPU writes to colour regs this frame
        self.mem.set_special_range_read_funcs(0xdf0000, 1, self.r8, self.r16, lambda a: (self.r16(a) << 16) | self.r16(a + 2))
        self.mem.set_special_range_write_funcs(0xdf0000, 1, self.w8, self.w16, lambda a, v: (self.w16(a, v >> 16), self.w16(a + 2, v & 0xffff)))
        self.mem.set_special_range_read_funcs(0xbf0000, 1, self.cr8, self.cr16, lambda a: (self.cr16(a) << 16) | self.cr16(a + 2))
        self.mem.set_special_range_write_funcs(0xbf0000, 1, self.cw8, self.cw16, lambda a, v: (self.cw16(a, v >> 16), self.cw16(a + 2, v & 0xffff)))
        self.mem.set_invalid_func(lambda *a: None)

    # ---- custom chips
    def r16(self, addr):
        o = addr & 0x1fe
        if o == 0x002: return self.dmacon
        if o == 0x004: return (self.line >> 8) & 1
        if o == 0x006: return ((self.line & 0xff) << 8)
        if o == 0x00a: return self.joyword(0)
        if o == 0x00c: return self.joyword(1)
        if o == 0x016: return 0xff00
        if o == 0x01c: return self.intena
        if o == 0x01e: return self.intreq
        return self.reg.get(o, 0)
    def r8(self, addr):
        v = self.r16(addr & ~1)
        return (v >> 8) & 0xff if not addr & 1 else v & 0xff
    def w16(self, addr, v):
        o = addr & 0x1fe
        if o == 0x096: self.dmacon = self.setclr(self.dmacon, v)
        elif o == 0x09a: self.intena = self.setclr(self.intena, v)
        elif o == 0x09c: self.intreq = self.setclr(self.intreq, v)
        else:
            self.reg[o] = v
            if 0x180 <= o < 0x1c0: self.pal_writes[o] = v
            if 0x0e0 <= o < 0x0f0: self.bpl_cpu = True
    def w8(self, addr, v):
        o = addr & ~1
        cur = self.reg.get(o & 0x1fe, 0)
        self.w16(o, (v << 8) | (cur & 0xff) if not addr & 1 else (cur & 0xff00) | v)
    @staticmethod
    def setclr(cur, v):
        return cur | (v & 0x7fff) if v & 0x8000 else cur & ~v
    def joyword(self, port):
        # bits: right = bit1, left = bit9, down = bit1^bit0, up = bit9^bit8
        d = self.joy[port]; r, l, u, dn = d & 8, d & 4, d & 1, d & 2
        b1 = 1 if r else 0; b9 = 1 if l else 0
        b0 = b1 ^ (1 if dn else 0); b8 = b9 ^ (1 if u else 0)
        return (b9 << 9) | (b8 << 8) | (b1 << 1) | b0

    # ---- CIAs ($BFE001 = CIA-A PRA etc.)
    def cr8(self, addr):
        if addr == 0xbfe001:
            v = 0xff
            if self.fire[0]: v &= ~0x40
            if self.fire[1]: v &= ~0x80
            return v
        if addr == 0xbfed01:          # CIA-A ICR
            return 0x08 if self.cia.get('sdr_ready') else 0
        if addr == 0xbfec01:          # keyboard SDR
            self.cia['sdr_ready'] = False
            return self.cia.get('sdr', 0xff)
        if addr == 0xbfef01 and self.tb_left > 0:     # CIA-A CRB while timer B runs
            self.tb_left -= TB_TICKS_PER_POLL          # (a poll loop pass, in E clock ticks)
            if self.tb_left <= 0:
                self.cia[addr] = self.cia.get(addr, 0) & ~1     # one-shot: START clears
        return self.cia.get(addr, 0xff)
    def cr16(self, addr): return (self.cr8(addr) << 8) | self.cr8(addr + 1)
    def cw8(self, addr, v):
        self.cia[addr] = v
        if addr == 0xbfe701:          # CIA-A timer B high: load the latch
            ticks = (v << 8) | self.cia.get(0xbfe601, 0)
            if self.cia.get(0xbfef01, 0) & 0x08:      # one-shot mode starts it
                self.cia[0xbfef01] |= 1
                self.tb_left = ticks
                self.tb_starts.append(ticks)
        elif addr == 0xbfef01 and not v & 1:          # CRB written with START clear
            self.tb_left = 0
    def cw16(self, addr, v): self.cw8(addr, v >> 8); self.cw8(addr + 1, v & 0xff)

    # ---- running
    def irq(self, level, vector):
        sr = self.cpu.r_sr()
        if ((sr >> 8) & 7) >= level: return False
        # enter supervisor, push PC and SR
        if not sr & 0x2000:
            self.cpu.w_usp(self.cpu.r_sp()); self.cpu.w_sp(self.cpu.r_isp())
        if self.cpu_type == '68000':
            ssp = self.cpu.r_sp() - 6
        else:                       # 68010+: format 0 frame with the vector offset
            ssp = self.cpu.r_sp() - 8
            self.mem.w16(ssp + 6, vector & 0xfff)
        self.mem.w32(ssp + 2, self.cpu.r_pc()); self.mem.w16(ssp, sr)
        self.cpu.w_sp(ssp)
        self.cpu.w_sr((sr & 0xf8ff) | 0x2000 | (level << 8))
        self.cpu.w_pc(self.mem.r32(vector))
        return True

    def start(self, pc=0xac0):
        self.cpu.pulse_reset()
        self.cpu.w_sr(0x2700); self.cpu.w_sp(0x7fff0); self.cpu.w_isp(0x7fff0)
        self.cpu.w_pc(pc)

    def run_frame(self):
        self.pal_writes = {}
        # set when the CPU writes BPLxPT this frame. The VBlank handler runs
        # after the copper list's first moves, so its writes are what is shown.
        self.bpl_cpu = False
        steps = 64
        for i in range(steps):
            self.line = i * 312 // steps
            if i == steps * 260 // 312:
                # end of the display: keep what is on screen now. After this the
                # game may start drawing into the buffer that is still displayed
                # (it is not visible on a real Amiga, but a grab taken at the end
                # of the frame would see it).
                self.snap = (dict(self.reg), self.mem.r_block(0, 0x80000), self.bpl_cpu)
            if self.keys and not self.cia.get('sdr_ready') and i == 0:
                code = self.keys.pop(0)
            else:
                code = None
            if code is not None:
                # Amiga sends ~(code<<1 | up) rotated: SDR = ~((c << 1) | (c >> 7))
                c = code & 0xff
                self.cia['sdr'] = (~((c << 1) | (c >> 7))) & 0xff
                self.cia['sdr_ready'] = True
                self.intreq |= 0x0008       # ReadKeyboard polls INTREQR bit 3 in VBlank
            if i == steps // 2:
                self.intreq |= 0x0010
                if self.intena & 0x4000 and self.intena & 0x0010:
                    self.irq(3, 0x6c)
            r = self.cpu.execute(CYC_FRAME // steps)
            self.last = r
        self.line = 0
        self.intreq |= 0x0020
        if self.intena & 0x4000 and self.intena & 0x0020:
            self.irq(3, 0x6c)
        self.frame += 1

    # ---- display
    def grab(self, path=None, scale=2):
        regs, ram, bpl_cpu = getattr(self, 'snap', None) or (dict(self.reg), self.mem.r_block(0, 0x80000), False)
        r16 = lambda a: (ram[a] << 8) | ram[a + 1]
        cop = regs.get(0x080, 0) << 16 | regs.get(0x082, 0)
        # copper: list of (vpos, reg, value)
        moves = []; pc = cop; vpos = 0; hi = 0
        for _ in range(4000):
            a, b = r16(pc), r16(pc + 2); pc += 4
            if a & 1 == 0:
                moves.append((vpos, a & 0x1fe, b))
            else:
                if a == 0xffff and b == 0xfffe: break
                if b & 1 == 0:          # WAIT
                    v = a >> 8
                    if v < (vpos & 0xff) and not hi: hi = 0x100
                    vpos = v | hi
        # BPLxPT: start of frame from regs (CPU writes) updated by copper moves before display
        diw = regs.get(0x08e, 0x3481); top = diw >> 8
        bp = [(regs.get(0xe0 + 4 * p, 0) << 16) | regs.get(0xe2 + 4 * p, 0) for p in range(4)]
        mod = regs.get(0x108, 0x78)
        col = [regs.get(0x180 + 2 * i, 0) for i in range(16)]
        mi = 0
        img = Image.new('RGB', (320, 200))
        px = img.load()
        def apply(r, v):
            if 0x180 <= r < 0x1a0: col[(r - 0x180) // 2] = v
            elif 0xe0 <= r < 0xf0:
                p = (r - 0xe0) // 4
                if r & 2: bp[p] = (bp[p] & 0xffff0000) | v
                else: bp[p] = (bp[p] & 0xffff) | (v << 16)
        # moves before the display window. The copper list runs from line 0;
        # if the VBlank handler then set BPLxPT itself (the game does, from
        # ScreenFront) those CPU values win over the list's bitplane moves.
        while mi < len(moves) and moves[mi][0] < top:
            if not (bpl_cpu and 0xe0 <= moves[mi][1] < 0xf0):
                apply(moves[mi][1], moves[mi][2])
            mi += 1
        for y in range(200):
            v = top + y
            while mi < len(moves) and moves[mi][0] <= v:
                apply(moves[mi][1], moves[mi][2]); mi += 1
            rows = [ram[bp[p] & 0x7ffff:(bp[p] & 0x7ffff) + 40] for p in range(4)]
            for x in range(320):
                byte, bit = x >> 3, 7 - (x & 7)
                c = 0
                for p in range(4):
                    if rows[p][byte] >> bit & 1: c |= 1 << p
                w = col[c]
                px[x, y] = (((w >> 8) & 15) * 17, ((w >> 4) & 15) * 17, (w & 15) * 17)
            for p in range(4): bp[p] += 40 + mod
        if scale != 1: img = img.resize((320 * scale, 200 * scale), Image.NEAREST)
        if path: img.save(path)
        return img

    def type_keys(self, raw_codes, hold=2):
        """Queue key presses: each raw Amiga code is pressed, held, then released."""
        for c in raw_codes:
            self.keys += [c] * 1 + [None] * hold + [c | 0x80] + [None] * hold

RAW = {**{c: 0x10 + i for i, c in enumerate('QWERTYUIOP')},
       **{c: 0x20 + i for i, c in enumerate('ASDFGHJKL')},
       **{c: 0x31 + i for i, c in enumerate('ZXCVBNM')},
       **{str((i + 1) % 10): 0x01 + i for i in range(10)},
       'SPACE': 0x40, 'HELP': 0x5f, **{f'F{i}': 0x4f + i for i in range(1, 11)}}
