# Architecture

Frogger II: Threeedeep! is a 16 KB Atari 5200 cartridge on the two-chip board: the chips answer at $6000 and $8000 and
again at $4000 and $A000, and the source assembles the window $6000-$9FFF (`config/target.json`). The code is 56
functions in three units (`src/code_6000.s`, `src/code_8018.s`, `src/code_8D33.s`; `docs/CODE-MAP.md`) among five data
blocks, the last the 3-byte header (`assets/MANIFEST.json`). What follows is read from the matched source; each
function's purpose line is in `docs/functions.tsv`. The image keeps no names: a function or a RAM location carries one
only where a checked fact gives it (the start vector and the keypad vector for `CartridgeStart` and
`KeyboardImmediateHandler`; for RAM a register the value goes to, an indirect access, a loop bound or a mask test,
[glossary](GLOSSARY.md)), `docs/NAMES.md` lists each name with its fact, and the rest keep their systematic names
(`include/ram.inc`). Its status rows carry words of its own (BERTHS, LEVEL, TIME and BONUS among them), and the pages
use them for what they label ([glossary](GLOSSARY.md)); a reading the code does not settle is marked as a guess.

## Boot

`CartridgeStart` (the start vector) clears zero page and the POKEY, GTIA and ANTIC registers and copies twelve bytes from
`D_8F2A`+$14 to the BIOS's interrupt vectors at $0200 (VIMIRQ to VKYBDF). It turns on player-missile graphics (GRACTL 3,
PMBASE $28, the DMA shadow `D_0007` at $3E, single-line resolution), so the missiles are at $2B00 and players 0 to 3 at
$2C00-$2F00, and enables the keypad interrupt ($40 into `D_0000` and IRQEN). It builds a bit-reversal table at `D_3000`
and through it writes to $3100 a mirrored copy of the bytes at `D_8858`+$215, then sets `D_00A1` to 3 and runs the
block-copy list for that entry (`func_8018`). It runs on into `func_6086`, which clears zero page $83-$FF, sets the
starting values (screen `D_00A1` 1, the level `D_00A0` from `D_0082`, four tries in reserve in `D_009C`, the clock
`D_00F7` at $60), starts the tune (`D_008A`) and runs on into `func_60B5`.

## Screens and the idle loop

The game state is a screen number `D_00A1` (0, 1 or 2; the demo wraps it at 3) and a level `D_00A0` (0 to 5), which
selects the screen's tables. The status rows show the level as `D_00A0` plus `D_00FC` plus one after the word LEVEL
(`func_87D8`). `func_60B5` builds a screen behind a blank display: it points the display list shadow at a
one-instruction list and VVBLKD at `func_877A`, clears $1F00-$2FFF (`func_8844`), runs the screen's block-copy list
(`func_8018`), copies the screen's 8-byte blocks to their listed addresses (characters of the set at $1400,
`FORMATS.md`), loads the eleven row speeds into `D_1C00`, draws the screen's pieces into the map at $2000, and sets up
the screen's own objects and display list interrupt:

| `D_00A1` | Display list interrupt | Set-up calls |
|---|---|---|
| 0 | `func_8D33` | `func_842B`, `func_875A` |
| 1 | `func_8E9A` | `func_845A`, `func_847F` |
| 2 and up | `func_8DEE` | `func_866E` twice, `func_871C` |

It then shows the display list at `D_1E00`, points VVBLKD at `func_63A9`, enables the interrupts and loops forever:
whenever the handler sets `D_00E9`, the loop calls `func_8123` and clears it. `func_60B5` resets the stack on entry,
because every change of screen reaches it by `jmp`, several of them from inside the vertical-blank handler.

## Screen changes

A game starts on screen 1 (`func_6086`). Every change of screen is a `jmp` to `func_60B5` with a new `D_00A1`; the
source has six of them, and `func_6086` also runs on into `func_60B5` when a game starts:

| From | To | When | Where |
|---|---|---|---|
| 1 | 0 | on row 0, the character under the figure is neither blank nor a free berth | `func_8302` |
| 0 | 1 | the countdown `gCount_A3` ends with `D_00F5` clear. It starts at $15 when the figure on row 0 is not on a free berth, when on a lower row it touches no playfield and missiles 0 and 1 touch no player, and on row 5 while `D_0535` is 2 | `func_63A9`, `@L_6D87` and `@L_69A5` |
| 0 | 2 | the countdown ends with `D_00F5` set: on row 6 the figure touched player 2 or 3 while `D_00C2` was clear, which starts it at $40. The code runs on into `@L_6D72`, which sets it again to $15 when the figure touches no playfield and missiles 0 and 1 touch no player | `func_63A9`, `@L_6D60` and `@L_6993` |
| 2 | 0 or 1 | the figure reaches row $0A: 0 when it touches playfield there, else 1 | `func_63A9`, `@L_6C49` |
| any | 1 | the tally after a filled berth ends, with the clock back at $60 | `func_63A9`, `@L_6468` |
| any | 1 | a try is lost with one or more in reserve | `func_8123` |
| any | the next | in the demo, every 256 frames | `func_8835` |

