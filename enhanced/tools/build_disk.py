"""Lay out the enhanced disk.

Usage: build_disk.py <bootblock.bin> <loader.bin> <main.bin> <out.adf>

The original loader reads exactly 708 sectors (sectors 100-807, 362,496 bytes) to $600, so the
enhanced game image must fit in that: a shorter image is padded with zeros, a longer one is an
error (growing it would mean changing the loader's sector count; see enhanced/TODO.md). The
disk itself is made by original/tools/build_adf.py, the same way as the original: the decoy
AmigaDOS file system, the boot block, the loader and the game image. Then this prints how the
image compares with the original's.
"""
import hashlib, os, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ORIG = os.path.join(os.path.dirname(os.path.dirname(HERE)), 'original')
GAME_SIZE = 708 * 512

boot, loader, main, out = sys.argv[1:5]
img = open(main, 'rb').read()
if len(img) > GAME_SIZE:
    sys.exit(f'game image is {len(img)} bytes: {len(img) - GAME_SIZE} more than the loader reads '
             f'({GAME_SIZE})')
free = GAME_SIZE - len(img)
img += bytes(free)
padded = os.path.splitext(main)[0] + '_padded.bin'
open(padded, 'wb').write(img)
subprocess.run([sys.executable, '-I', os.path.join(ORIG, 'tools', 'build_adf.py'),
                boot, loader, padded, out], check=True)

orig_main = open(os.path.join(ORIG, 'data', 'main_0600.bin'), 'rb').read()
diff = sum(a != b for a, b in zip(img, orig_main))
sha = hashlib.sha1(open(out, 'rb').read()).hexdigest()
print(f'game image: {len(img) - free} bytes (+{free} padding), {diff} bytes differ from the original')
print(f'{out}: SHA-1 {sha}' + ('  (identical to the original disk)'
      if open(out, 'rb').read() == open(os.path.join(ORIG, 'data', 'IK.adf'), 'rb').read() else ''))
