# Formats

What the code reads and writes, from the matched source (`src/`) and the data blocks (`assets/MANIFEST.json`). Each
section says what the code shows and what is not known.

## Save data

None. The cartridge is ROM (`config/target.json`), and every direct store in `src/` goes to RAM ($0000-$3FFF) or a
hardware register: nothing is kept across a power-off.

## Level data

A screen (`D_00A1`, 0 to 2) and a level (`D_00A0`, 0 to 5) select tables in `D_8F2A`, which `func_60B5` reads when it
builds the screen:

- `D_8F2A`+$865 (a byte per screen): the length in bytes of the destination list, two per block (18, 48 and 88: 9, 24
  and 44 blocks); `D_8F2A`+$859 (a word per screen): where the 8-byte blocks start; `D_8F2A`+$85F (a word per screen):
  the list of destination words. Every destination lies in the character set at $1400, which the display list
  interrupts alternate with the one at $1000 every 32 frames, so these blocks are the characters that differ between the
  two (Inferred: animation frames).
- `D_8F2A`+$543 (a word per screen, pointing to a word per level): eleven row speeds; each nonzero one is added to
  `D_00FC` and stored in `D_1C00` (zero: a still row; bit 7: the direction).
- `D_8F2A`+$519 (a word per screen, pointing to a word per level): the pieces drawn into the map at $2000. A piece is a
  shape pointer followed by placements. The shape's first byte gives its width less one (high nibble) and its further
  lines (low nibble; when nonzero, each line is also written $30 on, its second copy); its lines follow. A placement is
  a map address word, a repeat count and a step. A zero high byte ends the placements, a zero shape pointer the list.
  The eighteen words point to nine lists, three for each screen, of seven or eight pieces; they use 22 shapes, whose
  pointers all lie between `D_8F2A`+$3D6 and +$4D0.
- `D_8F2A`+$F82 (a word per screen): the 25 bytes `func_63A9` copies to `D_0480` every fourth frame. The display list
  interrupts read 24 of them, a COLPF1 and a COLPF2 value for each of twelve bands (`D_0480` and `D_048C`); the three
  lists lie 24 bytes apart.
- `D_8F2A`+$105E (a byte per level: 5, 6, 7, 8, 9, 9): the quota of berths `func_63A9` compares with `D_009B` at the
  tally to advance the level; `D_8F2A`+$1D0 (a byte per level: 18, 18, 18, 21, 21, 21): the count of `D_053A` at which
  `func_858D` adds 1500 to the bonus.

The map is 22 display lines, two to a row, $60 bytes apart from $2000 (the load addresses in the display list, and the
tables at `D_8F2A`+$5F1 and +$607). A line scrolls by moving its load address through a 48-byte window (`func_80A5`,
`func_80D2`) and shows 48 bytes from there, so a line that scrolls holds its 48 bytes twice, $30 apart.

`func_8018` also copies blocks for the screen through the pointers at `D_8000`, each list in this order: the display
list, 79 bytes from the start of `D_8858` to $1E00; the characters from `D_8F2A`+$629 to both sets, $1000 and $1400
(560 bytes for screen 0; screen 1 keeps the first $C8 bytes of them and takes 368 from +$8C2, screen 2 keeps the first
$48 and takes 648 from +$B22); and the screen's 24 colour bytes to `D_0480`. A fourth list, entry 3, runs once at
power-on and builds the status rows' font (below). The screen's player-missile objects come from the shape tables at
$8D03 and $8D23 (`func_85E0`) and the tables at $8B82, $8B8E, $8C99, $8CB5 and $8CD3 (`func_847F`, `func_875A`). Two
of the sixteen shape pointers at $8D03, entries $0B and $0C, point into the mirrored copy `CartridgeStart` makes at
$3100.

## Asset formats

- `D_8000` ($8000, 24 bytes, pointers): three tables of four words, one word per entry 0 to 3, pointing to the lists of
  sources, of destinations and of 16-bit counts that `func_8018` copies; a zero count ends a list.
- `D_8858` ($8858, 1,243 bytes): the display list at its start (79 bytes, copied to $1E00 for every screen); at +$4F
  the place in it of each of the 22 lines' load addresses (`func_80A5`, `func_80D2`, `func_82C0`); the sound entries'
  starting frequencies at +$65 and their pointers at +$78, 19 of each (`func_84AC`); the left halves of the two-player
  figure from +$215, 204 bytes to their $FF end (`CartridgeStart`, `func_63A9`, `func_81B1`), its frames at +$2E4 and
  +$2EA (`func_8123`), and the objects' tables and shape pointers from +$2FE to +$4CB (`func_60B5`, `func_847F`,
  `func_875A`, `func_85E0`).
