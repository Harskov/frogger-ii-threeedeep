# core

The game's own logic: the functions that touch no audio or display register. Most are called from the vertical-blank
handler `func_63A9` or the screen builder `func_60B5` ([architecture](ARCHITECTURE.md)); each one's purpose line is in
`docs/functions.tsv`. The game keeps no names: what a RAM location is for is read from its use and, where the code
does not settle it, marked as a guess.

## Functions

**Game flow.** `func_6086` sets up a new game and runs into `func_60B5`; the vertical blank enters it when key code
$09 or $19 sets `D_0080`. `func_8123`, called by the idle loop of `func_60B5` when `D_00E9` is set, plays a three-frame
figure (pausing with the busy-wait `func_81A8`), takes one from `D_009C` and either rebuilds screen 1 or ends the game.
`func_8835` wraps the screen number `D_00A1` at 3 for the demo and rebuilds.

**Block copies.** `func_8018` runs the block-copy list for entry `D_00A1` from the three word tables at `D_8000`,
copying each entry with `func_8068`; `func_808A` clears a block, and `func_8844` uses it to clear $1F00-$2FFF before a
screen is built.

**Rows and the map.** The playfield is eleven rows, each two display lines of a 48-byte window into the map at $2000.
`func_80A5` and `func_80D2` step one line's scan address in the display list at `D_1E00` up or down by one byte within
its window, the coarse step of a row's scroll. `func_82E2` gives the player's row `D_00A2` from its y `D_00E4`;
`func_82C0` points `D_0092` at that row's line and returns the column for the x `D_00E3`; `func_82BA` returns the
character there. `func_853D` snaps `D_00E3` to the nearest column holding code $27 on the player's row; `func_858D`
clears that place, counts `D_053A`, adds 25 to the counter `D_00EB`/`D_00EC` (15 more at the entry's figure from
`D_8F2A`+$1D0) and starts a sound.

**Slots.** `func_8302` tests the character under the player on row 0: inside one of the screen's three position
ranges it fills that slot (a bit in `D_0098`, one more in `D_009B`, 1000 on the count) and draws its 3-by-4 block of
codes $1E-$23 through `func_83A8`; elsewhere it answers by screen or restarts at screen 0.

**The two-player figure.** Players 0 and 1 together draw a 22-row figure, its right half the mirrored copy
`func_6000` makes at $3100. `func_81B1` places it for the screen from tables in `D_8F2A`; `func_81EB` draws it at row
`D_00E4`, `func_81FE` erases it, and `func_820F` moves it to `D_008D`/`D_00AE` and redraws it. Its x position is set
by `func_82F6` (platform). That it is the player's figure follows from its moving with the stick and fire button in
`func_63A9`; what it depicts the code does not say.

**Objects on players 2 and 3 and the missiles.** `func_85E0` looks up shape A in the word table at $8D03 and its
length at $8D23; `func_85F8`, `func_860D` and `func_8622` copy it to the player 2, player 3 and missile pages (or erase
it when A's top bit is set). Built on them: `func_842B` (the object at slot $90, shapes $0B-$0F, flashing with sound
$0B while `D_00F5` is set) with `func_83F8`, which moves `D_00CA` back and forth by bit 7 of `D_0522`; `func_845A`
and `func_847F` (screen 1: a random `D_052A`, a lane `D_052C` of $68, $80 or $98, and the 15-byte shapes of entry
`D_0523`); `func_8637` (shape 2 moved to one of eight random slots); `func_86A9`, `func_86B7` (with its return
`func_86B6`) and `func_86EA` (the step, the two-frame animation and the erasing of the two entries `func_866E` starts);
`func_875A` (the last 16 less `D_0537` entries of three tables from slot $62); `func_86FC` (clears two bytes in four
map rows from the pointer `D_00E0`).

**Counters and the status rows.** `func_8226` adds `D_00BA`/`D_00BB` in decimal to the six-digit count at
`D_009D`-`D_009F` and runs into `func_824C`, which writes its digit codes to `D_1F2E`; probably the score. `func_8288`
writes the four digits of `D_00EB`/`D_00EC` to `D_1F4A`. `func_80FB` draws `D_009C` as code-3 pairs at `D_1F38`;
`func_865F` writes one digit at `D_1F02` from the table at $9F88 less `D_009B`; `func_87D8` fills the status rows at
$1F00 from tables in `D_8F2A`, the game's counters with `D_0080` set and the demo's lines otherwise.

**Input.** `func_6F88` reads the frame's direction from the keypad code or the analog stick ([architecture](ARCHITECTURE.md#input)).

## Not known yet

What the code-$27 places, the slots and the objects are in the game: the code tests and draws character codes and
shapes, and no string names them. The meaning of `D_053A`, `D_0537` and most other RAM locations is read from their
use only.

## Evidence

- The label: each of these functions touches no audio or display register (`a52.py names labels`; the evidence column
  of `docs/functions.tsv`).
- The calls: `func_8123` from `func_60B5`'s idle loop at `@L_6398`; `func_8835` and `func_6086` from `func_63A9`'s
  keypad and demo code (`src/code_6000.s`).
- The text: `func_8123` copies the nine bytes at `D_8F2A`+$10C7 ($21 $1B $27 $1F $00 $29 $30 $1F $2C, "GAME OVER" in
  the game's character codes, A = $1B) to `D_1F38` (`src/code_8018.s`).
- The tables and offsets named here are the operands in `src/code_8018.s` and `src/code_6000.s`.
