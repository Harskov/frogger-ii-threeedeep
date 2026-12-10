#!/usr/bin/env python3
"""lint_a52.py — the readability lint of an Atari 5200 source tree (src/**/*.s and include/*.inc in ca65's syntax).

    python3 lint_a52.py [--target SLUG|--repo PATH] [FILES…] [--json]

Errors: syntax-error (a line a52asm does not read: an unknown instruction or directive, an operand it cannot parse),
draft-unreviewed (the line `; draft: <fn> (disassembly, unreviewed)` prepare puts above a draft's label: the operator removes
it once the text is reviewed), process-comment (a `;` note naming the pipeline: a run, an attempt, a match score, a tool, a
script, a knowledge file, or saying `matched`; the game's own scoring passes), trace-leftover (a `.out`, `.warning` or `.error`
directive, which prints while assembling and is no part of the original), incbin-in-source (an `.incbin`, or an `.include` of
anything but a header under include/: the original's bytes are no source), fake-body-unexplained (a `!FAKE` note without what
the author would have written), placeholder-left (TODO, FIXME, XXX or ??? in a note). Advisories: fake-body,
numeric-address (an absolute operand written as a four-digit number: a register mirror, the BIOS, or an address still to
name), bios-shadow-name (an operand that writes one of the BIOS's zero-page locations, $00 to $18, by the include's shadow name:
a game may take that page for its own, so the source writes `D_0008`, not `PCOLR0`, in every function), bytes-in-code (four or more
`.byte` lines in a row inside a function: code the trace did not reach, or a table to name), long-function (more than 200
instructions). Without FILES: every src/**/*.s under the repository (or the current folder). Exit 0 no error, 1 an error,
2 usage. The same file is the public tree's tools/lint_a52.py (it needs a52asm.py beside it, nothing else).
"""
import argparse
import json
import os
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import a52asm as asm  # noqa: E402

# a score is the pipeline's in its own forms only: 100, a decimal or a percentage after `score`, not followed by points, per,
# for or each. The game's own scoring is a note's business (`score 10 per dot`: remediation-107, pack-atari#7)
PROCESS = re.compile(r"\b(run \d{4}-\d{2}-\d{2}|attempt[- ]\d+|matched\b|normali[sz]ers?\b|friction|F-\d+\b|K\d-|"
                     r"scor(?:e|ed)\s*(?:at\s+)?[:=]?\s*(?:100(?:\.0+)?|\d{1,2}\.\d+|\d{1,3}(?:\.\d+)?\s?%)(?![\d.])"
                     r"(?!\s*(?:points?|pts|per|for|each)\b)|"
                     r"a52asm|a52dis|compile\.py|ledger\.py|lint_a52|batch lane|remediation|disassembler output)", re.I)
# the original's bytes taken into the source: a function written as `.incbin "orig/…"` assembles to its bytes with no source
# at all (remediation-107, pack-atari#3); the headers under include/ are the only file a source includes
INCLUDE_OK = re.compile(r'^\s*"include/[\w.-]+\.inc"\s*$')
PLACEHOLDER = re.compile(r"\b(TODO|FIXME|XXX)\b|\?\?\?")
DRAFT = re.compile(r"^\s*;\s*draft:\s*\S+\s*\(disassembly, unreviewed\)")
DIRECTIVES = {".setcpu", ".org", ".byte", ".byt", ".word", ".addr", ".dbyt", ".lobytes", ".hibytes", ".res", ".incbin", ".include",
              ".assert", ".segment"}
TRACE = {".out", ".warning", ".error"}
# a number standing for an address, bare or as an immediate's byte (`#>$2660`); a label plus an offset is a name (`D_8F2A+$1068`)
NUMERIC = re.compile(r"(?<![\w+\-])\$[0-9A-Fa-f]{4}\b(?!\s*[+\-]\s*[A-Za-z_])")

# the include's names of the zero page the BIOS uses (knowledge/registers.json, `bios_ram`)
BIOS_SHADOW = re.compile(r"\b(?:POKMSK|RTCLOK|CRITIC|ATRACT|SDLST[LH]|SDMCTL|PCOLR[0-3]|COLOR[0-4]|PADDL[0-7])\b")


def finding(path, line, rule, level, text):
    return {"path": str(path), "line": line, "rule": rule, "level": level, "text": text.strip()[:80]}


def comment_of(line):
    code = asm.strip_comment(line)
    rest = line[len(code):]
    return rest[rest.index(";") + 1:] if ";" in rest else ""


def note_rules(path, i, note, raw, out):
    if DRAFT.match(raw):
        out.append(finding(path, i, "draft-unreviewed", "error", raw))
        return
    if PROCESS.search(note):
        out.append(finding(path, i, "process-comment", "error", raw))
    if PLACEHOLDER.search(note):
        out.append(finding(path, i, "placeholder-left", "error", raw))
    if "!FAKE" in note:
        if re.search(r"!FAKE:\s*\S", note):
            out.append(finding(path, i, "fake-body", "advisory", raw))
        else:
            out.append(finding(path, i, "fake-body-unexplained", "error", raw))


