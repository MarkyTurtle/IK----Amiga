"""A scripted play-through for the emulator checks (check_align.py, check_reloc_run.py).

play(a, f, off) is called before each frame f of a run that starts at power-on. It
covers the attract mode and demo, then a one-player game with joystick play, both
bonus rounds, pause mode and the FREZ code:

  frame 3400        F1: a one-player game
  3500 onwards      the joystick and fire button cycle through every direction
  while fighting    BoutsToBonus is held at 2, so every round after a bout is a bonus
                    round (balls and bombs alternate)
  5700, 5850        ARCH (a code word and its message), PAC (a background gag)
  6000, 6600        SPACE: pause mode (state 6, during a bout), then back
  9300              FREZ typed (PauseFlag), 9500 a key to carry on

off is how far the build's variables sit below the original's (0 for a build at $600,
$100 for one at $500), for the pokes.
"""
GAME_STATE, BOUTS_TO_BONUS = 0x678, 0x84d
F1, SPACE = 0x50, 0x40
RAW = {c: 0x10 + i for i, c in enumerate('QWERTYUIOP')}
RAW.update({c: 0x20 + i for i, c in enumerate('ASDFGHJKL')})
RAW.update({c: 0x31 + i for i, c in enumerate('ZXCVBNM')})
word = lambda w: [RAW[c] for c in w]
KEYS = {3400: [F1], 5700: word('ARCH'), 5850: word('PAC'), 6000: [SPACE], 6600: [SPACE],
        9300: word('FREZ'), 9500: [SPACE]}


def play(a, f, off=0):
    if f in KEYS:
        a.type_keys(KEYS[f])
    if f > 3500:
        a.joy[0] = [0, 8, 4, 1, 2, 9, 5, 6, 10][(f // 37) % 9]
        a.fire[0] = (f // 23) % 3 == 0
        if a.mem.r8(GAME_STATE - off) == 1:
            a.mem.w8(BOUTS_TO_BONUS - off, 2)
