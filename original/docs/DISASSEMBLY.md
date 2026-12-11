# IK+ (Amiga): guide to the disassembly

This guide covers what has been disassembled, how the source is produced and verified, how
the game is laid out in memory, and what is understood so far.

The companion documents are:

- `LOADER.md`: the boot block, stage-2 loader and Rob Northen trackloader;
- `FORMATS.md`: the display, pictures, fighters, font and sound effects;
- `MUSIC.md`: the music player and song;
- `FIGHT.md`: moves, joystick, computer opponents, hits and points;
- `BONUS.md`: the bonus rounds;
- `HALLOFFAME.md`: game over, the table, name entry and belts;
- `KEYS.md`: keyboard commands and typed codes;
- `SCENERY.md`: the second code block - sea, sun, background gags, sprite routines;
- `ATTRACT.md`: the title sequence, the demo, and the screenshot emulator;
- `TITLE_GFX.md`: how the title and attract graphics are drawn;
- `DRAWING.md`: how a frame of a bout is drawn - frame rate, double buffering,
  the erase list, fighters, shadows and text.

## Status at a glance

| | |
|---|---|
| Disk | decoded from the IPF; every sector's checksum is valid; it rebuilds byte-identical from source and data |
| Boot block, loader | hand-commented source, byte-identical (`src/bootblock.s`, `src/loader.s`) |
| Game image | `src/main.s` plus 38 section files in `src/game/`, generated and byte-identical: 362,496 bytes, 10,019 instructions, 2,062 labels |
| Named so far | every label (1,807 named by hand, the rest loop/exit names), 580 comment blocks, 169 commented lines, 214 data tables laid out by type; every routine that is called, and every entry of a code table, has a name and a comment box; "called from" lines on 228 routines |
| Fully understood | start-up, interrupts and pause, display and copper, input, picture conversion, fighter drawing and mirroring, shadows, font and message printing, sound effects, music player and song, the game-state flow, the round clock and bonus-round selection, moves and animation, joystick mapping, computer opponents, hit detection and scoring, the bonus rounds, hall of fame and belts, keyboard commands and codes, the second code block, the title sequence and pause mode, the status line, the judge and his speech bubble, screen swapping and erasing, shadow slant |
| Pointers | every address stored in a data table is a label (1,534), checked by assembling at a second address |
| Data labels | none left as `D_xxxxx`: every variable and table has a name, or is written as an offset into a named array or picture |
| Not yet | nothing left unnamed: no `L_xxxxx` or `D_xxxxx` labels remain. The enhanced game and its plan are in `../../enhanced` (`TODO.md`) |
| Assets | all pictures, fighter frames (×3 colours), every move as a frame strip, shadows, font, sound effects, instruments and the song (WAV/PNG, plus a playable `dl.IK+`) |

## Repository layout

The repository has two trees: `original/` (this disassembly; the paths below are inside it)
and `enhanced/` (the enhanced game, a hand-edited copy of `original/src`).

```
disk/IK.ipf                 original disk image
data/IK.adf                 decoded disk
data/bootblock.bin, loader.bin, main_0600.bin    raw pieces of the disk
data/dos/                   the decoy AmigaDOS files (ik.s, ik.bin, Trashcan.info)
data/disk/residue.*         disk sectors no source can generate (see README)
data/assets/gfx, audio      extracted assets
src/bootblock.s             boot block              (hand-maintained)
src/loader.s                stage 2 + RN_DiskIO     (hand-maintained)
src/main.s                  the game: header + one include per section  (GENERATED)
src/game/*.s                the 38 sections of the game                 (GENERATED)
src/hardware.i              custom chip and CIA register names          (GENERATED)
data/bin/*.bin              pictures, samples and fighter frames, pulled in with incbin
src/music/ik_music.s        music player + song     (GENERATED - do not edit)
tools/                      everything that decodes, generates, extracts and builds
docs/                       this guide and the format documents
build.sh                    assemble everything and check it against the original
```

## Building and checking

`./build.sh` needs `vasmm68k_mot` and `python3`. It:

1. assembles the boot block, the loader, `main.s` and `ik_music.s`;
2. compares each with the original bytes;
3. builds the disk image from them (see the README for how), and checks it matches the
   ADF and a fresh decode of the IPF;
4. builds `dl.IK+`;
5. assembles `main.s` a second time at `$500` and checks, with `tools/check_reloc.py`,
   that every pointer in the data tables moved with it (see below).

`tools/check_reloc_run.py build/main.bin build/main_at_500.bin [frames]` (needs
`machine68k`) runs both builds in the emulator through `tools/scenario.py` (a one-player
game with both bonus rounds, pause mode and some codes), and checks they
run the same code and draw the same screens frame by frame. `check_reloc.py` only sees the
tables it is told about. This run finds a number in the code that is really an address,
or a table entry written as a label that is really a number. Either kind breaks the game
once code in front of it grows or shrinks. It found:
- `#$48220` (`FighterFrameTable`, three times), `#$2C5CA` (`ArenaPicture`, seven),
  `#$343CA` (`SfxSamples`) and two sprite-sheet addresses, now written as labels
  (`OPERANDS`);
- `TextRowTable`'s `$4E20`, a screen offset that happens to equal `TStep03_Sparkles`'s
  address, now a number again (`DATA_NUMBERS`);
