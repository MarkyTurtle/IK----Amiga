# Building

* **`original/`**: the original game. Its source is generated from the disassembly's
  annotations and reassembles byte-identical to the original disk.
* **`enhanced/`**: the enhanced game. Its source is edited by hand; building it makes a
  playable disk image (ADF).

## What you need

| Tool | Needed for | Notes |
|---|---|---|
| [vasm](http://sun.hasenbraten.de/vasm/) (`vasmm68k_mot`), the 68000 assembler with Motorola syntax | every build | Build it from its source (`make CPU=m68k SYNTAX=mot`). Tested with vasm 2.0f |
| [Python](https://www.python.org/) 3 | the disk builders, the tests, the tools | Tested with Python 3.13 |
| Python packages `capstone`, `numpy`, `pillow`, `machine68k` | see below | `pip install capstone numpy pillow machine68k` |
| An Amiga emulator and a Kickstart ROM | playing the disks | [WinUAE](https://www.winuae.net/), [FS-UAE](https://fs-uae.net/) or [Amiberry](https://github.com/BlitterStudio/amiberry) |

| Package | Used by |
|---|---|
| `capstone` | the tracer and generator of the original's source (`original/tools/trace_main.py`, `gen_main.py`), the alignment check |
| `numpy`, `pillow` | extracting the pictures and frames, screenshots |
| `machine68k` | the study emulator (`original/tools/ikemu.py`): screenshots, `check_align.py`, `enhanced/tools/test_boot.py` |

## The original

```
original/build.sh                            # assembles everything, checks it byte-identical
cd original && sh tools/extract_all.sh       # regenerates the source, docs and assets from the disk
```

`original/build.sh` checks the boot block, loader, game, music module and the whole ADF
against the original (SHA-1 `2e822636dd3e77e3b8a9775c64a622ad77520ab8`), and that every
pointer in the data moves when the game is assembled at another address. To change the
original's source, edit `original/tools/main_ann.py` and regenerate (see
`original/docs/DISASSEMBLY.md`), never `original/src/game/*.s` directly.

## The enhanced game

```
enhanced/build.sh                       # -> enhanced/build/IK_enhanced.adf
python3 enhanced/tools/test_disk.py     # boots the disk (from DF0, DF1, DF3) to the demo
python3 enhanced/tools/test_boot.py     # 68000, 68010, 68EC020, 68030: title, demo, F1, a bout
```

`enhanced/build.sh` assembles the enhanced bootblock (`enhanced/src/boot.s`) and the game
from `enhanced/src/main.s`, then lays out the raw disk. Open `IK_enhanced.adf` in DF0 of an
A500 or A1200, or write it to a floppy.

## GitHub Actions

`.github/workflows/` runs on every push:

* **original**: `original/build.sh`; the ADF and the `dl.IK+` music module are kept as
  artifacts.
* **enhanced**: `enhanced/build.sh`, `test_disk.py`, `test_boot.py`, and the relocation
  and alignment runs; the ADF and the tests' screenshots are kept as artifacts.
