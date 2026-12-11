# IK+ (International Karate+) - Amiga

System 3, 1988, by Archer Maclean: a disassembly of the original Amiga disk, and an
enhanced version of the game built from it.

| | |
|---|---|
| [`original/`](original) | **The original disk, disassembled**: the boot block, Rob Northen's loader and the whole game as commented source that reassembles byte-identical to the disk (38 files, every routine named and commented, generated from `original/tools/main_ann.py`), the extracted pictures, fighter frames, sound effects and music, and the docs. [`original/docs/DISASSEMBLY.md`](original/docs/DISASSEMBLY.md) is the place to start |
| [`enhanced/`](enhanced) | **The enhanced game** (in progress): a hand-edited copy of the original's source, on a new raw disk booted by the 4489_byteloader from a file table. So far: the A1200 fixes (keyboard, restart, VBR, caches, AGA registers), the new disk, and the hall of fame saved to it; [`enhanced/TODO.md`](enhanced/TODO.md) is the plan |
| [`BUILDING.md`](BUILDING.md) | What to install, and how to build and check both |

```
original/build.sh                    # the original disk, checked byte-identical
enhanced/build.sh                    # -> enhanced/build/IK_enhanced.adf
python3 enhanced/tools/test_disk.py  # boots the enhanced disk in an emulator, to the demo
python3 enhanced/tools/test_boot.py  # runs the enhanced game on four CPUs and checks it
```

GitHub Actions build both on every push (`.github/workflows/original.yml` and
`enhanced.yml`); each run keeps its disk image as an artifact. The Rob Northen Copylock
protection on the original disk is out of scope and not analysed.
