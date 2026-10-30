#!/usr/bin/env python3
"""configure.py — the standalone build of this repository: the cartridge reassembled from src/ with your own copy, and the check.

    python3 configure.py             prepare, build and check in one go
    python3 configure.py --prepare   check orig/<file> against the SHA-1 in config/atari5200-ca65/checksum.sha1
    python3 configure.py --build     reassemble build/<file> from src/ and include/, write build/build.json
    python3 configure.py --check     run tools/check.py

Needs Python 3.8 or newer and nothing else: tools/a52asm.py assembles the 6502 source (ca65's syntax) with the standard
library, and tools/a52build.py composes the image from config/atari5200-ca65/layout.json. Put your own copy of the cartridge at
orig/<file>: a function not yet written (a `; @reference <name>` line) and a data block with no source take their bytes from
it. Nothing of the game but its code is in this repository. The source is in ca65's syntax (cc65 2.19).
"""
import argparse
import hashlib
import json
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE / "tools"))
import a52asm as asm  # noqa: E402
import a52build as ab  # noqa: E402

CONF = HERE / "config" / "atari5200-ca65"


def original():
    line = (CONF / "checksum.sha1").read_text(encoding="utf-8").split("\n")[0].rstrip("\r").split(None, 1)
    return line[0].lower(), HERE / line[1]


def prepare():
    want, path = original()
    if not path.is_file():
        print(f"put your own copy of the game at {path.relative_to(HERE)} (its SHA-1 is {want})")
        return 1
    got = hashlib.sha1(path.read_bytes()).hexdigest()
    if got != want:
        print(f"{path.relative_to(HERE)} has SHA-1 {got}; this repository is built from {want}")
        return 1
    print(f"{path.relative_to(HERE)}: SHA-1 ok")
    return 0


def build():
    _want, path = original()
    try:
        data, rep = ab.build(HERE)
    except (ab.BuildError, asm.AsmError) as e:
        print(f"build FAILED: {e}")
        return 1
    out = HERE / "build" / path.name
    out.write_bytes(data)
    (HERE / "build" / "build.json").write_text(json.dumps({"artifact": f"build/{path.name}", "regions_from_source": rep["units_built"],
                                                           "regions": rep["units_reference"], "sha256": hashlib.sha256(data).hexdigest()},
                                                          indent=1) + "\n", encoding="utf-8")
    print(f"build: {rep['units_built']} of {rep['units_reference']} regions from source -> build/{path.name}")
    return 0


def check():
    return subprocess.run([sys.executable, str(HERE / "tools" / "check.py")]).returncode


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0], formatter_class=argparse.RawDescriptionHelpFormatter, epilog=__doc__)
    ap.add_argument("--prepare", action="store_true")
    ap.add_argument("--build", action="store_true")
    ap.add_argument("--check", action="store_true")
    a = ap.parse_args()
    steps = [s for s, on in (("prepare", a.prepare), ("build", a.build), ("check", a.check)) if on] or ["prepare", "build", "check"]
    for s in steps:
        rc = {"prepare": prepare, "build": build, "check": check}[s]()
        if rc:
            return rc
    return 0


if __name__ == "__main__":
    sys.exit(main())
