"""Amiga custom chip and CIA register names (OCS/ECS), for the generated source.

Custom registers are offsets from CUSTOM ($DFF000), as in the NDK's
hardware/custom.i but with the usual upper-case demo-coder names: the source
writes an absolute access as (CUSTOM+DMACON).l, a copper MOVE as
dc.w DMACON,value, and an access through a base register as DMACON(a5).
CIA registers are offsets from CIAA ($BFE001) or CIAB ($BFD000).
"""

CUSTOM_BASE = 0xdff000
CIAA_BASE = 0xbfe001
CIAB_BASE = 0xbfd000

def _custom():
    r = {}
    def put(off, name, comment): r[off] = (name, comment)
    for off, name, c in [
        (0x000, 'BLTDDAT', 'blitter destination early read (dummy)'),
        (0x002, 'DMACONR', 'DMA control (read)'),
        (0x004, 'VPOSR', 'beam position, high bit / LOF (read)'),
        (0x006, 'VHPOSR', 'beam position, vertical and horizontal (read)'),
        (0x008, 'DSKDATR', 'disk data early read (dummy)'),
        (0x00a, 'JOY0DAT', 'mouse / joystick port 1 counters (read)'),
        (0x00c, 'JOY1DAT', 'joystick port 2 counters (read)'),
        (0x00e, 'CLXDAT', 'collision data (read)'),
        (0x010, 'ADKCONR', 'audio / disk control (read)'),
        (0x012, 'POT0DAT', 'pot counters port 1 (read)'),
        (0x014, 'POT1DAT', 'pot counters port 2 (read)'),
        (0x016, 'POTGOR', 'pot pin data (read): second fire buttons'),
        (0x018, 'SERDATR', 'serial port data and status (read)'),
        (0x01a, 'DSKBYTR', 'disk data byte and status (read)'),
        (0x01c, 'INTENAR', 'interrupt enable bits (read)'),
        (0x01e, 'INTREQR', 'interrupt request bits (read)'),
        (0x020, 'DSKPTH', 'disk DMA pointer (high)'),
        (0x022, 'DSKPTL', 'disk DMA pointer (low)'),
        (0x024, 'DSKLEN', 'disk DMA length and start'),
        (0x026, 'DSKDAT', 'disk DMA data write'),
        (0x028, 'REFPTR', 'refresh pointer'),
        (0x02a, 'VPOSW', 'beam position write, high'),
        (0x02c, 'VHPOSW', 'beam position write'),
        (0x02e, 'COPCON', 'copper control (danger bit)'),
        (0x030, 'SERDAT', 'serial port data and stop bits'),
        (0x032, 'SERPER', 'serial port period and control'),
        (0x034, 'POTGO', 'pot port control'),
        (0x036, 'JOYTEST', 'write all joystick counters'),
        (0x038, 'STREQU', 'strobe: horizontal sync with VB and EQU'),
        (0x03a, 'STRVBL', 'strobe: horizontal sync with VB'),
        (0x03c, 'STRHOR', 'strobe: horizontal sync'),
        (0x03e, 'STRLONG', 'strobe: long horizontal line'),
        (0x040, 'BLTCON0', 'blitter control 0'),
        (0x042, 'BLTCON1', 'blitter control 1'),
        (0x044, 'BLTAFWM', 'blitter first-word mask, source A'),
        (0x046, 'BLTALWM', 'blitter last-word mask, source A'),
        (0x048, 'BLTCPTH', 'blitter pointer C (high)'), (0x04a, 'BLTCPTL', 'blitter pointer C (low)'),
        (0x04c, 'BLTBPTH', 'blitter pointer B (high)'), (0x04e, 'BLTBPTL', 'blitter pointer B (low)'),
        (0x050, 'BLTAPTH', 'blitter pointer A (high)'), (0x052, 'BLTAPTL', 'blitter pointer A (low)'),
        (0x054, 'BLTDPTH', 'blitter pointer D (high)'), (0x056, 'BLTDPTL', 'blitter pointer D (low)'),
        (0x058, 'BLTSIZE', 'blitter start and size'),
        (0x05a, 'BLTCON0L', 'blitter control 0, low byte (ECS)'),
        (0x05c, 'BLTSIZV', 'blitter vertical size (ECS)'),
        (0x05e, 'BLTSIZH', 'blitter horizontal size and start (ECS)'),
        (0x060, 'BLTCMOD', 'blitter modulo C'), (0x062, 'BLTBMOD', 'blitter modulo B'),
        (0x064, 'BLTAMOD', 'blitter modulo A'), (0x066, 'BLTDMOD', 'blitter modulo D'),
        (0x070, 'BLTCDAT', 'blitter data C'), (0x072, 'BLTBDAT', 'blitter data B'),
        (0x074, 'BLTADAT', 'blitter data A'),
        (0x078, 'SPRHDAT', 'ext. logic UHRES sprite pointer (ECS)'),
        (0x07c, 'DENISEID', 'chip revision (ECS)'),
        (0x07e, 'DSKSYNC', 'disk sync pattern'),
        (0x080, 'COP1LCH', 'copper list 1 pointer (high)'),
        (0x082, 'COP1LCL', 'copper list 1 pointer (low)'),
        (0x084, 'COP2LCH', 'copper list 2 pointer (high)'),
        (0x086, 'COP2LCL', 'copper list 2 pointer (low)'),
        (0x088, 'COPJMP1', 'restart the copper at list 1 (strobe)'),
        (0x08a, 'COPJMP2', 'restart the copper at list 2 (strobe)'),
        (0x08c, 'COPINS', 'copper instruction fetch'),
        (0x08e, 'DIWSTRT', 'display window start (top left)'),
        (0x090, 'DIWSTOP', 'display window stop (bottom right)'),
        (0x092, 'DDFSTRT', 'display data fetch start'),
        (0x094, 'DDFSTOP', 'display data fetch stop'),
        (0x096, 'DMACON', 'DMA control (write; bit 15 = set/clear)'),
        (0x098, 'CLXCON', 'collision control'),
        (0x09a, 'INTENA', 'interrupt enable (write; bit 15 = set/clear)'),
        (0x09c, 'INTREQ', 'interrupt request (write; bit 15 = set/clear)'),
        (0x09e, 'ADKCON', 'audio / disk control (write; bit 15 = set/clear)'),
    ]:
        put(off, name, c)
    for ch in range(4):
        b = 0x0a0 + 0x10 * ch
        put(b + 0, f'AUD{ch}LCH', f'audio channel {ch} sample pointer (high)')
        put(b + 2, f'AUD{ch}LCL', f'audio channel {ch} sample pointer (low)')
        put(b + 4, f'AUD{ch}LEN', f'audio channel {ch} length in words')
        put(b + 6, f'AUD{ch}PER', f'audio channel {ch} period')
        put(b + 8, f'AUD{ch}VOL', f'audio channel {ch} volume (0-64)')
        put(b + 10, f'AUD{ch}DAT', f'audio channel {ch} data')
    for p in range(6):
        put(0x0e0 + 4 * p, f'BPL{p+1}PTH', f'bitplane {p+1} pointer (high)')
        put(0x0e2 + 4 * p, f'BPL{p+1}PTL', f'bitplane {p+1} pointer (low)')
    for off, name, c in [
        (0x100, 'BPLCON0', 'bitplane control 0: depth, HAM, colour, lace'),
        (0x102, 'BPLCON1', 'bitplane control 1: horizontal scroll'),
        (0x104, 'BPLCON2', 'bitplane control 2: sprite / playfield priority'),
        (0x106, 'BPLCON3', 'bitplane control 3 (ECS)'),
        (0x108, 'BPL1MOD', 'bitplane modulo, odd planes'),
        (0x10a, 'BPL2MOD', 'bitplane modulo, even planes'),
    ]:
        put(off, name, c)
    for p in range(6):
        put(0x110 + 2 * p, f'BPL{p+1}DAT', f'bitplane {p+1} data')
    for s in range(8):
        put(0x120 + 4 * s, f'SPR{s}PTH', f'sprite {s} pointer (high)')
        put(0x122 + 4 * s, f'SPR{s}PTL', f'sprite {s} pointer (low)')
        put(0x140 + 8 * s, f'SPR{s}POS', f'sprite {s} start position')
        put(0x142 + 8 * s, f'SPR{s}CTL', f'sprite {s} stop position and control')
        put(0x144 + 8 * s, f'SPR{s}DATA', f'sprite {s} data A')
        put(0x146 + 8 * s, f'SPR{s}DATB', f'sprite {s} data B')
    for c in range(32):
        put(0x180 + 2 * c, f'COLOR{c:02d}', f'colour {c}')
    for off, name, c in [
        (0x1c0, 'HTOTAL', 'horizontal line count (ECS)'), (0x1c2, 'HSSTOP', 'horizontal sync stop (ECS)'),
        (0x1c4, 'HBSTRT', 'horizontal blank start (ECS)'), (0x1c6, 'HBSTOP', 'horizontal blank stop (ECS)'),
        (0x1c8, 'VTOTAL', 'vertical line count (ECS)'), (0x1ca, 'VSSTOP', 'vertical sync stop (ECS)'),
        (0x1cc, 'VBSTRT', 'vertical blank start (ECS)'), (0x1ce, 'VBSTOP', 'vertical blank stop (ECS)'),
        (0x1dc, 'BEAMCON0', 'beam counter control (ECS)'),
        (0x1de, 'HSSTRT', 'horizontal sync start (ECS)'), (0x1e0, 'VSSTRT', 'vertical sync start (ECS)'),
        (0x1e2, 'HCENTER', 'horizontal position for vsync (ECS)'),
        (0x1e4, 'DIWHIGH', 'display window high bits (ECS)'),
        (0x1fe, 'NO_OP', 'no operation'),
    ]:
        put(off, name, c)
    return r

