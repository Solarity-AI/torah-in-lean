#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
# SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
"""Text round trip: the verses the Lean code exports (docs/inheritance/verses.json) equal the pinned files, byte for byte.

  python3 tools/inheritance/check_text.py
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
BOOK = {"Num": "Numbers", "Deut": "Deuteronomy", "2Kgs": "2 Kings", "Zech": "Zechariah"}


def read(name):
    out = []
    for line in (ROOT / "data" / "verses" / name).read_text(encoding="utf-8").splitlines():
        b, c, v, t = line.split("\t")
        out.append((f"{BOOK[b]} {c}:{v}", t))
    return out


def main() -> int:
    got = json.loads((ROOT / "docs" / "inheritance" / "verses.json").read_text(encoding="utf-8"))
    jps, web = read("jps1917.tsv"), read("web.tsv")
    want = [{"ref": r, "jps": j, "web": w} for (r, j), (_, w) in zip(jps, web)]
    if got == want:
        print(f"✅ text round trip: {len(got)} verses in docs/inheritance/verses.json equal data/verses/ in both translations")
        return 0
    bad = [w["ref"] for g, w in zip(got, want) if g != w] or ["(different verse count)"]
    print("❌ text round trip differs at:", ", ".join(bad[:10]))
    return 1


if __name__ == "__main__":
    sys.exit(main())
