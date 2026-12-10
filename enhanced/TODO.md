# Enhanced IK+: to do

`enhanced/src/` holds the enhanced game's source, a copy of the original's generated
source edited by hand (`tools/fork_source.py` made it, as in the Ghosts'n Goblins and New
Zealand Story projects). Nothing in it has been changed yet, so `enhanced/build.sh` still
makes a disk identical to the original. `original/` stays byte-identical, generated from
`original/tools/main_ann.py`.

## How the enhanced disk is built

- **The boot block and Rob Northen's loader are kept.** `enhanced/build.sh` assembles
  them from `original/src/` unchanged. The loader reads sectors 100-807 (708 sectors,
  362,496 bytes) to `$600` and jumps there, so the enhanced game image has to fit in that.
  `tools/build_disk.py` pads a shorter image with zeros and stops on a longer one.
  (A loader that reads a file table is planned; see below.)
- **The disk is laid out by `original/tools/build_adf.py`**, as the original is: the decoy
  AmigaDOS file system (its `ik.bin` holds the game image too), the boot block, the loader
  and the game. (A raw disk with no file system is planned; see below.)
- **Checks.** `tools/test_boot.py` boots the image in `original/tools/ikemu.py` on a
  68000 and a 68EC020: title, demo bout, F1 start, the bout running.
  `original/tools/check_align.py <frames> ../enhanced/build/main.bin` looks for odd word
  and longword accesses. CI runs `build.sh` and `test_boot.py` on every push.
- **Docs.** Each change is listed here, ticked, with the routine it changes and why;
  `enhanced/README.md` says what the enhanced game does differently.

## Room for new code

Until the file-table loader exists, the image can't grow past 362,496 bytes, so new code has
to fit in the space the game already has:

- **The tail of the image is not free.** `LeftoverMemory` (`$57810`-`$58DFF`, 5,616 bytes)
  is loaded, but the mirrored fighter frames are built over it at start-up (from `$57820`).
- **Dead code and data can go:**
  - `DiskCheck` and its helpers (`$2475C`-`$248C9`, 366 bytes) and `BumCopyTrap`;
  - `FixFrameTable`, `DrawOneEchoUnused`, `ShowFighterMask` / `ShowSpriteMask` /
    `CopyMaskToScreen`, `PrintHexWord` / `PrintHexByte`, `SparkleRandomOld`,
    `DrawSpriteHitW`, `EraseSpriteBW`, `Unused1981A`;
  - the German text and tables (about 1.9 KB), if the German option is dropped.
- **Moving code is safe.** Every pointer in the tables is a label (the original's
  relocation check proves it), so labels can move. Code in the first 32 KB is reached with
  absolute short (`.w`) addresses, so whatever is reached that way must stay below `$8000`.

## Fixes for newer machines (A1200 and up)

See "Running on an A1200" in `original/docs/DISASSEMBLY.md` for why each of these matters.

- [ ] **Keyboard handshake timed by hardware, not by the CPU.** `ReadKeyboard`
  (`$01A48`) holds KDAT low for `ReadJoysticks` plus twelve `mulu.w`. That's about
  110 µs on a 68000 but about 35 µs on a 14 MHz 68EC020; at least 85 µs is needed. Two
  ways to fix it:
  - **CIA timer:** start CIA-A timer B as a one-shot (`CIAA+CIACRB`, RUNMODE), loaded
    with at least 61 ticks of the 709 kHz E clock (86 µs; use a little more). Set the
    serial port to output (`CIACRA` = `$40`) and wait for the timer's ICR bit or for START
    to clear, then release KDAT. Timer A must stay free, because the serial port uses it in
    output mode.
  - **Inline TOD wait:** CIA-B's event counter (`CIAB+CIATODLOW`) counts horizontal sync
    pulses, one every 64 µs. Read it, then wait until it has changed twice: that is
    between 64 and 128 µs, so always over 85 µs once two changes have been seen. It needs
    no timer setup, and the same wait could be done with `VHPOSR` by waiting two raster
    lines.

  Either way the delay becomes the same on every CPU. The `mulu.w` block goes, and
  `ReadJoysticks` can stay where it is.
