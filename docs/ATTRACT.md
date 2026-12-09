# IK+ title sequence and attract mode

State 8 (`GS8_Attract`) runs at start-up and after every game. It plays the
title sequence, then a demo game. The demo ends with the Top 50 table, and
then everything starts again.

![Key moments, captured with tools/capture_attract.py](images/attract_overview.png)

## Two things at once

The title sequence is split between the VBlank interrupt and the
foreground.

* **VBlank: the title steps.** `TitleSequenceTick` runs one entry of
  `TitleStepTable` every frame:
  * `TitleStep` is the current step;
  * `TitleStepFrames` counts frames within the step;
  * a step sets `TitleStepDone` when it has finished, and the next frame
    moves on.

  The palette for these screens is written straight to the colour registers
  from `PaletteWork`.
* **Foreground: the fighter echoes.** `GS8_Attract` draws the IK+ logo, then
  waits for `EchoesOn`, which step 13 sets. From then on it runs a computer
  fight between the three fighters every frame:
  * `SetDemoSkill` sets them to level 5;
  * their outlines are recorded into the collision-mask buffer (the same
    mechanism as the bonus rounds, see `SCENERY.md`);
  * `MakeBigEcho` and `MakeSmallEcho` shrink the outlines to half and a
    quarter width (`HalveWidth`) into a 16-frame history;
  * `DrawEchoes` draws 22 copies round the screen. Each copy has its own
    delay (`EchoDelay`), size (`EchoSize`), mirroring (`EchoMirror`, using
    `ReverseWord`) and position (`EchoScreenPos`). The overlapping
    single-plane copies give the rainbow effect.

  In the first 64 frames the fighters join in one at a time.

After the last step sets `TitleFinished`, `DemoCountdown` runs for 18 more
frames. `StartGame` then starts a demo game with no human players.

## The title steps

How each of these is drawn (copper wipe, sparkles, fades, the tile puzzle,
the split, the echoes) is in `TITLE_GFX.md`.

`TitlePicture` holds every piece of the title screens: the logo (top left),
the help page (top right), the credits, the "Software Studios" panel and the
music credit. The steps copy pieces of it into a 160x121 box in the middle of
the screen.

![Each title step, 20 frames after it starts](images/title_steps.png)

| Step | Routine | What happens |
|---|---|---|
| 0 | - | nothing |
| 1 | `TStep01_CopperSetup` | set up `CopperLogoBands`: ten palette bands of reds for the logo |
| 2 | `TStep02_RevealLogo` | the logo appears as the copper bands slide down the screen. 300 sparkles (`InitSparkles`, `MoveSparkles`) bounce over it in plane 3, and colour 13 runs through `SparkleColours`. After 300 frames the logo shimmers (`LogoShimmer1`/`2`) and the sparkles are re-aimed (`ShuffleSparkles`). Lasts 450 frames |
| 3 | `TStep03_Sparkles` | sparkles only, 5 frames |
| 4 | `TStep04_FadeToSparkles` | the logo fades out, leaving magenta sparkles (`FadePalette`) |
| 5 | `TStep05_FadeOut` | fade to black |
| 6 | `TStep06_ClearScreen` | clear the screen |
| 7 | `TStep07_DrawLogo` | draw the logo into the box (`DrawTitleLogo`) |
| 8 | `TStep08_DrawCredits` | merge the credits over it (`OverlayCredits`) |
| 9 | `TStep09_DrawMusicCredit` | merge "MUSIC BY DAVE LOWE" (`OverlayMusicCredit`) |
| 10-12 | `TStep10_Fade`... | fade the credit colours in, one group at a time |
| 13 | `TStep13_FadeIn` | fade in the dark red logo behind the credits; sets `EchoesOn` |
| 14 | `TStep14_Hold` | hold for 300 frames |
| 15-16 | `TStep15_Fade`, `TStep16_FadeLogo` | the logo fades away behind the credits |
| 17 | `TStep17_CreditsOnly` | redraw the credits without the logo (`CreditsOnly`, `SolidifyText`) |
| 18 | `TStep18_Hold` | hold for 50 frames |
| 19 | `TStep19_Fade` | dim the credits |
| 20 | `TStep_ClearBox` | clear the box |
| 21 | `TStep21_Wait` | wait 20 frames |
| 22 | `TStep22_SetupTiles` | choose a random stride from `TileStrides` (7, 37, 13 or 17) |
| 23 | `TStep23_TileReveal` | the "A Software Studios production in association with Marjacq Micros" panel appears one 16x13 tile at a time (60 tiles; `TileOrder`, or `TileOrderGerman`) |
| 24 | `TStep24_PanelEffects` | rows of the panel roll left or right, or slide up or down |
| 25 | `TStep25_Hold` | hold for 200 frames; the three IK+ coins cycle colours (`CycleCoinColours`) |
| 26-27 | `TStep26_SetupSplit`, `TStep27_SplitPanel` | the panel splits apart (`SplitRows`, `SplitColumns`) |
| 28 | `TStep_ClearBox` | clear the box |
| 29 | `TStep29_Wait` | wait 50 frames |
| 30 | `TStep30_DrawHelpPage` | draw the help page (`DrawHelpPage`) |
| 31 | `TStep31_HelpColours` | the help page's colours run through `HelpColourTable` (154 entries, 3 frames each) for about 18 seconds |
| 32 | - | end: `TitleFinished` |

