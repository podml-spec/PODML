#!/usr/bin/env python3
"""Check that the README's complex example matches examples/11-complex.xml.

The README repeats the example inline so that readers can follow it without
opening another file. Repetition drifts, so validate.sh enforces the copy.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
README = ROOT / "README.md"
EXAMPLE = ROOT / "examples" / "11-complex.xml"
BLOCK = re.compile(r"A complex episode.*?```xml\n(.*?)```", re.S)


def main() -> int:
    readme = README.read_text(encoding="utf-8")
    match = BLOCK.search(readme)
    if match is None:
        print("README: complex example block not found", file=sys.stderr)
        return 1
    embedded = match.group(1).strip()
    source = EXAMPLE.read_text(encoding="utf-8").strip()
    if embedded == source:
        return 0
    print(
        "README: complex example differs from examples/11-complex.xml",
        file=sys.stderr,
    )
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