The two rows from screen 0 share one `jmp`. While the countdown runs with `D_00F5` clear, the figure moves down one
scan line every other frame and is drawn one line shorter each time; with `D_00F5` set it is not drawn and the clock
stops.

## The frame: `func_63A9`

Nearly all the work happens in the deferred vertical-blank handler `func_63A9` (3,039 bytes), once per frame:

- the fixed colours and character base (CHBASE $18), and a step of the two-voice tune (`func_8791`);
- the tally `D_00E8`, which `func_8302` starts each time a berth is filled: while it runs, it moves the bonus
  `D_00EB`/`D_00EC` into the score at `D_009D` (`func_8226`), then counts the clock `D_00F7` down at two points a unit;
  at its end, when the berths filled `D_009B` equal the level's quota at `D_8F2A`+$105E (5, 6, 7, 8, 9 and 9), it clears
  the berths and advances `D_00A0` (up to 5, then `D_00FC` up to 3); either way it rebuilds screen 1 with the clock at
  $60;
- every fourth frame, the 25 colours behind the pointer `gPointer_C3` copied to `D_0480`, which the display list
  interrupts load band by band;
- the scrolling: each of the eleven rows with a nonzero speed in `D_1C00` (bit 7 the direction) adds it to its
  accumulator in `D_0500`; each overflow of 16 steps the row's fine scroll in `D_0510`, and four fine steps make a coarse
  step of the row's two display lines (`func_80A5` one way, `func_80D2` the other). When `D_00EA` is set the player on
  that row (`D_00A2`) is carried with it, and carrying past an edge sets `D_00E9`;
- the screen's own work, by `D_00A1` (the objects of the table above, the player's movement from `func_6F88`, the
  fire button TRIG0, the tests of `func_8302` and `func_853D`);
- in a game, the clock: `D_00F7` falls by one every 32 frames (not while `D_00F5` is set) and is drawn as a bar after
  the word TIME on the status rows (`D_1F00`+$1B, with character 2's shape at $1810 rewritten for the remainder); below
  zero it sets `D_00E9`;
- the keypad commands and the sound sequencer (below), and the exit through the BIOS at $FCB2.

`D_00E9` is set in three kinds of place: where the player's x position `gPlayer0HorizontalPosition` leaves its range
(about $29-$C7: carried by a row, drifting on screen 1, moving on screen 2); at `@L_6E19`, which each screen's tests of
the collision registers reach (P0PL, P1PL, P0PF, P1PF and P2PL: what the figure may touch differs by screen and row);
and when the clock passes zero. In a game, `func_8123` then draws three frames of the player's figure one after the
other, takes one from the tries in reserve `D_009C` (the count `func_80FB` draws) and either rebuilds screen 1 or, below
zero, ends the game with "GAME OVER" on the status rows. A game starts with `D_009C` at 4, and `func_63A9` adds one, up
to 6, at `@L_6BF2`.

## Game and demo

`D_0080` is set during a game. With it clear the handler counts `D_00F8` and, every 256 frames while no tune plays,
moves to the next screen with `D_00A0` at 5 (`func_8835`): an unattended demo cycling the three screens. The keypad
handler `KeyboardImmediateHandler` keeps the key code's low five bits in `D_00FF` (at most one key every two frames,
through `D_00FE`); the vertical blank reads it:

| Code | What the handler does |
|---|---|
| $09, $19 | sets `D_0080` and starts a game (`func_6086`) |
| $07 | toggles `D_0081`: `func_6F88` then reads the direction from the keypad instead of the stick |
| $03 | toggles `D_0082` between 0 and 2: the level a game starts at, shown as 1 or 3 |

Codes $07 and $03 also clear `D_0080`, so during a game they end it. The demo's status rows state both choices
(`func_87D8`): KEY, character $04 and JOYSTICK or KEYPAD by `D_0081`; KEY, character $35, LEVEL and the digit `D_0082`
plus one. The cartridge does not say which keys give these codes, and the shapes of characters $04 and $35 are the BIOS's
(`FORMATS.md`).

## Input

`func_6F88` gives the frame one direction bit in `gFlags_F9`: from `D_00FF` with `D_0081` set, else from the analog
stick's pot shadows (`$11`, `$12`), each tested against a low and a high edge in `D_0550` that follow the readings, up
to the limits at `D_6FE9`. The fire button is TRIG0, read in `func_63A9`.

## Sound

Two engines share POKEY. Channels 3 and 4 play the tune of `D_8F2A`+$49 (`func_8791`, one note every eight ticks while
`D_008A` is set; any effect stops it). Channels 1 and 2 play the effects: `func_84AC` starts entry A of the table at
`D_8858`+$78, and the end of `func_63A9` steps it every `D_00CD` frames, adding each byte of the entry's data to its
channel's frequency until a $80 ends it. See [audio](audio.md).

## Subsystems

- [audio](audio.md) — 2 function(s)
- [core](core.md) — 43 function(s)
- [platform](platform.md) — 11 function(s)

## Not known yet

What each screen shows and what its objects are: the code moves shapes on players 2 and 3 and the missiles, tests
character codes under the player and fills berths, but no string or table names the screens or the objects. The meaning
of most RAM locations is read from their use only. Which keypad keys give the four command codes is not in the
cartridge.
