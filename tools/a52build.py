#!/usr/bin/env python3
"""a52build.py — the Atari 5200 pack's composition: the cartridge image assembled from src/ and the user's own original.

    python3 a52build.py [--root DIR] [--out FILE] [--json]

Reads config/atari5200-ca65/layout.json (the inventory writes it: every code unit with its functions' names, addresses and
sizes, every data block, in address order, tiling the image) and writes build/main.s, one assembly file in ca65's syntax:
the platform header (include/atari5200.inc), the RAM names (include/ram.inc), `.org` at the image's first address, then each
region in order — a unit file's text (src/<unit>.s), where a `; @reference <fn>` line stands for a function not yet written
and becomes its label and an `.incbin` of its bytes from orig/<file>; a data block's source (src/data/<name>.s) or its label
and an `.incbin` — and an `.assert` that every function and block sits at its address. a52asm.py assembles it to
build/<file>. A unit file the layout names but the tree lacks is all reference lines. Writes build/ only. Exit 0 built,
1 the assembly failed (file:line: text), 2 no layout or no original. The same file is the public tree's tools/a52build.py.
"""
import argparse
import hashlib
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import a52asm as asm  # noqa: E402

LAYOUT = Path("config") / "atari5200-ca65" / "layout.json"
REFERENCE = re.compile(r"^;\s*@reference\s+(\S+)\s*$")


class BuildError(Exception):
    pass


def hexa(v):
    return f"${v:04X}"


def read_layout(root):
    p = Path(root) / LAYOUT
    if not p.is_file():
        raise BuildError(f"no {LAYOUT} (the inventory writes it)")
    return json.loads(p.read_text(encoding="utf-8"))


def functions(layout):
    """{name: (addr, size)} of every function in the layout."""
    return {f["name"]: (f["addr"], f["size"]) for r in layout["regions"] if r["kind"] == "code" for f in r["functions"]}


def labels(layout):
    """{name: addr} of every function and data block."""
    out = {n: a for n, (a, _s) in functions(layout).items()}
    out.update({r["name"]: r["start"] for r in layout["regions"] if r["kind"] == "data"})
    return out


def expand(text, fns, orig_rel, base):
    """A unit file's text with every reference line replaced by the function's label and the .incbin of its bytes."""
    out = []
    for ln in text.splitlines():
        m = REFERENCE.match(ln)
        if m:
            name = m.group(1)
            if name not in fns:
                raise BuildError(f"; @reference {name}: no such function in the layout")
            addr, size = fns[name]
            out += [f"{name}:", f'        .incbin "{orig_rel}", {hexa(addr - base)}, {hexa(size)}']
        else:
            out.append(ln)
    return "\n".join(out) + "\n"


def compose(root, layout, orig_rel):
    """(the text of build/main.s, {unit: 'file'|'reference'}) of the image composed from the tree."""
    root = Path(root)
    base = layout["base"]
    fns = functions(layout)
    parts = ['.setcpu "6502"', '.include "include/atari5200.inc"']
    if (root / "include" / "ram.inc").is_file():
        parts.append('.include "include/ram.inc"')
    parts.append(f".org {hexa(base)}")
    used = {}
    for r in layout["regions"]:
        if r["kind"] == "code":
            f = root / r["file"]
            if f.is_file():
                text = f.read_bytes().decode("utf-8")
                used[r["unit"]] = "file"
            else:
                text = "".join(f"; @reference {x['name']}\n" for x in r["functions"])
                used[r["unit"]] = "reference"
            parts.append(f"; ---- {r['unit']} ({hexa(r['start'])}-{hexa(r['end'] - 1)})")
            parts.append(expand(text, fns, orig_rel, base).rstrip("\n"))
        else:
            f = root / r["file"] if r.get("file") else None
            if f is not None and f.is_file():
                parts.append(f.read_bytes().decode("utf-8").rstrip("\n"))
                used[r["name"]] = "file"
            else:
                parts += [f"{r['name']}:", f'        .incbin "{orig_rel}", {hexa(r["start"] - base)}, {hexa(r["end"] - r["start"])}']
                used[r["name"]] = "reference"
    parts.append("; ---- every function and block at its address")
    for name, addr in sorted(labels(layout).items(), key=lambda kv: kv[1]):
        parts.append(f'.assert {name} = {hexa(addr)}, error, "{name} is not at {hexa(addr)}"')
    return "\n".join(parts) + "\n", used


def build(root, layout=None, out_dir="build"):
    """(image bytes, report) of the tree; BuildError or asm.AsmError on a failure."""
    root = Path(root)
    layout = layout or read_layout(root)
    orig_rel = f"orig/{layout['original']}"
    if not (root / orig_rel).is_file():
        raise BuildError(f"no {orig_rel}: put your own copy of the game there")
    text, used = compose(root, layout, orig_rel)
    d = root / out_dir
    d.mkdir(parents=True, exist_ok=True)
    (d / "main.s").write_text(text, encoding="utf-8")
    res = asm.assemble(d / "main.s", text, include_dirs=[root])
    if res.origin != layout["base"] or len(res.data) != layout["size"]:
        raise BuildError(f"the image assembled to {len(res.data)} bytes at {hexa(res.origin)}; the original is {layout['size']} at {hexa(layout['base'])}")
    return res.data, {"units_built": sum(1 for v in used.values() if v == "file"), "units_reference": len(used), "used": used}


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0], formatter_class=argparse.RawDescriptionHelpFormatter, epilog=__doc__)
    ap.add_argument("--root", default=".")
    ap.add_argument("--out")
    ap.add_argument("--json", action="store_true")
    a = ap.parse_args()
    root = Path(a.root).resolve()
    try:
        layout = read_layout(root)
        data, rep = build(root, layout)
    except BuildError as e:
        print(f"build: {e}")
        return 2
    except asm.AsmError as e:
        print(f"build FAILED: {e}")
        if a.json:
            print(json.dumps({"ok": False, "error": str(e)}))
        return 1
    out = Path(a.out) if a.out else root / "build" / layout["original"]
    out.write_bytes(data)
    print(f"build: {rep['units_built']} of {rep['units_reference']} regions from source -> {out.name} (sha256 {hashlib.sha256(data).hexdigest()[:16]})")
    if a.json:
        print(json.dumps({"ok": True, "artifact": str(out), **{k: v for k, v in rep.items() if k != "used"}}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
