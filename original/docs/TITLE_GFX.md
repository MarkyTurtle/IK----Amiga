# How the title and attract graphics are drawn

`ATTRACT.md` lists what happens in the title sequence, step by step. This file
explains how each effect is drawn. The code is in `src/game/attract.s` (the attract-mode
fight and the echoes), `title.s` (palettes, the step table, copper bands, sparkles) and
`title_steps.s` (fades, credits, the tile puzzle, the split, the help page), unless
another file is named.

As in the rest of the game, the blitter is not used. Every effect is the 68000
moving words with `movem`, shifting with `lsr`/`roxr`, and combining planes
with `and`/`or`. The copper is used for one effect (the logo wipe) and the
palette for several others.

![Title effects and two buffers you never see, captured with tools/capture_title_gfx.py](images/title_gfx.png)

## The display in attract mode

| What | Where | Notes |
|---|---|---|
| The screen you see | `$70000` | 320x200, 4 interleaved planes: each line is plane 0-3 at 40 bytes each (160 bytes a line) |
| The title box | `$7190A` | 160x121 pixels at x 80, screen line 40. Every title picture is drawn here |
| The panel area | `$7262A` | 160x78 at x 80, line 61: the "Software Studios" panel, 10x6 tiles of 16x13 |
| Hidden screen | `$78000` | never shown in attract mode: the fighters are drawn here, and the mirrored echoes are kept here |
| Outline mask | `$66E20` | one plane, 40 bytes a line: the fighters' outlines (see "Echoes") |
| Echo history | `$68E20`, `$6C020` | 16 big (160x40) and 16 small (80x20) one-plane echoes |
| Sparkle table | `WorkBuffers` | 300 sparkles, 12 bytes each |

**The copper list.** In state 8 the VBlank interrupt points the copper at
`CopperTitle` (`display.s`). It sets the bitplanes to `$70000` (planes at
`+$00`, `+$28`, `+$50`, `+$78`), 4 planes, the normal display window, and three
copper interrupts for the sound effects. It holds no colours. The double
buffering of the game is switched off: `ScreenFront` and `ScreenBack` still
exist, but the copper always shows `$70000`.

**The palette.** Each VBlank, `VBlankTitle` writes `Palette` (all black) to the
colour registers. `TitleSequenceTick` then writes `PaletteWork` over it, from
step 1 on. `PaletteWork` is 16 words; colours 8-15 of it are named
`PaletteWorkHi`. Every fade and colour cycle changes `PaletteWork`, and the next
VBlank shows the result.

**Who draws when.** The title steps run in the VBlank interrupt, one call a
frame (`TitleSequenceTick`, `TitleStepTable`). The echoes are drawn by the
foreground loop in `GS8_Attract`, at the same time. The two never draw in the
same planes, as the next section explains.

## Plane 3 as a separate layer

The title screens use the four planes as two layers:

* **planes 0-2, colours 0-7:** the echoes, and the credit text while it is
  shown in colours 1-7;
* **plane 3, colours 8-15:** the logo, the sparkles, the coins in the panel,
  and the credits once `SolidifyText` has copied them there.

Because a pixel with plane 3 set always takes a colour from 8-15, anything in
plane 3 hides the echoes behind it. Each layer also has its own eight
colours, so one can fade while the other stays. Most of the effects below
depend on this:

* the logo is stored in `TitlePicture` with plane 3 set (colours 9-15, mostly
  13). `GS8_Attract` draws it, then clears plane 3 inside the box. During the
  reveal the logo therefore shows in colours 0-7, which the copper bands
  control, and plane 3 is free for the sparkles;
* step 7 redraws the logo with plane 3 intact, so `FadeTo13` can fade it in
  as dark reds behind the credits;
* step 17 (`SolidifyText`) ORs the credits' planes 0-2 into plane 3. The text
  moves to colours 9-15, which `Palette17` sets to the same colours. Step 19
  can then dim the credits by fading colours 8-15 while the echoes in 1-7 stay
  bright.

## The pictures

`TitlePicture` (`$248CA`, `pictures.s`) is a full 320x200 picture holding
every piece of the title screens. Like the arena and the sprite sheet, it is
stored in Atari ST layout and converted to Amiga interleaved layout once, at
start-up (`ConvertPictures`, see `FORMATS.md`).

