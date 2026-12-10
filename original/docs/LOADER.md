# IK+ (Amiga): the stage-2 loader

`src/loader.s` is the hand-commented source of disk sectors 2–6, and it rebuilds
byte-identical. It does two jobs:

1. **Take over the machine and load the game.** That's `Stage2_Start` and `LoadGame`,
   about 130 bytes.
2. **Read the disk.** That's `RN_DiskIO`, Rob Northen Computing's trackloader, about 2 KB.
   It can read, write and format standard AmigaDOS-format tracks. IK+ only reads.

## From boot block to game

```
Kickstart ──> boot block (sectors 0-1)
                AllocMem($a00, CHIP|CLEAR)          -> buffer B
                trackdisk CMD_READ sectors 2-6      -> B
                Forbid(), SuperState(), jmp B
              stage 2 at B
                Stage2_Start: OS off, copy B+$64..B+$8fd -> $7c066..$7c8ff
              $7c066 LoadGame
                RN_DiskIO(drive 0, sector 100, 708 sectors, read) -> $600
                jmp $600 ──> game
```

`Stage2_Start` does the following:

- **Takes the trap vector.** It points TRAP #0 at itself and executes it. The boot block
  has already called `SuperState()`, so this only guarantees supervisor mode.
- **Shuts the OS out:**
  - raises the CPU interrupt mask to 7;
  - disables all interrupts in INTENA;
  - stops copper DMA (bitplanes are left alone);
  - puts the stack at `$80000`;
  - blacks out the 16 colours and clears the sprite data registers.
- **Leaves VERTB enabled.** It turns INTEN + VERTB back on in Paula. Nothing is serviced
  until the game lowers the CPU mask.
- **Relocates itself.** It copies the loader proper (`$89A` bytes) to just below
  `$80000 - $3700` and jumps there. All of low memory is then free for the game.

### Memory while the game loads (512K chip RAM)

```
$000000 ┌──────────────────────┐
        │ vectors              │
$000600 ├──────────────────────┤
        │ game image (708 sec) │  362,496 bytes
$058e00 ├──────────────────────┤
        │ (free)               │
$07c066 ├──────────────────────┤
        │ LoadGame + RN_DiskIO │  relocated code, $89a bytes
$07c900 ├──────────────────────┤
        │ MFM work buffer      │  $32c6 bytes (gap + 11 sector slots)
$07fbc6 ├──────────────────────┤
        │ stack (~1K)          │
$080000 └──────────────────────┘
```

## RN_DiskIO interface

| reg | in | out |
|---|---|---|
| d0.w | bits 0–1: drive 0–3. Bit 2 set: side 0 only, so sector numbers count cylinders and tracks step by 2. Bit 2 clear: AmigaDOS numbering across both sides | 0 = OK (Z set), else an error code |
| d1.w | first sector, 0–1759 | on error: the sector being worked on |
| d2.w | number of sectors (0 = do nothing) | preserved |
| d3.w | bit 15: motor off when done. Low byte: 0 = read, 1 = write, 2 = format | preserved |
| a0.l | data buffer | preserved |
| a1.l | MFM work buffer, `$32C6` bytes of chip RAM | preserved |

`LoadGame` passes `d0=0, d1=100, d2=708, d3=$8000, a0=$600`.

### Error codes

| d0 | meaning |
|---|---|
| `$18` | no sector header with a good checksum found |
| `$19` | data checksum error |
| `$1A` | not every wanted sector was found on the track |
| `$1B` | bad header: format byte not `$FF`, wrong track, or bad sector or gap count |
| `$1C` | write-protected |
| `$1D` | no disk in the drive |
| `$1E` | sector range beyond 1759, or track 0 not found when recalibrating |
| `-1` | timeout: the disk DMA never finished, or a sector never arrived (6 s) |

## The stack frame (`link a6,#-$24`)

`RN_DiskIO` keeps all of its state on the stack, so the code needs no variables of its
own. It saves 13 registers with `movem`. Then `link` pushes `a6`, points `a6` at the
frame, and moves `a7` down by `$24` to reserve 36 bytes of locals:

```
          ┌──────────────────────────┐
 $38(a6)  │ return address           │
          ├──────────────────────────┤
 $04(a6)  │ saved d1  (d1..a5,       │  <- $28(a7): written on error, so the
   ...    │ 13 longs, from movem)    │     caller gets the failing sector in d1
          ├──────────────────────────┤
 $00(a6)  │ caller's a6 (link)       │  <- a6
          ├──────────────────────────┤
 -$02     │ FR_NODMA    .w  always 0 │  fake INTREQR for decode pass 2
 -$04     │ FR_DONEMAP  .w           │  bit n = sector n done
 -$06     │ FR_DONE     .w           │  sectors done this track
 -$08     │ FR_SLOT     .w           │  buffer slot being decoded
 -$0a     │ FR_PART2    .w           │  sectors after the gap (DMA #2)
 -$0c     │ FR_PART1    .w           │  sectors before the gap (DMA #1)
 -$0e     │ FR_WANT     .w           │  sectors wanted from this track
 -$10     │ FR_FIRST    .w           │  first wanted sector in the track
 -$12     │ FR_TRACK    .w           │  cylinder*2 + side
 -$14     │ FR_STEP     .w           │  1 or 2
 -$18     │ FR_MFMBUF   .l           │  a1
 -$1c     │ FR_DATA     .l           │  a0, advanced per track
 -$1e     │ FR_CMD      .w           │  d3 (-$1d = command byte)
 -$20     │ FR_REMAIN   .w           │  d2, counts down
 -$22     │ FR_START    .w           │  d1
 -$24     │ FR_DRIVE    .w           │  d0 & 3                <- a7
          └──────────────────────────┘
```

