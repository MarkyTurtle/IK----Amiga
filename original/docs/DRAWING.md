# How a frame of a bout is drawn

This file follows one frame of a fight, from erasing the last frame to
showing the new one. The frame and sprite data formats are in `FORMATS.md`, the
sprite routines and collision masks in `SCENERY.md`, and the title screens in
`TITLE_GFX.md`. As everywhere in this game, the drawing is done by the 68000;
the blitter is never used.

![A frame of the demo bout, captured with tools/capture_drawing.py](images/drawing.png)

## Frame rate

The fight is not drawn every VBlank. `WaitFrame` waits until `FramesElapsed`
(counted in the VBlank) passes `GameSpeedTable[GameSpeed + MusicSlowFlag]`:

| `GameSpeed` + `MusicSlowFlag` | 0 | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|---|
| VBlanks per game frame | 2 | 4 | 5 | 6 | 7 | 8 |

The normal speed is 2: a new picture every 5 VBlanks, 10 frames a second on a
PAL machine. That was measured in `tools/ikemu.py` as well: during the demo
bout `SwapScreens` runs every 5 frames. The bomb round sets speed 1 (4
VBlanks). The F6-F10 keys pick the others.

Only the drawing runs at that rate. The VBlank interrupt still runs every
frame: the clock, the timers, the music and sound, the sea and the gags
(`SCENERY.md`), and the bonus rounds' balls and bombs.

## One frame of `GS1_Fight`

```
FighterControl        input, computer opponents, AnimateFighter for all three
EraseAndDrawFighters
  EraseSprites          erase last frame's drawing on the back screen
    EraseListed           ...every run in the erase list, from the arena picture
    ClearShadowStrip      ...and the shadow strip
  DrawFighters          blue first, then the two others, TopFighter last
    DrawCurrentFighter    one fighter: body, erase list, mask, shadow, extras
SlantShadows          splay the shadows
WaitFrame             wait for the frame's VBlanks
  SwapScreens           at raster line $D2-$FA: swap screens, erase lists, masks;
                        status line, belt colours
CheckHits             (and the sound effects, the pause key)
```

`CodeMessageFrame` replaces the drawing part while a code message is shown.
`BoutOverFrame`, `WaitMessage`, `BallsFrame` and `BombsFrame` are the same
pattern for the other states.

## Two screens and everything that goes with them

Each frame is drawn on the back screen while the front screen is shown.
`SwapScreens` flips `ScreenToggle` (0 or 4) and takes the new set of pointers
from `ScreenSetTable`:

| Entry | Toggle 0 | Toggle 4 |
|---|---|---|
| `ScreenBack` (being drawn) | `$78000` | `$70000` |
| `EraseList` | `EraseListA` | `EraseListB` |
| `ScreenFront` (shown) | `$70000` | `$78000` |
| `HitMaskFighters` (last frame's, for testing) | `$66E20` | `$68E20` |
| `HitMaskSprites` | `$6AE20` | `$6CE20` |
| `HitMaskFightersNext` (being recorded) | `$68E20` | `$66E20` |
| `HitMaskSpritesNext` | `$6CE20` | `$6AE20` |

So each screen has its own erase list: a screen is always erased using the
list that was filled the last time that same screen was drawn, two frames
ago. The VBlank writes `ScreenFront` into the bitplane registers (see
"The display in attract mode" in `TITLE_GFX.md` for why that wins over the
copper list). The swap waits for raster lines `$D2`-`$FA` (`WaitRaster`),
below the fight area, so the change can't tear the picture.

The four mask buffers are 8,000 bytes each (one plane, 40 bytes a line). In
attract mode the same memory, from `$68E20`, holds the echo history.

## Erasing: the erase list

Nothing is erased with a rectangle. Every run a fighter draws is noted, and
only those runs are put back:

* **Recording.** While drawing, the fighter routines write one entry for each
  run of the frame to `EraseListWrite`: the screen address (long) and the
  line count (word), 6 bytes. A run is one 16-pixel column of the frame,
  shifted into two words, so 32 pixels wide on screen. The judge (drawn with
  the fighter routines) and sprites drawn with `DrawSpriteList` add entries
  the same way; a sprite's entry gets one line more than the sprite
  (`addq.w #1` on its count). A list holds
  up to 60 entries (`$168` bytes).
* **Erasing.** `EraseListed` walks the list. For each entry it copies the same
  32 pixels × lines in all four planes back from the arena picture: the source
  is `ArenaPicture` + (address & `$7FFE`), because a screen and the picture
  have the same layout. When mask recording is on, it also clears those lines
  in the collision masks being recorded. Then `ClearEraseList` zeroes the list.

The magenta boxes in the picture above are the 13 runs of one frame: three
fighters, each a few columns wide. Everything else on the screen is not
touched.

`RestoreFightArea` is the bigger hammer. It copies the whole bottom of the
arena, 83 lines from line 117, back on both screens. It is used when a state
changes (bonus rounds, hall of fame, pause).

## Drawing a fighter

`DrawCurrentFighter` calls one of `DrawFighterWhite`, `DrawFighterRed` and
`DrawFighterBlue` through `DrawFighterTable`. The three are the same code
except for which planes the frame's three bit-planes go to (the table is in
`FORMATS.md`), which is the only thing that colours the fighters.

