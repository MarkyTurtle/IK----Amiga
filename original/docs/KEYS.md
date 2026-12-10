# IK+ keyboard commands and typed codes

## How keys are read

* **Reading the keyboard.** `ReadKeyboard` (VBlank) reads the CIA-A serial
  port. `KeyMap` turns each Amiga raw key code into the PC/Atari ST scan code
  the game was written for, for example `$3B` = F1 and `$48` = cursor up.
* **The key buffer.** `LastKey` (`$986`-`$989`) holds the last four keys,
  newest first. A key press shifts the buffer along. Its release sets bit 7
  of the newest key.
* **Matching words.** `KeyCommands` (VBlank) runs `PackLastKeys` each frame.
  That makes `LastKeys4` = the four keys as one long, the first typed in the
  top byte. A typed word is therefore matched while its last letter is still
  held: the first three bytes carry the release bit, the last does not.
  `FISH` is `$A1979F23`.

## Keys

The game's own help page (the last title screen, see `ATTRACT.md`) lists most of these.


| Key | Action |
|---|---|
| F1 / F2 | start a one- or two-player game; in the demo, fire on port 2 starts one player and fire on port 1 two |
| F3 | music on/off |
| F4 | sound effects on/off |
| F6-F10 | game speed 0-4 (`SpeedKeys`); the sprite sheet has the labels BORING, YAWN, NORMAL, SWIFT, TURBO |
| `=` or keypad `+` | music volume up |
| `-` or keypad `-` | music volume down |
| keypad `*` or `8` | next sea-ripple colour (`RippleColour`: `$C68`, `$26E`, `$E86`, `$4AE`) |
| S | shadow colour `$333`/`$444` (`ShadowColour`) |
| J | the judge's robe: plain or checked (`JudgeRobe`, frames `$46`/`$52` on) |
| T | (early rounds, in `NextMove`) the trousers fall down |
| B | (balls round) other shield picture (`AltShield`) |
| SPACE | pause mode (state 6, `GS6_PauseMode`): the fighters line up and do a kata; space or fire carries on |
| P | (in pause mode) sound effects for the kata on/off (`PauseSfx`) |
| HELP | (during a bout) message 0-3: demo mode, or each player's current belt |

## Typed words

| Word | Effect |
|---|---|
| FREZ | pause (`PauseFlag`); any key resumes |
| FAST | while the T is held, the music plays four times as fast (`MusicTick` three extra times a frame) |
| FILT | toggle the audio filter (CIA-A PRA bit 1, `FilterOff`) |
| PAC, FISH, BIRD, PERI | start one of the background gags (`GagPac`, `GagFish`, `GagBird`, `GagPeri`, run by the second code block) |
| TITL | restart from `Init` |
| GERM / UK | German / English text (`Language`) |

The 20 `CodeWords` work during a bout or the bout-over screen. Each one shows
a message (`ShowCodeMessage`, `CodeMessages[n + 4]`) for 250 frames at game
speed 2:

| Word | Message |
|---|---|
| ARCH | IK+ (C) 1988 ARCHER MACLEAN |
| FUCK, CUNT | TUT TUT ANY MORE OF THAT AND THE GAME WILL BE TOTALLY RESET |
| EDHK | WHY HAVE DAN AND MIKE BEEN LAZY RECENTLY |
| FOOK | NEVER MIND FOO: GOLFS ARNT SO BAD... |
| ANGL | WHY DIDNT I BUY PDS EARLIER... |
| SHAH | GO ON SHAHID: BUY ANOTHER COPY... |
| ANBK | FANCY ANOTHER TRIP TOO BLACKPOOL... |
| STEW | STRANGE PLACE TO KEEP THE PHONE: STEWART |
| TOTO | CHEERS TO ALL AT INTOTO |
| GPZP | GARY: ME OLD MATE: WHEN YAH COMING UP |
| GLZP | GARY: YOU WONT TELL ANYONE: WILL YOU.. |
| SIMR | SIMON: TYPE 'FREZ' TO TAKE PHOTOS |
| SUNL | SPECIAL HELLO TO SUE AND NEIL FROM ARCH |
| JACQ | WELL JACQUI: THATS ANOTHER ONE IN THE CAN... |
| SLAN | THIS IS AN EXAMPLE OF THE SHADOW SLANT |
| DATE | A.S. PRODUCTION VERSION 20TH DEC 1988 |
| WANK | SWEATY HANDS SLIP OFF JOYSTICKS |
| DICK | TITHEAD |
| JUMP | IK+ JUMPERS ARE AVAILABLE TO ORDER |

The two words marked in `CodeRude` add one to `RudeCount`. Typing one a second
time restarts the game (`Init`).

The text uses the game's font codes. `:` stands for a comma, `<` for a full
stop and `]` for an apostrophe. The messages are copied here with those
converted. Message 24, the last in the table, is "BUM COPY.....": the copy
protection's message, which also sets off a trap that wrecks the game. It can
never be shown, because the disk check that would trigger it is never called
(see "Copy protection" in `DISASSEMBLY.md`).
