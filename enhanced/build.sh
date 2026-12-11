#!/bin/sh
# Build the enhanced IK+ disk: enhanced/build/IK_enhanced.adf
#   enhanced/build.sh            (needs python3 and vasmm68k_mot on PATH)
#
# The disk is raw, with no file system (tools/build_disk.py): the bootblock
# (src/boot.s, with the 4489_byteloader) reads a file table and loads the files.
# For now there is one, the game image, at $600, entered there.
set -e
cd "$(dirname "$0")"
mkdir -p build
vasmm68k_mot -quiet -Fbin -no-opt -o build/boot.bin src/boot.s
vasmm68k_mot -quiet -Fbin -no-opt -L build/main.lst -o build/main.bin src/main.s
python3 -I tools/build_disk.py build/boot.bin build/IK_enhanced.adf 0x600 build/main.bin@0x600
# the game again at $500, for tools/check_reloc_run.py (CI): every address in the
# code must be a label, or the enhanced edits will break it as they move things
sed 's/^\t\torg\t\$600$/\t\torg\t$500/' src/main.s > src/_main_at_500.s
vasmm68k_mot -quiet -Fbin -no-opt -o build/main_at_500.bin src/_main_at_500.s
rm src/_main_at_500.s
