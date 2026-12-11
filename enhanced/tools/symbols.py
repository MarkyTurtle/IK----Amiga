"""The enhanced game's symbols, from the listing build.sh writes (build/main.lst):
symbols()['MaskRam'] -> its value."""
import os, re

HERE = os.path.dirname(os.path.abspath(__file__))
LST = os.path.join(HERE, '..', 'build', 'main.lst')


def symbols(path=LST):
    out = {}
    for line in open(path, errors='replace'):
        m = re.match(r'^([0-9A-F]{8}) (\w+)$', line.rstrip())
        if m:
            out[m.group(2)] = int(m.group(1), 16)
    return out
