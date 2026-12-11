# IK+ enhanced

The game rebuilt from the disassembly in [`../original`](../original), to be improved for
newer machines (the A1200 first) without losing anything the original does. The disk is a
new one: a raw disk with no file system, booted by a bootblock that loads the files in a
file table with the 4489_byteloader (*The disk*, below).

**Status:** in progress. The changes so far:

- **A new disk.** The bootblock (`src/boot.s`) reads a file table and loads each file, of any
  length, to any address with the [4489_byteloader](https://github.com/MarkyTurtle/4489_byteloader),
  as the Ghosts'n Goblins and New Zealand Story enhanced disks do. It boots from any drive
  (DF0-DF3, on Kickstart 2.0 and later) and replaces the original's boot block, Rob
  Northen's loader and the decoy AmigaDOS file system. The game is one file for now.
- **The hall of fame is saved to the disk.** When a player gets into it, the table is
  written to track 1 (unless the disk is write-protected), and it is loaded at boot
  (`src/game/hofsave.s`). A new disk starts with the original table.
- **The keyboard works on any CPU.** The handshake is timed by a CIA timer (about 106 µs)
  instead of a CPU delay loop that was too short on an A1200 (`ReadKeyboard_Ack`).
- **A clean start on any CPU.** The restart after F1/F2 no longer relies on a 68000
  interrupt frame. The vector base is put back at 0, and on a 68020/030 the instruction
  cache is cleared and the data cache turned off. The AGA display registers are set to
  OCS values.
- **Random numbers that don't depend on where things are in memory** (`RandomWord`), and
  two small original bugs fixed (the title's copper bands a line low, a stray copy in the
  music player).
- **Dead code is gone.** The copy-protection code and checks (none of which could fire) and a dozen unused routines are removed: 1,132 bytes.
- **The leftover bytes are gone.** The image no longer carries the 5,616 bytes left over
  from the development machine. They were overwritten at start-up anyway, and the space is
  now free for new code.

Each change is ticked in [`TODO.md`](TODO.md) with the details, and marked `ENHANCED` in the
source.

```
enhanced/build.sh                       # -> enhanced/build/IK_enhanced.adf
python3 enhanced/tools/test_disk.py     # boots the disk in original/tools/ikemu.py, to the demo
python3 enhanced/tools/test_boot.py     # runs the game image on four CPUs and checks it
```

(`../BUILDING.md` has what to install.)

| File | What it is |
|---|---|
| `src/main.s`, `src/game/*.s` | **The enhanced game's source**, edited by hand: a copy of `original/src` made by `tools/fork_source.py`. Same 38 files, same labels and comments; `incbin`s use the original's binaries in `original/data/bin/` |
| `src/hardware.i`, `src/structs.i` | Register names and record fields, copied with the source |
| `src/boot.s` | **The bootblock**: finds the drive booted from, takes the machine over, reads the file table, loads the files, enters the game as the original's loader did |
| `src/byteloader.i` | The 4489_byteloader, as published (the same file as in the other enhanced projects) |
| `build.sh` | Assembles the bootblock and the enhanced game, then `tools/build_disk.py` |
| `tools/build_disk.py` | Lays out the raw disk: the bootblock with its checksum, the file table, the files; checks the files' memory ranges. `--table <adf>` prints a disk's table |
| `src/game/hofsave.s` | The hall of fame on the disk: `HofLoadSaved`, `HofSave` (R-Type's track writer) and the game's own copy of the byteloader |
| `tools/test_disk.py` | Boots the disk in the emulator from Kickstart's call to the bootblock (a faked exec), booted from DF0, DF1 and DF3, and with the DMA starting at a random sector: every file loaded, the machine as the original's loader left it, only the boot drive used; then the game to its demo bout. Then the hall of fame on the disk: saving, reloading, write protection, another disk, a bad record, an unreadable track, and a real game saving through `GS4_HallOfFame` |
| `tools/ikfloppy.py` | The floppy drive for `ikemu.py` (the drive lines, disk DMA reads and writes, DSKBLK), from the other projects' `floppy.py` and R-Type's `WritingFloppy` |
| `tools/symbols.py` | The enhanced game's symbols from `build/main.lst` (for `build.sh` and the tests) |
| `tools/test_boot.py` | Runs the image in the study emulator on a 68000, 68010, 68EC020 and 68030: title, demo bout, F1 start, the bout running, the keyboard handshake, the VBR, caches and AGA registers; saves a screenshot of each |
| `build/main_at_500.bin` | The game assembled at `$500` too, for `original/tools/check_reloc_run.py`, which checks that no address is written as a number (CI runs it, and `check_align.py`) |
| `tools/fork_source.py` | How `src/` was made (kept for the record; it won't overwrite `src/` without `--force`) |
| `TODO.md` | The plan: the A1200 fixes, room for new code, other ideas |

## Working on it

- Edit `src/` directly: it is no longer generated. `original/` is not touched by enhanced
  work, and stays byte-identical.
- `build_disk.py` prints where each file goes on the disk and in memory.
- Each change gets its own entry in `TODO.md`, ticked when done, with what it changes.

## The disk

A raw 880K disk (11 sectors a track, `$4489` sync) with no file system. Workbench would call it
`NDOS`; Kickstart only needs the bootblock.

| Disk offset | What |
|---|---|
| `$000-$3FF` | the bootblock (`src/boot.s`): `'DOS',0`, its checksum (worked out by `build_disk.py`), then the code and the byteloader |
| `$400-$5FF` | the file table: `'IKFT'`, version.w (1), count.w, the entry address, where to write the boot drive (the game's `BootDrive`); then per file its disk offset, length, flags (bit 0: clear the memory instead of loading; bit 1: may fail, one try, then cleared) and load address, longs |
| `$600-$15FF` | free, for small files |
| `$1600-$2BFF` | track 1, for the hall of fame: its first sector holds the saved table (`'IKHF'`, version, saves, checksum, the 306 bytes); zeros on a new disk. The file table loads it to `HofLoaded` as a file that may fail |
| `$2C00-` | the files in table order: now only the game, `main.bin`, loaded to `$600` |

The bootblock:

1. finds the drive booted from, while Kickstart is still there: it opens `trackdisk.device`'s
   units 3 to 0 until one is the boot request's (DF0 if none is). Kickstart 1.3 boots only
   from DF0, 2.0 and later from any drive;
2. calls `SuperState()`, then turns off interrupts and DMA;
3. copies its loader to `$7C200` (its own buffer could be anywhere in chip RAM, where the
   game goes) and goes on there;
4. reads the file table to `$7C000` and loads every file. A load that fails is tried again;
   after 8 failures `COLOR00` turns red while it goes on trying;
5. writes the drive booted from into the game (`BootDrive`), for the hall of fame's
   saves;
6. leaves the machine as the original's loader did: the colours black, the sprites' data
   cleared, `INTENA` = INTEN + VERTB with the CPU's mask at 7, the stack at `$80000`; then
   jumps to the entry with `a0` = it.

While loading, `$7C000-$7FFFF` holds the table, the loader, its MFM buffer (`$7C800`) and the
stack, so `build_disk.py` keeps files out of it, and out of the vectors below `$400`.