- with `MaskRam` moving with the image (as the enhanced game's does), the distances from
  the echo slots to their mirrored copies on the hidden screen (`#$F1E0`, `#$F1EA`,
  `#$F1F4`), now `$78000-(MaskRam+$2000)`.

When the screens differ, it prints the first and last differing screen bytes.

`RandomWord` reads up to 32 KB either side of `Random`, vectors included, so its numbers
depend on where everything is. The run gives both builds the same numbers instead.

The GitHub Action does all of this on every push and uploads the ADF and the module.
**Every change to the source must leave these checks passing.**

`tools/extract_all.sh` redoes everything from the IPF: decode, split, file-system
extraction, code trace, source generation, asset extraction, and residue. Then it runs
`build.sh`.

## How `main.s` is made

```
data/main_0600.bin ──> tools/trace_main.py ──> build/trace.json  (which bytes are code)
                                │
tools/main_ann.py ──────────────┼──> tools/gen_main.py ──> src/main.s + src/game/*.s + data/bin/*
(names, block and line comments)│
```

1. **`trace_main.py`** follows the code by recursive descent from:
   - the entry point (`$600`) and the soft-restart handler;
   - the interrupt handlers the game installs (VBlank, copper, audio, catch-all);
   - jump tables it finds as `lea table,An … movea.l (An,Dn),Am … jsr/jmp (Am)`;
   - a short list of routines reached only through registers or data, and dead routines
     found by scanning the gaps. These are listed at the top of the file.

   Everything not reached is treated as data. About 40 KB is code, in two blocks:
   `$600`–`$D5D3` and `$1894C`–`$1C18D`.
2. **`gen_main.py`** writes labelled source vasm can assemble:
   - branch targets become `L_xxxxx`, except that inside a named routine a loop head
     (reached by a backward branch that its code flows into) is `Routine_Loop`, and a
     target that only returns is `Routine_Exit` (`AUTO_BRANCH_NAMES`); every other branch target is named by hand in `main_ann.py`;
   - referenced data becomes `D_xxxxx` until it is named (every one is named now);
   - an address inside an array, inside an `incbin` picture or inside an instruction is
     written as `Name+offset` (`HumanControlled+1`, `SpriteSheetPicture+$5b58`), with no
     label of its own;
   - absolute addresses inside the image become labels, written as `(label).w` or
     `(label).l` so the original instruction sizes are kept;
   - a few encodings are forced to match the original: explicit branch sizes, bit
     operations sized by their operand, and `moveq` with signed values;
   - known jump and pointer tables are written as `dc.l label`. That covers the jump
     tables the tracer finds, the data tables listed in `PTRTABLES` (message tables,
     title steps, sprite-address tables for the gags, bomb states and others), and every
     pointer in the music data (order lists, channel set-up, instruments and pattern
     commands), which `tools/ikmusic.py` finds by walking the song. 1,534 pointers in
     all, so the data can be edited and moved without breaking them. The game itself
     can only move down, not up: it reaches its first 32 KB with absolute short (`.w`)
     addresses, which can't go past `$7FFF`.
3. **`main_ann.py`** holds the human knowledge:
   - `NAMES`: address → label;
   - `BLOCK`: a comment box placed before an address;
   - `LINE`: a comment at the end of the instruction at an address;
   - `HEADER`: the memory map at the top of `main.s`;
   - `SECTIONS`: where the source is split into files;
   - `BINARIES`: which large blobs become `incbin` files;
   - `PTRTABLES`, `MUSIC_POINTERS`: data that holds addresses (see above);
   - `REFEXPR`: address → expression, for array elements the code uses directly and for
     bases that lie inside code (`SceneryMask-4`);
   - `IMM_NUMBERS`: instructions whose operand only looks like an address, such as screen
     offsets (`lea ($3d52).w,a2` then `adda.l (ScreenFront).w,a2`), so it stays a number;
   - `COPPER`: the copper lists, written as `dc.w` instructions (see below);
   - `HWBASE`: code ranges where an address register holds a hardware base, so its
     displacements get register names (`INTENA(a5)` in `DiskCheck`, `AC_PER(a2)` in the
     music player).

   Addresses in `BLOCK` and `LINE` must be the start of an instruction or data item;
   anything else is dropped.

The generator also does some work of its own to keep the source readable:
- **Caller headers.** Every called routine gets a `; Called from ...` line under its
  comment box. A routine without a box would get a one-line header instead, such as
  `; --- CodeMessageFrame: called from GS1_Fight, WaitMessage`; none are left.
- **Zero runs.** Runs of 32 or more zero bytes become `dcb.b n,0`.
- **Hardware registers.** Every custom chip and CIA address is written with the names in
  `src/hardware.i` (generated from `tools/hwregs.py`, the usual upper-case names of the
  NDK's `hardware/custom.i`): `move.w #$7fff,(CUSTOM+INTENA).l`,
  `move.b (CIAA+CIASDR).l,d0`. Registers are offsets from `CUSTOM` (`$DFF000`), `CIAA`
  (`$BFE001`) or `CIAB` (`$BFD000`); `AC_PTR`..`AC_DAT` are the offsets inside one audio
  channel. `src/music/ik_music.s` carries its own copy of the few it uses.
- **Copper lists.** `CopperGame`, `CopperTitle` and `CopperLogoBands` are decoded into
  copper instructions, one per line: a MOVE is `dc.w COLOR01,$0ccc`, a WAIT keeps its two
  words with a comment (`dc.w $4301,$ff00 ; wait for line $43 (67)`), and the list ends
  with `dc.w $ffff,$fffe`. Labels that point at a value inside the list (`CopRipple`, the
  belt colours, the band WAITs) split that instruction over two lines.
- **Text and key codes.** Text the game prints is written as strings, in the game's own
  codes: `@` is a space, `<` a full stop and `:` a comma (the mapping is in the `Font`
  comment and `KEYS.md`), and `$9C` / `$9B` end a line / a message. Typed words and keys are
  ST/PC keyboard scan codes, not ASCII, so they stay as numbers, with the word or key in a
  comment (`cmpi.l #$a19392ac,(LastKeys4).w ; typed "FREZ"`, `CodeWords`).
- **Labels inside blobs.** A label that falls inside an `incbin` blob is defined with `equ`
  relative to the blob's own label.

### The source files

`main.s` holds the memory map, `org $600` and one `include` per section. vasm is run from
the repo root, so `include`/`incbin` paths are relative to it.

| file | from | contents |
|---|---|---|
| `vars.s` | `$00600` | entry jump and game variables |
| `mainloop.s` | `$00AC0` | start, soft restart, exception vectors, main loop |
| `display.s` | `$00BF0` | copper lists, display set-up, VBlank, title VBlank |
| `sound.s` | `$01228` | copper and audio interrupts, sound effects, music tick |
| `init.s` | `$016F2` | default high scores, Init, interrupt installation |
| `input.s` | `$01A48` | keyboard and joysticks |
| `gfxsetup.s` | `$01BCA` | ST picture conversion, mirrored fighter frames |
| `fight.s` | `$01E4A` | state 1: the fight; code messages and the BUM COPY trap |
| `attract.s` | `$024AC` | state 8: attract mode, the hidden fight and its echoes |
| `title.s` | `$02A1A` | title sequence: palettes, step table, copper bands, sparkles |
| `workbuffers.s` | `$0312C` | work buffers used by the title effects (`dcb`) |
| `title_steps.s` | `$04E20` | title steps 3-31: fades, credits, the tile puzzle, the split, the help page |
| `rounds.s` | `$05B30` | pause mode (6), bout over (3), rounds, bonus selection, placing the fighters |
| `frame.s` | `$0648C` | drawing a frame: draw order, frame pacing, screen swap |
| `keys.s` | `$06674` | keyboard commands and code words |
| `status.s` | `$06AD8` | the status line: round, clock, speed, player icons |
| `control.s` | `$06D24` | player input and computer opponents |
| `combat.s` | `$07666` | hit detection; also fighter control, starting a game, random numbers |
| `score.s` | `$07C32` | status-line text, points and score |
| `judge.s` | `$07E32` | the judge, his speech bubble and dust |
| `text.s` | `$08324` | messages, `ShowMessage`, `DrawChar`, colours, font |
| `fighters.s` | `$09366` | fighter drawing and animation |
| `halloffame.s` | `$0A110` | state 4: hall of fame |
| `erase.s` | `$0ADAE` | erasing last frame's sprites, shadows and their slant |
| `bonus_balls.s` | `$0B706` | state 5: bonus round, balls |
| `bonus_bombs.s` | `$0C5AC` | state 7: bonus round, bombs |
| `music_player.s` | `$0D284` | music player |
| `music_data.s` | `$0D5D4` | music data (structured version: `src/music/ik_music.s`) |
| `scenery.s` | `$187C8` | second code block: its variables; the sea (waves, sun reflection, shore, glints) |
| `gags.s` | `$191F4` | background gags, and `SceneryMask` |
| `german.s` | `$1B340` | German text |
| `sprites.s` | `$1BAFE` | sprite and collision routines for the gags and bonus rounds |
| `gfx_data.s` | `$1C18E` | `FixFrameTable` (unused), erase lists, sprite sheet (`incbin`) |
| `protection.s` | `$2475C` | the disk check, never called (see "Oddities") |
| `pictures.s` | `$248CA` | title and arena pictures (`incbin`) |
| `sfx_data.s` | `$342CA` | sound-effect tables; samples (`incbin`) |
| `fighter_data.s` | `$48220` | fighter frame table; shadows and frames (`incbin`) |
| `leftover.s` | `$57810` | leftover memory from the development machine (`incbin`) |

The files have to follow the game's own memory order, or it would not rebuild
byte-identical, so each one is a stretch of the image that does one job. Where the
programmers put something away from the rest of its system, it stays there: `DefaultHof` is
at the start of `init.s`, the German text sits in the second code block, and `combat.s`
also holds `FighterControl`, `StartGame` and the random-number routines. The caller headers
show who uses what.

**To annotate, add to `main_ann.py`, then regenerate and run `build.sh`:**

```
python3 tools/trace_main.py data/main_0600.bin build/trace.json
python3 tools/gen_main.py   data/main_0600.bin build/trace.json tools/main_ann.py src/main.s
python3 tools/gen_music.py  data/main_0600.bin src/main.s src/music/ik_music.s
./build.sh
```

`gen_music.py` copies the player code, with its names and comments, from `main.s` and the files it includes, so
annotations to the music player show up in both files.

### Conventions

- `L_xxxxx` is a code label, `D_xxxxx` a data label, and `xxxxx` is the address. A label
  inside an instruction would be written as `L_xxxxx+n`. The generator supports this for
  self-modifying code, but the game has none (see "Oddities"), and every label now has a
  name.
- Every line ends with `; $xxxxx`, its address in the running game.
- Named routines use CamelCase (`DrawFighterWhite`). Local steps inside a routine use a short
  prefix: `MC_` is `MusicChannel`, `MCmd_` a music command, `MP_` `MusicPlayer`.
- **A short absolute address of `$8000` or more is sign-extended by the 68000.** One
  instruction, `lea $fffffe4a.w` at `$0117C`, points into the Kickstart ROM area, not at
  `$FE4A`. The generator writes such operands in full.

## From disk to game

1. **The boot block** loads the stage-2 loader. Stage 2 takes over the machine, moves itself
   to `$7C066`, and loads 708 sectors to `$600` with the Rob Northen trackloader (see
   `LOADER.md`).
2. **`$600`** jumps to `Start` (`$AC0`), which goes to `Init` (`$17A0`). `Init` runs once,
   unless the warm-start magic word at `$64C` says it already has:
   - supervisor mode, black palette, hardware set-up;
   - CPU exception vectors 2–15 → `SoftRestart` (`InstallExceptionVectors`);
   - audio filter off;
   - mirrored fighter frames built (`BuildMirroredFighters`);
   - the second code block initialised;
   - the three pictures converted from Atari ST layout (`ConvertPictures`);
   - interrupts installed (`InstallInterrupts`);
   - the arena copied to both screen buffers;
   - the default hall of fame set up.
3. **`MainLoop`** (`$B38`) then runs forever, dispatching on `GameState` (`$678`).

The game never touches the disk again.

## Interrupts and the frame

| vector | handler | does |
|---|---|---|
| level 3 (`$6C`) | `Level3Interrupt` | COPER → `CopperInterrupt`; VERTB → `VBlank` |
| level 4 (`$70`) | `AudioInterrupt` | end of a sound-effect sample on channel 3 |
| others | `AckInterrupt` | acknowledge and return |
| CPU exceptions | `SoftRestart` | restart the game |

**`VBlank`** is the game's heartbeat at 50 Hz. Each frame it:

- sets the bitplane pointers and refreshes the copper list's values;
- runs the sound-effect queue and `MusicTick` (which calls `MusicPlayer`);
- reads the keyboard and joysticks;
- updates the timers;
- ticks the second code block;
- drives the fighters and effects.

**Pause.** When `PauseFlag` is set, `VBlank` swaps the interrupted foreground PC on the stack
(`$3E(a7)`) for `PauseSpin`, a tight loop, and keeps the real PC in `PausedPC`. Unpausing
puts it back. The foreground freezes mid-instruction-stream with no cooperation needed.

## How the hardware is used: no blitter

The game never uses the blitter. Every graphic is drawn by the 68000.

- **No blitter registers.** No game source file touches a blitter register
  (`$DFF040`-`$DFF074`), either directly or through a base address in a register.
- **Blitter DMA is never on.** At start-up `Init` turns on only master DMA, bitplanes and
  the copper (`DMACON` = `$8380`). The blitter-enable bit (`$0040`) is never set; later
  `DMACON` writes only switch audio channels on and off.
- **The only blitter use on the disk** is in the Rob Northen trackloader, which decodes MFM
  sector data with it while loading (see `LOADER.md`). It never draws anything.

Every drawing routine uses the CPU instead:

| What | Routines | How |
|---|---|---|
| fighters | `DrawFighterWhite` / `Red` / `Blue` | each line of a frame shifted with `ror.l` and merged with `and`/`or`, plane by plane; each fighter routes the 3 data bits to its own bitplanes |
| sprite-sheet items (balls, bombs, score tags, stars, gags) | `DrawSprite`, `DrawSpriteW`, `EraseSprite`... | the same shift-and-mask, with an outline mask made by OR-ing the 4 planes |
| text | `DrawChar`, `DrawCharAt` | the 8-pixel font plotted a byte at a time |
| sea and sun | `DrawSunReflection`, `DrawWaterLights`, `DrawGlints` | bytes written straight into both screens |
| pictures and mirrored fighters | `ConvertPictures`, `BuildMirroredFighters` | built by the CPU at start-up |
| collisions (bonus rounds) | `DrawSpriteHit`, `EraseSpriteHit` | CPU `and`/`or` over the outline masks |

Three other chips do work for the game:

- the **copper** for the palettes, the sky gradient and per-line colour changes, and the
  copper interrupts that time sound effects;
- **Paula** for sound;
- the **CIAs** for the keyboard and timing.

The likely reason is the Atari ST heritage (see "Oddities worth knowing"). The ST has no
blitter as standard, so the drawing code was written for a CPU-only machine and kept for
the Amiga version. The fighter frames are stored as short runs of 16-pixel columns, a
format that suits the CPU.

## Running on an A1200 (68EC020, AGA, Kickstart 3)

Nothing in the code needs a 68000, but one thing depends on CPU speed. What was checked:

- **Supervisor mode throughout.** The boot block enters supervisor mode with `SuperState`,
  the loader and `Init` take `trap #0`, and the game never returns to user mode, so the
  instructions that are privileged on the 68010 and later (`move sr`, `rte`) are legal.
- **Vectors at address 0.** The game writes its vectors at `$08`-`$80`. That assumes the
  vector base register is 0, which it is after a boot-block start on a stock A1200 (only
  extra software or an accelerator's tools would move it).
- **No self-modifying code**, and no code is copied after the loader's own move (see
  "Oddities"). The 68EC020's 256-byte instruction cache can't hold stale code.
- **Exception frames.** The VBlank's pause trick edits the stacked PC at `$3E(a7)`, which
  is the same place in the 68020's 4-word frame. The one hand-made frame, in
  `VBlank_RestartGo` (F1 / F2 start a game), pushes a 68000-style 6-byte frame and does
  `rte`. A 68020 also reads a format word, from `$500`, which the game never writes. In
  the emulator, with a 68EC020 and `$500` holding `$0000`, `$1000`, `$2000` or `$A000`,
  F1 still starts the game: a bad format word causes a format error, whose vector
  (`$38`) is `SoftRestart`, the same place the `rte` was going. Only `$1xxx` there would
  send the `rte` somewhere else, and even that worked in the test.
- **The `$FFFFFE4A.w` trick** in the copy check (`$FFFFFE4A + $7D0 = $61A`) wraps the
  same in 32 bits.
- **AGA.** The game doesn't touch `FMODE`, `BPLCON3` or `BPLCON4`. After a boot-block
  start Kickstart 3 leaves them at their defaults (`FMODE` 0), so the display, built from
  OCS registers only, comes out as on an A500.
- **Alignment.** Every word and longword access to an absolute address is to an even
  address, and so is every word or longword data table. `tools/check_align.py` runs the game
  for 20,000 frames of `tools/scenario.py`. That covers the title, the demo, a one-player
  game with both bonus rounds, pause mode, the hall of fame, a code word, a gag and FREZ.
  It checks 41 million accesses through address registers, and none is odd. On a 68000 an
  odd access would cause an address error (and, here, a `SoftRestart`), so this is what a
  game that works on an A500 would show. CI runs it.
- **Frame timing** comes from the VBlank (`WaitFrame` counts VBlanks) and the copper and
  audio interrupts, so a faster CPU doesn't speed the game up.
- **Disk.** The boot block reads the loader with `trackdisk.device`; the loader times the
  drive with CIA-B timer A, not CPU loops.
- **Keyboard handshake: the one real risk.** After reading a key, `ReadKeyboard` holds
  KDAT low (CIA-A serial port to output) for `ReadJoysticks` plus twelve `mulu.w`
  instructions. That is about 110 µs on a 7 MHz 68000, but only about 30-40 µs on a
  14 MHz 68EC020. The keyboard expects at least 85 µs, so on an A1200 key presses may be
  lost, or the keyboard may reset itself. Joystick play doesn't depend on it; the F-keys,
  space (pause), HELP and the typed code words do.
- **A second CPU delay.** `AudioInterrupt` waits with 13 reads of chip RAM before it
  touches channel 3. Chip RAM reads are paced by the bus more than by the CPU, so this
  should still be long enough on an A1200, but it is the other place where the game times
  something with instructions.

`tools/ikemu.py` can run the game on a 68EC020 (`Amiga(image, cpu='68EC020')`). That
showed the title, the demo, a keyboard start and a bout running normally. The emulator
doesn't model the keyboard's timing or AGA, so the handshake and the display are for a
real machine to confirm.

## Memory map (game running)

| range | contents |
|---|---|
| `$00600`–`$00ABF` | entry jump, game variables |
| `$0312C`–`$04E1F` | `WorkBuffers`: run-time buffers, zeros on disk |
| `$00AC0`–`$0D283` | main code: start-up, display, interrupts, input, title sequence, game logic, fighter drawing, text, sound effects |
| `$0D284`–`$0D5D3` | music player |
| `$0D5D4`–`$187C7` | music data and instrument samples |
| `$18848`–`$1C18D` | second code block: entry jumps at `$1894C`/`$18952`, its variables at `$18848`. Its data includes the German text (`$1B340`–`$1BA90`) |
| `$1CA5C`–`$2475B` | sprite sheet picture (ST layout) |
| `$248CA`–`$2C5C9` | title / credits picture |
| `$2C5CA`–`$342C9` | arena picture |
| `$342CA`–`$481F7` | sound-effect tables and 18 samples |
| `$48220`–`$4A19F` | fighter frame table and shadow frames |
| `$4A1A0`–`$5780F` | fighter frames |
| `$57810`–`$58DFF` | leftover bytes from the development machine (the end of the image) |
| `$57820`–`$66DFF` | mirrored fighter frames, built at start-up over the leftover bytes and on (`FighterFrameTable+$F600`) |
| `$66E20`–`$6EE1F` | `MaskRam`: four one-plane 8,000-byte masks, `$2000` apart. In a bout they are the hit masks (`DRAWING.md`); in attract mode, the outline mask and the echo history (`TITLE_GFX.md`). The source writes every address in it as `MaskRam+offset` (`RAMEXPR` in `main_ann.py`). The mirrored echoes are kept on the hidden screen at the same distance from it, `$78000-(MaskRam+$2000)` |
| `$70000`, `$78000` | the two screen buffers (outside the image) |

A run of `tools/scenario.py` (20,000 frames) leaves only these untouched between the end
of the image and `$80000`: `$6ED7A`–`$6FFFF` (4,742 bytes), the gaps after the screens
(`$77D00`–`$77FFF`, `$7FD00`–`$7FFE3`; the stack is above). So the original fills 512K of
chip RAM: there was 32 bytes between the mirrored frames and `MaskRam`.

## Code map: what is named

**Start-up and control**

| routine | address |
|---|---|
| `GameEntry` | `$00600` |
| `Start` | `$00AC0` |
| `SoftRestart` | `$00AD4` |
| `InstallExceptionVectors` | `$00B16` |
| `MainLoop` | `$00B38` |
| `Init` | `$017A0` |
| `InstallInterrupts` | `$01936` |
| `Level3Interrupt` | `$01984` |
| `AckInterrupt` | `$019B8` |

**Display**

| routine | address |
|---|---|
| `CopperGame` | `$00BF0` |
| `CopperTitle` | `$00E74` |
| `UpdateCopperList` | `$00EC4` |
| `SetBitplanePointers` | `$00EF4` |
| `InitDisplay` | `$00F24` |
| `PauseSpin` | `$00F8A` |
| `VBlank` | `$00F8E` |
| `VBlankTitle` | `$0120C` |
| `ConvertPictures` / `ConvertPictureST` | `$01BCA` / `$01BF8` |
| `CopyArenaToScreens` | `$01CD6` |
| `Palette` | `$02A1A` |
| `TitleSequenceTick` / `TitleStepTable` | `$02A98` / `$02B02` |

**Input**

| routine | address |
|---|---|
| `ReadKeyboard` / `KeyMap` | `$01A48` / `$01ADE` |
| `ReadJoysticks` | `$01B5E` |

**Fighters**

| routine | address |
|---|---|
| `BuildMirroredFighters` | `$01CF6` |
| `DrawFighterTable` | `$09366` |
| `DrawFighterWhite` / `Red` / `Blue` | `$093C8` / `$094C8` / `$095CE` |
| `DrawShadow` | `$0AF7E` |
| `Random` | `$0785C` |

**Text**

| routine | address |
|---|---|
| `TextColourTable` | `$08E1E` |
| `Font` | `$0909E` |

**Sound effects**

| routine | address |
|---|---|
| `CopperInterrupt` | `$01228` |
| `AudioInterrupt` | `$012CC` |
| `SfxReset` | `$013CC` |
| `SfxFromAnimation` / `SfxEventTable` | `$013F6` / `$0145C` |
| `PlaySfx` | `$0159A` |
| `SfxStartSample` | `$0162C` |

**Music:** `MusicTick` (`$0133C`), `MusicPlayer` (`$0D284`) and its helpers. See `MUSIC.md`.

**Text**

| routine | address |
|---|---|
| `ShowMessage` | `$08A2E` |
| `DrawChar` | `$08C2A` |
| `MessageTableEnglish` / `German` | `$08926` / `$1B86E` |
| `MessageColours` | `$089CE` |

`Language` (`$632`) picks English or German. Messages are numbered by `MessageNumber`.

**Variables:** `FrameCounter`, `MusicEnabled`, `SfxEnabled`, `MusicSlowFlag`, `MusicVolume`,
`ScreenFront`, `ScreenBack`, `PausedPC`, `WarmStartMagic`, `GameState`, `PauseFlag`,
`SfxBusy`, `GameSpeed`, `FramesElapsed`, `CurrentFighter`, `FighterPoints`, `RoundNumber`,
`RoundClock`, `ClockFrames`, `BoutsToBonus`, `BonusToggle`, `Joy0State`, `Joy1State`,
`Language`, `MessageNumber`, `TextRow`, `TextColumn`, `TextColour`, `TextDoubleHeight`.

### Game states

`MainLoop` calls one routine per value of `GameState`. States 4, 5 and 7 are followed by
`ResetBout`.

| state | routine | role | how it was identified |
|---|---|---|---|
| 1 | `GS1_Fight` | a bout | per-frame loop; goes to 3 when `BoutContinues` says time is up or someone has 6 points, and to 6 when the bout is stopped |
| 3 | `GS3_BoutOver` | rank the fighters | compares the fighters' points pair by pair |
| 4 | `GS4_HallOfFame` | high-score table / name entry | prints "POS NAME BELT SCORE"; entered from `L_0615A`, returns to 8 |
| 5 | `GS5_BonusBalls` | bonus round: balls | chosen every third round when `BonusToggle` is 0 |
| 6 | `GS6_PauseMode` | pause (space bar) | the fighters do a 13-move kata in two groups until space or fire, then back to 1 |
| 7 | `GS7_BonusBombs` | bonus round: bombs | chosen when `BonusToggle` is 1. The toggle flips each time, so balls and bombs alternate, starting with balls |
| 8 | `GS8_Attract` | title and attract mode | set by `Init`; uses the title picture; prints "DEMO" |

The round logic is named too:
- **The clock.** `RoundClock` is a 30-second BCD clock, counted down by `VBlank` every 50
  frames using `ClockFrames`.
- **Rounds.** `RoundNumber` counts in BCD, and `BoutsToBonus` makes every third round a
  bonus round.
- **Pacing.** `WaitFrame` paces the game to `GameSpeedTable[GameSpeed]`; that is what the
  F6–F10 speed keys change.
- **Fighters.** `CurrentFighter` (0–2) selects the fighter that per-fighter routines work
  on, and `FighterPoints` holds the three scores.

### The fight

`GS1_Fight` calls `FighterControl` each frame: `ReadPlayerInput`, then
`ComputerOpponent` and `AnimateFighter` for each fighter. `CheckHits` then tests the
attacker/victim pairs with `HitCheck`, and `AwardPoints` scores them. The full
description, with the move list, joystick tables and computer-opponent tables, is in
`FIGHT.md`.

| routine / table | address | role |
|---|---|---|
| `FighterControl` | `$0777E` | per-frame fighter update |
| `ReadPlayerInput` | `$06D24` | joystick to `RequestedMove` |
| `ComputerOpponent` | `$06FF0` | computer move choice (defend, attack by range) |
| `ChooseTarget` | `$06F42` | which fighter a computer fighter goes for |
| `SetRoundSkill` | `$06F04` | per-round skill from `Difficulty` and `RoundSkillTable` |
| `MeasureRange` | `$07402` | `Range`, `RangeCoarse`, `Relation` between two fighters |
| `CheckHits` / `HitCheck` | `$07666` / `$078D2` | hit detection, half or full point |
| `AttackFrames` ... `BodyEdge` | `$074B0`-`$07665` | strike points, target points, scores, down times |
| `AddScore` | `$07D44` | add to the BCD score |
| `DrawDazedStars` / `DrawScorePopup` / `DrawImpactFlash` | `$091D6` / `$09290` / `$092FE` | hit effects |
| `AwardPoints` | `$07CCC` | add points, redraw markers |
| `StartMove` / `NextMove` | `$09830` / `$097B0` | start a move / pick the next one |
| `AnimateFighter` | `$098F8` | one animation step |
| `MoveStartStep` / `MoveStepFrame` / `MoveStepDX` / `MoveStepFlags` | `$09E0A` / `$09E34` / `$09F28` / `$0A01C` | the 42 moves |
| `JoyMovesRight` / `JoyMovesLeft` / `JoyBlockRight` / `JoyBlockLeft` | `$06E6C`-`$06ECC` | joystick to move |

### Bonus rounds

`GS5_BonusBalls` and `GS7_BonusBombs` share an object system (`MoveObject`, 8.8 fixed
point, run from VBlank by `BallsVBlank` / `BombsVBlank`) and use pixel collision tests
from the second code block. See `BONUS.md`.

### Hall of fame and keys

`GS4_HallOfFame` takes the player who came third: `SortHof`, `EnterName`, `DrawHofTable`;
belts come from `BeltFromScore` / `BeltThresholds` and also colour the fighters' belts
(`SetBeltColours`). `KeyCommands` (VBlank) handles the keyboard and the typed words. See
`HALLOFFAME.md` and `KEYS.md`.

### Second code block

`SceneryTick` (VBlank) animates the sea, the sun's reflection and the glints, and runs one
background gag at a time (`GagTick`). `DrawSprite`, `EraseSprite` and `DrawSpriteHit` are
the shared sprite and pixel-collision routines. See `SCENERY.md`.

### Title sequence

`GS8_Attract` runs the 33 title steps from VBlank (`TitleSequenceTick`, `TitleStepTable`)
and the "fighter echoes" in the foreground, then a demo game. See `ATTRACT.md`.

### Each frame of a bout: panel, judge, screens

- **Status line.** `DrawStatusLine` writes "LV" and the level, "TIME=" (or "DEMO", or a
  flashing "PAUSE") and the clock, which flashes in its last 6 seconds (`DrawPanelChar`).
  `DrawSpeedLabel`/`DrawSpeedName` show "SPEED = NORMAL" and so on;
  `FlashPlayerIcons` flashes each player's fist icon at the start of a bout.
- **The judge.** `UpdateJudge` handles every message (`RequestedMessage`): `PlaceJudge` finds
  the widest gap between the fighters (`JudgeSpaceMap`, 40 columns), `DrawBubble` draws a
  speech bubble sized to the text in the message band (line 117), `ShowMessage` fills it,
  and `DrawJudge` draws the judge with the white fighter's routine (frame `$46`, talking
  frames while he speaks), with a few puffs of dust as he appears (`DrawJudgeDust`).
- **Frame pacing and screens.** `WaitFrame` waits for the game speed, then falls through into
  `SwapScreens`, which waits for the raster, swaps screens, erase lists and collision masks,
  and redraws the status line.
- **Erasing.** Every 32-pixel run a fighter draws, and every sprite drawn with
  `DrawSpriteList`, is listed (`EraseList`, one per screen); `EraseSprites` copies the arena
  picture back under each one when that screen comes round again, then `ClearShadowStrip`
  empties lines 192-199. Shadows are drawn there in plane 0 and `SlantShadows` splays them
  outwards from the middle of the screen.
- **Drawing order.** `DrawFighters` draws blue first, then the one of white and red that
  is not `TopFighter`, then `TopFighter`, which is the fighter attacking or blocking.

`DRAWING.md` follows one frame through all of this.

## Oddities worth knowing

- **Development leftovers:**
  - the assembler symbol table at about `$57E00`;
  - "A.S. PRODUCTION VERSION 20TH DEC 1988" and other notes from Archer Maclean in the
    variables area;
  - a random-number routine at `$2E9C` and a few other dead routines (listed in
    `trace_main.py`);
  - `FixFrameTable` (`$1C18E`), never called: it subtracts `$20` from entries of
    `FighterFrameTable`, wipes itself and restarts the game, which looks like a one-off
    fix-up run once during development.
- **ST heritage.** The game was written on the Atari ST:
  - its pictures are still in ST layout and are converted at start-up;
  - the keyboard is mapped to ST/PC scan codes (`KeyMap`);
  - every graphic is drawn by the CPU, with no blitter (see "How the hardware is used").
- **Disk mastering.** The DOS file system is a decoy that reserves space for the raw data
  (see the README).
- **Copy protection.** The Copylock string is in the boot block, but there's no key track,
  and the protection chain in the game has its first link removed:
  1. `DiskCheck` (`$2475C`, after the sprite sheet) reads the track under the head raw,
     with its own disk-block interrupt and no sync, and searches every bit offset for the
     words `$8944` then `$2444` (marks of the kind Copylock key tracks use). It writes
     `DiskCheckResult` (`$061A`): 0 if found, `$FFFF` if not.
  2. While the round clock shows 26 (`RoundClock` is BCD, so the test is
     `cmpi.b #$26`; the clock starts at 30, so this is the fifth second of every bout),
     the VBlank reads `DiskCheckResult` in disguise, every frame: `lea $fffffe4a.w,a0`
     then `tst.w $7d0(a0)`, which wraps round to `$061A`. If it is non-zero, it shows
     code message 24, "BUM COPY.....".
  3. `BumCopyTrap`: when that message has 50 frames left, the game writes `$60`
     longwords forward through memory from `$2484`, over its own code and data, and
     crashes.
  4. A second, separate test in `GS3_BoutOver` (the screen after each bout), on every frame:
     `lea $be2.w,a0` then `tst.w -$5c8(a0)`, `$61A` again. If it is non-zero it replaces
     the state's return address with `PauseSpin`, so when the bout-over screen ends the
     game hangs for ever (the VBlank, music included, carries on). This one shows no
     message.

  `DiskCheck` hides its own writes the same way (`$962 - $348` and `$9C6 - $3AC`). The
  source writes all four as `DiskCheckResult` plus or minus the offset, so they are easy
  to find; they assemble to the original addresses.

  Nothing calls `DiskCheck`, so `DiskCheckResult` stays 0 and the trap never fires:
  - no instruction or data in the game, the loader or the boot block holds its address,
    as an absolute or a PC-relative reference (every even offset of the image was tried);
  - no interrupt or exception vector points at it: the game sets levels 1, 2, 5, 6 and 7
    to `AckInterrupt`, level 3 to `Level3Interrupt`, level 4 to `AudioInterrupt`, trap #0
    to `InitSupervisor` and the CPU exceptions to `SoftRestart`. Only `DiskCheck` itself
    would put `DiskCheckInterrupt` in the level-1 vector;
  - in the emulator, running the title, the demo and several bouts (the round clock going
    through every value from 30 to 0, and the check at 26 running), the PC never enters
    `DiskCheck` and `$061A` stays 0. `DriveStepIn` next to
  `DiskCheck` is never called either.
- **No self-modifying code.** Nothing in the game writes to its own instructions:
  - statically, the only instruction that writes to an absolute address inside code is in
    `BumCopyTrap`, which uses the longword at `$1366` (`MusicTick`'s `rts` and the next
    instruction) as a counter while it wrecks memory;
  - in the emulator (title, demo, several played bouts, pause), the bytes of every
    instruction the tracer found are unchanged after 8,000 frames, no instruction that
    ran had changed before it ran, and the CPU never ran code outside the game image.

  Code is only moved before the game starts: the stage-2 loader copies itself to the top
  of memory and jumps there (`src/loader.s`), and the game is loaded at `$600` and run in
  place.
- **Black-hole sprites.** The bombs and their fragments are not drawn in colours:
  `EraseSpriteB` clears the picture's outline to colour 0, and `EraseSpriteHit` later ORs
  the arena back into the hole while testing for collisions. The blasts are fighter frames,
  drawn by borrowing the blue fighter's slot (`DrawBlast`). See `BONUS.md`.
- **A self-solving puzzle.** The "Software Studios" panel in the title sequence is placed
  with its tiles scrambled (`TileOrder`), and 14 row and column moves then slide them into
  place. A German version of the puzzle exists but is never shown (`TITLE_GFX.md`).
- **An easier eighth balls round.** `BallSpeedCap` ends with 0, so the eighth balls round
  (`BallsRoundCount` 7) caps the ball speed at 1.0 instead of 1.875 (see `BONUS.md`).
- **Messages in the source.** Every message has a name (`Msg00`-`Msg41`,
  `CodeMsg00`-`CodeMsg24`, and `MsgDE..`/`CodeMsgDE..` for German), with its decoded text
  in a comment above it. The comments are generated from the bytes by `main_ann.py`.