CUSTOM = _custom()
CUSTOM_NAME = {o: n for o, (n, _) in CUSTOM.items()}

# Offsets of one audio channel's registers from its AUDxLCH, for code that
# keeps the channel base in an address register.
AUDIO = {0: ('AC_PTR', 'sample pointer'), 4: ('AC_LEN', 'length in words'),
         6: ('AC_PER', 'period'), 8: ('AC_VOL', 'volume (0-64)'), 10: ('AC_DAT', 'data')}

CIA = {0x000: ('CIAPRA', 'port A data'), 0x100: ('CIAPRB', 'port B data'),
       0x200: ('CIADDRA', 'port A direction'), 0x300: ('CIADDRB', 'port B direction'),
       0x400: ('CIATALO', 'timer A low'), 0x500: ('CIATAHI', 'timer A high'),
       0x600: ('CIATBLO', 'timer B low'), 0x700: ('CIATBHI', 'timer B high'),
       0x800: ('CIATODLOW', 'event counter bits 0-7'), 0x900: ('CIATODMID', 'event counter bits 8-15'),
       0xa00: ('CIATODHI', 'event counter bits 16-23'), 0xc00: ('CIASDR', 'serial data (keyboard)'),
       0xd00: ('CIAICR', 'interrupt control'), 0xe00: ('CIACRA', 'control A'),
       0xf00: ('CIACRB', 'control B')}

