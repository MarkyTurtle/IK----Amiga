# IK+ bonus rounds

Every third round is a bonus round (see `rounds.s`). The game alternates
between balls (`GS5_BonusBalls`, state 5) and bombs (`GS7_BonusBombs`,
state 7), starting with balls.

Only human players take part, one after the other: `BonusPlayer` starts at
fighter 1 and counts down to 0, and fighters with no player are skipped.
Each turn has two possible endings:

* the player survives every ball or bomb: a 5000-point bonus (`ScoreAdd = $50`,
  BCD hundreds) and message `$15`;
* the player is hit: the fighter falls (`BonusFallMove`) and the turn ends.

After the bonus round, `BallsRoundCount` or `BombsRoundCount` goes up by one
(0-7, then wrapping). The next round of the same kind is then harder, mostly:

| Round count | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---|---|---|---|---|---|---|---|
| Balls: top speed (`BallSpeedCap`) | 1.25 | 1.375 | 1.5 | 1.625 | 1.75 | 1.875 | 1.875 | 1.0 |
| Balls: first flashing slot (`BallPlainSlots`) | 4 | 3 | 3 | 4 | 2 | 1 | 0 | 1 |
| Bombs: first interval, frames (`BombIntervalStart`) | 150 | 120 | 90 | 50 | 50 | 50 | 50 | 25 |

(These tables are read from the game by `tools/gen_bonus_doc.py`, which writes
this file from `tools/bonus_doc.md.in`.) The eighth balls round is the odd one
out: its cap is 0, so the speed stops rising at 1.0 instead of
1.875, and that round is slower than the two before it.

![A one-player game, pause mode and both bonus rounds, captured with tools/capture_play.py](images/play.png)

## Shared object system

Both rounds move their objects with the same code, in the VBlank interrupt.
There are up to ten objects, each stored as a set of one-byte arrays indexed
by `ObjectIndex`:

| Array | Meaning |
|---|---|
| `ObjX` / `ObjXFrac` | X, 8.8 fixed point, 2-pixel units (on screen 3-`$B6`) |
| `ObjY` / `ObjYFrac` | height, 8.8; screen line = Y + `$60` |
| `ObjVX` / `ObjVXFrac` | horizontal speed |
| `ObjVY` / `ObjVYFrac` | vertical speed (down is positive) |
| `ObjGravity` | added to the vertical speed (fraction) each frame |
| `ObjFloor` | Y of the floor; the object bounces there |
| `ObjFlags` | `$01` in play, `$02` already scored, `$04` halve VX, `$08` halve VY on each bounce, `$20` alternate double and half VY on each bounce, `$10` halve next |
| `ObjType`, `ObjSpin` | picture and animation step |
| `ObjBounces` | bounce counter |
| `ObjScreenPtr`, `ObjShadowPtr` | where the object and its shadow were drawn, for erasing |

`MoveObject` applies gravity, moves the object, and bounces it off the
floor: the position is mirrored, `NegateVY` reverses the speed, and a bounce
sound plays. It removes an object that leaves the screen.

Collisions are pixel tests (`DrawSpriteHit`, `EraseSpriteHit` in the second
code block). Each object's outline is tested against masks of what the
fighter and the shield or foot mark drew the frame before, not against boxes.
See `SCENERY.md`.

## Balls (state 5)

The fighter stands in the middle with a shield. Balls bounce in from both
sides.

* **Shield.** `ShieldControl` reads the joystick (`ShieldJoyDir`, 8
  directions) and moves through `ShieldStates`. There are seven positions:
  shield high, middle or low, facing either way. Pushing the other way turns
  the fighter round. Each position sets the shield's X, Y and sprite, the
  fighter's frame and X:

  | Position | 0 | 1 | 2 | 3 | 4 | 5 | 6 |
  |---|---|---|---|---|---|---|---|
  | Shield X (`ShieldXTable`) | $58 | $58 | $58 | $58 | $68 | $68 | $68 |
  | Shield Y (`ShieldYTable`) | $20 | $35 | $4A | $35 | $20 | $35 | $4A |
  | Fighter X (`ShieldFighterX`) | $48 | $48 | $48 | $48 | $58 | $58 | $58 |

* **Launching.** `LaunchBall` adds `BallSpeed` to `LaunchTimer` each frame. At
  `$2C` it puts a ball in the first free slot 0-3 (slot 4 is the shield). Each
  ball:
  * starts at the left or right edge (random), at a random height from
    `BallStartY` ($20, $30, $40, $20, $30, $40, $20, $20);
  * moves towards the middle at `BallSpeed`, with gravity `BallGravity`.

  Each launch speeds things up:
  * `BallGravity` rises by 1 a ball, to `$38`;
  * `BallSpeed` starts at `$0.80` (half a unit a frame) and rises by 8/256 a
    ball, up to 1 + `BallSpeedCap[BallsRoundCount]`/256 (see the table above).
