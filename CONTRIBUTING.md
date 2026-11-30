# Contributing to Frogger II Threeedeep

Pull requests are welcome on `src/`. The maintainer's tooling imports a merged pull request's source at the next run,
rebuilds it with the pinned toolchain and records a match only when the rebuilt code matches the original under the
project's criterion (the compiled code must be byte for byte the original's); a function that does not match stays as the reference line. Everything outside
`src/` (the documentation, the symbol map, shared headers) is generated from the maintainer's workbench, so a correction
there is welcome as an issue and is carried over by hand.

## The toolchain

a52asm 1; criterion `bytes`. `python3 configure.py` installs it from the pinned release into `tools/` and
`tools/check.py` compares the rebuilt artifact with your own original. No scratch from decomp.me or any other site is
copied here: the work is clean-room from the original file.

### Atari 5200 specifics

- `python3 configure.py` reassembles the cartridge from `src/` and your own copy at `orig/` and runs `tools/check.py`, which compares the two images byte for byte and names the first function that differs. `tools/lint_a52.py` is the lint the maintainer's tooling applies before accepting a function (`python3 tools/lint_a52.py src/...`).
- A unit file's `; @reference <name>` line marks a function not yet written; replace the line with the function's source (its label, its instructions) and keep every other line.
- The assembler follows ca65's rule for the address size: an operand known on an earlier line and below $100 takes the zero-page form. Where the original used an absolute instruction on a zero-page address, write `a:` before the operand (`sta a:D_0080`).
- Names: a function stays `func_<address>`, a data block `D_<address>` and a RAM location `D_<address>` until a name can be checked against the code (a string it shows, a named caller or callee). Comments say why, not what each instruction does.


## Naming

A name is written only with evidence a script can check (a string the function references, an SDK prototype a value is
passed to, a library symbol, a checked caller or callee, a member tested against a mask or bounding a loop); without it the
systematic name stays (it is better to leave it unnamed than name it wrongly). `docs/NAMES.md` lists every name with its
evidence, and the symbol map in `symbols/` carries it too. Original identifiers kept by the bytecode are names with evidence.
A pull request that names something states the facts; the maintainer's tooling checks them before the name is written.

## Readability

`python3 tools/lint_a52.py <file>` (the contributor copy of the project's lint) refuses decompiler temporaries and
artifacts, pipeline comments, debug leftovers, unexplained `!FAKE` markers and placeholders. Comments say why and what is
uncertain, at most three lines per function; they never narrate the code. One definition per type.

## Pull requests

Keep a pull request small: one subsystem or a handful of functions. Its title names the result a reviewer can see
("Match `func_00123456` and its two callers"), not the activity ("Camera work"). In a comment and in the description,
name the function or the variable that acts and say what it does in literal words ("reads", "adds", "calls"). The audit
workflow refuses any game-derived file. AI-assisted source is welcome when it meets the criterion and the lint; say so in the pull request.