def absolute(v):
    """Symbolic form of a hardware address, or None."""
    if v == CUSTOM_BASE: return 'CUSTOM'
    o = v - CUSTOM_BASE
    if 0 <= o < 0x200 and o in CUSTOM_NAME: return f'CUSTOM+{CUSTOM_NAME[o]}'
    for base, nm in ((CIAA_BASE, 'CIAA'), (CIAB_BASE, 'CIAB')):
        o = v - base
        if o in CIA: return f'{nm}+{CIA[o][0]}'
    return None

def include_text():
    """src/hardware.i: every name, with what it is."""
    out = [';' + '=' * 77,
           '; hardware.i - Amiga custom chip and CIA register names (OCS/ECS)',
           '; (generated by tools/gen_main.py from tools/hwregs.py)',
           ';',
           '; Custom registers are offsets from CUSTOM: the game writes an absolute',
           '; access as (CUSTOM+DMACON).l, a copper MOVE as dc.w DMACON,value. CIA',
           '; registers are offsets from CIAA or CIAB.',
           ';' + '=' * 77, '',
           f'CUSTOM\t\tequ\t${CUSTOM_BASE:x}', '']
    for o in sorted(CUSTOM):
        n, c = CUSTOM[o]
        out.append(f'{n:<12}\tequ\t${o:03x}\t; {c}')
    out += ['', '; one audio channel, from its AUDxLCH', '']
    for o in sorted(AUDIO):
        n, c = AUDIO[o]
        out.append(f'{n:<12}\tequ\t${o:x}\t; {c}')
    out += ['', f'CIAA\t\tequ\t${CIAA_BASE:x}\t; CIA-A: odd addresses (low byte)',
            f'CIAB\t\tequ\t${CIAB_BASE:x}\t; CIA-B: even addresses (high byte)', '']
    for o in sorted(CIA):
        n, c = CIA[o]
        out.append(f'{n:<12}\tequ\t${o:03x}\t; {c}')
    out.append('')
    out += ['; CIA-A port A bits', 'CIAB_LED\tequ\t1\t; power LED off / audio filter off',
            'CIAB_GAMEPORT0\tequ\t6\t; fire button, port 1 (0 = pressed)',
            'CIAB_GAMEPORT1\tequ\t7\t; fire button, port 2 (0 = pressed)', '']
    return '\n'.join(out) + '\n'

def needed_equates(text):
    """equ lines for the names used in some source text (for stand-alone files)"""
    import re
    used = set(re.findall(r'\b[A-Z][A-Z0-9_]+\b', text))
    out = []
    if 'CUSTOM' in used: out.append(f'CUSTOM\t\tequ\t${CUSTOM_BASE:x}')
    for o in sorted(CUSTOM):
        n, c = CUSTOM[o]
        if n in used: out.append(f'{n:<12}\tequ\t${o:03x}\t; {c}')
    for o in sorted(AUDIO):
        n, c = AUDIO[o]
        if n in used: out.append(f'{n:<12}\tequ\t${o:x}\t; {c}')
    for nm, b in (('CIAA', CIAA_BASE), ('CIAB', CIAB_BASE)):
        if nm in used: out.append(f'{nm}\t\tequ\t${b:x}')
    for o in sorted(CIA):
        n, c = CIA[o]
        if n in used: out.append(f'{n:<12}\tequ\t${o:03x}\t; {c}')
    return out