* **Ball kinds.** Slots from `BallPlainSlots[BallsRoundCount]` up
  (4, 3, 3, 4, 2, 1, 0, 1) get the flashing, skipping ball. It has flags `$31` and
  alternates high and low bounces. The others get a random type 0-7.
* **Deflecting.** A ball that touches the shield (`ObjHitShield`) plays a sound,
  reverses, and scores 100 (`AddScoreKeep`).
* **Getting hit.** A ball that touches the fighter (`ObjHitBody`) sets
  `BonusPlayerHit`. The shield flies away, the fighter falls the way the ball
  was going (`BonusFallMoves`: move 17 or 18), and `ThudOnLanding` plays the
  landing sound. Balls still in the air then bounce off him.
* **End.** After 64 balls (`BonusLaunched`), the round waits for the screen to
  empty (`ObjectsInPlay`) and pays the bonus.

`DrawBallShadows` draws a shadow under each ball, smaller the higher the ball
is (`ShadowShape`).

## Bombs (state 7)

The fighter moves with the normal joystick controls (`ReadPlayerInput`,
`AnimateFighter`). Bombs drop in from above. The round runs at `GameSpeed` 1,
and colour 1 of the game palette turns red (`$E00`) until it ends.

* **Dropping.** `DropBomb` counts `BombTimer` down. The reload value
  `BombInterval` starts at `BombIntervalStart[BombsRoundCount]`
  (150, 120, 90, 50, 50, 50, 50, 25 frames) and drops by 8 with each bomb, to 8.
  * A bomb goes into slot 0 or 1, but only if that slot and its fragment slots
    are empty.
  * The first six bombs fall at fixed places (`BombDropX`: 8, 7, 6, 12, 13, 14;
    X = value × 8 + 16); the rest at random places (values 3-18).
* **Fuse.** Each bomb steps through `BombStateTable`:

  | `BombState` | Routine | What happens |
  |---|---|---|
  | 1 | `BombLanded` | falls and bounces; waits `FuseLength` frames |
  | 2 | `BombFuse` | the fuse burns down (`FuseBurnt`, one step every 4 frames, 26 steps, `FuseSprites`) |
  | 3 | `BombPause` | a second wait of `FuseLength` |
  | 4 | `BombLastFuse` | the fuse burns to step 35 |
  | 5 | (drawn by `DrawBlasts`) | exploded: the blast, drawn with the blue fighter's frames `$49`-`$51` (`BlastFrames`) |
  | 6 | `FragmentFly` | a fragment flying out of the blast |

  `FuseLength` starts at `$30` and drops by 2 a bomb, to 4. From the 27th
  bomb it is 0, so the bomb explodes as soon as state 2 ends.
* **Kicking.** `DrawFootMark` puts a small mark at the fighter's foot on the
  low-kick or sweep frame, during the first three frames of the hold.
  `KickBomb` tests each bomb against it. A kicked bomb flies off the way the
  fighter faces and scores 100. It leaves the screen without exploding.
* **Exploding.** `ExplodeBomb` throws fragments with random speeds
  (`FragmentSpeeds`: -0.746 to 0.746 added to the bomb's horizontal speed, and a
  vertical speed of -3 to -1.5, up being negative): 4 of them, or 3 when the other bomb is still in play.
  They go into slots 2-5 for bomb 0 and 6-9 for bomb 1. A fragment that
  touches the fighter (`FragmentHitsPlayer`) knocks him down, away from it.
* **End.** After 32 bombs, the round waits for the screen to clear and pays
  the bonus.

## Odds and ends

* `HideFighters` and `BombsSetup` put every fighter on the blank frame
  `$57` before the round starts, so the fighters you don't control vanish.
* The bomb bodies and the fragments are not drawn in colours: `DrawBomb` and
  `DrawFragment` call `EraseSpriteB`, which clears the outline of the
  picture's plane 0 to colour 0 (black) in all four planes. Only the fuse is a
  normal sprite. `EraseSpriteHit` removes such a hole by ORing the arena
  picture back under the same outline, and tests it against the collision
  masks at the same time (`KickBomb`, `FragmentHitsPlayer`). `EraseSpriteBW`
  does the same without the test and is never called.
* The blast borrows the blue fighter's slot for a moment (`DrawBlast` saves
  and restores its frame, X, facing and mask recording) and is drawn by
  `DrawFighterBlue`, so it goes into the erase list like a fighter.
* `BombsFrame` keeps the player's `IdleCounter` under 16 every frame, so the
  trousers can't fall down in the bomb round.
* `DelayedSfx`/`DelayedSfxTimer` play a sound a few frames later; the VBlank
  routine counts them down.
* `PrintHexLong`/`Word`/`Byte` at `$C538` are unused debug routines left in
  the code. They print a number in hex with the score-digit routine.
