#!/bin/sh
# Re-extract everything from the IPF, then rebuild and verify:
#   tools/extract_all.sh [disk/IK.ipf]
# Needs python3 with capstone, numpy and pillow, and vasmm68k_mot.
set -e
cd "$(dirname "$0")/.."
IPF=${1:-disk/IK.ipf}; O=data; T=tools
mkdir -p $O/dos
python3 -I $T/ipf2adf.py "$IPF" $O/IK.adf
python3 -I - $O <<'PY'
import sys; o=sys.argv[1]; d=open(o+'/IK.adf','rb').read()
open(o+'/bootblock.bin','wb').write(d[0:0x400])          # sectors 0-1
open(o+'/loader.bin','wb').write(d[0x400:0xe00])          # sectors 2-6
open(o+'/main_0600.bin','wb').write(d[100*512:808*512])   # sectors 100-807, load $600
PY
python3 -I $T/ofs.py $O/IK.adf $O/dos
mkdir -p build
python3 -I $T/trace_main.py $O/main_0600.bin build/trace.json
python3 -I $T/gen_main.py   $O/main_0600.bin build/trace.json $T/main_ann.py src/main.s
python3 -I $T/extract_gfx.py   $O/main_0600.bin $O/assets/gfx
python3 -I $T/extract_audio.py $O/main_0600.bin $O/assets/audio
python3 -I $T/extract_moves.py   $O/main_0600.bin $O/assets/gfx
python3 -I $T/extract_hits.py    $O/main_0600.bin $O/assets/gfx
python3 -I $T/gen_fight_doc.py  $O/main_0600.bin $T/fight_doc.md.in > docs/FIGHT.md
python3 -I $T/gen_bonus_doc.py  $O/main_0600.bin $T/bonus_doc.md.in > docs/BONUS.md
python3 -I $T/gen_music.py     $O/main_0600.bin src/main.s src/music/ik_music.s
vasmm68k_mot -quiet -Fhunkexe -kick1hunks -nosym -no-opt -o "$O/assets/audio/dl.IK+" src/music/ik_music.s
mkdir -p build
vasmm68k_mot -quiet -Fbin -no-opt -o build/bootblock.bin src/bootblock.s
vasmm68k_mot -quiet -Fbin -no-opt -o build/loader.bin    src/loader.s
vasmm68k_mot -quiet -Fbin -no-opt -o build/main.bin      src/main.s
python3 -I $T/make_residue.py $O/IK.adf build/bootblock.bin build/loader.bin build/main.bin
./build.sh
