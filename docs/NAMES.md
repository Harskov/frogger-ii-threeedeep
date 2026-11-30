# Names and their evidence — Frogger II Threeedeep

Every name in this repository that is not a placeholder, with the facts it stands on. A name is written only after a script has checked each cited fact against the code and every word of the name against those facts; this page lets anyone check them again. A placeholder (`func_00123456`, `unk_1C`, `D_00123456`) is a thing no checked fact names yet: it is better unnamed than named wrongly. Generated from the ledger at each publication; never edited by hand.

Classes of evidence:

- anchored — a fact in the artifact that carries the name (a string, an SDK prototype, a library symbol)
- propagated — a neighbour's checked name (a caller, a callee, a member assigned from another)
- behavioural — what the matched code demonstrably does (a mask test, a loop bound, a self-pointer); descriptive words only
- original — an identifier the artifact kept

| Named with checked evidence | Count |
|---|---|
| Game functions | 2 of 56 (54 placeholders, 0 awaiting evidence) |
| Functions, library included | 2 of 56 (54 placeholders, 0 awaiting evidence) |
| Types | 0 of 0 (0 placeholders, 0 awaiting evidence) |
| Members the matched code reaches | 0 of 0 (0 placeholders, 0 awaiting evidence) |
| Globals the matched code reaches | 56 of 209 (153 placeholders, 0 awaiting evidence) |

## Functions

| Function | Address or script | Class | Evidence |
|---|---|---|---|
| `CartridgeStart` | 0x6000 | anchored | the cartridge's start vector (GOCART) points at it — checked: the cartridge's start vector (GOCART) points at it |
| `KeyboardImmediateHandler` | 0x8F17 | anchored | its address is stored to VKYBDI — checked: its address is stored to VKYBDI |

## Globals