- [ ] **A proper exception frame in `VBlank_RestartGo`** (`$0108C`, F1/F2 start a game).
  It pushes a 68000-style 6-byte frame and does `rte`; a 68010 or later also reads a format
  word, from `$500`. Push a format-0 word on 68010+, or replace the `rte` with
  `move.w #$2000,sr` and `jmp SoftRestart`.
- [ ] **Vectors through the VBR.** On a 68010 or later, read the VBR (`movec vbr,d0` in
  supervisor mode, after reading the CPU type from `AttnFlags` while the OS is still up) and install the game's interrupt
  and exception vectors relative to it, not at `$0`. That matters on machines where
  something has moved the VBR into fast RAM.
- [ ] **AGA registers to their OCS values** at start-up: `FMODE` (`$1FC`) = 0,
  `BPLCON3` = `$0C00`, `BPLCON4` = `$0011`. A boot-block start leaves them like that
  already, but a start from a launcher or another program might not.
- [ ] **Caches.** Clear the CPU caches after the loader has read the game (with
  `CacheClearU` while the OS is still up, or `CACR` directly), and turn the data cache off
  on a 68030 or later, because the game writes to chip RAM while the custom chips read it.
- [ ] **32-bit clean pointers.** Check that no table keeps flags in the top byte of an
  address. The A1200's 68EC020 ignores those bits, but a 68030 or later doesn't.

- [ ] **Alignment, everywhere.** `original/tools/check_align.py` found no odd word or longword
  access in 12,000 frames, but it didn't reach the bombs round or pause mode, and it can't
  see code that never ran. Extend it to drive those states (and the code words), add it
  to CI for both builds, and check every change with it. A 68000 needs aligned
  accesses, and a 68020 or later is slower without them.
- [ ] **`AudioInterrupt`'s delay** (13 reads of chip RAM before it touches channel 3) could
  wait a raster line instead, like the keyboard fix.

## A raw disk, no AmigaDOS file system (planned)

Not started. The enhanced disk doesn't need to stay a valid AmigaDOS disk. The boot block
takes over the machine and nothing reads the disk through DOS, so the decoy file system
(root block, bitmap, `ik.s`, `ik.bin`, `Trashcan.info`) can go and every sector after the
boot block is ours.

- **What Kickstart still needs.** Only the boot block (sectors 0-1): the `DOS\0` type and a
  valid checksum, or it won't boot. Kickstart doesn't check the root block before running
  the boot block. Workbench will show the disk as unreadable (`NDOS` or `BAD`) if it is
  inserted after start-up. That is fine, as long as the README says so.
- **The layout is then free.** Sectors 2-6 stay the stage-2 loader (the boot block reads
  them there). After that, files can be put anywhere in sectors 7-1759, about 877 KB.
  `tools/build_disk.py` would lay them out itself, packed in load order from the file table
  on, so the drive head only moves forward. It wouldn't call `original/tools/build_adf.py`,
  and the residue and decoy files aren't needed.
- **Other things it allows:**
  - the table can sit right after the loader (sector 7), rather than at 100;
  - free sectors can be zeros, or set aside for a save area such as the hall of fame;
  - a file can start on a track boundary (a multiple of 11 sectors) if that loads faster.
- **Checks.** `test_boot.py` already boots the image without DOS, so it covers this too. It
  is also worth a test that the boot block checksum is right, because a disk with a bad one
  just won't boot. The checksum is a constant in `bootblock.s` (`$280041D6`), so
  `build_disk.py` must work it out and write it whenever the boot block changes. The tools
  are already there: `original/tools/bootsum.py` in this repo (fixes a file in place), and
  `bootblock_checksum()` in the New Zealand Story's `enhanced/tools/build_disk.py` (the same
  add-with-carry sum, as a function). `build_disk.py` should always write it rather than
  trust the source, and `test_boot.py` should check it.

## Loader with a file table (planned)

Not started. The loader would read a table of files instead of one fixed 708-sector run,
so the game can be split into files of any length, each loaded to any (even) address.
That removes the 362,496-byte limit on the image.

