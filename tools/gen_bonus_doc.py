"""Build docs/BONUS.md from tools/bonus_doc.md.in and the bonus-round tables.

Usage: gen_bonus_doc.py <main_0600.bin> tools/bonus_doc.md.in > docs/BONUS.md
"""
import sys, struct
d = open(sys.argv[1], 'rb').read(); B = 0x600
def t(a, n): return list(d[a - B:a - B + n])
def sw(a, n): return [struct.unpack_from('>h', d, a - B + 2 * i)[0] for i in range(n)]

start_y = t(0xc124, 8)        # BallStartY
plain = t(0xc12c, 8)          # BallPlainSlots
cap = t(0xc134, 8)            # BallSpeedCap
interval = t(0xc5a4, 8)       # BombIntervalStart
shield_x = t(0xc514, 7); fighter_x = t(0xc51b, 7); shield_y = t(0xc522, 7)
drop_x = t(0xc994, 6)          # BombDropX
blast = t(0xccf2, 12); blast = blast[:blast.index(0xff)]
fall = t(0xbc5e, 2)           # BonusFallMoves
frag = sw(0xcf8c, 32)         # FragmentSpeeds

def num(x): return f'{x:.3f}'.rstrip('0').rstrip('.')
def speed(c): v = num(1 + c / 256); return v if '.' in v else v + '.0'
rows = ['| Round count | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |', '|---|' + '---|' * 8,
        '| Balls: top speed (`BallSpeedCap`) | ' + ' | '.join(speed(c) for c in cap) + ' |',
        '| Balls: first flashing slot (`BallPlainSlots`) | ' + ' | '.join(map(str, plain)) + ' |',
        '| Bombs: first interval, frames (`BombIntervalStart`) | ' + ' | '.join(map(str, interval)) + ' |']
byround = '\n'.join(rows)
shield = ['| Position | ' + ' | '.join(map(str, range(7))) + ' |', '|---|' + '---|' * 7,
          '| Shield X (`ShieldXTable`) | ' + ' | '.join(f'${v:02X}' for v in shield_x) + ' |',
          '| Shield Y (`ShieldYTable`) | ' + ' | '.join(f'${v:02X}' for v in shield_y) + ' |',
          '| Fighter X (`ShieldFighterX`) | ' + ' | '.join(f'${v:02X}' for v in fighter_x) + ' |']
shield = ['  ' + r for r in shield]        # inside a list item
vals = dict(
    BYROUND=byround, SHIELD='\n'.join(shield),
    STARTY=', '.join(f'${v:02X}' for v in start_y),
    SPEEDMIN=speed(min(cap)), SPEEDMAX=speed(max(cap)),
    PLAIN=', '.join(map(str, plain)), INTERVALS=', '.join(map(str, interval)),
    DROPX=', '.join(map(str, drop_x)),
    BLAST=f'`${blast[0]:02X}`-`${blast[-1]:02X}`', FALL=f'{fall[0]} or {fall[1]}',
    # FragmentSpeeds: 16 words added to the bomb's horizontal speed, then 16
    # vertical speeds (negative = up)
    FRAGDX=f'{num(min(frag[:16]) / 256)} to {num(max(frag[:16]) / 256)}',
    FRAGVY=f'{num(min(frag[16:]) / 256)} to {num(max(frag[16:]) / 256)}',
    CAPLAST=speed(cap[7]), CAPPREV=speed(cap[6]),
)
tpl = open(sys.argv[2]).read()
for k, v in vals.items(): tpl = tpl.replace('{{' + k + '}}', v)
assert '{{' not in tpl, 'unfilled placeholder'
sys.stdout.write(tpl)
