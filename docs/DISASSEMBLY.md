# IK+ (Amiga): guide to the disassembly

This guide covers what has been disassembled, how the source is produced and verified, how
the game is laid out in memory, and what is understood so far.

The companion documents are:

- `LOADER.md`: the boot block, stage-2 loader and Rob Northen trackloader;
- `FORMATS.md`: the display, pictures, fighters, font and sound effects;
- `MUSIC.md`: the music player and song.

## Status at a glance

| | |
|---|---|
| Disk | decoded from the IPF; every sector's checksum is valid; it rebuilds byte-identical from source and data |
| Boot block, loader | hand-commented source, byte-identical (`src/bootblock.s`, `src/loader.s`) |
| Game image | `src/main.s`, generated and byte-identical: 362,496 bytes, 9,880 instructions, 1,892 labels |
| Named so far | 122 labels, 55 comment blocks, 120 commented lines |
| Fully understood | start-up, interrupts and pause, display and copper, input, picture conversion, fighter drawing and mirroring, shadows, font, sound effects, music player and song |
| Not yet | game logic (moves, AI, hits, scoring), bonus round, hall of fame, title-sequence steps, the second code block's internals |
| Assets | all pictures, fighter frames (×3 colours), shadows, font, sound effects, instruments and the song (WAV/PNG, plus a playable `dl.IK+`) |

## Repository layout

```
disk/IK.ipf                 original disk image
data/IK.adf                 decoded disk
data/bootblock.bin, loader.bin, main_0600.bin    raw pieces of the disk
data/dos/                   the decoy AmigaDOS files (ik.s, ik.bin, Trashcan.info)
data/disk/residue.*         disk sectors no source can generate (see README)
data/assets/gfx, audio      extracted assets
src/bootblock.s             boot block              (hand-maintained)
src/loader.s                stage 2 + RN_DiskIO     (hand-maintained)
src/main.s                  the game                (GENERATED - do not edit)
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
4. builds `dl.IK+`.

The GitHub Action does the same on every push and uploads the ADF and the module.
**Every change to the source must leave these checks passing.**

`tools/extract_all.sh` redoes everything from the IPF: decode, split, file-system
extraction, code trace, source generation, asset extraction, and residue. Then it runs
`build.sh`.

## How `main.s` is made

```
data/main_0600.bin ──> tools/trace_main.py ──> build/trace.json  (which bytes are code)
                                │
tools/main_ann.py ──────────────┼──> tools/gen_main.py ──> src/main.s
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
   - branch targets become `L_xxxxx`;
   - referenced data becomes `D_xxxxx`;
   - absolute addresses inside the image become labels, written as `(label).w` or
     `(label).l` so the original instruction sizes are kept;
   - a few encodings are forced to match the original: explicit branch sizes, bit
     operations sized by their operand, and `moveq` with signed values;
   - known jump and pointer tables are written as `dc.l label`.
3. **`main_ann.py`** holds the human knowledge:
   - `NAMES`: address → label;
   - `BLOCK`: a comment box placed before an address;
   - `LINE`: a comment at the end of the instruction at an address;
   - `HEADER`: the memory map at the top of `main.s`.

**To annotate, add to `main_ann.py`, then regenerate and run `build.sh`:**

```
python3 tools/trace_main.py data/main_0600.bin build/trace.json
python3 tools/gen_main.py   data/main_0600.bin build/trace.json tools/main_ann.py src/main.s
python3 tools/gen_music.py  data/main_0600.bin src/main.s src/music/ik_music.s
./build.sh
```

`gen_music.py` copies the player code, with its names and comments, from `main.s`, so
annotations to the music player show up in both files.

### Conventions

- `L_xxxxx` is a code label, `D_xxxxx` a data label, and `xxxxx` is the address. A label
  inside an instruction (self-modified code, or a variable kept in an operand) is written as
  `L_xxxxx+n`.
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

## Memory map (game running)

| range | contents |
|---|---|
| `$00600`–`$00ABF` | entry jump, game variables |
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
| `$57820`– | mirrored fighter frames, built at start-up |
| about `$57E00` | leftover assembler symbol table from the development machine |
| `$70000`, `$78000` | the two screen buffers (outside the image) |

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

**Variables:** `FrameCounter`, `MusicEnabled`, `SfxEnabled`, `MusicSlowFlag`, `MusicVolume`,
`ScreenFront`, `PausedPC`, `WarmStartMagic`, `GameState`, `PauseFlag`, `SfxBusy`.

### Game states: the next layer to work on

`MainLoop` calls one routine per value of `GameState`. Several are followed by a common
routine `L_0623C` and frame counters (`D_008E8` / `D_008E9`, taken modulo 8).

| state | routine(s) | likely role, to be confirmed |
|---|---|---|
| 1 | `L_01E4A` | |
| 3 | `L_05D12` | |
| 4 | `L_0A110`, `L_0623C` | |
| 5 | `L_0B706`, `L_0623C` | |
| 6 | `L_05B42` | |
| 7 | `L_0C5AC`, `L_0623C` | |
| 8 | `L_024AC` | |

The title, demo, fight, bonus round and hall of fame are the obvious candidates. Working
out which state is which, then naming the routines each calls, is the natural next step. The
fighters' animation data (moves, frame sequences, hit boxes) and the computer opponent's
decision code will hang off the fight state.

## Oddities worth knowing

- **Development leftovers:**
  - the assembler symbol table at about `$57E00`;
  - "A.S. PRODUCTION VERSION 20TH DEC 1988" and other notes from Archer Maclean in the
    variables area;
  - a random-number routine at `$2E9C` and a few other dead routines (listed in
    `trace_main.py`).
- **ST heritage.** The game was written on the Atari ST. Its pictures are still in ST
  layout and are converted at start-up.
- **Disk mastering.** The DOS file system is a decoy that reserves space for the raw data
  (see the README).
- **Copy protection.** The Copylock string is in the boot block, but there's no key track
  and no disk check after loading.
