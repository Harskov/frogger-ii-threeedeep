# platform

The functions at the hardware boundary: the start vector, the interrupt handlers the game installs, and the functions
that write ANTIC's or GTIA's display registers. A `platform` label says which hardware a function touches, not what
most of it does: `func_60B5` and `func_63A9` carry most of the game ([architecture](ARCHITECTURE.md)). The registers,
the BIOS routine and the vectors are tabled in `PLATFORM.md`.

## Functions

- `CartridgeStart`: the start vector. Clears the registers and zero page, installs the six interrupt vectors from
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
- `KeyboardImmediateHandler`: the keypad interrupt (VKYBDI): when `D_00FE` is 2 or more it keeps the key code's low
  five bits in `D_00FF`, and it clears `D_00FE` either way.
- `func_82F6`: sets player 0 at the x `gPlayer0HorizontalPosition` and player 1 eight colour clocks to its right
  (HPOSP0, HPOSP1).
- `func_866E`: starts object entry Y (0 or 1) at x $D0 (HPOSP2 plus Y) and a random height $8C-$9B, and draws its shape
  on the player 2 or 3 page.
- `func_871C`: draws the object at slot $32 on the player 2, 3 and missile pages, at double width (SIZEM) for shapes 5
  to 7, else shapes 8 to $0A at normal width.

## The display list and the bands

The screen's display list is in RAM at `D_1E00`: the first copy of every screen's block-copy list (`func_8018`) puts
the 79 bytes at the start of `D_8858` there, so each screen starts from the same list. It loads the upper status row at
$1F00, then 22 playfield lines at $2000, $2060, $20C0 and on, $60 bytes apart, then the lower status row at $1F28. The
table at `D_8858`+$4F gives, for each of the 22 lines, where its load address sits in the list (7, $0A, $0D and on to
$46). `func_80A5` and `func_80D2` (core) change these addresses to scroll the rows, and `func_60B5` adds a random
amount (0 to 31) to two of them (`D_1E19`, `D_1E1C`) when it builds a screen. The list's interrupts mark bands down the
screen, and the handler of the screen counts them in `D_00C7`, which `func_63A9` resets to 0 every frame.

While a screen is built the display list is the three bytes at `D_8F2A`+$106B ($41 $00 $20): one jump instruction and
no line, a blank screen.

## Evidence

- The start vector: the cartridge's start vector points at `CartridgeStart` (`docs/functions.tsv`).
- The handlers: `CartridgeStart` and `func_60B5` store `func_63A9` and `func_877A` to VVBLKD, `func_60B5` stores
  `func_8D33`, `func_8E9A` and `func_8DEE` to VDSLST, and `D_8F2A`+$14 holds `KeyboardImmediateHandler` for VKYBDI
  (`PLATFORM.md`, `src/code_6000.s`).
- The registers each function writes: the operands in `src/code_6000.s`, `src/code_8018.s` and `src/code_8D33.s`.
- The display list: the first source, destination and count of each screen's lists behind the pointers at `D_8000`
  are $8858, $1E00 and $4E (`func_8068` copies the count plus one); its bytes begin $70 $70 $C2 $00 $1F $10 $54 $00
  $20 $D4 $60 $20 and end $42 $28 $1F $41 $00 $20.
