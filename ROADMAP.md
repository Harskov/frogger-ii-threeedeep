# Roadmap — Frogger II Threeedeep

The project serves four purposes — preservation, recompilation, porting and learning — and orders its milestones by what helps other people soonest. Each milestone's exit is a file or a record, not a judgment. Generated from `config/milestones.json` and the match records; never edited by hand.

| # | Milestone | Status | Exit judged on |
|---|---|---|---|
| M1 | Contributable | done | public-build.json ok=True; matched outside their unit: 0 |
| M2 | Identified | done | name pass closed: True; unlabelled game functions: 0; review pending: 0 |
| M3 | Platform boundary | done | 11/11 platform functions matched; PLATFORM.md present |
| M4 | Core | current | 43/43 core functions matched; FORMATS.md missing |
| M5 | Gameplay | done | 0/0 gameplay functions matched (no function carries the label) |
| M6 | Complete | done | 56/56 game functions matched; check ok=True |
| M7 | Documented | later | docs.py check on the tree as it stands: 7 gap(s), first: 56 matched function(s) without a purpose line: ['func_6000', 'func_6086', 'func_60B5', 'func_63A9', 'func_6F88']; last recorded ok=None (never run) |
| M8 | Behaviour-verified | not required | last behaviour compare ok=None at never |
| M9 | Reverse-engineered | done | names without checked evidence: 0; matches since the last name pass: 0; named types with two layouts: 0 |
| M10 | Designed | later | no design document yet |

Readability debt: 0 function(s) carry a `// !FAKE:` body and 0 carry a lint finding (see CONTRIBUTING.md); a pull request that replaces one with plain source that still matches is welcome.

Reverse-engineering debt: 0 name(s) wait for a fact a script can check (M9); [docs/NAMES.md](docs/NAMES.md) lists every name with its evidence.
