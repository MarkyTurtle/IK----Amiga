# Enhanced IK+: to do

`enhanced/src/` holds the enhanced game's source, a copy of the original's generated
source edited by hand (`tools/fork_source.py` made it, as in the Ghosts'n Goblins and New
Zealand Story projects). Every hand edit is marked `ENHANCED` in a comment. `original/` stays byte-identical, generated from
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
- **Checks.** CI runs these on every push:
  - `tools/test_boot.py` boots the image in `original/tools/ikemu.py` on a 68000 and a
    68EC020: title, demo bout, F1 start, the bout running, the keyboard handshake;
  - `original/tools/check_reloc_run.py` runs the game assembled at `$600` and at `$500`
    (`build.sh` makes both) and checks they run the same code and draw the same screens.
    An address written as a number would break as soon as an edit moves code;
  - `original/tools/check_align.py 8000 ../enhanced/build/main.bin` checks for odd word and
    longword accesses.
- **Docs.** Each change is listed here, ticked, with the routine it changes and why;
  `enhanced/README.md` says what the enhanced game does differently.

## Room for new code

Until the file-table loader exists, the image can't grow past 362,496 bytes, so new code has
to fit in the space the game already has:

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
- [ ] **A random number generator that doesn't depend on the layout:** keep `RandomWord`'s
  mix, but read from a fixed table (copied out of the original image) rather than the code
  around `Random`. Its numbers would then stay the same as code moves.
- [ ] **Small bugs:**
  - `SetCopperBands` writes the first band's WAIT twice, so every band is one line lower
    than intended;
  - the music player copies `+$3E`, the next channel block's first word, into `CH_SPARE`
    on every note (for channel 3 that is the word after the last block).

  Both are harmless, but easy to fix.
