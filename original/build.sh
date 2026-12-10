#!/bin/sh
# Rebuild the original IK+ disk image from source and verify it is
# byte-identical to the ADF decoded from the original IPF.
#   ./build.sh            (needs python3 and vasmm68k_mot on PATH)
set -e
cd "$(dirname "$0")"
mkdir -p build
# src/main.s is generated (python3 tools/trace_main.py + tools/gen_main.py, see README)
vasmm68k_mot -quiet -Fbin -no-opt -o build/bootblock.bin src/bootblock.s
vasmm68k_mot -quiet -Fbin -no-opt -o build/loader.bin    src/loader.s
vasmm68k_mot -quiet -Fbin -no-opt -o build/main.bin      src/main.s
vasmm68k_mot -quiet -Fbin -no-opt -DORIGINAL -o build/music.bin src/music/ik_music.s
vasmm68k_mot -quiet -Fhunkexe -kick1hunks -nosym -no-opt -o "build/dl.IK+" src/music/ik_music.s
python3 -I tools/build_adf.py build/bootblock.bin build/loader.bin build/main.bin build/IK.adf
cmp data/bootblock.bin build/bootblock.bin && echo "bootblock : identical"
cmp data/loader.bin    build/loader.bin    && echo "loader    : identical"
cmp data/main_0600.bin build/main.bin      && echo "main      : identical"
python3 -I -c "import sys; a=open('data/main_0600.bin','rb').read()[0xd284-0x600:0x187c8-0x600]; sys.exit(a!=open('build/music.bin','rb').read())" && echo "music     : identical (src/music/ik_music.s = game bytes \$d284-\$187c7)"
python3 -I tools/check_dl.py "build/dl.IK+" data/main_0600.bin >/dev/null && echo "dl.IK+    : header and sample table check out"
cmp "data/assets/audio/dl.IK+" "build/dl.IK+" && echo "dl.IK+    : module rebuilt"
cmp data/IK.adf        build/IK.adf        && echo "IK.adf    : identical to the original disk"
sed 's/^\t\torg\t\$600$/\t\torg\t$500/' src/main.s > build/main_at_500.s
vasmm68k_mot -quiet -Fbin -no-opt -o build/main_at_500.bin build/main_at_500.s
python3 -I tools/check_reloc.py data/main_0600.bin build/main_at_500.bin
if [ -f disk/IK.ipf ]; then
  python3 -I tools/ipf2adf.py disk/IK.ipf build/IK_from_ipf.adf >/dev/null
  cmp build/IK_from_ipf.adf build/IK.adf && echo "IK.adf    : identical to a fresh decode of disk/IK.ipf"
fi
