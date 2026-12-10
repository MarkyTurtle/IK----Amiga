# IK+ (Amiga): the music player and song

The in-game tune was composed by Rob Hubbard for the C64 original. Dave Lowe (Uncle Art)
arranged it for the Amiga and wrote the player. Amiga music players know the format as
**"Dave Lowe"**, prefix `dl.`.

| | |
|---|---|
| Player code | `$D284`–`$D5D3`, called every frame (50 Hz) from `MusicTick` |
| Song data | `$D5D4`–`$187C7` |
| Source | `src/game/music_player.s` and `music_data.s`, annotated through `tools/main_ann.py`. `src/music/ik_music.s` is the same code and data as structured, commented source |
| Python model | `tools/ikmusic.py` lists, renders and exports instruments |
| Playable module | `data/assets/audio/dl.IK+`, built from `ik_music.s` |

## Song facts

- **One song, four voices.** The voices play through their own order lists in parallel.
  All four lists are exactly 22,848 frames long, so the song loops after **7 min 37 s**
  with the voices in step.
- **79 patterns** are referenced by the order lists. Some start inside another pattern and
  share its ending.
- **15 instruments** are used, out of 18 records; 10 distinct samples, plus a shared
  silent loop.
- **Timing grid.** Every note and rest is a multiple of 6 frames (0.12 s). If a 6-frame
  step is a sixteenth note, the tempo is about 125 BPM.
- **Pitch.** 52 different periods are used, from 127 to 678.
- **Commands used:**

| command | count |
|---|---|
| instrument | 936 |
| envelope | 880 |
| next pattern | 1,048 |
| rest | 451 |
| vibrato | 10 |
| slide | 6 |
| vibrato off | 5 |

  The two filter commands are never used.

## How the player runs

`MusicPlayer` calls `MusicChannel` for each voice with:

- `a0` = the voice's channel block;
- `a2` = its Paula registers (`$DFF0A0` + n×`$10`);
- `d1` = the DMACON value that starts it (`$8200` | bit);
- `d5` = the bit that stops it.

**Sharing voice 3 with the sound effects.** Sound effects use channel 3 too. While one is
playing (`SfxBusy`), voice 3 writes to `MusicDummyRegs` instead, and `d1`/`d5` touch no DMA
bits. The music keeps time silently and comes back when the effect ends.

### One voice, one frame (`MusicChannel`)

```
active (+$00) <> 0 ............. voice is off: return
frames left (+$02) = 0 ......... Music_ReadStream: run commands until a note,
                                 start the note (period, duration, envelope restart,
                                 vibrato restart, DMA on)
frames left = 1 ................ MC_NoteLastFrame: sampled instruments stop their DMA
                                 (so the next note restarts the sample), then effects
type (+$04) = 3 ................ Music_NoteLoop: the attack has just started, so
                                 queue the loop part, then effects
otherwise ...................... count down, then effects

effects = pitch slide -> vibrato -> write AUDxPER if either moved it
          -> one envelope step -> AUDxVOL = value * MusicVolume / 16
```

**How the attack-then-loop trick works.** Paula latches `AUDxLC`/`AUDxLEN` when a sample
starts. So the player sets the attack part and starts DMA. On the next frame it writes the
loop part, which Paula picks up automatically when the attack ends.

## The note stream

A pattern is a stream of 16-bit words:

| word | meaning |
|---|---|
| `> $64` | **note**: the word is a Paula period; the next word is the duration in frames |
| `<= $64` | **command**: a byte offset into `MusicCommandTable` (`$D4EE`), followed by its arguments |

| cmd | arguments | what it does |
|---|---|---|
| `$00` | – | stop. The stream doesn't advance, so the voice stays here |
| `$04` | `instrument.l` | select an instrument |
| `$08` | – | next pattern from the order list. A 0 entry wraps to the start |
| `$0C` | `envelope.l` | volume envelope for the following notes |
| `$10` | `dir.w step.w target.w delay.w` | pitch slide. `dir` 1 adds `step` to the period each frame (pitch **down**), anything else subtracts (pitch **up**). It stops at `target`, and starts after `delay` frames |
| `$14` | `delay.w reload.w up.w down.w extra.l` | vibrato: every `reload`+1 frames, step through −down, −down, +up, +up. The first step comes after `delay`. `extra` is stored but never read |
| `$18` | – | slide off |
| `$1C` | – | vibrato off |
| `$20` | `frames.w` | rest: volume 0 for that many frames (`SilentEnvelope`) |
| `$24` / `$28` | – | audio filter on / off, through the power LED bit (unused in this song) |

Notes are named in `ik_music.s` using ProTracker periods, where `C-1` = 856, `C-2` = 428
and `C-3` = 214. A suffix such as `+20c` marks a period that is off equal temperament.

## Order lists

There is one list per voice: `MusicOrder0`–`3`, from `$D6D6`. Each is a list of pattern
pointers ended by 0, and the player loops back to the start of the list.

At start-up every voice's stream points at `MusicStartup` (`$D6D4`), a single "next
pattern" command, and its order list at an empty list (`MusicEmptyOrder`, `$D6CC`). The first frame therefore
wraps each voice to the top of its own list.

## Channel block (`$3E` bytes per voice, `MusicChannel0`–`3` at `$D5D4`)

