# IK+ (International Karate+) — the original disk, disassembled

This folder is the byte-identical disassembly. The enhanced game, built from a hand-edited
copy of this source, is in [`../enhanced`](../enhanced). All commands below are run from
this folder.

System 3, 1988, by Archer Maclean. This repo holds the analysis of an SPS IPF of the Amiga
release: the decoded disk, a commented and re-assemblable boot block and loader, and the
extracted game image and files. The Rob Northen Copylock protection is out of scope and
not analysed.

## Contents

| Path | What |
|---|---|
| `disk/IK.ipf` | original SPS/CAPS image |
| `data/IK.adf` | decoded 880K ADF (all 1760 sectors, header + data checksums valid) |
| `data/bootblock.bin` | sectors 0–1 |
| `data/loader.bin` | sectors 2–6, stage-2 loader |
| `data/main_0600.bin` | sectors 100–807: the whole game, 362,496 bytes, load/run address `$600` |
| `data/dos/` | files from the AmigaDOS file system (`ik.s`, `ik.bin`, `Trashcan.info`) |
| `src/bootblock.s` | commented boot block, rebuilds **byte-identical** |
| `src/loader.s` | hand-commented stage-2 loader and Rob Northen trackloader, rebuilds **byte-identical** |
| `docs/LOADER.md` | how the loader works: relocation, `RN_DiskIO` interface, stack frame, MFM buffer, two-pass track read, drive control |
| `src/main.s`, `src/game/*.s` | the whole game, split into 38 section files (generated, labelled, commented, hardware registers and copper lists by name), rebuilds **byte-identical** |
| `src/hardware.i` | custom chip and CIA register names used by the source (generated from `tools/hwregs.py`) |
| `data/bin/` | pictures, sound samples and fighter frames as binary files, pulled into the source with `incbin` |
| `src/music/ik_music.s` | the music player and song as commented, structured source (generated): named notes, decoded commands, labelled patterns, instruments, envelopes and samples; builds the game bytes exactly, or a playable `dl.IK+` module |
| `docs/DISASSEMBLY.md` | **start here**: guide to the disassembly - how the source is made and checked, conventions, memory map, interrupts, what is named, what is next |
| `docs/MUSIC.md` | the music player and song: stream format, commands, channel block, instruments, envelopes, the `dl.` module, editing |
| `docs/FORMATS.md` | display, picture, fighter, font, sound-effect and music formats |
| `docs/HALLOFFAME.md` | game over, the hall of fame table, name entry, belts and belt colours |
| `docs/KEYS.md` | keyboard commands and the typed code words |
| `docs/ATTRACT.md` | the title sequence step by step, the fighter echoes, the demo game; the small emulator used to capture screenshots |
| `docs/TITLE_GFX.md` | how the title graphics are drawn: plane 3 as a layer, the copper wipe, sparkles, fades, the self-solving tile puzzle, the split, the echoes |
| `docs/DRAWING.md` | how a frame of a bout is drawn: frame rate, the two screens, the erase list, drawing a fighter, draw order, shadows and their splay, text |
| `docs/SCENERY.md` | the second code block: animated sea and sun, background gags (bird, fish, Pac-Man, periscope...), sprite and collision routines |
| `docs/BONUS.md` | the two bonus rounds: shared object physics, balls and shield, bombs, fuses, kicks and fragments |
| `docs/FIGHT.md` | the fight: moves and animation tables, joystick mapping, computer opponents, hits and points (generated with the real table values) |
| `data/assets/gfx/` | arena, title and sprite-sheet pictures; all fighter frames in 3 colours; shadows; font; every move as a frame strip; strike and target points (PNG) |
| `data/assets/audio/` | 18 sound effects and 15 music instruments (WAV), with tables; `dl.IK+` module for EaglePlayer/UADE |
| `data/disk/residue.bin` + `.map` | the 348 sectors that can't be generated (see below) |
| `tools/` | IPF decoder, OFS extractor, ADF builder, labelled disassembler, boot-block checksum fixer |
| `build.sh` | rebuilds the original disk from source and verifies it |

## Disassembly of the game

`src/main.s` is generated, so annotate it through the tool rather than by hand:

1. `tools/trace_main.py` traces the code by recursive descent from the entry point, the
   interrupt handlers and the jump tables it finds. That gives about 40 KB of code, in
   `$600`–`$D5D2` and `$1894C`–`$1C18E`. The rest of the image is data.
2. `tools/gen_main.py` turns the trace into labelled source that vasm can assemble.
3. Names and comments come from `tools/main_ann.py`. Add to that file and regenerate:

