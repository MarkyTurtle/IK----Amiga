#!/bin/sh
# Re-extract everything from the IPF, then rebuild and verify:
#   tools/extract_all.sh [disk/IK.ipf]
# Needs python3 (capstone only to regenerate src/loader.s) and vasmm68k_mot.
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
vasmm68k_mot -quiet -Fbin -no-opt -o build/bootblock.bin src/bootblock.s
vasmm68k_mot -quiet -Fbin -no-opt -o build/loader.bin    src/loader.s
vasmm68k_mot -quiet -Fbin -no-opt -o build/main.bin      src/main.s
python3 -I $T/make_residue.py $O/IK.adf build/bootblock.bin build/loader.bin build/main.bin
./build.sh
