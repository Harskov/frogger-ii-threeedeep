# platform

The functions at the hardware boundary: the start vector, the interrupt handlers the game installs, and the functions
that write ANTIC's or GTIA's display registers. A `platform` label says which hardware a function touches, not what
most of it does: `func_60B5` and `func_63A9` carry most of the game ([architecture](ARCHITECTURE.md)). The registers,
the BIOS routine and the vectors are tabled in `PLATFORM.md`.

## Functions

- `func_6000`: the start vector. Clears the registers and zero page, installs the six interrupt vectors from
  `D_8F2A`+$14, sets up player-missile graphics (PMBASE $28, single-line) and the keypad interrupt, builds the
  bit-reversal table at `D_3000` and the mirrored shapes at $3100, and runs into `func_6086`.
- `func_60B5`: builds the screen `D_00A1` behind a blank display, installs its display list interrupt (`func_8D33`,
  `func_8E9A` or `func_8DEE`), shows the display list at `D_1E00` with VVBLKD at `func_63A9`, and idles, calling
  `func_8123` when `D_00E9` is set. It writes HPOSP0-HPOSM3, NMIEN, VDSLST, VVBLKD and SIZEM.
- `func_63A9`: the deferred vertical-blank handler of a running screen, every frame; it leaves through the BIOS at
  $FCB2. It reads TRIG0, RANDOM and the collision registers and writes the colours, CHBASE, HSCROL, CONSOL, HITCLR,
  the player positions and POKEY's channels 1 and 2.
- `func_877A`: the deferred vertical-blank handler while a screen is built: steps the tick `D_00E2`, plays the tune,
  sets CHBASE to $40 and silences channels 1 and 2, then leaves through the BIOS at $FCB2.
- `func_8D33`, `func_8E9A`, `func_8DEE`: the display list interrupts of screen 0, screen 1 and the screens past 1. Each
  call serves the next band `D_00C7` of the screen: its fine scroll from `D_0510` and colours from `D_048C` and
  `D_0480`; on some bands the character base, the background and the place and colour of players 2 and 3.
- `func_8F17`: the keypad interrupt (VKYBDI): when `D_00FE` is 2 or more it keeps the key code's low five bits in
  `D_00FF`, and it clears `D_00FE` either way.
- `func_82F6`: sets player 0 at the x `D_00E3` and player 1 eight colour clocks to its right (HPOSP0, HPOSP1).
- `func_866E`: starts object entry Y (0 or 1) at x $D0 (HPOSP2 plus Y) and a random row $8C-$9B, and draws its shape on
  the player 2 or 3 page.
- `func_871C`: draws the object at slot $32 on the player 2, 3 and missile pages, at double width (SIZEM) for shapes 5
  to 7, else shapes 8 to $0A at normal width.

## The display list and the bands

The screen's display list is in RAM at `D_1E00` (which of the block copies puts it there is not traced yet);
`func_80A5` and `func_80D2` (core) change its scan addresses to scroll the rows, and `func_60B5` adds a random amount
to two of its bytes (`D_1E19`, `D_1E1C`) when it builds a screen. Its interrupts mark bands down the screen, and the handler of the screen
counts them in `D_00C7`, which `func_63A9` resets to 0 every frame.

## Evidence

- The start vector: the cartridge's start vector points at `func_6000` (`docs/functions.tsv`).
- The handlers: `func_6000` and `func_60B5` store `func_63A9` and `func_877A` to VVBLKD, `func_60B5` stores
  `func_8D33`, `func_8E9A` and `func_8DEE` to VDSLST, and `D_8F2A`+$14 holds `func_8F17` for VKYBDI (`PLATFORM.md`,
  `src/code_6000.s`).
- The registers each function writes: the operands in `src/code_6000.s`, `src/code_8018.s` and `src/code_8D33.s`.
