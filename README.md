# Frogger II Threeedeep

[![Audit](https://github.com/Harskov/frogger-ii-threeedeep/actions/workflows/audit.yml/badge.svg)](https://github.com/Harskov/frogger-ii-threeedeep/actions/workflows/audit.yml)
[![Code](https://bytematch.dev/Harskov/frogger-ii-threeedeep.svg?label=Code&measure=matched_code_percent)](https://bytematch.dev/Harskov/frogger-ii-threeedeep)
[![Functions](https://bytematch.dev/Harskov/frogger-ii-threeedeep.svg?label=Functions&measure=matched_functions)](https://bytematch.dev/Harskov/frogger-ii-threeedeep)

A decompilation of Frogger II Threeedeep (Atari 5200). It builds the following file:

| File | SHA-1 | Size |
|---|---|---|
| `Frogger II - Threeedeep! (USA).a52` | `3d815594cf674694b04bb0ff90bf635d7d402fc2` | 16384 bytes |

**This repository contains no game assets**: no original file, no extracted asset, no decompiler output and no reference
P-code or assembly. Building it needs your own copy of the game. The source was written function by function, much of it
with AI assistance, and accepted only when the pinned toolchain rebuilt it to match the original; see
[How the source was made](#how-the-source-was-made-and-the-ai-disclosure).

## Building

1. Clone this repository.
2. Put your own copy of the cartridge at `orig/Frogger II - Threeedeep! (USA).a52` (its SHA-1 must be the one above).
3. `python3 configure.py` reassembles the image from `src/` with `tools/a52asm.py` (Python's standard library
   only; the source is in ca65's syntax) and runs `tools/check.py`, which
   compares it with your original byte for byte and prints `check: OK` when they agree.

## Progress

**56 of 56 game functions are matched** (6,688 of 6,688 bytes of code, 100.0 %). 2 of the matched and 2 of all game functions carry a name whose evidence a script checked; so do 56 of 209 globals the matched code reaches; 56 functions carry a subsystem label. Every name and its evidence: [docs/NAMES.md](docs/NAMES.md).

| Milestone | Status | Exit judged on |
|---|---|---|
| M1 Contributable | done | public-build.json ok=True; matched outside their unit: 0 |
| M2 Identified | done | name pass closed: True; unlabelled game functions: 0; review pending: 0 |
| M3 Platform boundary | done | 11/11 platform functions matched; PLATFORM.md present |
| M4 Core | done | 43/43 core functions matched; FORMATS.md present |
| M5 Gameplay | done | 0/0 gameplay functions matched (no function carries the label) |
| M6 Complete | done | 56/56 game functions matched; check ok=True |
| M7 Documented | done | docs.py check ok on the tree as it stands; last recorded ok=True (2026-12-09T15:46:26Z) |
| M8 Behaviour-verified | not required | last behaviour compare ok=None at never |
| M9 Reverse-engineered | done | names without checked evidence: 0; matches since the last name pass: 0; named types with two layouts: 0 |
| M10 Designed | current | GAME-DESIGN-DOCUMENT.md Final; gdd.py check ok=False; check stale: the facts, the tables' config or gdd.py changed since it ran, and the document fails the check now; written at 56 of 56 game functions matched; last name pass 2026-11-26T08:39:47Z; now 56 of 56 game functions matched; last name pass 2026-11-30T11:21:53Z; former names: 1; no audit recorded on this text (S14's closing `gdd.py check --run <run>`) |

The milestones and why they come in this order: [ROADMAP.md](ROADMAP.md).

The same reports are tracked on [ByteMatch](https://bytematch.dev/Harskov/frogger-ii-threeedeep): the report workflow uploads it on every push (`cart_report`).

## How the source was made, and the AI disclosure

The source here was written function by function and accepted only when the pinned toolchain rebuilt it to match the
original under the project's criterion (the compiled code must be byte for byte the original's). Much of it was drafted with AI assistance (Claude, and the
batch lane's models); every accepted function was rebuilt and compared by the tooling on the maintainer's machine, and
the commit that adds a function carries a credit line naming who wrote it (`Co-Authored-By: Claude <noreply@anthropic.com>`
for the operator's model, `Assisted-by: <model> (batch)` for the batch lane). A name — of a function, a type, a struct member
or a global — is written only after a script has checked each fact it cites against the code (a string, an SDK prototype, a
library symbol, a checked caller, what the matched code does with a member) and every word of the name against those facts;
otherwise the systematic placeholder stays. [docs/NAMES.md](docs/NAMES.md) lists every name with its evidence, so each one can
be checked again. Where the only source that matches is one a programmer would not have written, the function carries a
`// !FAKE:` comment that says what is forced and why, and [ROADMAP.md](ROADMAP.md) counts these functions under
"Readability debt".

## Platform: Atari 5200

The game is an Atari 5200 cartridge, written in 6502 assembly. `src/` holds that code in ca65's syntax, one file per stretch of code between two data blocks (`src/code_<address>.s`), each function beginning at its label; `include/atari5200.inc` names the console's registers (Atari's own names, as cc65 carries them) and `include/ram.inc` the RAM the code uses. A function is accepted when its source assembles to exactly the original's bytes at its address. Data blocks (pictures, tables, text) stay in your own copy of the cartridge: the build takes their bytes from it, except a pointer table, a fill run or the cartridge header written as source under `src/data/`. The rebuild must give an image byte-identical to your copy (`python3 configure.py`).


## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md): the layout, the toolchain, the naming rule, the readability lint and what the
maintainer's tooling does with a merged pull request.

## Layout

`src/` the source in the layout the toolchain consumes (one file per unit; a function not yet accepted is a reference
line) · `docs/` the architecture, the subsystem pages, the code map and `NAMES.md` (every name and its evidence), and the [game design document](docs/design/GAME-DESIGN-DOCUMENT.md) · `config/atari5200-ca65/` the toolchain pin and the
checksum · `symbols/` the symbol map with its evidence · `tools/` the contributor copies of the lint and the check ·
`progress/report.json` the progress report.

## License

The source in this repository is dedicated to the public domain under CC0 1.0 Universal (see LICENSE). The game itself is not
covered: nothing of it is here.