- `D_8F2A` ($8F2A, 4,307 bytes): sound entry 6's data in its first 20 bytes, the six interrupt vectors at +$14, the
  tune at +$49 (`func_8791`, 113 bytes and a closing zero), the level tables above, the status-row contents
  (`func_87D8`), the berth pointers at +$61D and +$623 (`func_83A8`), and at its end the bytes the BIOS would read as
  the cartridge's name, which hold "GAME OVER" at +$10C7 in the game's character codes. At +$BB, between the tune's
  zero and the level tables, are 27 bytes of ASCII that no instruction reads: `@ 1984 PARKER BROTHERS -LMG`.
- `D_6FE9` ($6FE9, 4,119 bytes) has three parts. Its first eight bytes are the stick's four limits and four direction
  bits (`func_6086`, `func_6F88`). The next 15 are ASCII, ` Larry Gelberg `, which no instruction reads. The last
  4,096, $7000-$7FFF, repeat $6000-$6FFF byte for byte: the code of `src/code_6000.s`, the eight table bytes and the
  text again. No operand in `src/` addresses $6FF1-$7FFF, and no pointer in the tables named on this page leads there.
- `D_9FFD` ($9FFD, 3 bytes, header): the year byte $FF, which makes the BIOS start the cartridge at once without its
  title screen, and the start vector $6000.
- Text and digits are character codes of the game's own font: digit n is $0A+n (`func_824C`, `func_8288`), and the
  letters run from $1B for A ("GAME OVER" above). The status rows' font is at $1800 (CHBASE $18 in `func_63A9`): the
  power-on copy list (entry 3 of `D_8000`) puts characters 0 to 3 there from $9E8C and the rest from the console's BIOS
  ($F850 for characters $04 to $33, $F818 for $35), which the cartridge does not hold. So character c from $04 to $33
  has the shape of the BIOS's eight bytes at $F850 + 8 × (c − 4).
- The texts, all in `D_8F2A` and all copied to the status rows at $1F00:

  | Offset | Bytes | Reads | Copied by, to |
  |---|---|---|---|
  | +$23 | 11 | JOYSTICK (bit 7 set) | `func_87D8`, `D_1F09`, in the demo while `D_0081` is clear |
  | +$2E | 11 | KEYPAD (bit 7 set) | `func_87D8`, `D_1F09`, in the demo while `D_0081` is set |
  | +$2D0 | 5 | SUPER (bit 7 set) | `func_858D`, `D_1F3F` |
  | +$4E3 | 6 | BONUS and character $14 | `func_87D8`, `D_1F44`, in a game |
  | +$4E9 | 24 | BERTHS, LEVEL and TIME | `func_87D8`, `D_1F03`, in a game |
  | +$501 | 7 | KEY and character $04 | `func_87D8`, `D_1F02`, in the demo |
  | +$507 | 18 | KEY, character $35 and LEVEL | `func_87D8`, `D_1F15`, in the demo |
  | +$10C7 | 9 | GAME OVER | `func_8123`, `D_1F38` |
- Graphics: players 0 to 3 at $2C00-$2F00 and the missiles at $2B00 (PMBASE $28, single-line, `CartridgeStart`).
  The two-player figure is 22 rows. Its right halves are the left halves mirrored through the bit-reversal table at
  `D_3000` (`CartridgeStart`): a frame that faces up or down pairs a left half with its own mirror, a frame that faces
  left or right with the mirror of another (the pointer tables at `D_8858`+$48B and +$49B, `func_63A9`). The objects'
  shapes are copied last byte first (`func_85F8`, `func_860D`, `func_8622`).

## Evidence

- The level tables: `func_60B5` in `src/code_6000.s` (the operands `D_8F2A`+$519, +$543, +$859, +$85F, +$865 and
  +$F82, and the piece loop from `@L_61AC` to `@L_626C`).
- The lines: the display list at `D_8858` loads $2000, $2060, $20C0 and on (its bytes $54 $00 $20, $D4 $60 $20,
  $54 $C0 $20), and `func_83A8` in `src/code_8018.s` writes each line of a berth's block at Y and at Y plus $30.
- The second half of `D_6FE9`: in the original, the 4,096 bytes from file offset $1000 equal the 4,096 from offset 0
  (the image starts at $6000).
- The block copies: `func_8018` in `src/code_8018.s` and `assets/MANIFEST.json` (`D_8000`, kind `pointers`).
- The text: the nine bytes at `D_8F2A`+$10C7 ($21 $1B $27 $1F $00 $29 $30 $1F $2C), which `func_8123` copies to the
  status rows.
