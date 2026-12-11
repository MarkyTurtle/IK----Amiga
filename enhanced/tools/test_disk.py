"""Boot the enhanced disk (build/IK_enhanced.adf) in the emulator, from Kickstart's call to the
bootblock (src/boot.s) to the game, with the 4489_byteloader reading the disk through
tools/ikfloppy.py.

Kickstart is faked as far as the bootblock uses it: an ExecBase whose OpenDevice (a 68000
stub) opens any trackdisk unit that has a drive, and whose SuperState returns (the emulator
starts in supervisor mode); a boot IORequest for the unit booted from; the bootblock in a
buffer in chip RAM where the game will go (as Kickstart's could be).

For each case (booted from DF0, DF1 and DF3; the DMA starting at a random sector):
  - the bootblock's checksum is right (or Kickstart wouldn't boot it);
  - it reaches the entry ($600) with every file loaded as on the disk, the boot drive
    written where the table says (the game's BootDrive), a0 = the entry,
    the CPU's interrupt mask 7, the stack at $80000, INTENA = INTEN + VERTB, the colours
    black, the drive's motor off;
  - only the drive booted from was used;
  - the game then gets to its demo bout (GameState 1, 3,300 frames after the entry).

The hall of fame on the disk (src/game/hofsave.s), with the drive taking writes:
  - a new disk boots with the default table (Archer Maclean's);
  - HofSave, called on the title, writes track 1 as a well-formed track (every sector's
    MFM, checksums and info checked) with the table in sector 0; booting that disk again
    gives the saved table, with no entry flagged new; saving twice counts 2 saves;
  - booted from DF1, the save goes to DF1; a one-player game played into the hall of fame
    (its score held high) saves the table through GS4_HallOfFame;
  - nothing is written to a write-protected disk, or over a sector 0 that is neither
    zeros nor a record (another disk);
  - a record with a bad checksum, or a track 1 that can't be read, gives the default table
    and the game still boots.
A DMA that starts at a random sector takes many more reads: the byteloader reads 11 sectors'
worth of words, so it gets the whole track only when the DMA starts at sector 0.

  python3 enhanced/tools/test_disk.py [adf]
"""
import os, struct, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from ikfloppy import DiskAmiga                         # noqa: E402
import build_disk                                      # noqa: E402

EXEC, BOOTBUF, BOOT_SP = 0x1000, 0x20000, 0x60000
OPENDEV, SUPERSTATE = 0x2000, 0x2040
DEVICE, NAME, BOOTREQ = 0x2100, 0x2200, 0x2300
UNITS = [0x2400 + 0x40 * n for n in range(4)]   # trackdisk's unit structures, DF0-DF3


class Stop(Exception):
    pass


def boot(adf, unit, drives, random_start=False, limit=2500, **kw):
    a = DiskAmiga(adf, unit=unit, random_start=random_start, **kw)
    m = a.mem
    m.w_block(BOOTBUF, adf[:1024])
    # exec: OpenDevice (d0 = unit, a1 = IORequest) opens a unit with a drive
    mask = sum(1 << n for n in drives)
    m.w_block(OPENDEV, bytes.fromhex(
        '223c%08x' % mask +              # move.l #mask,d1
        '0101' '670e' +                  # btst d0,d1; beq.s .none
        '2200' 'ed89' +                  # move.l d0,d1; lsl.l #6,d1
        '0681%08x' % UNITS[0] +          # addi.l #UNITS,d1
        '23410018' '7000' '4e75' +       # move.l d1,$18(a1); moveq #0,d0; rts
        '70ff' '4e75'))                  # .none: moveq #-1,d0; rts
    m.w_block(SUPERSTATE, bytes.fromhex('70004e75'))         # moveq #0,d0; rts
    for lvo, to in ((-0x1bc, OPENDEV), (-0x96, SUPERSTATE)):
        m.w16(EXEC + lvo, 0x4ef9); m.w32(EXEC + lvo + 2, to)
    m.w_block(NAME, b'trackdisk.device\0')
    m.w32(DEVICE + 0xa, NAME)
    m.w32(BOOTREQ + 0x14, DEVICE); m.w32(BOOTREQ + 0x18, UNITS[unit])
    m.w32(4, EXEC)
    a.start(pc=BOOTBUF + 12)
    a.cpu.w_sp(BOOT_SP); a.cpu.w_isp(BOOT_SP); a.cpu.w_sr(0x2000)
    from machine68k import Register as R
    a.cpu.w_reg(R.A6, EXEC); a.cpu.w_reg(R.A1, BOOTREQ)
    entry = build_disk.read_table(adf)[1]
    def pc_changed(pc):
        if pc == entry: raise Stop
    a.cpu.set_pc_changed_callback(pc_changed)
    frames = 0
    try:
        while frames < limit:
            a.run_frame(); frames += 1
    except Stop:
        pass
    a.cpu.set_pc_changed_callback(None)
    return a, frames


