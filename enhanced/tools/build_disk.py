"""Lay out the enhanced disk: a raw 880K disk with no file system.

Usage: build_disk.py <boot.bin> <out.adf> <entry> [--drive-var <address>]
                     <file>@<address> [<file>@<address> ...] [save@<address>]
       (an address is hex, $-prefixed or 0x-prefixed; <entry> likewise)
       build_disk.py --table <adf>      prints a disk's file table

--drive-var: where the bootblock writes the drive booted from (the table's +$0C).
save@<address>: an entry for the save sector (the first of SAVE_TRACK, left as zeros
here, so a new disk has no saved table), loaded with flag 1: if it can't be read, the
memory is cleared and the game boots anyway.

The disk (see src/boot.s):

  $000-$3FF   the bootblock (boot.bin), its checksum worked out here
  $400-$5FF   the file table: 'IKFT', version 1, count, the entry address, where to write
              the boot drive; then per file its offset on the disk, length, flags and load
              address
  SAVE_TRACK  one whole track kept free for saving the hall of fame (enhanced/TODO.md):
              track 1 (cylinder 0, the lower head), $1600-$2BFF
  the rest    the files, in the order given, each where the last one ended (a file never
              straddles the save track: it goes after it)

The bootblock loads every file to its address and jumps to the entry. Checked here: the
bootblock is 1,024 bytes and starts 'DOS',0; the files fit on the disk and in the table; no
two files overlap in memory; no file reaches the bootblock's loader, MFM buffer and stack
($7C000-$7FFFF) or the vectors and system area below $400; load addresses are even.
"""
import hashlib, os, struct, sys

DISK = 80 * 2 * 11 * 512                # 901,120 bytes
TRACK = 11 * 512
FT_OFFSET, FT_SIZE = 0x400, 512
FT_MAX = (FT_SIZE - 16) // 16
SAVE_TRACK = 1
SAVE = (SAVE_TRACK * TRACK, (SAVE_TRACK + 1) * TRACK)
FIRST = FT_OFFSET + FT_SIZE             # the first byte after the table
BOOT_AREA = (0x7c000, 0x80000)          # the loader, its MFM buffer and stack while loading
LOW = 0x400                             # below this: the vectors and what Kickstart keeps there


def bootsum(b):
    """the bootblock checksum: the add-with-carry sum of its 256 longs, inverted"""
    b = bytearray(b); b[4:8] = bytes(4); s = 0
    for i in range(256):
        s += struct.unpack_from('>I', b, i * 4)[0]
        if s > 0xffffffff: s = (s & 0xffffffff) + 1
    struct.pack_into('>I', b, 4, ~s & 0xffffffff)
    return bytes(b)


def bootsum_ok(b):
    return bootsum(b) == bytes(b[:1024])


def read_table(adf):
    t = adf[FT_OFFSET:FT_OFFSET + FT_SIZE]
    assert t[:4] == b'IKFT', 'no IKFT file table'
    ver, n, entry = struct.unpack_from('>HHL', t, 4)
    files = [struct.unpack_from('>LLLL', t, 16 + 16 * i) for i in range(n)]
    return ver, entry, files                    # (offset, length, flags, address)


def num(s):
    return int(s[1:], 16) if s.startswith('$') else int(s, 0)


def main():
    if sys.argv[1] == '--table':
        ver, entry, files = read_table(open(sys.argv[2], 'rb').read())
        print(f'IKFT version {ver}, entry ${entry:x}, boot drive to '
              f'${struct.unpack_from(">L", open(sys.argv[2], "rb").read(), FT_OFFSET + 12)[0]:x}')
        for o, l, f, a in files:
            print(f'  disk ${o:05x}-${o + l - 1:05x}  {l:7d} bytes -> ${a:05x}-${a + l - 1:05x}  flags {f}')
        return
    boot_path, out, entry = sys.argv[1], sys.argv[2], num(sys.argv[3])
    args, drive_var, save = sys.argv[4:], 0, None
    if args[:1] == ['--drive-var']:
        drive_var, args = num(args[1]), args[2:]
    files = []
    for spec in args:
        path, addr = spec.rsplit('@', 1)
        if path == 'save':
            save = num(addr); continue
        files.append((path, num(addr), open(path, 'rb').read()))

    boot = open(boot_path, 'rb').read()
    if len(boot) != 1024 or boot[:4] != b'DOS\0':
        sys.exit(f'{boot_path}: not a 1,024-byte bootblock starting DOS,0')
    if len(files) + (save is not None) > FT_MAX:
        sys.exit(f'{len(files)} files: the table holds {FT_MAX}')

    disk = bytearray(DISK)
    disk[:1024] = bootsum(boot)
    table = bytearray(FT_SIZE)
    struct.pack_into('>4sHHLL', table, 0, b'IKFT', 1, len(files) + (save is not None), entry, drive_var)
    pos, placed = FIRST, []
    for i, (path, addr, data) in enumerate(files):
        n = len(data) + (len(data) & 1)              # (an even length: a word at a time)
        if pos < SAVE[1] and pos + n > SAVE[0]:
            pos = SAVE[1]                            # never across the save track
        if pos + n > DISK:
            sys.exit(f'{path}: does not fit on the disk ({pos + n - DISK} bytes over)')
        if addr & 1:
            sys.exit(f'{path}: load address ${addr:x} is odd')
        end = addr + n
        if addr < LOW:
            sys.exit(f'{path}: ${addr:x} is below ${LOW:x}')
        if addr < BOOT_AREA[1] and end > BOOT_AREA[0]:
            sys.exit(f'{path}: ${addr:x}-${end - 1:x} runs into the loader at ${BOOT_AREA[0]:x}-${BOOT_AREA[1] - 1:x}')
        for p2, a2, e2 in placed:
            if addr < e2 and end > a2:
                sys.exit(f'{path} and {p2} overlap in memory')
        disk[pos:pos + len(data)] = data
        struct.pack_into('>LLLL', table, 16 + 16 * i, pos, n, 0, addr)
        placed.append((path, addr, end))
        print(f'  {os.path.basename(path):12s} {n:7d} bytes  disk ${pos:05x}-${pos + n - 1:05x}  '
              f'-> ${addr:05x}-${end - 1:05x}')
        pos += n
    if save is not None:
        if save & 1 or save < LOW or (save < BOOT_AREA[1] and save + 512 > BOOT_AREA[0]) or \
                any(save < e2 and save + 512 > a2 for _, a2, e2 in placed):
            sys.exit(f'save: ${save:x} is not a free, even address')
        struct.pack_into('>LLLL', table, 16 + 16 * len(files), SAVE[0], 512, 2, save)
        print(f'  {"(save)":12s} {512:7d} bytes  disk ${SAVE[0]:05x}-${SAVE[0] + 511:05x}  '
              f'-> ${save:05x}-${save + 511:05x}  (may fail)')
    disk[FT_OFFSET:FT_OFFSET + FT_SIZE] = table
    open(out, 'wb').write(disk)
    free = DISK - pos
    print(f'{out}: {len(files)} file(s), entry ${entry:x}, boot drive to ${drive_var:x}, {free} bytes free after the last file, '
          f'save track {SAVE_TRACK}; SHA-1 {hashlib.sha1(disk).hexdigest()}')


if __name__ == '__main__':
    main()
