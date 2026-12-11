# Enhanced IK+: to do

`enhanced/src/` holds the enhanced game's source, a copy of the original's generated
source edited by hand (`tools/fork_source.py` made it, as in the Ghosts'n Goblins and New
Zealand Story projects). Every hand edit is marked `ENHANCED` in a comment. `original/` stays byte-identical, generated from
`original/tools/main_ann.py`.

## How the enhanced disk is built

- **A raw disk, booted by the 4489_byteloader** (done; see the two sections below and
  `enhanced/README.md`, *The disk*). `enhanced/build.sh` assembles the bootblock
  (`src/boot.s`) and the game (`src/main.s`). `tools/build_disk.py` lays out the bootblock
  with its checksum, the file table and the files.
- **Checks.** CI runs these on every push:
  - `tools/test_disk.py` boots the disk in `original/tools/ikemu.py`, with a faked exec and
    the floppy drive in `tools/ikfloppy.py`. It boots from DF0, DF1 and DF3, and with the
    DMA starting at a random sector, then runs the game to its demo bout;
  - `tools/test_boot.py` runs the game image on a 68000, 68010, 68EC020 and 68030: title,
    demo bout, F1 start, the bout running, the keyboard handshake, the VBR, the caches, the
    AGA registers, no access outside RAM;
  - `original/tools/check_reloc_run.py` runs the game assembled at `$600` and at `$500`
    (`build.sh` makes both) and checks they run the same code and draw the same screens.
    An address written as a number would break as soon as an edit moves code;
  - `original/tools/check_align.py 20000 ../enhanced/build/main.bin` checks for odd word and
    longword accesses through `original/tools/scenario.py`.
- **Docs.** Each change is listed here, ticked, with the routine it changes and why;
  `enhanced/README.md` says what the enhanced game does differently.

## Room for new code

The original loader's limit (708 sectors, 362,496 bytes) has gone with the new disk. The
limit now is memory, and on a 512K machine it is tight. The game image starts at `$600`;
the mirrored fighter frames follow it (`$F5E0` bytes from `FighterFrameTable+$F600`); then
`MaskRam`, four one-plane masks used up to `MaskRam+$7F5B`; then the screens at `$70000`.
In the original there were 32 bytes between the mirrored frames and `MaskRam`, and
`$6ED7C-$6FFFF` (4,740 bytes) after it. A run of `scenario.py` touches nothing else
there.

- [x] **`MaskRam` follows the image.** The first enhanced growth (`$4C` bytes) ran the
  mirrored frames 44 bytes into the masks at `$66E20`. That garbled the tail of the last
  mirrored frame in every bout, and no test noticed it. The original's source now writes
  every address in that area as `MaskRam+offset` (`RAMEXPR` in `main_ann.py`). It also
  writes the distance from the echo slots to their mirrored copies on the hidden screen
  as `$78000-(MaskRam+$2000)`. In the enhanced source `leftover.s` sets `MaskRam` just after
  the mirrored frames, and the build stops if the masks would reach `$70000`.
  `check_reloc_run.py` found the echo distances. `test_boot.py` now checks that the
  mirrored frames are untouched by a bout.
- **So the image can grow by about 4.7 KB** before something has to give: dead code to
  remove (below), data moved into files loaded only when needed, or memory beyond 512K.
  Things that help:
- [x] **The leftover bytes are gone.** `LeftoverMemory` (`$57810`-`$58DFF`, 5,616 bytes)
  was junk from the development machine. The mirrored fighter frames are built over it at
  start-up, from `$57820` to `$66DFF`, and nothing reads it. With it zeroed, memory outside
  that area matched the original's over 7,000 frames of attract mode and a game. The
  enhanced image now ends there (`src/game/leftover.s`), which leaves 5,604 bytes of room
  after the keyboard fix. `leftover.s` stops the build if the mirrored frames would reach
  the screen at `$70000`.
  `FighterFrameTableMirrored` is now `FighterFrameTable+$F600`, because that is how the code
  finds a mirrored frame (`BuildMirroredFighters`).
