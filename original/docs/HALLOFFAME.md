# IK+ hall of fame and belts

## Who goes to the hall of fame

After each bout, `GS3_BoutOver` ranks the three fighters into `FirstPlace`,
`SecondPlace` and `ThirdPlace`. A human player who comes third is out. The
game goes to state 4 (`GS4_HallOfFame`) with `HofPlayer` set to that fighter.
When no player is out and the table is shown anyway, `HofPlayer` is `$80`.

Each player's game score is kept in `PlayerScores` (`$7D6`: player 1 at +0/+1,
player 2 at +3/+4). It is stored as four BCD digits counting hundreds, so
`$1250` means 125,000.

## The table

There are 51 entries. Entries 0-49 are the table itself; entry 50 holds the
newcomer. Each field is a 51-byte array, so the fields of one entry are `$33`
bytes apart:

| Array | Address | Field |
|---|---|---|
| `HofScoreHigh` | `$98E` | score, high BCD byte (hundreds) |
| `HofScoreLow` | `$9C1` | score, low BCD byte |
| `HofNewFlag` | `$9F4` | 1 = the entry just added |
| `HofInitial1`-`3` | `$A27`, `$A5A`, `$A8D` | three initials (font codes: ASCII - `$30`) |

On a cold start, `Init` fills the table:

* **Scores:** entry 0 has 10,000. Entries 1-50 count down from 9,900 to
  5,000.
* **Initials:** the 153 letters read in order spell a message:
  > WHY NOT TRY PRESSING THE ASTERISK KEY OR THE T KEY FOR TROUSERS TO DROP OR
  > THE S KEY FOR SHADOWS... MOST OF THE TWENTY CODES ARE FOUR LETTERS LONG FOR
  > EXAMPLE TRY TYPING FISH

  followed by `ADM` (Archer Maclean) repeated. See `KEYS.md` for the codes.

## Getting in

1. The player's score goes into entry 50, flagged in `HofNewFlag`.
2. If it beats entry 49 (`CompareHof`), `SortHof` sorts all 51 entries,
   highest first. It is a plain bubble sort; `SwapHof` swaps all six arrays.
   The flagged entry gives `HofNewPos`.
3. Message `$12` appears. The fighter stands to one side and the other two
   disappear.
4. `EnterName` takes three initials from that player's joystick
   (`ReadEntryJoystick`):
   * left/right step through the letters (`EntryChar` `$10`-`$2A`: `@` for a
     space, then A-Z), repeating every 5 frames;
   * fire, on release, takes the letter;
   * the cursor flashes, and `DrawEntryBorder` (run from VBlank while
     `BorderOn` is set) marches a ring of animated sprites round the box.

   Entry stops after three letters, or when `SlowTimer` reaches 10.
   `SlowTimer` counts once every 256 frames, so 10 is about 51 seconds.
   `EntryName` is then copied into the initials of entry `HofNewPos`.
5. The fighter bows (frames `$31`/`$30`), the table stays up, and the game
   goes to the title (state 8).

A score that does not get in gets message `$13`. Then, and at once for a
score of zero, message `$14` is shown, both players go back to computer
control, and the table is shown with `HofDemo`.

## Showing the table

`DrawHofTable` draws the header `POS NAME BELT SCORE` (`HofHeader`; German:
`HofHeaderGerman`). It then draws six rows from `HofTopRow`. Each row has:

* the position (BCD, through `PrintBCD`);
* the initials;
* the belt name for the score (`PrintBeltName`);
* the score with `00` after it.

`DrawCharAt` draws each character from the `Font`, in `CharColour` and with a
dark outline.

With no new entry, `HofDemo` runs a computer fight behind the table. The
list scrolls up from row 49 on its own. After that the cursor keys (scan codes
`$48`/`$50` in `LastKey`) scroll it by hand, until `SlowTimer` reaches 5.

## Belts

`BeltFromScore` counts how many of the 23 `BeltThresholds` a score reaches.
That count, 0-23, picks one of the 24 `BeltNames`:

| Belt | From score |
|---|---|
| WHITE 1, 2, 3 | 0, 6,000, 7,500 |
| YELLOW 1, 2, 3 | 10,000, 12,000, 15,000 |
| GREEN 1, 2, 3 | 18,000, 20,000, 24,000 |
| PURPLE 1, 2, 3 | 26,000, 30,000, 34,000 |
| BROWN 1, 2, 3 | 38,000, 43,000, 47,000 |
| BLACK 1-8 | 50,000, 55,000, 60,000, 67,500, 75,000, 85,000, 92,500, 100,000 |
| MEGAHERO | 125,000 |

The belt shows on the fighter as well. `SetBeltColours` sets each human
fighter's belt colour from his score, using `BeltColoursP1`/`P2`:

* white `$EEE`/`$CCC`;
* yellow `$EE0`/`$CC0`;
* green `$6E6`/`$0C0`;
* purple `$A0A`/`$E0E`;
* brown `$A40`/`$E86`;
* black `$000`.

A computer fighter's belt is red (`$C00`). Pressing HELP during a bout shows
each player's current belt (see `KEYS.md`).
