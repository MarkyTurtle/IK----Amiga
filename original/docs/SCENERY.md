# IK+ scenery and the second code block

The second code block (`$187C8`-`$1C18D`: `src/game/scenery.s`, `gags.s`, `german.s` and
`sprites.s`) has three jobs:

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
* **Waves on the shore.** `DrawWaterLights` redraws 18 bytes along the two
  shorelines: 10 running up the left shore (x 8-88, lines 89 to 80) and 8 down
  the right (x 216-304, lines 80-88). Each byte's pattern comes from a wave
  phase, so the edge of the water laps in and out; a pattern of 0 leaves the
  shore bare. It writes only to the screen being shown (`ScreenFront`).
* **Glints.** `DrawGlints` draws the short light dashes on the sea, straight
  into both screens. Each glint is a byte whose pattern also comes from the wave
  phases and comes in a mirrored pair, one on the left of the sea and one on the
  right. When its pattern falls to 0 the glint is gone, and it moves to a new
  spot picked from a table of 64 (`FrameCounter` plus a wave phase).

So the dashes in the bottom-left of the sea come and go by design: at some
moments a glint pair is fading out or has just moved, and that corner is
empty. Counting changed pixels in that corner over 60 frames of the demo gave
between 22 and 48, never none, changing every other frame as the waves step.

The water effects are drawn only into the screen being shown, while the
fighters are drawn into the back screen and the two are swapped. So the back
screen's reflection is always a frame or more out of date, and it can have a
hole in it: a gag remembers where it was drawn as an absolute screen address,
and if the screens have swapped since then, its erase (`RestoreBackground`,
which copies the clean arena picture back, with no reflection in it) lands on
the back screen. The periscope does this at the lower left of the reflection.
None of it is ever seen, because when that screen comes to the front the
next VBlank redraws the reflection before the beam reaches it. (Early
screenshots from `tools/ikemu.py` showed these holes because it displayed the
wrong screen; see `ATTRACT.md`.)

## Background gags

`GagTick` runs one gag at a time, chosen by `GagState`:

| State | Routine | What it is |
|---|---|---|
| 0 | `GagIdle` | nothing running; picks the next gag |
| 1 | `GagBirdFly` | a bird flapping across the sky: one of four, 16x5 pixels, four wing frames each (`BirdFrames`), in colour 0 or 1 |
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
  * half the time a bird, spider, caterpillar or fish. A random 0-31 picks it: bits 3-4
    the gag (`GagPickGag`) and bits 0-2 one of its eight variants. The variant's start
    position comes from `GagStartX` and `GagStartY`, and for the bird and spider their
    colour from `GagStartColour` (`GagColour`: 0 = black, otherwise colour 1). The
    caterpillar goes through its eight paths in turn (`CaterpillarPath`) instead;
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
| `EraseSprite`, `EraseSpriteW` | put the arena picture back under a sprite's outline (all four planes OR-ed) |
| `EraseSpriteB` | clear the outline of the picture's plane 0 to colour 0: the black bomb bodies and fragments |
| `EraseSpriteBW` | never called: OR the arena picture back under a plane-0 outline |
| `DrawSpriteHit` | test an outline against the collision masks: d0 = fighters, d1 = other sprites |
| `EraseSpriteHit` | undo an `EraseSpriteB` hole (OR the arena back under the outline) and test it at once (d3, d4) |

`DrawSprite` has two options:

* **Clipping.** With a5 = 0 the sprite is clipped at the screen edges
  (`EdgeMaskLeft`/`Mid`/`Right`). With a5 = `$28` it is ANDed instead with
  `SceneryMask` (`$1A328`): 1 bit per pixel, 40 bytes a line, for screen
  lines 16-118, set where sky or sea shows and clear where the gate, the
  tree or the land is in front. So the bird, the fish and the periscope pass
  behind the scenery. The code points 4 bytes before the mask, into the end
  of `ErasePeriscope`; those bytes are line 16's left 32 pixels, never drawn
  over.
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