- **Dead code and data can go:**
  - `DiskCheck` and its helpers (`$2475C`-`$248C9`, 366 bytes) and `BumCopyTrap`;
  - `FixFrameTable`, `DrawOneEchoUnused`, `ShowFighterMask` / `ShowSpriteMask` /
    `CopyMaskToScreen`, `PrintHexWord` / `PrintHexByte`, `SparkleRandomOld`,
    `DrawSpriteHitW`, `EraseSpriteBW`, `Unused1981A`;
  - the German text and tables (about 1.9 KB), if the German option is dropped.
- **Moving code is safe now.** The first enhanced edit (12 bytes in `ReadKeyboard`)
  stopped the demo from starting. Some addresses were written as numbers in the code
  (`#$48220`, `FighterFrameTable`), and they didn't move with the labels. The table
  check (`check_reloc.py`) only covers the tables it is told about.
  `check_reloc_run.py` now runs the game at `$600` and at `$500` and compares them, which
  found those numbers and one wrong label. All are fixed in `original/tools/main_ann.py`
  (see `DISASSEMBLY.md`), and it runs in CI for both builds. Code in the first 32 KB is
  reached with absolute short (`.w`) addresses, so whatever is reached that way must stay
  below `$8000`.
- **The random numbers change with the layout.** `RandomWord` mixes in bytes read from up
  to 32 KB either side of `Random`: code, data and the vectors. Any edit in that range
  gives different numbers: the demo bouts and the computer's moves play out differently.
  That is harmless, but it means two builds can't be compared frame by frame unless they
  are given the same numbers, as `check_reloc_run.py` does. A layout-free generator would
  make tests repeatable (see Other ideas).

## Fixes for newer machines (A1200 and up)

See "Running on an A1200" in `original/docs/DISASSEMBLY.md` for why each of these matters.

- [x] **Keyboard handshake timed by hardware, not by the CPU.** Done with the CIA timer,
  in `ReadKeyboard_Ack` (`src/game/input.s`). After KDAT goes low it starts CIA-A
  timer B as a one-shot with 75 E clock ticks: 106 µs on PAL, 105 µs on NTSC. It reads
  the joysticks while the timer runs, then waits for START to clear and releases KDAT.
  It also clears timer B's bit in the CIA-A interrupt mask, so the timer can't raise a
  PORTS interrupt; nothing else uses timer B. `ikemu.py` models the one-shot, and
  `test_boot.py` checks every handshake uses it. 12 bytes longer than the original.
  The original routine, for the record: `ReadKeyboard`
  (`$01A48`) holds KDAT low for `ReadJoysticks` plus twelve `mulu.w`. That's about
  110 µs on a 68000 but about 35 µs on a 14 MHz 68EC020; at least 85 µs is needed. Two
  ways to fix it:
  - **CIA timer:** start CIA-A timer B as a one-shot (`CIAA+CIACRB`, RUNMODE), loaded
    with at least 61 ticks of the 709 kHz E clock (86 µs; use a little more). Set the
    serial port to output (`CIACRA` = `$40`) and wait for the timer's ICR bit or for START
    to clear, then release KDAT. Timer A must stay free, because the serial port uses it in
    output mode.
  - **Inline TOD wait:** CIA-B's event counter (`CIAB+CIATODLOW`) counts horizontal sync
    pulses, one every 64 µs. The first change can come straight after the read, so it
    takes three changes to be sure of 128 µs (two give only 64). The same wait could be
    done with `VHPOSR`. Not used: the timer is exact and leaves the raster alone.

  Either way the delay becomes the same on every CPU. The `mulu.w` block goes, and
  `ReadJoysticks` can stay where it is.
- [x] **A proper restart in `VBlank_RestartGo`** (`$0108C`, F1/F2 start a game). It
  pushed a 68000-style 6-byte frame (SoftRestart, SR `$2000`) and did `rte`. A 68010 or
  later also reads a format word, which came from `$500`. Now it sets SR to `$2000` and
  jumps to `SoftRestart`, which is the same on every CPU (`src/game/display.s`).
  The original mostly got away with it, by luck. For any format the CPU rejects, it takes a
  format error, and the game points every exception vector (2-15) at `SoftRestart`, so it
  ends up there anyway. But formats a 68020 accepts (`$1`, `$2`, `$9`, `$A`, `$B`) would
  have it pop a longer frame of junk. In the emulator F1 still started the game with junk
  at `$500`, because Musashi's 68EC020 lands on `SoftRestart` either way. So
  `test_boot.py` only shows that the new restart works; it can't show the old one fail.