| Piece | Label | Where in the picture | Size |
|---|---|---|---|
| IK+ logo | `TitlePicture` | top left | 160x121 |
| help page | `TitleHelpPage` | top right | 160x120 |
| credits | `TitleCredits` | line 120, left | 160x81 |
| "Software Studios" panel | `TitleStudioPanel` | line 120, right | 160x78 |
| "Music by Dave Lowe" | `TitleMusicCredit` | line 160, left | 160x41 |

Four routines copy pieces into the box:

* `DrawTitleLogo` copies 121 lines with `movem.l` (five longwords = 160 pixels,
  per plane);
* `DrawHelpPage` does the same with `move.l`, 120 lines;
* `CreditsOnly` copies the credits and clears 22 lines above and below them;
* `OverlayPicture` merges a picture over what is already there. For each
  32-pixel group it makes a mask, NOT (plane 0 | plane 1 | plane 2 | plane 3)
  of the picture. Each screen plane becomes (screen AND mask) OR picture. Where
  the picture has a pixel it wins, and elsewhere the screen shows through.
  `OverlayCredits` and `OverlayMusicCredit` use it to put the credits over the
  logo.

`TStep06_ClearScreen` clears the whole screen with `movem.l` of ten zero
registers, working down from `$77D00`. `TStep_ClearBox` clears the box by
`movem.l` from `Palette`, which is all zeros: a handy source of five zero
longwords.

## Logo reveal: a copper wipe (step 2)

For step 2, `CopperTitleOn` points the copper at `CopperLogoBands` instead of
`CopperTitle`. It does this every frame, after the VBlank has set
`CopperTitle`, and restarts the copper with a write to `COPJMP1`.
`CopperLogoBands` sets up the display the same way, then has ten bands one line
apart. Each band is a WAIT followed by colours 0-7:

```
line L+1: 000 600 800 a00 c00 e00 000 ccc
line L+2: 000 500 700 800 a00 c00 000 ccc
...       (each band darker)
line L+9: 000 000 000 000 000 000 000 000    (all black to the bottom of the screen)
```

Above the bands, colours 0-7 are the CPU's `PaletteWork` (bright reds). Below
them they are black, so the logo, drawn in colours 0-7, is invisible. Every
other frame `RevealLogo_MoveBands` moves `CopperBandLine` down one line, and
`SetCopperBands` rewrites the ten WAIT lines. The logo is uncovered from the
top, with an 8-line fade at the edge. Colours 8-15 are not in the bands, so
the sparkles are not affected.

`SetCopperBands` writes the first band's WAIT twice (`CopperLogoBands+$2c`), so
the line it meant to put there is overwritten by the next one. Every band ends
up one line lower than the list's own starting values. It makes no visible
difference.

## Sparkles (steps 2-5)

`InitSparkles` fills `WorkBuffers` with 300 sparkles of 12 bytes:

| Offset | Contents |
|---|---|
| 0, 2 | X, Y in 10.6 fixed point (pixels × 64) |
| 4, 6 | speeds, in the same units |
| 8 | the bit last plotted (from `PixelBits`) |
| 10 | the byte offset it was plotted at |

Every sparkle starts at one of four points from `SparkleStartsA`/`B`/`C`; each
call to `InitSparkles` uses the next set. Its speeds are random, and a pair is
rejected if both speeds are small (`InitSparkles_Check`: their OR must be at
least `$20`) or if their product is over `$2000`. The kept speeds are halved,
so a sparkle moves by up to 2 pixels a frame.

Each frame `MoveSparkles` does this for every sparkle:

1. clears its old pixel in plane 3 of `$70000`. It uses the saved bit and
   offset, so it never recalculates the old position;
2. adds the speed. At the box edges (X 85-229, Y 45-149) it negates the speed
   and tries again, so sparkles bounce;
3. computes the byte offset `(Y × 160) + (X / 16) × 2` and the bit
   `PixelBits[X & 15]`, and ORs the pixel into plane 3.

A sparkle only sets plane 3, so its colour is 8 plus the logo colour under it.
Each frame of step 2 copies the reveal palette (`PaletteFadeSource`) into
colours 0-7 and into colours 8-15 as well. Colour 13 is then overwritten,
written straight to the hardware register, with the next entry of
`SparkleColours`. The copper bands blank only colours 0-7, so:

* a sparkle over the background is colour 8, black, and can't be seen;
* a sparkle over the logo shows that logo pixel's colour, even below the
  bands where the logo itself is still black. Most of the logo is colour 5,
  so most sparkles on it show colour 13, which changes colour all the time.

