# IK+ (Amiga): data formats and how they are used

All addresses are run-time addresses in the game image, which loads at `$600`. Labels refer
to `src/main.s`. `tools/extract_gfx.py`, `tools/extract_audio.py` and `tools/ikmusic.py`
implement everything described here.

## Display

- **Screen.** 320×200 lores with 4 bitplanes (`BPLCON0=$4200`, DIW `$3481`–`$FCC1`).
- **Interleaved bitplanes.** Each line holds plane 0–3 at 40 bytes each, so a line is 160
  bytes and the modulo is 120. A full screen is 32,000 bytes.
- **Double-buffered** at `$78000` and `$70000` (`ScreenFront`, `SetBitplanePointers`).
- **Drawn by the CPU.** The blitter is never used for graphics: blitter DMA is never
  switched on, and the fighters, sprites, text and sea effects are all drawn by the 68000
  with shifts and `and`/`or` masks. See "How the hardware is used" in `DISASSEMBLY.md`.
- **The palette lives in the copper list** (`CopperGame`, `$BF0`):
  - the score-panel palette at raster line `$21`;
  - the scenery palette at line `$43`;
  - per-line changes of colour 2, which make the sunset sky gradient, plus a few others;
  - the fighter palette from about screen line 100: skin `c88`, white gi `ccc`, grey `888`,
    red `c00`, blue `00f` and so on.
- **Copper interrupts.** `INTREQ=$8010` moves in the copper list raise copper interrupts
  at set lines. `CopperInterrupt` uses them to start queued sound effects.
- **Title screen** palettes are 16-word tables between the title-step routines. The final one
  is `PaletteTitle` (`$5116`). The title sequence is a 33-step state machine
  (`TitleStepTable`).

## Pictures (ST layout)

`ArenaPicture` (`$2C5CA`), `TitlePicture` (`$248CA`) and `SpriteSheetPicture` (`$1CA5C`)
are each 320×200×4 = 32,000 bytes, stored the way an **Atari ST** screen is laid out:

```
line = 20 × [ plane0.w plane1.w plane2.w plane3.w ]   (16 pixels per group)
```

`ConvertPictures` converts all three in place to Amiga interleaved layout once, at start-up
(guarded by a flag at `$1BC8`). `CopyArenaToScreens` then copies the arena into both screen
buffers. The sprite sheet holds the bonus-round balls, bombs and shields, the ripple
animation, score pop-ups, the IK+ logo, "SPEED" text and so on. Code refers into it at fixed
offsets.

## Fighters

### Frame table

`FighterFrameTable` (`$48220`) has 96 longs. Each is an offset from `$48220` to a frame;
0 means the slot is unused. 85 frames hold graphics: every move, plus the referee, the
explosion and the "TOP 50 SCORES" sign.

### Frame data

A frame is a list of runs, ended by a run whose count is 0:

```
offset.w   raw: row*160 + column_bytes*4   (column_bytes = 0,2,4,6: 16-pixel columns)
count.w    bits 0-6 = number of lines; bit 7 = flag kept for the erase list
count × { w0.w w1.w w2.w }                 one line of a 16-pixel column, 3 bits/pixel
```

The offsets are rewritten in place at start-up into real interleaved screen offsets
(`ConvertRunOffset`).

### Mirrored copies

`BuildMirroredFighters` builds left-facing copies at `FighterFrameTableMirrored`
(`$57820`, +`$F600`). It bit-reverses each word and mirrors the column offset
(`MirrorRunOffset`).

### Drawing

Fighters are drawn by the **CPU**, not the blitter (`DrawFighterWhite`, `DrawFighterRed`,
`DrawFighterBlue`; the whole frame is in `DRAWING.md`):

- Each 3-word line is shifted with `ror.l` by 0–14. That gives the fighters 2-pixel
  horizontal resolution.
- The mask is `w0|w1|w2`.
- The three fighters share one set of frames. Each routes the bits to different bitplanes,
  which is all that gives them different colours:

| fighter | plane 0 | plane 1 | plane 2 | plane 3 |
|---|---|---|---|---|
| white | 0 | w0 | w1 | w2 |
| red   | w1 | w0 | w1 | w2 |
| blue  | w1 | w0 | 0 | w2 |

### Shadows

`ShadowFrames` (`$483A0`) holds 96 frames × 8 lines × 80 pixels, 1 bitplane, 10 bytes per
line. `DrawShadow` ORs them into plane 0 of lines 192-199, and `SlantShadows` then splays
them outwards. While `RecordFighterMask` is on (bonus rounds, attract mode), the fighter's
mask is also OR-ed into a 1-plane collision mask. How a whole frame is erased and drawn is
in `DRAWING.md`.

## Font

`Font` (`$909E`) has 48 characters, each 8×5 pixels in 1 bitplane, 5 bytes per character.
They cover codes `$30`–`$5F`. `TextColourTable` (`$8E1E`) holds 16 entries of 4 plane-mask
words.

The text uses this character mapping:

