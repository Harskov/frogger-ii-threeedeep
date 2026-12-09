# core

The game's own logic: the functions that touch no audio or display register. Most are called from the vertical-blank
handler `func_63A9` or the screen builder `func_60B5` ([architecture](ARCHITECTURE.md)); each one's purpose line is in
`docs/functions.tsv`. The image keeps no names: a RAM location named here carries a checked fact (`docs/NAMES.md`;
the name forms are in the [glossary](GLOSSARY.md)), and what the others are for is read from their use and, where the
code does not settle it, marked as a guess.

## Functions

**Game flow.** `func_6086` sets up a new game and runs into `func_60B5`; the vertical blank enters it when key code
$09 or $19 sets `D_0080`. `func_8123`, called by the idle loop of `func_60B5` when `D_00E9` is set, returns at once in
the demo. In a game it starts sound $0C, draws three frames of the two-player figure one after the other (`func_81A8`, a
busy-wait, holds each on the screen), takes one from the tries in reserve `D_009C` and either rebuilds screen 1 or ends
the game. `func_8835` wraps the screen number `D_00A1` at 3 for the demo and rebuilds. The changes of screen
are tabled on the [architecture](ARCHITECTURE.md#screen-changes) page.

**Block copies.** `func_8018` runs the block-copy list for entry `D_00A1` from the three word tables at `D_8000`,
copying each entry with `func_8068`; `func_808A` clears a block, and `func_8844` uses it to clear $1F00-$2FFF before a
screen is built.

**Rows and the map.** The playfield is eleven rows of two display lines each. The 22 lines start $60 bytes apart in the
map at $2000 and each scrolls through a 48-byte window: `func_80A5` and `func_80D2` step one line's scan address in the
display list at `D_1E00` up or down by one byte within its window, the coarse step of a row's scroll. A line shows 48
bytes from its scan address, so what scrolls is stored twice, $30 apart, in the line's $60 bytes. `func_82E2` gives the
player's row `D_00A2` from its y `D_00E4`; `func_82C0` points `gPointer_92` at that row's line and returns the column
for the x `gPlayer0HorizontalPosition`; `func_82BA` returns the character there. `func_853D` snaps
`gPlayer0HorizontalPosition` to the nearest column holding code $27 on the player's row; `func_858D` clears that place
on both of the row's lines, adds one to `D_053A` and 25 to the bonus `D_00EB`/`D_00EC`, and starts a sound. When the count reaches the level's figure at `D_8F2A`+$1D0 (18 while `D_00A0` is 0
to 2, 21 from 3) it adds 1500 more and writes SUPER before the word BONUS.

**Berths.** `func_8302` tests the character under the player on row 0: a code $09-$1D inside one of the screen's
three position ranges is a free berth, and it fills it (a bit in `D_0098`, one more in `D_009B`, 1000 on the score) and
draws its block through `func_83A8`: codes $1E-$20 on the row's upper line and $21-$23 on the lower, each written
twice, $30 apart. When `D_00A5` is set it also calls `func_858D`. When the character is not a free berth, the result
depends on the screen: on screen 0 `func_8302` returns 1 and on screen 2 it returns 3; on screen 1 it returns 0 over a
blank character (code 0), and over any other it sets `D_00A1` to 0 and jumps to `func_60B5`, which builds screen 0. Each
screen has three berths, nine in all; a level asks for 5 to 9 of them (`D_8F2A`+$105E).

**The two-player figure.** Players 0 and 1 together draw a 22-row figure, its right half the mirrored copy
`CartridgeStart` makes at $3100. `func_81B1` places it for the screen from tables in `D_8F2A`; `func_81EB` draws it at row
`D_00E4`, `func_81FE` erases it, and `func_820F` moves it to `D_008D`/`D_00AE` and redraws it. Its x position is set
by `func_82F6` (platform). That it is the player's figure follows from its moving with the stick and fire button in
`func_63A9`; what it depicts the code does not say.

**Objects on players 2 and 3 and the missiles.** `func_85E0` looks up shape A in the word table at $8D03 and its
length at $8D23; `func_85F8`, `func_860D` and `func_8622` copy it to the player 2, player 3 and missile pages (or erase
it when A's top bit is set). These functions draw through them:

- `func_842B` draws the object at slot $90 from shapes $0B to $0F. While `D_00F5` is set, its player 3 shape alternates
  between $0D and $0F every four ticks, and each $0F comes with a call for sound $0B.
- `func_8637` erases shape 2 and draws it again at slot $3E, $AE or $BE, picked at random from a table of eight.
- `func_86B7` switches one of the two entries that `func_866E` (platform) starts between shapes 0 and 1 each time the
  entry's timer runs out (`func_86B6` is its early return); `func_86EA` erases an entry's shape.

These do not use the shape table:

- `func_83F8` moves the x position `D_00CA` by one: up while bit 7 of `gFlags_0522` is set, from $CF on to $09, and down
  while it is clear, from $21 on to $E8.
- `func_845A` (screen 1) picks `D_052A` and player 2's x `gPlayer2HorizontalPosition_052C` ($68, $80 or $98) from one
  RANDOM read; `func_8E9A` writes that x to HPOSP2.
- `func_847F` (screen 1) copies the two 15-byte shapes of entry `D_0523` to the player 3 and missile pages.
- `func_875A` copies 16 less `D_0537` bytes of each of three tables to the player 2, 3 and missile pages, from slot $62
  down.
- `func_86A9` gives an entry a random step of 0 to -3.
- `func_86FC` clears two bytes of the map at the pointer `gPointer_E0`, on two display lines and in each line's second
  copy.

**Counters and the status rows.** The display list loads two status rows, at $1F00 above the playfield's lines and at
$1F28 below them. `func_87D8` fills them from tables in `D_8F2A`. In a game (`D_0080` set) the upper row reads BERTHS,
LEVEL and TIME: `func_865F` writes before BERTHS the digit of the level's quota less the berths filled `D_009B`, the
level's digit follows LEVEL, and `func_63A9` draws the clock's bar after TIME. The lower row holds the score, the tries
and the bonus: `func_8226` adds `D_00BA`/`D_00BB` in decimal to the six-digit score at `D_009D`-`D_009F` and runs into
`func_824C`, which writes its digit codes to `D_1F2E` (the rows give this figure no label; it takes 15 for a hop up that
starts above the line in `D_00A6`, which `func_81B1` sets when a screen is built and each paid hop moves up one row, 1000 for a berth, and the bonus and the clock at the tally); `func_80FB` draws the tries in reserve
`D_009C` at `D_1F38`, one code 3 each, two bytes apart; `func_8288` writes the four digits of `D_00EB`/`D_00EC` to
`D_1F4A`, after the word BONUS at `D_1F44`. Outside a game the upper row holds the demo's lines: KEY with JOYSTICK or
KEYPAD, and KEY with LEVEL and the starting level's digit.

**Input.** `func_6F88` reads the frame's direction from the keypad code or the analog stick ([architecture](ARCHITECTURE.md#input)).

## Not known yet

What the code-$27 places and the objects are in the game: the code tests and draws character codes and shapes, and no
string names them (the status rows name only the berths). The meaning of `D_0537` and most other RAM locations is read
from their use only.

## Evidence

- The label: each of these functions touches no audio or display register (the operands in `src/code_6000.s`
  and `src/code_8018.s`; the evidence column of `docs/functions.tsv` names the callers).
- The calls: `func_8123` from `func_60B5`'s idle loop at `@L_6398`; `func_8835` and `func_6086` from `func_63A9`'s
  keypad and demo code (`src/code_6000.s`).
- The text: `func_8123` copies the nine bytes at `D_8F2A`+$10C7 ($21 $1B $27 $1F $00 $29 $30 $1F $2C, "GAME OVER" in
  the game's character codes, A = $1B) to `D_1F38` (`src/code_8018.s`). Under the same codes the 24 bytes `func_87D8`
  copies from `D_8F2A`+$4E9 read " BERTHS   LEVEL    TIME ", the six from +$4E3 start with BONUS, and the five
  `func_858D` copies from +$2D0 read SUPER.
- The lines: the display list's load addresses ($2000, $2060, $20C0 and on, 22 of them) are the bytes of `D_8858` that
  `func_8018` copies to `D_1E00`, and `func_83A8` writes each line of a berth's block at Y and at Y plus $30.
- The tables and offsets named here are the operands in `src/code_8018.s` and `src/code_6000.s`.