```
python3 tools/trace_main.py data/main_0600.bin build/trace.json
python3 tools/gen_main.py   data/main_0600.bin build/trace.json tools/main_ann.py src/main.s
```

The display, interrupts, input, picture conversion, fighter drawing, sound effects, music
player, moves, joystick handling, computer opponents, hit scoring, the bonus rounds,
the hall of fame, the keyboard commands, the second code block (scenery, gags, sprite
routines) and the title sequence are named and commented: every routine that is called has
a name.

## Extracting the assets

```
python3 tools/extract_gfx.py   data/main_0600.bin data/assets/gfx
python3 tools/extract_audio.py data/main_0600.bin data/assets/audio [--render music.wav]
python3 tools/extract_moves.py data/main_0600.bin data/assets/gfx      # after extract_gfx
python3 tools/extract_hits.py  data/main_0600.bin data/assets/gfx      # after extract_gfx
python3 tools/gen_fight_doc.py data/main_0600.bin tools/fight_doc.md.in > docs/FIGHT.md
python3 tools/gen_bonus_doc.py data/main_0600.bin tools/bonus_doc.md.in > docs/BONUS.md

# screenshots: run the game in a small emulator (pip install machine68k)
python3 tools/capture_attract.py data/main_0600.bin docs/images   # title + demo
python3 tools/capture_title_gfx.py data/main_0600.bin docs/images # title effects, hidden buffers
python3 tools/capture_gags.py    data/main_0600.bin docs/images   # background gags
python3 tools/capture_drawing.py data/main_0600.bin docs/images   # erase list, shadow splay
python3 tools/check_align.py 12000                               # odd word/long accesses (should be none)
python3 tools/capture_play.py    data/main_0600.bin docs/images   # game, pause, bonus rounds
python3 tools/ikmusic.py       data/main_0600.bin --render music.wav     # 7m37s, 44.1 kHz
```

These need `numpy` and `pillow` (graphics) and `capstone` (the tracer). `ikmusic.py`
re-implements the game's music player in Python, frame for frame, so the render is the tune
as the game plays it.

## Rebuilding the original disk

`./build.sh` (needs `python3` and `vasmm68k_mot` on PATH) does the following:

1. Assembles `src/bootblock.s` and `src/loader.s`.
2. Builds `build/IK.adf` with `tools/build_adf.py`.
3. Checks the result is byte-identical to `data/IK.adf` and to a fresh decode of `disk/IK.ipf`.
   (SHA-1 `2e822636dd3e77e3b8a9775c64a622ad77520ab8`.)
4. Assembles the game again at `$500` and checks that every pointer in its data tables
   moved with it (`tools/check_reloc.py`), so the data can be edited safely. CI also
   runs both builds side by side in the emulator (`tools/check_reloc_run.py`) to find
   addresses written as numbers in the code.

The GitHub Action in `../.github/workflows/original.yml` builds vasm, runs the same check on
every push, and uploads the ADF.

The image is built in the same order the disk was mastered:

1. **Residue.** Sectors that no source can produce are copied in verbatim, 348 of 1760:
   - 16 file-system metadata blocks: root, file and dir headers, extension blocks, bitmap.
   - 70 stale OFS blocks of an earlier, all-zero `ik.bin` (808–868, 871–879).
   - 260 old free blocks (899–1154, 1162–1165), including formatter fill patterns.
   - 2 final file blocks (870, 1161) that hold stale DOS-buffer bytes after the payload.
2. **OFS data blocks.** These are regenerated for every file from `data/dos/` and the block
   lists in the headers. `ik.bin`'s content is `data/main_0600.bin`.
3. **Raw overlay.** The assembled boot block and loader go to sectors 0–6, and the game
   image to sectors 100–807.

In total, 1412 of the 1760 sectors are generated from source or data.

`tools/extract_all.sh` redoes the whole pipeline from the IPF: decode, split, extract,
regenerate the residue, build and verify.

## The IPF

- CAPS encoder, cylinders 0–81. Cylinders 0–79 on both heads are standard Amiga MFM:
  11 sectors per track, `$4489 $4489` sync, ~102.7–102.8 kbit per track.
- Every data track is tagged with density type 2 (auto/standard). Cylinders 80–81 are
  unformatted (type 1, noise).
- **No track uses a Copylock density type, and no track has non-standard sectors.** The
  Copylock string in the boot block is the only sign of the protection on the disk itself.
  I did not look for any protection check in the game code.

## Boot sequence