| offset | size | field |
|---|---|---|
| `+$00` | w | active: 0 = playing |
| `+$02` | w | frames left of the current note |
| `+$04` | w | instrument type: 0 = looped sample; otherwise sampled (1), with 3 meaning "attack just started" |
| `+$06` | w | current period |
| `+$08` | w | slide direction (0 = off) |
| `+$0A` | w | slide step |
| `+$0C` | w | slide target period |
| `+$0E` | w | slide start delay |
| `+$10` | w | vibrato state, 0 = off or 1–4 |
| `+$12` | l | envelope position |
| `+$16` | l | stream position |
| `+$1A` | l | order list position |
| `+$1E` | l | order list start |
| `+$22` | l | envelope for new notes |
| `+$26` | l | attack sample |
| `+$2A` | w | attack length (words) |
| `+$2C` | l | loop sample |
| `+$30` | w | loop length (words) |
| `+$32` | w | vibrato delay counter |
| `+$34` | w | vibrato delay reload |
| `+$36` | w | vibrato up amount |
| `+$38` | w | vibrato down amount |
| `+$3A` | w | vibrato extra (unused) |
| `+$3C` | w | unused. Each note copies `+$3E` into it, and `+$3E` is the next block's first word |

## Instruments (`MusicInstruments`, `$F886`)

Records come in two sizes, back to back:

```
type 0 (8 bytes):   0.w  sample.l  length.w            the whole sample loops
type 1 (14 bytes):  1.w  attack.l  length.w  loop.l  length.w
```

Lengths are in words. **Every sampled instrument in this song loops `SilentLoop`** (32 zero
bytes at `$F9D6`), so in practice they play once and stop. The type-0 instruments are
looping tones; their next note only changes the period.

Three records are unused, as is a short synthetic waveform at `$F964`.

## Envelopes (`$FA06`–`$FAF3`)

Each envelope is a list of volume words (0–64), one per frame, ending in `$FF`. `$FF`
holds the last value. There are 26 lists:

- 23 are a single level held (`n, $FF`). 7 of these are unused.
- 2 are 18-step decays.
- 1 is an unused 34-step envelope.

## Samples

All samples are signed 8-bit:

- `SilentLoop` at `$F9D6`;
- `MusicDummyRegs` (128 bytes of zeros) at `$FAF4`;
- the 10 real instrument samples, `MusicSamples` / `Smp_00`–`Smp_09`, from `$FB74`
  to `$187C7`.

Some instruments point at an odd address. Paula ignores bit 0.

## The `dl.` module

The archives' `dl.IK+` and ours are both AmigaDOS executables. They hold Wanted Team's
header followed by the game's own player and data:

```
moveq #-1,d0 / rts / "UNCLEART"
dc.l Init, Play, End, SubsongWord, SampleInfo, SampleInfoEnd, Init2, InitPlayer,
     FirstSubsongTable, SongName, Author, SpecialInfo, LoadSize, CalcSize,
     SamplesSize, SongSize, SpecialFX
```

- **The header.** `tools/gen_music_header.s` supplies it, with an Init that saves the four
  channel blocks the first time and restores them on every later start. The game never
  restarts the tune.
- **Sample table.** It also supplies `DL_SampleInfo`, the list of samples EaglePlayer
  shows (see below).
- **Building.** `build.sh` assembles `ik_music.s` twice:
  - with `-DORIGINAL -Fbin`, compared against the game bytes;
  - with `-Fhunkexe -kick1hunks` → `build/dl.IK+`.
- **Verified.** In UADE, which runs the real EaglePlayer "Dave Lowe" replayer, the module
  plays and matches `tools/ikmusic.py`.

### `DL_SampleInfo`: the module's sample list

The header's fifth and sixth pointers mark the start and end of this table. EaglePlayer uses
it only for its sample list (ModuleInfo and SampleInfo, where samples can be played or
saved). It plays no part in playback.

Each record is 14 bytes, laid out like the game's type-1 instrument record:

| offset | size | field | read by the replayer? |
|---|---|---|---|
| `+$00` | w | type | no (0 here) |
| `+$02` | l | sample start (0 = empty entry, shown with length 0) | **yes** |
| `+$06` | w | length in words (shown as ×2 bytes) | **yes** |
| `+$08` | l | loop start | no (0 here) |
| `+$0C` | w | loop length | no (0 here) |

- **Counting.** The replayer counts records as
  (`DL_SampleInfoEnd` − `DL_SampleInfo`) / 14.
- **Display.** It shows each record as raw signed 8-bit sound at volume 64.
- **Why a separate table.** IK+'s own instrument table mixes 8-byte and 14-byte records, so
  the replayer can't read it directly.
- **Contents.** `gen_music.py` writes one record for each distinct (sample, length) that a
  used instrument plays, 11 in all. Each record's comment names the instruments that use it.
- **Checking.** `tools/check_dl.py` loads the built module the way `LoadSeg` would,
  applying its relocations. It checks the header against the replayer's test, and checks
  that every record points at bytes identical to an instrument's sample in the game.
  `build.sh` runs it.

## Is there an editor?

No editor or tracker is known for this format. It is a playback format: Dave Lowe wrote the
music with his own tools and converted it into this data for each game's driver. EaglePlayer
and UADE can only play `dl.` files, and Wanted Team had to adapt each rip by hand.

The practical way to edit the music is the source itself:

1. Edit `src/music/ik_music.s`: change periods and durations, swap instruments or
   envelopes, re-order the order lists, or add patterns.
2. Build the module, then listen in UADE, or render with `tools/ikmusic.py` after
   assembling with `-DORIGINAL`:
   ```
   vasmm68k_mot -Fhunkexe -kick1hunks -nosym -no-opt -o dl.IK+ src/music/ik_music.s
   ```
3. To put the change back into the game, the edited block must still fit at `$D284`
   (46,404 bytes), or `main.s` must be changed to include `ik_music.s` in place of the
   region.

Note that `ik_music.s` is generated: re-running `gen_music.py` overwrites it. Keep an edited
copy under a new name.