- [x] **The vector base at 0, and the caches.** Both done at the top of `Init`
  (`src/game/init.s`), in supervisor mode from the boot block's `SuperState()`.
  Each `movec` is illegal on CPUs without that register; the illegal-instruction vector
  (`$10`, briefly `SkipIllegal`) steps over it, so no CPU check is needed.
  - **VBR back to 0** (68010+). The game writes its vectors at `$0`-`$FF`, starting with
    `trap #0` at `$80` straight after. If something before the game had moved the VBR to
    fast RAM, the very first `trap` would go astray.
  - **68020/030 caches.** `CACR` = `$0809`: the instruction cache cleared and on, since the
    loader has just written the game where other code may have run; the data cache off
    (68030), so the CPU never reads chip RAM that the blitter or disk DMA has changed under
    it. A 68040/060 (bit 15 or 31 set in what it reads back) is left alone, because
    turning its data cache off without pushing it first could lose data. A 68040 whose
    caches are already off gets `$0809` too, which only touches its reserved bits.
  - **Not done:** a proper 68040/060 path (`cpusha bc`, then caches as wanted), when there
    is one to test on.
  - **Tests.** `test_boot.py` runs a 68000, 68010, 68EC020 and 68030. It moves the VBR to
    `$C00000` and turns the instruction cache off first, then checks both are put right,
    and that the 68000 takes the skip.
- [x] **AGA registers to their OCS values** in `InitSupervisor`, after `HardwareOff`:
  `FMODE` = 0, `BPLCON3` = `$0C00`, `BPLCON4` = `$0011`. A boot from the boot block leaves
  them like that already; something run before (a launcher) might not. OCS and ECS ignore
  them. `test_boot.py` sets them to junk first and checks.
