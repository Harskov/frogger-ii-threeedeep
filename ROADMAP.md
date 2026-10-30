# Roadmap — Frogger II Threeedeep

The project serves four purposes — preservation, recompilation, porting and learning — and orders its milestones by what helps other people soonest. Each milestone's exit is a file or a record, not a judgment. Generated from `config/milestones.json` and the match records; never edited by hand.

| # | Milestone | Status | Exit judged on |
|---|---|---|---|
| M1 | Contributable | current | public-build.json ok=None; matched outside their unit: 0 |
| M2 | Identified | later | name pass closed: False; unlabelled game functions: 55; review pending: 0 |
| M3 | Platform boundary | later | 0/0 platform functions matched (no function carries the label; the labels are not all written yet); PLATFORM.md missing |
| M4 | Core | later | 0/0 core functions matched (no function carries the label; the labels are not all written yet); FORMATS.md missing |
| M5 | Gameplay | later | 0/0 gameplay functions matched (no function carries the label; the labels are not all written yet) |
| M6 | Complete | later | 0/55 game functions matched; check ok=True |
| M7 | Documented | later | docs.py check ok=None (never run) |
| M8 | Behaviour-verified | not required | last behaviour compare ok=None at never |
| M9 | Reverse-engineered | later | names without checked evidence: 0; matches since the last name pass: no name pass closed; named types with two layouts: 0 |

Readability debt: 0 function(s) carry a `// !FAKE:` body and 0 carry a lint finding (see CONTRIBUTING.md); a pull request that replaces one with plain source that still matches is welcome.

Reverse-engineering debt: 0 name(s) wait for a fact a script can check (M9); [docs/NAMES.md](docs/NAMES.md) lists every name with its evidence.
