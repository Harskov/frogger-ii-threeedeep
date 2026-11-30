# Platform boundary

What the game asks of the Atari 5200: the hardware registers and BIOS locations its code reads and
writes, the BIOS routines it calls or jumps to, and the interrupt vectors it points at its own code. A port or an
emulator provides these.

## Registers and BIOS locations

| Name | Address | Reads | Writes | Functions |
|---|---|---|---|---|
| VIMIRQ | $0200 | 0 | 1 | 1 |
| VVBLKD | $0204 | 0 | 2 | 1 |
| VDSLST | $0206 | 0 | 3 | 1 |
| HPOSP0 | $C000 | 0 | 3 | 3 |
| HPOSP1 | $C001 | 0 | 1 | 1 |
| HPOSP2 | $C002 | 0 | 11 | 6 |
| HPOSP3 | $C003 | 0 | 6 | 3 |
| HPOSM0 | $C004 | 0 | 3 | 1 |
| P0PF | $C004 | 4 | 0 | 1 |
| P1PF | $C005 | 4 | 0 | 1 |
| P3PF | $C007 | 1 | 0 | 1 |
| M0PL | $C008 | 2 | 0 | 1 |
| M1PL | $C009 | 2 | 0 | 1 |
| M2PL | $C00A | 1 | 0 | 1 |
| M3PL | $C00B | 1 | 0 | 1 |
| SIZEM | $C00C | 0 | 4 | 2 |
| P0PL | $C00C | 3 | 0 | 1 |
| P1PL | $C00D | 3 | 0 | 1 |
| P2PL | $C00E | 1 | 0 | 1 |
| P3PL | $C00F | 1 | 0 | 1 |
| TRIG0 | $C010 | 2 | 0 | 1 |
| COLPM2 | $C014 | 0 | 8 | 4 |
| COLPM3 | $C015 | 0 | 5 | 3 |
| COLPF0 | $C016 | 0 | 1 | 1 |
| COLPF1 | $C017 | 0 | 4 | 4 |
| COLPF2 | $C018 | 0 | 5 | 4 |
| COLPF3 | $C019 | 0 | 1 | 1 |
| COLBK | $C01A | 0 | 10 | 4 |
| PRIOR | $C01B | 0 | 1 | 1 |
| GRACTL | $C01D | 0 | 1 | 1 |
| HITCLR | $C01E | 0 | 4 | 4 |
| CONSOL | $C01F | 0 | 1 | 1 |
| DMACTL | $D400 | 0 | 1 | 1 |
| CHACTL | $D401 | 0 | 1 | 1 |
| HSCROL | $D404 | 0 | 4 | 4 |
| PMBASE | $D407 | 0 | 1 | 1 |
| CHBASE | $D409 | 0 | 8 | 5 |
| WSYNC | $D40A | 0 | 15 | 3 |
| VCOUNT | $D40B | 1 | 0 | 1 |
| NMIEN | $D40E | 0 | 5 | 2 |
| AUDF1 | $E800 | 0 | 2 | 2 |
| AUDC1 | $E801 | 0 | 5 | 3 |
| AUDC2 | $E803 | 0 | 4 | 3 |
| AUDF3 | $E804 | 0 | 1 | 1 |
| AUDC3 | $E805 | 0 | 3 | 2 |
| AUDF4 | $E806 | 0 | 1 | 1 |
| AUDC4 | $E807 | 0 | 4 | 2 |
| AUDCTL | $E808 | 0 | 1 | 1 |
| KBCODE | $E809 | 1 | 0 | 1 |
| RANDOM | $E80A | 12 | 0 | 7 |
| IRQEN | $E80E | 0 | 1 | 1 |
| SKCTL | $E80F | 0 | 1 | 1 |

## BIOS routines

| Address | Calls and jumps | Functions |
|---|---|---|
| $FCB2 | 2 | 2 |

## Interrupt vectors the game sets

| Vector | Handler |
|---|---|
| VVBLKD | func_63A9 |
| VVBLKD | func_877A |
| VDSLST | func_8D33 |
| VDSLST | func_8DEE |
| VDSLST | func_8E9A |
| VKYBDI | KeyboardImmediateHandler |