Before the copper wipe gets there, the logo shows only as moving coloured
specks (first picture above).

From frame 300 of the step, colours 8-15 are set from `LogoShimmer1`, and
from frame 390 from `LogoShimmer2`. That changes the colour of everything in
plane 3: the sparkles, and later their trails. `MoveSparkles` then moves
only the first 25 sparkles. The rest are erased and not drawn again.
`ShuffleSparkles` re-aims those 25, either at speeds from `SparkleAimsA`/`B`
or at new random speeds that keep their direction. From frame 390 the erase
puts the pixel back instead of clearing it, so the 25 sparkles draw trails
across the logo.

Steps 4 and 5 keep moving the sparkles while `FadePalette` fades everything
except colour 13 (magenta) to black. The logo dissolves into sparkles.

## Fades (steps 4-5, 10-16, 19)

`FadePalette` takes a target palette in `a1` and a delay in `d0`. Every `d0`
frames (counted in `FadeDelay`) it moves each of the 16 colours of
`PaletteWork` one step towards the target. Each of red, green and blue moves
up or down by 1 separately. When nothing changes it sets `TitleStepDone`, so
a fade step lasts as long as its largest difference: at most 15 steps.

The targets are the 16-word tables between the step routines: `FadeTo04`,
`FadeTo05`, `FadeTo10`-`FadeTo13`, `FadeTo15`, `FadeTo16`. Step 19 reuses
`FadeTo12`.

## The panel puzzle (steps 22-24)

The "Software Studios" panel arrives as a sliding-tile puzzle that solves
itself.

**Step 23: the tiles are placed scrambled.** The panel is cut into 60 tiles,
10 across and 6 down, each 16x13 pixels. One tile a frame,
`TStep23_TileReveal` copies a tile into the panel area:

* `TileAddress` turns a tile number into an address: column × 2 bytes plus
  row × 13 lines;
* position `TileNext` gets source tile `TileOrder[TileNext]`;
* `TileNext` then steps by `TileStride` (7, 37, 13 or 17, picked at random by
  `TStep22_SetupTiles`), wrapping at 60. Each of these strides visits all 60
  positions, so the stride changes only the order the tiles appear in.

`TileOrder` is not 0, 1, 2…: it puts most tiles in the wrong place, so the
panel appears jumbled (third picture above).

**Step 24: the moves that solve it.** `TStep24_PanelEffects` then runs 14
moves, one after another. Each move is a column, row and width from
`EffectColumn`, `EffectRow` and `EffectWidth`, and one of four routines from
`EffectRoutines`, picked by `EffectKind`:

| Kind | Routine | What it does | Frames |
|---|---|---|---|
| 0 | `EffectShiftRight` | a row of `width + 1` tiles moves right one pixel a frame (`lsr` then `roxr` along the row, in all 4 planes): one tile in all. The left tile becomes blank and the right one drops off | 16 |
| 1 | `EffectSlideDown` | a one-tile-wide column moves down one line a frame (each line takes the one above) | 13 |
| 2 | `EffectShiftLeft` | as kind 0, leftwards, starting one tile left of the column | 16 |
| 3 | `EffectSlideUp` | as kind 1, upwards, starting one tile above the row | 13 |

The 14 moves are exactly the ones that turn `TileOrder`'s layout back into
the real panel. The panel has two blank tiles (43 and 47), and every move
pushes a tile into a gap. I checked this in the emulator: after step 24,
every tile on screen matches the source panel (some tiles look identical, so
a tile-by-tile simulation has to compare pixels, not tile numbers).
`TileOrderGerman` and the `...German` move tables are a second puzzle, with
15 moves, for the German panel. `TitleGerman` is never set, so that version
is never shown.

Both steps test `FrameCounter & 0` to decide whether to skip a frame. That
test is always zero, so they run every frame. It looks like a slower speed
was tried and then turned off.

## Coins, split and help page (steps 23-31)

* **Coins.** `CycleCoinColours` runs through steps 23-27. Every 4 frames it
  rotates colours 9-15 one place (`PaletteWorkHi+2` to `+14`). The three IK+
  coins in the panel are drawn in those colours, so they shimmer.
