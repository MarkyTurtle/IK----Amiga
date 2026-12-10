#!/bin/sh
# Build the enhanced IK+ disk: enhanced/build/IK_enhanced.adf
#   enhanced/build.sh            (needs python3 and vasmm68k_mot on PATH)
#
# The boot block and Rob Northen's loader are the original's, assembled from
# original/src (they are not changed: the loader reads sectors 100-807 to $600
# and jumps there). Only the game image comes from enhanced/src/main.s. The disk
# is laid out by original/tools/build_adf.py, as the original is.
set -e
cd "$(dirname "$0")"
mkdir -p build
vasmm68k_mot -quiet -Fbin -no-opt -o build/bootblock.bin ../original/src/bootblock.s
vasmm68k_mot -quiet -Fbin -no-opt -o build/loader.bin    ../original/src/loader.s
vasmm68k_mot -quiet -Fbin -no-opt -o build/main.bin      src/main.s
python3 -I tools/build_disk.py build/bootblock.bin build/loader.bin build/main.bin build/IK_enhanced.adf
# the game again at $500, for tools/check_reloc_run.py (CI): every address in the
# code must be a label, or the enhanced edits will break it as they move things
sed 's/^\t\torg\t\$600$/\t\torg\t$500/' src/main.s > src/_main_at_500.s
vasmm68k_mot -quiet -Fbin -no-opt -o build/main_at_500.bin src/_main_at_500.s
rm src/_main_at_500.s
