# IK+ scenery and the second code block

The second code block (`$187C8`-`$1C18D`, `src/game/module2.s`) has three
jobs:

* it brings the arena picture to life;
* it runs the little background gags;
* it holds the sprite and collision routines that the bonus rounds and hit
  effects use.

It also carries the German text tables. `Init` calls `SceneryInit` once, and
the VBlank interrupt calls `SceneryTick` every frame. Its variables are at
`$187C8`-`$18934`.

## The sea and the sun

`SceneryTickBody` animates the water every frame. The picture itself never
changes; these routines write bytes straight into both screens.

* **Wave phases.** `AnimateWaves` (every other frame) steps 21 phase
  counters (0-31), each at its own speed. `VaryWaves` changes those speeds
  slowly.
* **The sun's reflection.** `DrawSunReflection` redraws 21 lines under the
  sun (x 128-191, from line 78). Plane 1 is set and planes 2-3 take a pattern
  chosen by that line's wave phase, so the reflection shimmers.
* **Lights on the water.** `DrawWaterLights` sets 18 single bytes from
  the wave phases.
* **Glints.** `DrawGlints` flicks single bytes of light on and off at random
  spots on the sea.

## Background gags

`GagTick` runs one gag at a time, chosen by `GagState`:

| State | Routine | What it is |
|---|---|---|
| 0 | `GagIdle` | nothing running; picks the next gag |
| 1 | `GagBirdFly` | a bird flapping across the sky: one of four, 16x5 pixels, drawn from `BirdFrames` |
| 2 | `GagSpider` | a spider letting itself down on a thread from the gate's crossbar, pausing and climbing back |
| 3 | `GagCaterpillar` | a caterpillar inching along the path (12 frames) |
| 4 | `GagFishJump` | a fish jumping out of the sea (sprite-sheet frames at the top left) |
| 5 | `GagLeaf` | leaves drifting down from the tree on the right, leaving a trail of the last 16 positions |
| 6 | `GagPacMan` | Pac-Man |
| 7 | `GagPeriscope` | a periscope moving through the sea, near the sun's reflection |

![The gags, captured with tools/capture_gags.py](images/gags.png)

The pictures were captured by running the game in `tools/ikemu.py` (see `ATTRACT.md`).

`GagIdle` picks the next gag as follows:

* **When gags don't run.** There are none during the bonus rounds or name
  entry.
* **Typed words.** `PAC`, `PERI`, `FISH` or `BIRD` force that gag (see
  `KEYS.md`).
* **By chance.** Otherwise a new gag can start twice every 256 frames:
  * half the time a bird, spider, caterpillar or fish, with a start position and
    direction from `GagSetup`;
  * half the time `GagPickRare` uses `RareGagTable`: the leaf 13 times in 16,
    Pac-Man once and the periscope twice.

The gags draw over the screens directly. `RestoreBackground` and the
`Erase*` routines put the arena picture back from `ArenaPicture`.

## Sprite routines

All of these take an image from the sprite sheet. It is 16 pixels wide, with
four planes `$28` bytes apart and lines `$A0` apart. Colour 0 is transparent.

| Routine | Use |
|---|---|
| `DrawSprite` | d1 = x in pixels, d2 = y, d6 = lines, a1 = screen |
| `DrawSpriteW` | the same, x in 2-pixel units |
| `EraseSprite`, `EraseSpriteW`, `EraseSpriteB`, `EraseSpriteBW` | put the arena picture back under a sprite's outline |
| `DrawSpriteHit` | test an outline against the collision masks: d0 = fighters, d1 = other sprites |
| `EraseSpriteHit` | erase and test at once (d3, d4) |

`DrawSprite` has two options:

* **Clipping.** With a5 = 0 the sprite is clipped at the screen edges
  (`EdgeMaskLeft`/`Mid`/`Right`). With a5 = `$28` it is also masked by a
  1-plane scenery mask, so it passes behind the gate and the tree.
* **Erase list.** With d0 non-zero the sprite is listed for erasing
  (`DrawSpriteList`).

### Collision masks

The bonus rounds use pixel collisions:

* **Recording.** While `RecordFighterMask`/`RecordSpriteMask` are set, the
  fighter drawing routines OR each fighter's outline into
  `HitMaskFightersNext`. `DrawSprite` ORs its sprite's outline (the shield,
  the foot mark) into `HitMaskSpritesNext`.
* **Testing.** The masks swap with the screens (`$663C` table). A ball, bomb
  or fragment is tested against last frame's `HitMaskFighters` and
  `HitMaskSprites`.

That is how a ball can hit the shield rather than the fighter, and how a bomb
can only be kicked by the foot.