* **The split (steps 26-27).** The panel is pulled apart plane by plane, in
  two phases of 80 frames (`SplitPhase`, `SplitTimer`):
  * phase 2: `SplitRows` shifts the two halves of every line of plane 1
    outwards by one pixel a frame. Every other frame, `SplitColumns` moves the
    top half of plane 0 up and the bottom half down by one line;
  * phase 1: the same for plane 3 sideways and plane 2 vertically, but
    inwards.

  Because each plane moves a different way, the panel tears into its colour
  separations (pictures 7 and 8 above).
* **Help page (steps 30-31).** `DrawHelpPage` copies the page into the box.
  `TStep31_HelpColours` then steps through `HelpColourTable` every 3 frames.
  Colours 8-15 become the 8 entries ending at `HelpCycleIndex`, so each step
  slides the window one colour along the table. If the new entry's top nibble
  is non-zero, that many holds follow. In each hold the 8 colours rotate one
  place a step, 8 times (`HelpCycleHold`, `HelpCycleRepeat`,
  `HelpColours_Hold`). The help page is drawn only in colours 8-15 and the
  echoes only in 1-7, so the page cycles while the echoes keep their colours.

## Echoes (steps 13-32, foreground)

The rainbow figures round the edges are made from a computer fight that you
never see:

1. **The fight is drawn into the hidden screen.** Every frame `GS8_Attract`
   runs `ComputerOpponent`, `AnimateFighter` and `DrawCurrentFighter` for the
   three fighters, as in a real bout. `ScreenBack` is `$78000`, which is never
   shown. Each frame starts with `ClearEraseList`, which only empties the
   erase list, so nothing is erased and old poses pile up (bottom-left
   picture above). It never matters, because that screen is never shown.
2. **The outlines are recorded.** While `RecordFighterMask` is set, the draw
   routines also OR every fighter pixel into the one-plane outline mask at
   `$66E20`. That is the same mechanism as the bonus rounds' collision masks,
   see `SCENERY.md`. `AttractFrame` clears the 88 mask lines from `$67FA0`
   (line 112) each frame. For the first 64 frames `AttractJoinIn` leaves the
   mask off for some fighters, so they join in one by one.
3. **They are shrunk into a 16-frame history.** `MakeBigEcho` takes 80 lines
   from line 112, skipping every other line, and halves every line with
   `HalveWidth`: 320x80 becomes 160x40. `HalveWidth` keeps every other pixel by
   shifting 32 pixels out one at a time, alternating `lsr.w` and `roxr.l`.
   `MakeSmallEcho` halves the result again, to 80x20. Each one goes into slot
   `EchoFrame & 15` of `EchoBigSlots`/`EchoSmallSlots`. A mirrored copy, made
   with `ReverseWord` (bit-reversing each word) and written backwards along
   the line, goes to the same slot + `$F1E0`, which is in the hidden screen at
   `$78000`.
4. **22 copies are drawn.** `DrawEchoes` copies a slot to each of 22 places
   with `CopyEchoBlock` (`movem.l` of five longwords a line for big echoes,
   `movem.w` of five words for small). Each copy has its own entry in four
   tables:
   * `EchoDelay`: how many frames old the slot is (0 to -15);
   * `EchoSize`: 40 = big, 20 = small;
   * `EchoMirror`: bit 7 = the mirrored copy;
   * `EchoScreenPos`: the screen address. The address also picks the plane:
     `$70000`, `$70028` and `$70050` are the same place in planes 0, 1 and 2.

   The left side gets big echoes at lines 0 and 160 and small ones at lines 60,
   90 and 120. The right side gets the same, mirrored. At each place, copies
   with different delays go into different planes. Where a fighter's position
   in the three frames overlaps, the planes add up to the mixed colours of
   `PaletteTitle`: green, red, yellow, blue, cyan, magenta, white. That gives
   the rainbow trail.

The copy is a plain `move`, not an OR. A copy therefore replaces everything
in its own plane across its whole rectangle, which also wipes the copy from
the frame before. No erasing is needed.

`DrawOneEchoUnused`, straight after `DrawEchoes`, is an earlier version of it
that nothing calls: one big echo, 3 frames old, at `$70002`.

## Odds and ends

* `SetDemoSkill` sets the three echo fighters to difficulty 5, with a target
  mode and reaction skill taken from `FrameCounter`. Each title sequence's
  fight is therefore a little different.
* `SparkleRandom` just calls `RandomWord`. `SparkleRandomOld`, next to it, is
  an older generator, never called, that mixed in bytes of the sound samples.
* Step 0 and step 32 are `TStepNone`, a bare `rts`.