- **Which loader.** Two choices:
  - **Keep `RN_DiskIO`** and add a table loop to `LoadGame` (below). It reads whole sectors
    only, but it can also write and format, which saving the hall of fame needs.
  - **Use the 4489_byteloader** (MarkyTurtle/4489_byteloader), as the Ghosts'n Goblins and
    New Zealand Story enhanced disks do. It loads any number of bytes from any byte offset
    to any address, checks checksums and retries. It is about 400 bytes and needs a
    `$2EC0`-byte MFM buffer. Their `build_disk.py` already writes a byte-offset file table
    (NZS: `'NZSF'` at `$400`), so most of the tooling exists. It only reads, but the R-Type
    enhanced disk already pairs it with a small track writer for its high scores (see
    saving the hall of fame, below).
  The details below are written for `RN_DiskIO`; most of them apply to either.
- **Only the enhanced loader changes.** Fork `original/src/loader.s` to
  `enhanced/src/loader.s` and change `LoadGame` only. `RN_DiskIO`, the boot block and
  `Stage2_Start` stay as they are. The stage-2 code is `$8FD` bytes of the `$A00` the boot
  block reads (sectors 2-6), so about 250 bytes are free for the new code. That is enough
  for a table loop; if not, the boot block's `STAGE2_SIZE` can grow by a sector.
- **Table format.** One sector at a fixed place: sector 7, right after the loader, once the
  disk is raw (see above); sector 100, where the game starts now, while the decoy file
  system is kept:

  | offset | size | field |
  |---|---|---|
  | `$00` | l | magic `'IKFT'` |
  | `$04` | w | number of entries (up to 31) |
  | `$06` | w | flags (spare) |
  | `$08` | l | entry address: `jmp` here when all files are loaded |
  | `$0C` | l | spare |
  | `$10` | 16 bytes × n | entries |

  Each entry:

  | offset | size | field |
  |---|---|---|
  | `$0` | w | first sector |
  | `$2` | w | flags: bit 0 = no data on disk, just clear `length` bytes (BSS) |
  | `$4` | l | length in bytes |
  | `$8` | l | load address (even) |
  | `$C` | l | checksum (optional, 0 = not checked) |

  Files start on a sector boundary on the disk. Packing several into one sector isn't worth
  the extra code.
- **Any length.** `RN_DiskIO` only reads whole sectors. It decodes into `a0` with
  `move.l (a0)+`, so the address must be even on a 68000. The loader would:
  1. read `length / 512` whole sectors straight to the load address;
  2. read the last part-sector into a 512-byte buffer and copy the remaining
     `length & 511` bytes from there. The buffer can go just above the MFM buffer
     (`$7FBC6`-`$7FDC5`), leaving about 570 bytes for the stack.
  A read straight to the address would write past the end of the file; this avoids that.
- **Where files can go.** While the loader runs, `$7C000`-`$7FFFF` (loader, MFM buffer,
  stack) is in use, and so is the low vector area. `tools/build_disk.py` would check that no
  entry overlaps them and that no two entries overlap. Anything that has to end up in that
  area must be copied there by the game itself. With 1 MB, files could also go to slow or
  fast RAM above `$80000`, if the game is changed to use them.
- **Building it.** `tools/build_disk.py` would take a list of files (name, load address),
  lay them out as raw sectors after the table and write the table. A first step is one
  entry, the game image at `$600`, which should give the same game as now.
- **Uses.** The game could be split up: the code, then each picture, the samples and the
  music, each as its own file. New data could go in free memory the image doesn't reach:
  above the mirrored fighter frames (they end around `$66E20`, to be confirmed) and below
  the screens at `$70000`.
- **Later: loading during the game.** It would need `RN_DiskIO` kept resident and a
  `$32C6`-byte chip-RAM MFM buffer during play. The loader's home is overwritten by the
  screen at `$78000`, so both would have to move into the game. That is about 15 KB, which
  really only fits on a 1 MB machine. It also fits with saving the hall of fame (below).

## Other ideas

- [ ] **A hard-drive or WHDLoad-style start** (optional, later). The enhanced disk keeps Rob
  Northen's loader; a separate start from a file could load the same game image and quit
  back to the OS.