1. **Boot block** (`src/bootblock.s`). Has a `DOS\0` header, root block 880 and a valid
   checksum. It uses the Kickstart-supplied trackdisk IORequest to `AllocMem($A00, CHIP|CLEAR)`,
   then `CMD_READ` disk offset `$400`, length `$A00` (sectors 2–6), retrying until the read
   succeeds. After that it calls `Forbid()` and `SuperState()`, then `jmp` to the buffer. It
   never returns to the OS. The text *"Copylock Amiga (c)1988-90 Rob Northen Computing"*
   follows the code and is never referenced.
2. **Stage-2** (`src/loader.s`, `$000`). Points the TRAP #0 vector at itself and executes
   TRAP #0 to make sure of supervisor mode. Then it raises the interrupt mask to 7, disables INTENA and copper DMA,
   sets `SSP=$80000`, blacks out the palette and clears the sprites. It copies its own
   loader code (`$64–$8FD`) down to `$7C066` and runs it from there.
3. **LoadGame** (`$064`). Calls `RN_DiskIO` with drive 0, sector 100, count 708,
   `d3=$8000` (read, motor off when done) and destination `$600`. It retries forever on
   error, then does `jmp $600`.
4. **Game.** `$600: nop / jmp $AC0`; `$AC0` jumps to init at `$17A0`. The game code is
   absolute-addressed, so it must run at `$600`. The main loop dispatches on a state byte
   at `$678`. The routine at `$B16` points exception vectors 2–15 at `$AD4`, a soft restart.
   **The game never accesses the disk again**, so it is a single load with no high-score save.

### RN_DiskIO (Rob Northen trackloader)

A complete read/write/format routine that keeps all its state in a `link a6,#-$24` stack
frame. It reads a track in two disk DMA transfers split at the track gap, and decodes the
sectors with the blitter while the DMA is still running. See **`docs/LOADER.md`**.

## Disk map (sector = 512 bytes; track = sector / 11)

| Sectors | Content |
|---|---|
| 0–1 | boot block |
| 2–6 | stage-2 loader (raw, loaded by the boot block) |
| 7–99 | `ik.bin` OFS data blocks, intact (same bytes as the game image, never read at boot) |
| **100–807** | **game image, raw, read by RN_DiskIO to `$600`** |
| 808–868, 871–879 | stale OFS blocks, free in the bitmap (143–868 is all marked free) |
| 869–870 | `Trashcan.info` data |
| 880 | root block (volume `IK+`) |
| 881 / 887–897 (not 894) | `ik.bin` header + extension blocks |
| 882, 883, 885 | `Trashcan` dir, `Trashcan.info` header, `ik.s` header |
| 884, 894 | `Trashcan.info` / `ik.s` data |
| 886, 1155–1161, 1166–1759 | more `ik.bin` data blocks (intact) |
| 898 | bitmap block |
| 899–1154, 1162–1165 | free in the bitmap (old data) |

### How the disk was mastered (inferred)

- `ik.s` is a 13-byte source file: `ds.b 362496`.
- `ik.bin` (362,496 bytes) holds the game image. All 695 of its surviving data blocks match
  `main_0600.bin` byte for byte.
- That size is exactly 708 sectors, the length of the trackloader read.

So the disk was most likely built in two steps. First, a DOS disk was made with a file
reserving the game's space. Then sectors 2–6 and 100–807 were written raw. That clobbered
48 of `ik.bin`'s blocks (2–6 and 100–142), and the bitmap marks 143–868 free. The result is
a disk that Workbench sees as valid while the game boots without DOS.

## Inside the game image

- Text is stored twice, English at about `$8300` and German at about `$1B340`, in a custom
  character mapping (`@` = space, `<` = `.`, `:` = `,`, `_` = umlaut).
- Developer messages from Archer Maclean sit around `$16F0` and `$20BB`–`$2470`, for example
  *"A.S. PRODUCTION VERSION 20TH DEC 1988"*. Cheat and secret-key hints are at about
  `$8660`–`$8810`: `*` changes the ripples, `T` drops the trousers, `S` changes the shadow
  colour, `B` and `P` work in bonus/pause, F6–F10 set game speed.
- The full memory map is at the top of `src/main.s`, and the formats are in `docs/FORMATS.md`.
- **A development-machine symbol table** sits at about `$57E00`–`$58E00`. It holds assembler
  symbol records such as `ENCODESECTOR_ST`, `DECODEBLOCK`, `ENCODEBLOCK`, `DISKERRORAGAIN`,
  `KEYRELEASED`, `MYSTUFFOUT_`, `PRINTSTRING`. It is leftover RAM saved along with the
  binary, not game data.