STUB = 0x5f0                    # a return address for call(): bra.s *


def call(a, addr, frames=600):
    """run the game's routine at addr from where the CPU is (its interrupts go on)"""
    a.mem.w16(STUB, 0x60fe)
    sp = a.cpu.r_sp() - 4
    a.mem.w32(sp, STUB); a.cpu.w_sp(sp); a.cpu.w_pc(addr)
    for f in range(frames):
        a.run_frame()
        if a.cpu.r_pc() == STUB:
            return True
    return False


def hof(a, S):
    return a.mem.r_block(S['HofScoreHigh'], 306)


def hof_tests(adf, check):
    sys.path.insert(0, HERE)
    from symbols import symbols
    S = symbols()
    print('the hall of fame on the disk:')
    a, frames = boot(adf, 0, [0])
    for f in range(200): a.run_frame()
    default = hof(a, S)
    check(default[0] == 1 and a.mem.r8(S['HofInitial1']) == ord('W') - 0x30,
          'a new disk: the default table (entry 0 10,000, the message starting W)')
    mine = bytes((i * 7 + 3) & 0x7f for i in range(306))
    a.mem.w_block(S['HofScoreHigh'], mine)
    ok = call(a, S['HofSave'])
    check(ok and a.writes and a.writes[-1][0] == 1 and len(a.writes[-1][1]) == 11,
          f'HofSave writes track 1, a well-formed track: {a.writes}')
    rec = bytes(a.adf[0x1600:0x1600 + 12])
    check(rec[:4] == b'IKHF' and rec[4:8] == bytes([0, 1, 0, 1]) and bytes(a.adf[0x160c:0x160c + 306]) == mine,
          'the record: IKHF, version 1, 1 save, the table')
    check(bytes(a.adf[:0x1600]) == adf[:0x1600] and bytes(a.adf[0x1800:]) == adf[0x1800:],
          'nothing else on the disk changed')
    check(all(b == 0 for b in a.mem.r_block(S['MaskRam'], 0x8000)), 'MaskRam cleared afterwards')
    saved = bytes(a.adf)
    call(a, S['HofSave'])
    check(saved[0x1606:0x1608] != bytes(a.adf[0x1606:0x1608]) and a.adf[0x1607] == 2, 'saving again: 2 saves')
    b, _ = boot(saved, 0, [0])
    for f in range(200): b.run_frame()
    want = bytearray(mine); want[102:153] = bytes(51)       # HofNewFlag: none new
    check(hof(b, S) == bytes(want), 'booting the saved disk: the saved table (no entry new)')
    c, _ = boot(saved, 0, [0], protected=True)
    for f in range(200): c.run_frame()
    call(c, S['HofSave'])
    check(not c.writes and bytes(c.adf) == saved, 'write-protected: nothing written')
    other = bytearray(adf); other[0x1600:0x1604] = b'FOO!'
    d, _ = boot(bytes(other), 0, [0])
    for f in range(200): d.run_frame()
    call(d, S['HofSave'])
    check(not d.writes, 'sector 0 holds something else (another disk): nothing written')
    bad = bytearray(saved); bad[0x1700] ^= 0xff
    e, _ = boot(bytes(bad), 0, [0])
    for f in range(200): e.run_frame()
    check(hof(e, S) == default, 'a record with a bad checksum: the default table')
    h, _ = boot(adf, 1, [0, 1])
    for f in range(200): h.run_frame()
    call(h, S['HofSave'])
    check(h.writes and h.writes[-1][0] == 1, 'booted from DF1: the save goes to DF1')
    # a real game: F1, the joystick, a score kept at 999,900 until the player comes third;
    # the name entry runs out of time, and GS4_HallOfFame saves the table
    k, _ = boot(adf, 0, [0])
    for f in range(16000):
        if f == 3400: k.type_keys([0x50])
        if f > 3500:
            k.joy[0] = [0, 8, 4, 1, 2, 9, 5, 6, 10][(f // 37) % 9]; k.fire[0] = (f // 23) % 3 == 0
            if k.mem.r8(S['GameState']) == 1:
                k.mem.w8(S['PlayerScores'], 0x99); k.mem.w8(S['PlayerScores'] + 1, 0x99)
        k.run_frame()
        if k.writes: break
    check(k.writes and bytes(k.adf[0x1600:0x1604]) == b'IKHF' and k.adf[0x160c] == 0x99,
          f'a game played into the hall of fame saves it (frame {f}; entry 0 now 999,900)')
    g, frames = boot(saved, 0, [0], bad_tracks=[1], limit=4000)
    for f in range(200): g.run_frame()
    check(hof(g, S) == default and g.mem.r8(0x678) in (0, 8),
          f'track 1 unreadable: the default table, and the game boots ({frames} frames)')


def main():
    path = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, '..', 'build', 'IK_enhanced.adf')
    adf = open(path, 'rb').read()
    ver, entry, files = build_disk.read_table(adf)
    from machine68k import Register as R
    fails = 0
    def check(ok, what):
        nonlocal fails
        print(('  ok    ' if ok else '  FAIL  ') + what)
        fails += not ok
    check(build_disk.bootsum_ok(adf[:1024]) and adf[:4] == b'DOS\0', 'bootblock: DOS,0 and its checksum')
    for unit, drives, rnd in ((0, [0], False), (1, [0, 1], False), (3, [0, 1, 3], False), (0, [0, 1], True)):
        print(f'booted from DF{unit} (drives {drives}){", DMA from a random sector" if rnd else ""}:')
        a, frames = boot(adf, unit, drives, rnd, 10000 if rnd else 2500)
        pc = a.cpu.r_pc()
        check(pc == entry, f'reached the entry ${entry:x} after {frames} frames, {a.reads} track reads '
                           f'(PC ${pc:x})')
        if pc != entry:
            continue
        drive_var = struct.unpack_from('>L', adf, build_disk.FT_OFFSET + 12)[0]
        def got(addr, l):           # memory, with the boot drive's long as it is on the disk
            b = bytearray(a.mem.r_block(addr, l))
            if drive_var and addr <= drive_var < addr + l:
                i = drive_var - addr
                b[i:i + 4] = adf[o + i:o + i + 4]
            return bytes(b)
        ok = True
        for o, l, f, addr in files:
            if not f & 1:
                ok &= got(addr, l) == adf[o:o + l]
        check(ok, f'{len(files)} file(s) loaded as on the disk')
        check(not drive_var or a.mem.r32(drive_var) == unit,
              f'the boot drive written for the game: {a.mem.r32(drive_var) if drive_var else None}')
        sr = a.cpu.r_sr()
        check(a.cpu.r_reg(R.A0) == entry and sr & 0x2700 == 0x2700 and a.cpu.r_sp() == 0x80000,
              f'a0 = ${a.cpu.r_reg(R.A0):x}, SR ${sr:04x}, stack ${a.cpu.r_sp():x}')
        check(a.intena == 0x4020 and all(a.reg.get(0x180 + 2 * i, 0) == 0 for i in range(16)),
              f'INTENA ${a.intena:04x} (INTEN + VERTB), the colours black')
        check(not a.motor and a.selected_units == {unit},
              f'motor off; drives used: {sorted(a.selected_units)}')
        if unit == 0 and not rnd:
            for f in range(3300):
                a.run_frame()
            check(a.mem.r8(0x678) == 1, f'the game runs: the demo bout 3,300 frames after the entry (GameState {a.mem.r8(0x678)})')
            a.grab(os.path.join(HERE, '..', 'build', 'test_disk.png'))
    hof_tests(adf, check)
    print('test_disk:', 'all ok' if not fails else f'{fails} FAILED')
    sys.exit(1 if fails else 0)


if __name__ == '__main__':
    main()
