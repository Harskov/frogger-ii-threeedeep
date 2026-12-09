# audio

POKEY's four channels, shared by two players: a tune on channels 3 and 4 and sound effects on channels 1 and 2. Two
functions carry the `audio` label; the effects' sequencer itself is the end of the vertical-blank handler `func_63A9`,
which carries the `platform` label.

## Functions

- `func_8791`: the tune. While `D_008A` is set, every eighth tick of `D_00E2` it takes the next byte of the list at
  `D_8F2A`+$49: the low nibble picks channel 3's pitch and the high nibble channel 4's (a negative byte silences channel
  4), both from tables in `D_8F2A`. A zero byte ends the list, clears `D_008A` and silences both channels. It is called
  every frame by both vertical-blank handlers (`func_63A9`, `func_877A`). Two places set `D_008A`: `func_6086` at the
  start of a game and `func_8123` at its end, beside "GAME OVER". The list is 113 bytes long, one for every eight ticks, its
  zero at `D_8F2A`+$BA. Every call of `func_84AC` that gets past its first test stops the tune and puts it back at its first
  note, so in a game it plays only until the first sound effect.
- `func_84AC`: starts sound entry A on channels 1 and 2. Outside a game (`D_0080` clear) it only stores a nonzero A in
  `D_00F1` and returns; entry 0 still starts. Otherwise an entry already playing (`D_00CB`) keeps the channels unless A
  is higher than its number in `D_00CC`; when A is higher, `func_84AC` silences channels 1 and 2 first. To start entry A
  it reads the entry's header from the table at `D_8858`+$78 into `D_00CD`-`D_00CF`, `D_00ED` and `D_00EF` (one byte per
  channel, `gCount_CE` of them), takes the step pointer `gPointer_D6` from `D_8F2A`+$106E and the starting frequency
  from `D_00F1` (when that is zero, from the entry's byte at `D_8858`+$65). Then, even when the entry already playing
  kept the channels, it clears `D_008A` and `D_008B` and silences channels 3 and 4: the tune stops. Its callers pass
  entries $00 to $12: `func_63A9` most of them ($08 while the clock is below $14, $0D and $0E during the tally),
  `func_60B5` $10, `func_8123` $0C, `func_8226` $11, `func_8302` $0F, `func_83F8` $02, `func_842B` $0B and `func_858D`
  $12 and $07. Which sound each entry is, the code does not say.

## The effects' sequencer

At the end of every frame `func_63A9` steps the entry `func_84AC` started: every `D_00CD` frames it reads the next
control byte through `gPointer_D6` (the channels' distortion and volume, with `D_00EF`) and, for each of the entry's
`gCount_CE` channels, adds the next data byte to the channel's frequency in `D_00DE` and writes AUDF1 or AUDF2. A data
byte of $80 ends the entry and silences channels 1 and 2.

## Evidence

- The labels: `func_8791` stores to POKEY's AUDC3, AUDC4, AUDF3 and AUDF4, and `func_84AC` to AUDC1 at $84C8
  (`docs/functions.tsv`).
- The entry numbers: the value loaded before each call of `func_84AC` in `src/code_6000.s` and `src/code_8018.s`
  (`func_858D` reaches it by `jmp` with $07). The table at `D_8858`+$78 holds 19 words, one per entry; entry 6's data
  is the first 20 bytes of `D_8F2A` and entry $11's is at `D_8F2A`+$104A.
- The tune's length: the bytes from `D_8F2A`+$49 to the first zero, at +$BA.
- The sequencer: `func_63A9` from `@L_6F28` to its `jmp $FCB2` (`src/code_6000.s`).