| code | `0-9` | `:` | `;` | `<` | `=` | `>` | `?` | `@` | `A-Z` | `[` | `\` | `]` | `^` | `_` |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| shows as | 0-9 | , | ! | . | + | © | ▮ | space | A-Z | = | - | ' | / | Ü |

## Sound effects

- **Samples.** 18 signed 8-bit samples, packed from `SfxSamples` (`$343CA`).
- **Tables.** `SfxStartTable` (`$342CA`) and `SfxEndTable` (`$3434A`) are 32 longs each,
  holding offsets from `$343CA`.
- **Channel.** Effects always play on channel 3, at period `$166` (about 9.9 kHz). Grunts
  use a random period between `$13A` and `$188`, and some game states change the period
  (`SfxStartSample`).
- **Starting an effect.** `PlaySfx` only queues it. The VBlank moves the queue to
  `SfxPending` (`SfxStartQueued`), and the copper interrupts of the next frame do the rest.
  The first stops channel 3 (volume 0, DMA and its interrupt off). A later one starts the
  sample (`SfxStartSample`) once Paula has let go of the old one, and a third starts it again
  if it has not begun yet. So an effect always starts at the same point in the frame.
- **End of sample.** Paula raises the AUD3 interrupt when it takes the sample pointer, once at
  the start of the effect and again when the sample has been read. The second time,
  `AudioInterrupt` stops channel 3 and points it at `NullSample` (1 word), and clears
  `SfxBusy`.
- **Triggers.** `SfxFromAnimation` picks effects from the fighters' animation-frame changes
  through `SfxEventTable`. `PlaySfx` (d1 = sample number) queues one (see above).
- **Music on the shared channel.** While an effect plays (`SfxBusy`), the music player's
  channel-3 writes go to `MusicDummyRegs`.

## Music

The full description is in **`MUSIC.md`**. This section is a summary.


There is one song. Rob Hubbard composed it (for the C64 original), and Dave Lowe
(Uncle Art) arranged it for the Amiga and wrote the player. The title screen credits only
Dave Lowe. `MusicPlayer` (`$D284`) runs from the VBlank. `MusicSlowFlag` makes it skip 1
frame in 6.

**This is Dave Lowe's own music driver.** It is known to Amiga music players as the
**"Dave Lowe" format**: prefix `dl.`, played by Wanted Team's EaglePlayer replayer, which
UADE also uses. The archives already hold a `dl.IK+` (51,996 bytes). A `dl.` module isn't a
raw rip. It is an AmigaDOS executable (hunk file) holding:

- the game's own player and song;
- a header the replayer recognises: `moveq #-1,d0 / rts`, the tag `UNCLEART`, then pointers
  to Init, Play, End, the subsong number and a sample-info table, followed by names and sizes.

`src/music/ik_music.s` (generated by `tools/gen_music.py`) is the player and song as
structured, relocatable source. Order lists point at labelled patterns, patterns are decoded
command by command, and instruments point at sample labels. It builds two ways:

- **`-DORIGINAL -Fbin`** gives the game's bytes at `$D284`–`$187C7` exactly. `build.sh`
  checks this.
- **`-Fhunkexe -kick1hunks`** gives `dl.IK+` (52,268 bytes, 1,279 relocations). It plays in
  UADE through the real Dave Lowe replayer. Checked against `tools/ikmusic.py` over 60 s,
  the loudness envelopes correlate at 0.87 with no time offset, and 222 of 256 note onsets
  coincide.

`build.sh` produces `build/dl.IK+`. CI uploads it, and a copy is in `data/assets/audio/`.

- **Channels.** There are 4 channel blocks of `$3E` bytes each (`MusicChannel0`–`3`). Their
  layout is in the source.
- **Order lists.** Each channel has a list of pattern pointers (`MusicOrder0`–`3`), ended by
  0. At the end the list loops back to its start.
- **Patterns.** There are 79 patterns, at `$E764`–`$F87A`.
- **Stream words.** A word above `$64` is a note: a Paula period followed by a duration in
  frames. Anything else is a command offset into `MusicCommandTable`:

| cmd | args | effect |
|---|---|---|
| `$00` | – | stop (the channel stalls) |
| `$04` | ptr.l | instrument |
| `$08` | – | next pattern from the order list |
| `$0C` | ptr.l | volume envelope (words 0–64, `$FF` = hold) |
| `$10` | dir.w step.w target.w delay.w | pitch slide |
| `$14` | delay.w reload.w up.w down.w x.l | vibrato |
| `$18` / `$1C` | – | slide off / vibrato off |
| `$20` | dur.w | rest |
| `$24` / `$28` | – | audio filter on / off (power LED bit) |

- **Instruments** (`MusicInstruments`, 15). A type 0 instrument is `ptr.l len.w`, looped
  whole. Any other type is `type.w attack ptr.l len.w loop ptr.l len.w`. The attack part plays
  once and then the 32-byte loop part repeats. The DMA is switched off on the last frame of
  each note.
- **Volume.** `envelope × MusicVolume / 16`.
- **Length.** All four channels come to exactly 22,848 frames, so the tune is 7 min 37 s
  before it repeats.
