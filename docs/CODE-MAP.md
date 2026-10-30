# Code map

The cartridge image, $6000-$BFFF, in address order: each code unit's functions and each data block.
A function starts at the start vector, a JSR target, an interrupt vector the code sets, an added entry or another
function's branch target; a data block is bytes no path of the trace reached.

| Address | Name | Kind | Size (bytes) | File |
|---|---|---|---|---|
| $6000 | func_6000 | function | 134 | src/code_6000.s |
| $6086 | func_6086 | function | 47 | src/code_6000.s |
| $60B5 | func_60B5 | function | 756 | src/code_6000.s |
| $63A9 | func_63A9 | function | 3039 | src/code_6000.s |
| $6F88 | func_6F88 | function | 97 | src/code_6000.s |
| $6FE9 | D_6FE9 | data (bytes) | 4119 | — |
| $8000 | D_8000 | data (pointers) | 24 | — |
| $8018 | func_8018 | function | 80 | src/code_8018.s |
| $8068 | func_8068 | function | 34 | src/code_8018.s |
| $808A | func_808A | function | 27 | src/code_8018.s |
| $80A5 | func_80A5 | function | 45 | src/code_8018.s |
| $80D2 | func_80D2 | function | 41 | src/code_8018.s |
| $80FB | func_80FB | function | 40 | src/code_8018.s |
| $8123 | func_8123 | function | 133 | src/code_8018.s |
| $81A8 | func_81A8 | function | 9 | src/code_8018.s |
| $81B1 | func_81B1 | function | 58 | src/code_8018.s |
| $81EB | func_81EB | function | 19 | src/code_8018.s |
| $81FE | func_81FE | function | 17 | src/code_8018.s |
| $820F | func_820F | function | 23 | src/code_8018.s |
| $8226 | func_8226 | function | 38 | src/code_8018.s |
| $824C | func_824C | function | 60 | src/code_8018.s |
| $8288 | func_8288 | function | 50 | src/code_8018.s |
| $82BA | func_82BA | function | 6 | src/code_8018.s |
| $82C0 | func_82C0 | function | 34 | src/code_8018.s |
| $82E2 | func_82E2 | function | 20 | src/code_8018.s |
| $82F6 | func_82F6 | function | 12 | src/code_8018.s |
| $8302 | func_8302 | function | 166 | src/code_8018.s |
| $83A8 | func_83A8 | function | 80 | src/code_8018.s |
| $83F8 | func_83F8 | function | 51 | src/code_8018.s |
| $842B | func_842B | function | 47 | src/code_8018.s |
| $845A | func_845A | function | 37 | src/code_8018.s |
| $847F | func_847F | function | 45 | src/code_8018.s |
| $84AC | func_84AC | function | 145 | src/code_8018.s |
| $853D | func_853D | function | 80 | src/code_8018.s |
| $858D | func_858D | function | 83 | src/code_8018.s |
| $85E0 | func_85E0 | function | 24 | src/code_8018.s |
| $85F8 | func_85F8 | function | 21 | src/code_8018.s |
| $860D | func_860D | function | 21 | src/code_8018.s |
| $8622 | func_8622 | function | 21 | src/code_8018.s |
| $8637 | func_8637 | function | 40 | src/code_8018.s |
| $865F | func_865F | function | 15 | src/code_8018.s |
| $866E | func_866E | function | 59 | src/code_8018.s |
| $86A9 | func_86A9 | function | 13 | src/code_8018.s |
| $86B6 | func_86B6 | function | 1 | src/code_8018.s |
| $86B7 | func_86B7 | function | 51 | src/code_8018.s |
| $86EA | func_86EA | function | 18 | src/code_8018.s |
| $86FC | func_86FC | function | 32 | src/code_8018.s |
| $871C | func_871C | function | 62 | src/code_8018.s |
| $875A | func_875A | function | 32 | src/code_8018.s |
| $877A | func_877A | function | 23 | src/code_8018.s |
| $8791 | func_8791 | function | 71 | src/code_8018.s |
| $87D8 | func_87D8 | function | 93 | src/code_8018.s |
| $8835 | func_8835 | function | 15 | src/code_8018.s |
| $8844 | func_8844 | function | 20 | src/code_8018.s |
| $8858 | D_8858 | data (bytes) | 1243 | — |
| $8D33 | func_8D33 | function | 187 | src/code_8D33.s |
| $8DEE | func_8DEE | function | 172 | src/code_8D33.s |
| $8E9A | func_8E9A | function | 125 | src/code_8D33.s |
| $8F17 | func_8F17 | function | 19 | src/code_8D33.s |
| $8F2A | D_8F2A | data (bytes) | 4307 | — |
| $9FFD | D_9FFD | data (header) | 3 | — |
