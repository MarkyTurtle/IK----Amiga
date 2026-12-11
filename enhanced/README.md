# IK+ enhanced

The game rebuilt from the disassembly in [`../original`](../original), to be improved for
newer machines (the A1200 first) without losing anything the original does. The disk keeps
the original's boot block and Rob Northen's loader; only the game image is new.

**Status:** in progress. The changes so far:

- **The keyboard works on any CPU.** The handshake is timed by a CIA timer (about 106 µs)
  instead of a CPU delay loop that was too short on an A1200 (`ReadKeyboard_Ack`).
- **A clean start on any CPU.** The restart after F1/F2 no longer relies on a 68000
  interrupt frame. The vector base is put back at 0, and on a 68020/030 the instruction
  cache is cleared and the data cache turned off. The AGA display registers are set to
  OCS values.
- **The leftover bytes are gone.** The image no longer carries the 5,616 bytes left over
  from the development machine. They were overwritten at start-up anyway, and the space is
  now free for new code.

Each change is ticked in [`TODO.md`](TODO.md) with the details, and marked `ENHANCED` in the
source.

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
| `tools/test_boot.py` | Runs the image in the study emulator on a 68000, 68010, 68EC020 and 68030: title, demo bout, F1 start, the bout running, the keyboard handshake, the VBR, caches and AGA registers; saves a screenshot of each |
| `build/main_at_500.bin` | The game assembled at `$500` too, for `original/tools/check_reloc_run.py`, which checks that no address is written as a number (CI runs it, and `check_align.py`) |
| `tools/fork_source.py` | How `src/` was made (kept for the record; it won't overwrite `src/` without `--force`) |
| `TODO.md` | The plan: the A1200 fixes, room for new code, other ideas |

## Working on it

- Edit `src/` directly: it is no longer generated. `original/` is not touched by enhanced
  work, and stays byte-identical.
- `build_disk.py` prints how many bytes of the game image differ from the original, so an
  edit that should change nothing (a comment, a rename) can be checked.
- Each change gets its own entry in `TODO.md`, ticked when done, with what it changes.
