#!/usr/bin/env python3
"""check.py — the rebuilt cartridge against your original, byte for byte (run by configure.py; needs tools/a52asm.py).

    python3 tools/check.py

Compares build/<file> with orig/<file> (the file named in config/atari5200-ca65/checksum.sha1) and writes build/check.json:
`ok` when the two images are byte-identical, one row per function and data block of config/atari5200-ca65/layout.json, and
`first_diff`, the first function or block that differs. Exit 0 identical, 1 different or missing.
"""
import hashlib
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import a52asm as asm  # noqa: E402


def main():
    line = (ROOT / "config" / "atari5200-ca65" / "checksum.sha1").read_text(encoding="utf-8").split("\n")[0].rstrip("\r").split(None, 1)
    orig = ROOT / line[1]
    built = ROOT / "build" / orig.name
    layout = json.loads((ROOT / "config" / "atari5200-ca65" / "layout.json").read_text(encoding="utf-8"))
    out = {"ok": False, "criterion": "bytes", "first_diff": None, "units": []}
    if not orig.is_file() or not built.is_file():
        out["reason"] = f"missing: {orig.relative_to(ROOT) if not orig.is_file() else built.relative_to(ROOT)}"
    else:
        a, b = orig.read_bytes(), built.read_bytes()
        base = layout["base"]
        out["whole_file"] = {"original_sha256": hashlib.sha256(a).hexdigest(), "artifact_sha256": hashlib.sha256(b).hexdigest(), "bytes_equal": a == b}
        for r in layout["regions"]:
            items = [(f["name"], f["addr"], f["size"], r["unit"]) for f in r["functions"]] if r["kind"] == "code" else \
                [(f"data:{r['name']}", r["start"], r["end"] - r["start"], r["name"])]
            for name, addr, size, unit in items:
                x, y = a[addr - base:addr - base + size], b[addr - base:addr - base + size]
                same = x == y
                out["units"].append({"name": name, "ok": same, "detail": "identical" if same else "differs"})
                if not same and out["first_diff"] is None:
                    ra, rb = asm.disasm_rows(x, addr), asm.disasm_rows(y, addr)
                    out["first_diff"] = {"unit": unit, "function": name, "row": next((i for i in range(min(len(ra), len(rb))) if ra[i] != rb[i]), None)}
        if a != b and out["first_diff"] is None:
            n = min(len(a), len(b))
            out["first_diff"] = {"unit": "file", "function": None, "row": next((i for i in range(n) if a[i] != b[i]), n)}
        out["ok"] = a == b
    (ROOT / "build").mkdir(exist_ok=True)
    (ROOT / "build" / "check.json").write_text(json.dumps(out, indent=1) + "\n", encoding="utf-8")
    bad = sum(1 for u in out["units"] if not u["ok"])
    print(f"check: {'OK' if out['ok'] else 'FAILED'} ({len(out['units']) - bad}/{len(out['units'])} functions and blocks identical)"
          + (f"; first difference: {out['first_diff']}" if out["first_diff"] else "") + (f"; {out['reason']}" if out.get("reason") else ""))
    return 0 if out["ok"] else 1


if __name__ == "__main__":
    sys.exit(main())
