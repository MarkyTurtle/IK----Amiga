# An enhanced build: to do

None of this is started. The default build stays exactly what it is now: byte-identical to
the original disk, with CI checking it on every push. An enhanced build would be a second,
optional build made from the same source.

## How it would be built

- **Patches in the generator, not in the generated files.** Add a `PATCHES` annotation to
  `tools/main_ann.py`: `{address: (original length, replacement source)}`. `gen_main.py`
  would write each one as
  `ifd ENHANCED` / new code / `else` / original instructions / `endif`, so the files in
  `src/game/` still show the original code. Longer replacement code would go in a new
  section at the end of the image and be reached with a `jsr` or `jmp` from the patch site.
- **`build.sh ENHANCED`** assembles with `-DENHANCED` and writes `build/IK_enhanced.adf`
  next to the original. The checks that compare against the original disk are skipped for
  that build only.
- **CI** builds both. It keeps failing on any difference in the original build, and only
  checks that the enhanced one assembles and boots in `tools/ikemu.py` (title, demo, a
  keyboard start, one bout).
- **Docs.** Each patch is listed here, with the address it changes and why.

## Fixes for newer machines (A1200 and up)

See "Running on an A1200" in `DISASSEMBLY.md` for why each of these matters.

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

- [ ] **Alignment, everywhere.** `tools/check_align.py` found no odd word or longword
  access in 12,000 frames, but it didn't reach the bombs round or pause mode, and it can't
  see code that never ran. Extend it to drive those states (and the code words), add it
  to CI for both builds, and check every new patch with it. A 68000 needs aligned
  accesses, and a 68020 or later is slower without them.
- [ ] **`AudioInterrupt`'s delay** (13 reads of chip RAM before it touches channel 3) could
  wait a raster line instead, like the keyboard fix.

## Other ideas

- [ ] **A hard-drive or WHDLoad-style start.** Load the game image from a file in place of
  `RN_DiskIO`, and quit back to the OS.
- [ ] **Save the hall of fame** to the disk or to a file (the loader's `RN_DiskIO` can
  already write).
- [ ] **Remove the copy-protection remnants:** the two disguised tests of
  `DiskCheckResult` (VBlank and `GS3_BoutOver`) and `BumCopyTrap`. They can never fire,
  but they are dead weight.
- [ ] **Small bugs:**
  - `SetCopperBands` writes the first band's WAIT twice, so every band is one line lower
    than intended;
  - the music player copies `+$3E`, the next channel block's first word, into `CH_SPARE`
    on every note (for channel 3 that is the word after the last block).

  Both are harmless, but easy to fix.
