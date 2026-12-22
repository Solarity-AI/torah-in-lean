#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
# SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
"""Pin every source text: data/SHA256SUMS holds the SHA-256 of each file in data/text.

  python3 tools/pin.py           # compare (CI)
  python3 tools/pin.py --write   # after adding a text on purpose
"""
import hashlib
import sys

from config import CONFIG, ROOT, TEXT

SUMS = ROOT / "data/SHA256SUMS"


def main() -> int:
    want = "".join(f"{hashlib.sha256(p.read_bytes()).hexdigest()}  data/text/{p.name}\n"
                   for p in sorted(TEXT.glob("*.tsv")))
    if "--write" in sys.argv:
        SUMS.write_text(want, encoding="utf-8")
        print(f"✅ wrote {SUMS.relative_to(ROOT)}")
        return 0
    have = SUMS.read_text(encoding="utf-8")
    sources = (ROOT / "data/SOURCES.md").read_text(encoding="utf-8")
    bad = have != want
    if bad:
        print("❌ data/SHA256SUMS does not match the files in data/text")
    for line in want.splitlines():
        digest, name = line.split("  ")
        if digest not in sources or name not in sources:
            print(f"❌ data/SOURCES.md does not list {name} with its hash {digest}")
            bad = True
    listed = {f"data/text/{t['id']}.tsv" for t in CONFIG["texts"]}
    if listed != {l.split("  ")[1] for l in want.splitlines()}:
        print("❌ the texts in data/repo.json are not the files in data/text")
        bad = True
    if not bad:
        print(f"✅ {len(listed)} pinned texts match data/SHA256SUMS and data/SOURCES.md")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
