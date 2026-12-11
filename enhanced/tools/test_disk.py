"""Boot the enhanced disk (build/IK_enhanced.adf) in the emulator, from Kickstart's call to the
bootblock (src/boot.s) to the game, with the 4489_byteloader reading the disk through
tools/ikfloppy.py.

Kickstart is faked as far as the bootblock uses it: an ExecBase whose OpenDevice (a 68000
stub) opens any trackdisk unit that has a drive, and whose SuperState returns (the emulator
starts in supervisor mode); a boot IORequest for the unit booted from; the bootblock in a
buffer in chip RAM where the game will go (as Kickstart's could be).

For each case (booted from DF0, DF1 and DF3; the DMA starting at a random sector):
  - the bootblock's checksum is right (or Kickstart wouldn't boot it);
  - it reaches the entry ($600) with every file loaded as on the disk, a0 = the entry,
    the CPU's interrupt mask 7, the stack at $80000, INTENA = INTEN + VERTB, the colours
    black, the drive's motor off;
  - only the drive booted from was used;
  - the game then gets to its demo bout (GameState 1, 3,300 frames after the entry).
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


def boot(adf, unit, drives, random_start=False, limit=2500):
    a = DiskAmiga(adf, unit=unit, random_start=random_start)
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
        ok = all(a.mem.r_block(addr, l) == adf[o:o + l] for o, l, f, addr in files if not f & 1)
        check(ok, f'{len(files)} file(s) loaded as on the disk')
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
    print('test_disk:', 'all ok' if not fails else f'{fails} FAILED')
    sys.exit(1 if fails else 0)


if __name__ == '__main__':
    main()