def lint_text(path, text):
    """Findings of one source file."""
    out = []
    byte_run, ins_count, fn = 0, 0, None
    for i, raw in enumerate(text.splitlines(), 1):
        if raw.lstrip().startswith("; @reference "):
            byte_run = 0
            continue
        note = comment_of(raw)
        if note or DRAFT.match(raw):
            note_rules(path, i, note, raw, out)
        line = asm.strip_comment(raw).strip()
        if not line:
            continue
        m = asm.LABEL.match(line)
        if m:
            if not m.group("name").startswith("@"):
                if fn and ins_count > 200:
                    out.append(finding(path, i, "long-function", "advisory", f"{fn}: {ins_count} instructions"))
                fn, ins_count = m.group("name"), 0
            line = line[m.end():].strip()
            if not line:
                continue
        if asm.EQUATE.match(line) and not line.startswith("."):
            try:
                asm.Expr(asm.EQUATE.match(line).group("expr"))
            except asm.AsmError as e:
                out.append(finding(path, i, "syntax-error", "error", f"{e.msg}: {raw}"))
            continue
        m = asm.STATEMENT.match(line)
        if not m:
            out.append(finding(path, i, "syntax-error", "error", raw))
            continue
        op, rest = m.group("op").lower(), m.group("rest")
        if op in TRACE:
            out.append(finding(path, i, "trace-leftover", "error", raw))
            continue
        if op.startswith("."):
            if op == ".incbin" or (op == ".include" and not INCLUDE_OK.match(rest or "")):
                out.append(finding(path, i, "incbin-in-source", "error", raw))
                byte_run = 0
                continue
            if op not in DIRECTIVES:
                out.append(finding(path, i, "syntax-error", "error", f"a directive the pack does not assemble: {raw}"))
            byte_run = byte_run + 1 if op in (".byte", ".byt") else 0
            if byte_run == 4 and fn:
                out.append(finding(path, i, "bytes-in-code", "advisory", f"{fn}: four .byte lines in a row"))
            continue
        byte_run = 0
        if op not in asm.OPCODES:
            out.append(finding(path, i, "syntax-error", "error", f"not a 6502 instruction: {raw}"))
            continue
        try:
            asm.parse_operand(op, rest)
        except asm.AsmError as e:
            out.append(finding(path, i, "syntax-error", "error", f"{e.msg}: {raw}"))
            continue
        ins_count += 1
        if op not in asm.BRANCHES and NUMERIC.search(rest):
            out.append(finding(path, i, "numeric-address", "advisory", raw))
        if BIOS_SHADOW.search(rest or ""):
            out.append(finding(path, i, "bios-shadow-name", "advisory", raw))
    if fn and ins_count > 200:
        out.append(finding(path, len(text.splitlines()), "long-function", "advisory", f"{fn}: {ins_count} instructions"))
    return out


def registry_live(slug):
    reg = Path(os.environ.get("DECOMP_REGISTRY") or (HERE.parents[2] / "targets" / "registry.json"))
    if not reg.is_file():
        return None
    for t in (json.loads(reg.read_text(encoding="utf-8")).get("targets") or []):
        if t.get("slug") == slug:
            return t.get("live")
    return None


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0], formatter_class=argparse.RawDescriptionHelpFormatter, epilog=__doc__)
    ap.add_argument("--target", metavar="SLUG")
    ap.add_argument("--repo", metavar="PATH")
    ap.add_argument("--json", action="store_true")
    ap.add_argument("files", nargs="*")
    a = ap.parse_args()
    if a.target and not a.repo and not registry_live(a.target):
        print(f"{a.target!r} is not a registered target", file=sys.stderr)
        return 2
    root = Path(a.repo or (registry_live(a.target) if a.target else None) or ".").resolve()
    if a.files:
        files = [Path(f) for f in a.files]
    else:
        files = sorted((root / "src").rglob("*.s")) if (root / "src").is_dir() else []
    findings = []
    for f in files:
        p = f if f.is_absolute() else (root / f if (root / f).exists() else f)
        try:
            text = p.read_bytes().decode("utf-8")
        except (OSError, UnicodeDecodeError) as e:
            findings.append(finding(f, 0, "syntax-error", "error", f"unreadable: {e}"))
            continue
        shown = p.relative_to(root) if p.is_absolute() and str(p).startswith(str(root) + os.sep) else f
        findings += lint_text(shown, text)
    errs = sum(1 for x in findings if x["level"] == "error")
    debt = sum(1 for x in findings if x["rule"] in ("fake-body", "fake-body-unexplained"))
    for x in findings:
        print(f"{x['path']}:{x['line']}: {x['rule']}: {x['text']}")
    print(f"lint: {len(findings)} finding(s), {errs} error(s), readability debt {debt}")
    if a.json:
        print(json.dumps({"findings": findings, "errors": errs, "readability_debt": debt}))
    return 1 if errs else 0


if __name__ == "__main__":
    sys.exit(main())