- [ ] **Save the hall of fame to the disk** (needs the raw disk layout above). The table
  is 6 arrays of 51 bytes at `$98E`-`$ABF` (`HofScoreHigh`, `HofScoreLow`, `HofNewFlag`,
  `HofInitial1`-`3`; see `original/docs/HALLOFFAME.md`). Entries 0-49 are 300 bytes, so one
  sector holds them.
  - **Reuse R-Type's save.** The R-Type enhanced disk already does this:
    - `SaveHighScores` in `r-type---amiga/enhanced/src/disk.s` reads the track with the
      byteloader, which leaves all 11 sectors decoded in its buffer. It puts the new table
      in its block and MFM-encodes the whole track again, with a 700-word gap before
      sector 0 for the wrap-round. Then it selects the drive, waits for `/RDY`, skips the
      write on `/WPRO` and writes the track with `DSKLEN` bit 14.
    - `WritingFloppy` in its `tools/test_disk.py` extends `floppy.py` to take a write DMA.
      It checks the written MFM (no adjacent 1 bits, header and data checksums, sector
      info) and puts the sectors back into the ADF. The test then reloads them.
    IK+ would use the same two, minus the OFS block checksum, because the disk is raw. So
    the byteloader is the better choice of loader (see above).
  - **Where.** Set aside one track for the save and keep the files off it. R-Type writes with
    no write precompensation (`ADKCON` `$9100`), which is safe on the outer cylinders. So
    the save track should be below cylinder 40, such as track 2 (cylinder 1). Otherwise set
    the 140 ns precompensation, as `RN_DiskIO` does.
  - **Record.** Magic `'IKHF'`, a version, a count of saves, a checksum, then the 300
    bytes.
  - **Loading.** The file table loads the save sector into a buffer at boot. After `Init`
    has set up the default table, the game copies the saved one over it if the magic and
    checksum are good; otherwise it keeps the defaults. A fresh disk is built with no valid
    record, so it starts with Archer Maclean's table and its hidden message.
  - **When to save.** After `EnterName` in `GS4_HallOfFame`, only when a new entry got into
    the top 50. Not in the demo, or for `HofPlayer = $80`.
  - **Before writing:**
    - check CIA-A PRA bit 3 (`/WPRO`) and skip quietly if the disk is write-protected;
    - read the save track first and check its magic, so a different disk in the drive is
      never written over;
    - stop the music and sound effects and put up a short "SAVING" message. Writing takes a
      second or two with the motor on.
  - **Memory.** The reader and writer have to be in the game, because the loader's copy is
    overwritten by the screen at `$78000`. That is the byteloader (about 400 bytes) and the
    encoder (a few hundred) with R-Type's approach, or `RN_DiskIO` (about 2 KB). Writing also
    needs a chip-RAM buffer for the encoded track, about 13 KB. One idea is to borrow the back screen buffer while the hall of fame is shown:
    blank or freeze the display, save, then redraw. Otherwise it is about 15 KB extra, which
    only a 1 MB machine has to spare.
  - **Testing.** `ikemu.py` (machine68k) doesn't emulate the drive, while `floppy.py` and
    `WritingFloppy` are written for a Unicorn harness. Either port them to `ikemu`'s memory
    hooks or test the save in a small Unicorn harness, as R-Type's `test_disk.py` does.
    Test that it writes, reloads, copes with a bad checksum and leaves a write-protected
    disk alone. Check on a real A500 and A1200 too.
- [ ] **Remove the copy-protection remnants:** the two disguised tests of
  `DiskCheckResult` (VBlank and `GS3_BoutOver`), `BumCopyTrap` and `DiskCheck`. They can
  never fire, and removing them frees room for new code (see above).
- [ ] **Small bugs:**
  - `SetCopperBands` writes the first band's WAIT twice, so every band is one line lower
    than intended;
  - the music player copies `+$3E`, the next channel block's first word, into `CH_SPARE`
    on every note (for channel 3 that is the word after the last block).

  Both are harmless, but easy to fix.
