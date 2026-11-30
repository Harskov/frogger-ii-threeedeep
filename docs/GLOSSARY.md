# Glossary

The game keeps no identifiers. Its text is in its own character codes (letters from $1B for A, digits from $0A for 0).
The first rows are the game's own words, each with the code that writes it; the rest are the terms the pages use for
what the code does.

| Term | Meaning | Evidence |
|---|---|---|
| BERTHS | the word on the upper status row; before it `func_865F` writes the digit of the level's quota less the berths filled | `func_87D8`, `D_8F2A`+$4E9 |
| LEVEL | the word on the upper status row; after it `func_87D8` writes the digit `D_00A0` plus `D_00FC` plus one (in the demo, `D_0082` plus one) | `func_87D8`, `D_8F2A`+$4E9 and +$507 |
| TIME | the word on the upper status row; after it `func_63A9` draws the clock `D_00F7` as a bar | `func_87D8`, `func_63A9` |
| BONUS | the word on the lower status row; after it `func_8288` writes the four digits of `D_00EB`/`D_00EC` | `func_87D8`, `D_8F2A`+$4E3 |
| SUPER | written before BONUS when the places collected on screen 0 reach the level's figure, with 1500 on the bonus | `func_858D`, `D_8F2A`+$2D0 |
| KEY, JOYSTICK, KEYPAD | the demo's status row: KEY and a character before JOYSTICK or KEYPAD (`D_0081`), and KEY and a character before LEVEL | `func_87D8`, `D_8F2A`+$23, +$501 and +$507 |
| "GAME OVER" | the text `func_8123` writes to the lower status row when the tries in reserve `D_009C` fall below zero | `func_8123`, `D_8F2A`+$10C7 |
| screen | the value of `D_00A1` (0, 1 or 2): which tables `func_60B5` builds from and which display list interrupt it installs | `func_60B5`, `src/code_6000.s` |
| level | the value of `D_00A0` (0 to 5): it selects the row speeds and pieces `func_60B5` loads and the quota the tally compares. Once it is 5, a met quota adds one to `D_00FC` (up to 3) instead, which `func_60B5` adds to every moving row's speed; the status row shows the sum plus one | `func_60B5`, `func_63A9` |
| entry | an index into a table: a sound entry (`func_84AC`), an object entry 0 or 1 (`func_866E`), a block-copy list (`func_8018`) | `src/code_8018.s` |
| row | one of the eleven horizontally scrolling playfield rows, each two display lines, with a speed in `D_1C00`; a line scrolls through a 48-byte window and keeps what it shows twice, $30 apart | `func_63A9`, `func_80A5`, `func_80D2` |
| band | the stretch of screen between two display list interrupts; the screen's handler counts them in `D_00C7` | `func_8D33`, `func_8DEE`, `func_8E9A` |
| berth | one of the three places on row 0 of each screen that `func_8302` fills, a bit in `D_0098`-`D_009A`; the word is the status row's | `func_8302`, `func_83A8`, `func_87D8` |
| slot | a position in a player or missile page, the object's height on the screen: the X that `func_85F8`, `func_860D` and `func_8622` end a shape at | `src/code_8018.s` |
| shape | an entry of the word table at $8D03 that `func_85E0` looks up and `func_85F8`, `func_860D` and `func_8622` copy to a player or missile page | `src/code_8018.s` |
| tally | the countdown `D_00E8` after a filled berth, in which `func_63A9` moves the bonus `D_00EB`/`D_00EC` and the clock `D_00F7` into the score at `D_009D` | `func_63A9` |
| clock | `D_00F7`: $60 whenever a game starts, a try is lost or a tally ends, one less every 32 frames, drawn after TIME; a try is lost when it passes zero | `func_63A9` |
| score | the six decimal digits at `D_009D`-`D_009F`, shown on the lower status row without a label | `func_8226`, `func_824C` |
| bonus | the four decimal digits `D_00EC`/`D_00EB`, shown after BONUS and cleared whenever a screen is built | `func_8288`, `func_60B5` |
| try | what `func_8123` takes when `D_00E9` is set; `D_009C` holds the tries in reserve, drawn as one character 3 each, two bytes apart | `func_8123`, `func_80FB` |
| demo | the state with `D_0080` clear, in which the screens follow each other every 256 frames | `func_63A9`, `func_8835` |
| deferred vertical blank | the per-frame interrupt handler the BIOS runs through VVBLKD ($0204): `func_63A9`, or `func_877A` while a screen is built | `PLATFORM.md` |
| display list interrupt | an interrupt ANTIC raises at a marked display list line; the BIOS jumps through VDSLST ($0206) | `PLATFORM.md` |
| player-missile graphics | GTIA's four players and four missiles, drawn from the pages above PMBASE ($28 here: $2B00-$2FFF) | `CartridgeStart` |
| systematic name | a name with no evidence: `func_<addr>` for code, `D_<addr>` for data and RAM | `include/ram.inc` |
| checked name | a name a script checked against a fact of the code, listed with that fact in `docs/NAMES.md`. A function's says where it is installed (`CartridgeStart`, the start vector; `KeyboardImmediateHandler`, VKYBDI). For RAM, a register's name and role means a value moved at once between it and that register (`gPlayer0HorizontalPosition`: HPOSP0; `gCharacterBaseAddress`: CHBASE); `gPointer_<addr>` is the base of an indirect access and `gPointerHi_<addr>` the byte after it; `gCount_<addr>` bounds a loop; `gFlags_<addr>` is tested with a mask | `include/ram.inc`, `src/` |
