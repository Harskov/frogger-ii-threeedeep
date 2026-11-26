# Glossary

The game keeps no identifiers. Its text is in its own character codes (letters from $1B for A, digits from $0A for 0);
these are the terms the pages use for what the code does.

| Term | Meaning | Evidence |
|---|---|---|
| screen | the value of `D_00A1` (0, 1 or 2): which tables `func_60B5` builds from and which display list interrupt it installs | `func_60B5`, `src/code_6000.s` |
| entry | the value of `D_00A0` within a screen: it selects the row speeds and pieces `func_60B5` loads and the figures the tally compares | `func_60B5`, `func_63A9` |
| row | one of the eleven horizontally scrolling playfield rows, each two display lines of a 48-byte window, with a speed in `D_1C00` | `func_63A9`, `func_80A5`, `func_80D2` |
| band | the stretch of screen between two display list interrupts; the screen's handler counts them in `D_00C7` | `func_8D33`, `func_8DEE`, `func_8E9A` |
| slot (berth) | one of the three places on row 0 of each screen that `func_8302` fills, a bit in `D_0098`-`D_009A`; the status rows' header calls them BERTHS | `func_8302`, `func_83A8`, `func_87D8` |
| shape | an entry of the word table at $8D03 that `func_85E0` looks up and `func_85F8`, `func_860D` and `func_8622` copy to a player or missile page | `src/code_8018.s` |
| tally | the countdown `D_00E8` in which `func_63A9` moves the counter `D_00EB`/`D_00EC` and the timer `D_00F7` into the count at `D_009D` | `func_63A9` |
| demo | the state with `D_0080` clear, in which the screens follow each other every 256 frames | `func_63A9`, `func_8835` |
| "GAME OVER" | the text `func_8123` writes to the status rows when `D_009C` falls below zero | `func_8123` |
| deferred vertical blank | the per-frame interrupt handler the BIOS runs through VVBLKD ($0204): `func_63A9`, or `func_877A` while a screen is built | `PLATFORM.md` |
| display list interrupt | an interrupt ANTIC raises at a marked display list line; the BIOS jumps through VDSLST ($0206) | `PLATFORM.md` |
| player-missile graphics | GTIA's four players and four missiles, drawn from the pages above PMBASE ($28 here: $2B00-$2FFF) | `func_6000` |
| systematic name | a name with no evidence: `func_<addr>` for code, `D_<addr>` for data and RAM | `include/ram.inc` |
