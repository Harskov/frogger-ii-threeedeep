# Formats

What the code reads and writes, from the matched source (`src/`) and the data blocks (`assets/MANIFEST.json`). Each
section says what the code shows and what is not known.

## Save data

None. The cartridge is ROM (`config/target.json`), and every direct store in `src/` goes to RAM ($0000-$3FFF) or a
hardware register: nothing is kept across a power-off.

## Level data

A screen (`D_00A1`, 0 to 2) and an entry within it (`D_00A0`) select tables in `D_8F2A`, which `func_60B5` reads when it
builds the screen:

- `D_8F2A`+$865 (a byte per screen): the length in bytes of the destination list, two per block (18, 48 and 88: 9, 24
  and 44 blocks); `D_8F2A`+$859 (a word per screen): where the 8-byte blocks start; `D_8F2A`+$85F (a word per screen):
  the list of destination words. Every destination lies in the character set at $1400, which the display list
  interrupts alternate with the one at $1000 every 32 frames, so these blocks are the characters that differ between the
  two (Inferred: animation frames).
- `D_8F2A`+$543 (a word per screen, pointing to a word per entry): eleven row speeds; each nonzero one is added to
  `D_00FC` and stored in `D_1C00` (zero: a still row; bit 7: the direction).
- `D_8F2A`+$519 (a word per screen, pointing to a word per entry): the pieces drawn into the map at $2000. A piece is a
  shape pointer followed by placements. The shape's first byte gives its width less one (high nibble) and its further
  rows (low nibble; when nonzero, each row is also copied to the display line $30 on); its rows follow. A placement is
  a map address word, a repeat count and a step. A zero high byte ends the placements, a zero shape pointer the list.
  Map rows are $60 bytes apart, each row's two display lines $30 apart.
- `D_8F2A`+$F82 (a word per screen): the 25 colours `func_63A9` copies to `D_0480` every fourth frame.
- `D_8F2A`+$105E (a byte per entry): the slot count `func_63A9` compares with `D_009B` at the tally to advance the
  entry; `D_8F2A`+$1D0 (a byte per entry): the count of `D_053A` at which `func_858D` gives its larger bonus.

`func_8018` also copies blocks for the screen (and once at power-on, as entry 3) through the pointers at `D_8000`. The
screen's player-missile objects come from the shape tables at $8D03 and $8D23 (`func_85E0`) and the tables at $8B82,
$8B8E, $8C99, $8CB5 and $8CD3 (`func_847F`, `func_875A`).

## Asset formats

- `D_8000` ($8000, 24 bytes, pointers): three tables of four words, one word per entry 0 to 3, pointing to the lists of
  sources, of destinations and of 16-bit counts that `func_8018` copies; a zero count ends a list.
- `D_8858` ($8858, 1,243 bytes): the scan-address table at +$4F (`func_80A5`, `func_80D2`, `func_82C0`), the sound table
  at +$78 (`func_84AC`), the left halves of the two-player figure from +$215 (`func_6000`, `func_63A9`, `func_81B1`),
  its frames at +$2E4 and +$2EA (`func_8123`), and the objects' tables and shape pointers from +$2FE to +$4CB
  (`func_60B5`, `func_847F`, `func_875A`, `func_85E0`).
- `D_8F2A` ($8F2A, 4,307 bytes): the six interrupt vectors at +$14, the tune at +$49 (`func_8791`), the level tables
  above, the status-row contents (`func_87D8`), the slot pointers at +$61D and +$623 (`func_83A8`), and at its end the
  bytes the BIOS would read as the cartridge's name, which hold "GAME OVER" at +$10C7 in the game's character codes.
- `D_6FE9` ($6FE9, 4,119 bytes): the stick's four limits and four direction bits at its start (`func_6086`,
  `func_6F88`); the rest is not named in the code and not known.
- `D_9FFD` ($9FFD, 3 bytes, header): the year byte $FF, which makes the BIOS start the cartridge at once without its
  title screen, and the start vector $6000.
- Text and digits are character codes of the game's own font: digit n is $0A+n (`func_824C`, `func_8288`), and the
  letters run from $1B for A ("GAME OVER" above). The status rows' font is at $1800 (CHBASE $18 in `func_63A9`): the
  power-on copy list (entry 3 of `D_8000`) puts characters 0 to 3 there from $9E8C and the rest from the console's BIOS
  ($F850 for characters $04 to $33, $F818 for $35), which the cartridge does not hold.
- Graphics: players 0 to 3 at $2C00-$2F00 and the missiles at $2B00 (PMBASE $28, single-line, `func_6000`). The
  two-player figure is 22 rows; its right half is the left half mirrored through the bit-reversal table at `D_3000`
  (`func_6000`). The objects' shapes are copied last byte first (`func_85F8`, `func_860D`, `func_8622`).

## Evidence

- The level tables: `func_60B5` in `src/code_6000.s` (the operands `D_8F2A`+$519, +$543, +$859, +$85F, +$865 and
  +$F82, and the piece loop from `@L_61AC` to `@L_626C`).
- The block copies: `func_8018` in `src/code_8018.s` and `assets/MANIFEST.json` (`D_8000`, kind `pointers`).
- The text: the nine bytes at `D_8F2A`+$10C7 ($21 $1B $27 $1F $00 $29 $30 $1F $2C), which `func_8123` copies to the
  status rows.