Every helper routine reaches the frame through `a6`. Some of them push to the stack, but
they never touch `a6`. At the end, `unlk a6` drops the locals, `tst.l d0` sets the
result flags, and `movem` restores the registers without changing the flags. That
includes the patched `d1`.

## The MFM work buffer

```
+$0000  $400 bytes $aaaa    lead-in gap (write only)
+$0400  slot 0  ┐
+$0840  slot 1  │  11 x $440 bytes, one raw MFM sector each
  ...           │
+$2e80  slot 10 ┘
+$32c0  marker for slot 10 (+6 bytes the DMA can run over)

slot:  +$00 $aaaaaaaa   gap; ALSO the "complete" marker of the previous slot
       +$04 $4489       sync matched by the DMA (put back by the code)
       +$06 $4489       second sync - disk DMA writes from here
       +$08 info        odd/even: $ff | track | sector | sectors-to-gap
       +$10 label       16 bytes odd/even
       +$30 header sum  odd/even
       +$38 data sum    odd/even
       +$40 data        512 bytes of odd bits, then 512 of even bits
```

## How a track is read

1. **Seek and check.** `SeekCylinder` moves the head to the track. Then the code checks
   `/CHNG`: no disk gives error `$1D`.
2. **Clear the markers.** `ClearSectorSlots` zeroes the first long of slots 1–11.
3. **Probe.** `FindFirstSector` starts a 64-byte DMA read at the next sync and decodes the
   header that arrives. Its "sectors to gap" field tells how many sectors remain before
   the track gap:
   - `FR_PART1` = to-gap − 1, the sectors after the probed one, before the gap;
   - `FR_PART2` = 11 − `FR_PART1`.
4. **DMA #1** reads `FR_PART1 × $440` bytes into slot 0. `DecodeSectors` runs while the
   DMA does. For each slot it waits until the next slot's marker long is non-zero, which
   means the DMA has passed the end of this sector. Then it checks the header and data
   checksums and **blitter-decodes** the sector straight into the caller's buffer. As soon
   as `DSKBLK` shows that the DMA has finished, it returns, even mid-way, so DMA #2 can
   start without missing the first sector after the gap.
5. **DMA #2** syncs on the first sector after the gap. It reads `FR_PART2` sectors into
   the slots that follow. `DecodeSectors` is called again with `a4` pointing at the
   always-zero `FR_NODMA` word, so it never "sees" the DMA finish. It carries on from
   `FR_SLOT`, picking up anything left over from pass 1, until every slot is done.
6. **Check.** If not every wanted sector was found, the error is `$1A`. On any error the
   head is moved to cylinder 1 and recalibrated to track 0, then the read is retried. It
   makes 5 attempts in all.

The result is that a whole track is read in about one revolution plus the probe, wherever
the head happens to land. Most of the decoding happens while the disk is still turning.

### Writing and formatting

- **Write** is read-modify-write:
  - the track is read in full, even after the wanted sectors are found;
  - every header's sectors-to-gap is rewritten as 11 − slot;
  - the new data is blitter-encoded into the wanted slots, with fresh data checksums;
  - the whole buffer goes out as one `$32C2`-byte write. That is more than one
    revolution, so the tail overlaps the `$400`-byte lead-in gap.
- **Write precompensation** (140 ns) is used from track `$50`, which is cylinder 40,
  inwards.
- **Format** fills the buffer with `$AAAA` and builds 11 headers (`BuildFormatTrack`).
  The `$AAAA` fill is already the MFM encoding of zeros, so the data and checksums need
  no work. Then it writes the buffer.

### MFM on the blitter

- **Decode** is one descending blit. A is the odd-bits half, shifted 1: in descending mode
  the blitter shifts left. B is the even-bits half, and C = `$5555`. With minterm `$D8`:
  `D = (B & $5555) | ((odd << 1) & $AAAA)`.
- **Encode** takes four blits, two per half. They place the data bits and build each clock
  bit as NOR of its neighbours, using shifts of 1 and 2 with minterms `$B1` and `$8C`.
  `FixClockBit` then patches the three byte boundaries the blits can't see.

## Drive control

CIA-B port B signals are all active low:

| bit | signal | use |
|---|---|---|
| 7 | `/MTR` | latched by a drive on the falling edge of its `/SEL` (`PulseDriveSelect`) |
| 6–3 | `/SEL3`–`/SEL0` | drive select |
| 2 | `/SIDE` | low = upper head. Set from the current track's bit 0 (`DriveSelectBits`) |
| 1 | `DIR` | low = inwards |
| 0 | `/STEP` | pulse low then high, then wait 3 ms |

CIA-A `/CHNG`, `/WPRO` and `/TK0` are read for disk present, write-protect and track 0.

- **Motor.** On, then 200 ms to spin up. It is switched off at the end only if `d3` bit 15
  is set.
- **DriveTrackTable** holds each drive's current track. It starts at `$FFFF`, which
  forces a recalibration (up to 86 steps out) on first use.
- **Settle times.** 100 ms before a write, 2 ms after one.

## Timing

All delays and timeouts use CIA-B timer A in one-shot mode, loaded with `$02CC`. That is
716 ticks at 709,379 Hz, which is 1.009 ms on a PAL machine.

- **`DelayMs`** busy-waits.
- **`TimerTick`** suits polling loops. It counts `d0` down one each time a 1 ms period
  ends, and restarts the timer. Z set means time is up.