- [x] **32-bit clean pointers.** No table keeps flags in the top byte of an address, as far
  as running it shows. `test_boot.py` runs a 68030, which uses all 32 address bits (the
  68000 and the A1200's 68EC020 ignore the top 8). It checks that nothing is read or
  written outside RAM and the chip registers, through the attract mode, a demo bout and a
  game; a 12,000-frame run with joystick play found nothing either. Code that never runs
  in those (the bonus rounds, pause) isn't covered.

- [x] **Alignment, everywhere.** `original/tools/scenario.py` now drives a one-player
  game through both bonus rounds (it holds `BoutsToBonus` at 2), pause mode, a code word,
  a gag and FREZ. `check_align.py` runs it for 20,000 frames and finds no odd word or
  longword access, in the original or the enhanced game (41 million checked). CI runs it
  for both, and `check_reloc_run.py` uses the same scenario.
- [x] **`AudioInterrupt`'s delay: left as it is.** It is 13 `move.l`s from chip RAM.
  Those are bus cycles, so they are slower on a 68000 than on an A1200, but not
  CPU-bound like the keyboard's `mulu`s. Its purpose isn't known for certain: it sits
  between acknowledging the interrupt and reprogramming channel 3, which works either way.
  Nothing has been seen to go wrong, so there is nothing to fix without a real machine to
  show a fault.

## A raw disk, no AmigaDOS file system (done)

- [x] The decoy file system (root block, bitmap, `ik.s`, `ik.bin`, `Trashcan.info`) and the
  original's boot block and loader are gone. Kickstart only needs the bootblock: `'DOS',0`
  and a valid checksum, which `build_disk.py` always works out and writes (the
  add-with-carry sum, as `original/tools/bootsum.py`). `test_disk.py` checks it. The root
  block is never read; Workbench would call the disk `NDOS`.
- [x] Layout: the bootblock (`$000-$3FF`), the file table (`$400-$5FF`), free space to
  `$15FF`, track 1 (`$1600-$2BFF`) kept free for the hall of fame, then the files in
  table order. A file never straddles the save track. Track 1 is cylinder 0, on the outer
  half of the disk, where writing needs no precompensation (see the hall of fame below).

## Loader with a file table (done)

- [x] **The 4489_byteloader** (`src/byteloader.i`, the published file, as in the Ghosts'n
  Goblins and New Zealand Story enhanced disks). It loads any number of bytes from any
  offset on the disk to any even address, checks checksums and retries. The bootblock
  (`src/boot.s`, 708 of its 1,024 bytes used) follows the New Zealand Story's:
  - it finds the boot drive through `trackdisk.device` (DF0-DF3), calls `SuperState()` and
    takes the machine over;
  - it copies its loader to `$7C200`, reads the table to `$7C000` and loads each file;
  - it enters the game as Rob Northen's loader did (`Stage2_Start`).
  Its MFM buffer is `$7C800-$7F6BF`. Rob Northen's `RN_DiskIO` is no longer on the disk.
- [x] **The table** (`$400`, 512 bytes): `'IKFT'`, version.w, count.w (up to 31), the
  entry address, a spare long; then 16 bytes a file: disk offset, length, flags (bit 0:
  clear the memory instead of loading), load address. That is the order `movem.l` reads
  them into `d0-d2/a0`. `build_disk.py` checks the load addresses: even, not below `$400`,
  not in `$7C000-$7FFFF` while the loader is there, no two files overlapping. `--table`
  prints a disk's table.
- [x] **One file for now:** the game image, 356,956 bytes to `$600`, entry `$600`. Memory
  above the image is no longer zero-filled to `$58E00`, as the old 708-sector read did.
  Nothing reads it before the mirrored frames are built (checked with the leftover bytes).
- [ ] **Split the game into files.** The pictures, samples and music could become their own
  files. That is only worth it once something needs it, such as loading during the game.
- [ ] **Loading during the game** would need the byteloader (about 400 bytes) and its
  `$2EC0`-byte chip-RAM MFM buffer kept in the game, because the loader's home is
  overwritten by the screen at `$78000`. It goes with saving the hall of fame (below).
- **On a real machine:** the emulator's boot takes 1,414 frames, but its raster moves on
  only between slices of a frame, so the byteloader's waits run about five times too long.
  A real boot should take a few seconds. Worth timing, and trying from DF1 on Kickstart 3.

## Other ideas

- [ ] **A hard-drive or WHDLoad-style start** (optional, later). The enhanced disk keeps Rob
  Northen's loader; a separate start from a file could load the same game image and quit
  back to the OS.
- [ ] **Save the hall of fame to the disk** (the raw disk is done, with track 1 kept for it). The table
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
  - **Where.** Track 1 (cylinder 0, the lower head; `$1600-$2BFF`), which `build_disk.py`
    already keeps free. R-Type writes with no write precompensation (`ADKCON` `$9100`),
    which is safe on the outer cylinders, below 40.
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
  - **Testing.** `tools/ikfloppy.py` is `floppy.py` on `ikemu`; R-Type's `WritingFloppy`
    can be added to it the same way.
    Test that it writes, reloads, copes with a bad checksum and leaves a write-protected
    disk alone. Check on a real A500 and A1200 too.
- [ ] **Remove the copy-protection remnants:** the two disguised tests of
  `DiskCheckResult` (VBlank and `GS3_BoutOver`), `BumCopyTrap` and `DiskCheck`. They can
  never fire, and removing them frees room for new code (see above).
- [ ] **A random number generator that doesn't depend on the layout:** keep `RandomWord`'s
  mix, but read from a fixed table (copied out of the original image) rather than the code
  around `Random`. Its numbers would then stay the same as code moves.
- [ ] **Small bugs:**
  - `SetCopperBands` writes the first band's WAIT twice, so every band is one line lower
    than intended;
  - the music player copies `+$3E`, the next channel block's first word, into `CH_SPARE`
    on every note (for channel 3 that is the word after the last block).

  Both are harmless, but easy to fix.