The help page is the game's own key list: F1/F2 players, F3 music, F4
sound effects, F6-F10 speed, `+`/`-` volume, cursor keys scroll scores, `*`
ripple colour, S shadow colour, T trousers, P sound effects in pause mode, B
different shield, HELP belt colours, `????` lots of codes, GERM/UK, space
bar pause, fire buttons as F1/F2. It is signed "AM". See `KEYS.md`.

## The demo game

The demo is an ordinary game (state 1) with no human fighters. The top line
shows `DEMO` and a countdown in place of the clock. When it ends, the bout
is scored as usual (state 3). The hall of fame (state 4) then shows the Top 50
table, scrolling, over a computer fight (`HofDemo`), and the game returns to
state 8.

## Seeing it run: `tools/ikemu.py`

The pictures in these documents were made by running the game image in a
small emulator written for this project, `tools/ikemu.py`. It uses
`machine68k` (Musashi), installed with `pip install machine68k`. It supplies:

* 1 MB of RAM with the game loaded at `$600`, started at `Start`;
* custom registers that store writes and return the beam position,
  interrupt state and idle joystick/keyboard values on reads;
* one VERTB and one copper interrupt per frame (level 3);
* key presses through the CIA-A serial register, which `ReadKeyboard`
  polls (`type_keys`);
* `grab()`, which renders the screen through the copper list (colour changes
  and bitplane pointers per line). It uses a copy of memory taken when the beam
  reaches the end of the display, because after swapping screens the game may
  start drawing into the buffer that is still being shown; that is invisible
  on a real Amiga, but a grab taken at the end of the frame would catch it.
  The bitplane pointers follow the hardware order: `CopperGame` begins
  with fixed pointers to `$78000`, but the copper runs those moves at the top
  of the frame and the VBlank handler then writes `ScreenFront` into the
  registers itself (`SetBitplanePointers`), before the display starts. So when
  the CPU has set them that frame its values win. An earlier version let the
  copper list win, so every frame showing `$70000` was drawn from the hidden
  back screen, with holes where a gag had just been erased (see `SCENERY.md`).

It has no blitter (the game doesn't use one), no sound and no disk. It's
enough to watch the title sequence, the demo, typed codes and the gags, which
is how the gags in `SCENERY.md` were identified and how state 6 turned out to
be pause mode. `tools/capture_attract.py`, `tools/capture_gags.py` and
`tools/capture_play.py` (a one-player game, pause mode and both bonus rounds)
regenerate the pictures. The runs are
deterministic, so the frame numbers repeat.