| Global | Address | Class | Evidence |
|---|---|---|---|
| `gCharacterBaseAddress` | 0x00FD | anchored | func_8D33: its value stored to CHBASE — checked: func_8D33 at $8D53: D_00FD's value stored to CHBASE |
| `gCount_A3` | 0x00A3 | behavioural | func_63A9: bound — checked: func_63A9: it bounds the loop at $6987 (compared) |
| `gCount_B4` | 0x00B4 | behavioural | func_60B5: bound — checked: func_60B5: it bounds the loop at $6264 (compared) |
| `gCount_CE` | 0x00CE | behavioural | func_63A9: bound — checked: func_63A9: it bounds the loop at $6F59 (compared) |
| `gCount_FA` | 0x00FA | behavioural | func_63A9: bound — checked: func_63A9: it bounds the loop at $67F3 (compared) |
| `gFlags_0522` | 0x0522 | behavioural | func_83F8: mask-test — checked: func_83F8: it is tested against $80 at $83F8 |
| `gFlags_052B` | 0x052B | behavioural | func_63A9: mask-test — checked: func_63A9: it is tested against $80 at $67C5 |
| `gFlags_F9` | 0x00F9 | behavioural | func_63A9: mask-test — checked: func_63A9: it is tested against $04 at $6C98 |
| `gPlayer0HorizontalPosition` | 0x00E3 | anchored | func_82F6: its value stored to HPOSP0 — checked: func_82F6 at $82F6: D_00E3's value stored to HPOSP0 |
| `gPlayer2HorizontalPosition_052C` | 0x052C | anchored | func_8E9A: its value stored to HPOSP2 — checked: func_8E9A at $8F09: D_052C's value stored to HPOSP2 |
| `gPlayer2HorizontalPosition_052E` | 0x052E | anchored | func_63A9: its value stored to HPOSP2 — checked: func_63A9 at $67AA: D_052E's value stored to HPOSP2 |
| `gPlayer2HorizontalPosition_0532` | 0x0532 | anchored | func_8D33: its value stored to HPOSP2 — checked: func_8D33 at $8D92: D_0532's value stored to HPOSP2 |
| `gPlayer2HorizontalPosition_053C` | 0x053C | anchored | func_8DEE: its value stored to HPOSP2 — checked: func_8DEE at $8E52: D_053C's value stored to HPOSP2 |
| `gPlayer2HorizontalPosition_0544` | 0x0544 | anchored | func_8DEE: its value stored to HPOSP2 — checked: func_8DEE at $8E77: D_0544's value stored to HPOSP2 |
| `gPlayer3HorizontalPosition_0521` | 0x0521 | anchored | func_8D33: its value stored to HPOSP3 — checked: func_8D33 at $8DA0: D_0521's value stored to HPOSP3 |
| `gPlayer3HorizontalPosition_0545` | 0x0545 | anchored | func_8DEE: its value stored to HPOSP3 — checked: func_8DEE at $8E7D: D_0545's value stored to HPOSP3 |
| `gPointerHi_84` | 0x0084 | behavioural | func_60B5: pointer — checked: func_60B5 at $6163 reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_86` | 0x0086 | behavioural | func_60B5: pointer — checked: func_60B5 at $61BF reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_88` | 0x0088 | behavioural | func_8068: pointer — checked: func_8068 at $806C reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_8F` | 0x008F | behavioural | func_63A9: pointer — checked: func_63A9 at $6980 reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_91` | 0x0091 | behavioural | func_6000: pointer — checked: CartridgeStart at $606A reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_93` | 0x0093 | behavioural | func_8018: pointer — checked: func_8018 at $8048 reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_95` | 0x0095 | behavioural | func_6000: pointer — checked: CartridgeStart at $6070 reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_97` | 0x0097 | behavioural | func_63A9: pointer — checked: func_63A9 at $697B reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_B1` | 0x00B1 | behavioural | func_60B5: pointer — checked: func_60B5 at $6259 reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_B3` | 0x00B3 | behavioural | func_60B5: pointer — checked: func_60B5 at $6261 reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_B7` | 0x00B7 | behavioural | func_60B5: pointer — checked: func_60B5 at $6257 reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_C1` | 0x00C1 | behavioural | func_60B5: pointer — checked: func_60B5 at $6120 reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_C4` | 0x00C4 | behavioural | func_63A9: pointer — checked: func_63A9 at $647F reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_D1` | 0x00D1 | behavioural | func_847F: pointer — checked: func_847F at $849D reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_D3` | 0x00D3 | behavioural | func_847F: pointer — checked: func_847F at $84A2 reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_D5` | 0x00D5 | behavioural | func_63A9: pointer — checked: func_63A9 at $6F3E reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_D7` | 0x00D7 | behavioural | func_63A9: pointer — checked: func_63A9 at $6F3A reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_D9` | 0x00D9 | behavioural | func_858D: pointer — checked: func_858D at $8590 reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_DB` | 0x00DB | behavioural | func_85F8: pointer — checked: func_85F8 at $8603 reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_E1` | 0x00E1 | behavioural | func_86FC: pointer — checked: func_86FC at $86FF reads through it (hi byte of a zero-page pointer) |
| `gPointer_83` | 0x0083 | behavioural | func_60B5: pointer — checked: func_60B5 at $6163 reads through it (lo byte of a zero-page pointer) |
| `gPointer_85` | 0x0085 | behavioural | func_60B5: pointer — checked: func_60B5 at $61BF reads through it (lo byte of a zero-page pointer) |
| `gPointer_87` | 0x0087 | behavioural | func_8068: pointer — checked: func_8068 at $806C reads through it (lo byte of a zero-page pointer) |
| `gPointer_8E` | 0x008E | behavioural | func_63A9: pointer — checked: func_63A9 at $6980 reads through it (lo byte of a zero-page pointer) |
| `gPointer_90` | 0x0090 | behavioural | func_6000: pointer — checked: CartridgeStart at $606A reads through it (lo byte of a zero-page pointer) |
| `gPointer_92` | 0x0092 | behavioural | func_8018: pointer — checked: func_8018 at $8048 reads through it (lo byte of a zero-page pointer) |
| `gPointer_94` | 0x0094 | behavioural | func_6000: pointer — checked: CartridgeStart at $6070 reads through it (lo byte of a zero-page pointer) |
| `gPointer_96` | 0x0096 | behavioural | func_63A9: pointer — checked: func_63A9 at $697B reads through it (lo byte of a zero-page pointer) |
| `gPointer_B0` | 0x00B0 | behavioural | func_60B5: pointer — checked: func_60B5 at $6259 reads through it (lo byte of a zero-page pointer) |
| `gPointer_B2` | 0x00B2 | behavioural | func_60B5: pointer — checked: func_60B5 at $6261 reads through it (lo byte of a zero-page pointer) |
| `gPointer_B6` | 0x00B6 | behavioural | func_60B5: pointer — checked: func_60B5 at $6257 reads through it (lo byte of a zero-page pointer) |
| `gPointer_C0` | 0x00C0 | behavioural | func_60B5: pointer — checked: func_60B5 at $6120 reads through it (lo byte of a zero-page pointer) |
| `gPointer_C3` | 0x00C3 | behavioural | func_63A9: pointer — checked: func_63A9 at $647F reads through it (lo byte of a zero-page pointer) |
| `gPointer_D0` | 0x00D0 | behavioural | func_847F: pointer — checked: func_847F at $849D reads through it (lo byte of a zero-page pointer) |
| `gPointer_D2` | 0x00D2 | behavioural | func_847F: pointer — checked: func_847F at $84A2 reads through it (lo byte of a zero-page pointer) |
| `gPointer_D4` | 0x00D4 | behavioural | func_63A9: pointer — checked: func_63A9 at $6F3E reads through it (lo byte of a zero-page pointer) |
| `gPointer_D6` | 0x00D6 | behavioural | func_63A9: pointer — checked: func_63A9 at $6F3A reads through it (lo byte of a zero-page pointer) |
| `gPointer_D8` | 0x00D8 | behavioural | func_858D: pointer — checked: func_858D at $8590 reads through it (lo byte of a zero-page pointer) |
| `gPointer_DA` | 0x00DA | behavioural | func_85F8: pointer — checked: func_85F8 at $8603 reads through it (lo byte of a zero-page pointer) |
| `gPointer_E0` | 0x00E0 | behavioural | func_86FC: pointer — checked: func_86FC at $86FF reads through it (lo byte of a zero-page pointer) |
