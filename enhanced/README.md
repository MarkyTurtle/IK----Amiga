# IK+ enhanced

The game rebuilt from the disassembly in [`../original`](../original), to be improved for
newer machines (the A1200 first) without losing anything the original does. The disk keeps
the original's boot block and Rob Northen's loader; only the game image is new.

**Status:** set up, nothing changed yet. `build.sh` makes a disk identical to the original
(same SHA-1), and `test_boot.py` boots it on a 68000 and a 68EC020. What comes next is in
[`TODO.md`](TODO.md), starting with the keyboard handshake.

```
enhanced/build.sh                       # -> enhanced/build/IK_enhanced.adf
python3 enhanced/tools/test_boot.py     # boots it in original/tools/ikemu.py and checks it
```

(`../BUILDING.md` has what to install.)

| File | What it is |
|---|---|
| `src/main.s`, `src/game/*.s` | **The enhanced game's source**, edited by hand: a copy of `original/src` made by `tools/fork_source.py`. Same 38 files, same labels and comments; `incbin`s use the original's binaries in `original/data/bin/` |
| `src/hardware.i`, `src/structs.i` | Register names and record fields, copied with the source |
| `build.sh` | Assembles the original boot block and loader (from `original/src`) and the enhanced game, then `tools/build_disk.py` |
| `tools/build_disk.py` | Pads the game image to the 708 sectors the loader reads (and stops if it is too long), lays out the disk with `original/tools/build_adf.py`, and prints how the image differs from the original |
| `tools/test_boot.py` | Runs the image in the study emulator on a 68000 and a 68EC020: title, demo bout, F1 start, the bout running; saves a screenshot of each |
| `tools/fork_source.py` | How `src/` was made (kept for the record; it won't overwrite `src/` without `--force`) |
| `TODO.md` | The plan: the A1200 fixes, room for new code, other ideas |

## Working on it

- Edit `src/` directly: it is no longer generated. `original/` is not touched by enhanced
  work, and stays byte-identical.
- `build_disk.py` prints how many bytes of the game image differ from the original, so an
  edit that should change nothing (a comment, a rename) can be checked.
- Each change gets its own entry in `TODO.md`, ticked when done, with what it changes.