For the fighter's frame (from `FighterFrameTable`, or the mirrored copy when
he faces left):

1. The screen position is `ScreenBack + $3BFC + (FighterX & $F8) / 4`, with
   `FighterX & 7`, doubled, as the shift. `FighterX` counts 2-pixel steps, so a
   fighter moves 2 pixels at a time.
2. For each run: the run's offset is added. The address and count go into the
   erase list, and the matching address in `HitMaskFightersNext` is worked out
   (40 bytes a line instead of 160).
3. For each line of the run, the three words are loaded into longwords and
   shifted with `ror.l`, so they cover 32 pixels. The mask is `w0|w1|w2`.
   * If `RecordFighterMask` is on, the mask is ORed into the collision mask.
   * Each screen plane becomes (screen AND NOT mask) OR the fighter's bits for
     that plane. Plane 0 is only cleared for white; red and blue write `w1`
     there.
4. `DrawShadow` adds the shadow (below).

Afterwards, for frames `$24`-`$2F` (the hit reactions), `DrawCurrentFighter`
also draws the score pop-up, the dazed stars and the impact flash
(`DrawScorePopup`, `DrawDazedStars`, `DrawImpactFlash`).

**Order.** `DrawFighters` draws blue first, then the one of white and red that
is not `TopFighter`, then `TopFighter`. A step with flag `$01` makes its fighter (white or red)
`TopFighter`. That flag is on steps of the attacks and the block, so the
fighter who is attacking or blocking is drawn over the other. Blue is always
underneath.

**Pause mode.** `DrawPauseFighters` draws every fighter twice, the second copy
moved along (blue by `$68`, red by `$44`, white by `$1E`), which gives the row
of six figures.

## Shadows

The shadows sit in plane 0 of the bottom 8 lines of the screen, 192-199, and
are handled apart from everything else:

* **Drawing.** `DrawShadow` takes the fighter's 8-line, 80-pixel shadow frame
  from `ShadowFrames` (or the mirrored set built at start-up), shifts it like
  the body, and ORs it into the strip under him. It is not in the erase list.
* **Erasing.** `EraseSprites` clears plane 0 of the whole strip
  (`ClearShadowStrip`, 8 × 40 bytes). The arena picture has the strip cleared
  at start-up (`ClearShadowStripPicture`), so the floor there never had
  anything in plane 0.
* **Splaying.** `SlantShadows` then shifts the shadows outwards from the
  middle of the screen. The left half of each line (words 0-8) is shifted left
  and the right half right, one pixel per pass. Each line from 193 down gets
  more passes, and each pass covers a shorter stretch, ending nearer the edge.
  So a pixel moves further the lower it is and the further it is from the
  centre: line 193 moves the left 112 pixels by one, line 199 moves the
  leftmost word by 9. The result is the perspective of a light above the
  middle of the arena (bottom two strips of the picture above). The `SLAN`
  code turns it off and on (`KEYS.md`).

## Text

Three routines draw characters, all by plotting bytes with a colour per plane
from `TextColourTable`:

* `DrawChar` draws the judge's speech-bubble text: 5-line characters from
  `Font`, one byte wide, optionally double height, through `PlotBubbleByte`:
  the byte's set pixels take the text colour, the others are left alone. `DrawBubble` draws the
  bubble itself with the same routine.
* `DrawCharAt` draws the code messages and the hall of fame. It gives each
  letter an outline: the pixels either side of the letter,
  `((c>>1) | (c<<1) | c) XOR c`, are ORed into all four planes, so the
  outline is colour 15. `TextPlaneMask`
  can blank the text.
* `DrawPanelChar` draws the status line with `PanelFont` (8 lines). It writes
  to both screens at once, so the panel only has to be drawn when something
  changes and survives the screen swaps.

The message band and the bubble are removed with `ClearMessage`, which copies
the band back from the arena on both screens.

## Odds and ends

* `ShowFighterMask` and `ShowSpriteMask` are unused debug routines: they copy
  80 lines of a collision mask onto the screen, in all four planes
  (`CopyMaskToScreen`).
* `EraseListed` stops after 59 entries (`$3C` checked before each), one fewer
  than the list's room.
