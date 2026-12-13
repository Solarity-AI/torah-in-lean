#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
# SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
"""Banned-words lint (PLAN.md 3.1 rule 5).

Readings are shown side by side with no verdict, so these phrases fail the build in every tracked text
file (case-insensitive). PLAN.md, which defines the list, and this file are exempt; a line in
tools/lint_allow.txt is allowed verbatim.

  python3 tools/lint_words.py
"""
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BANNED = [
    "error in the torah", "errors in the torah", "contradiction in the torah", "contradictions in the torah",
    "the torah is wrong", "torah is inconsistent", "torah proved consistent", "proved the torah",
    "error in the bible", "the bible is wrong", "barbaric", "primitive law", "the correct reading",
    "the right reading", "the true meaning",
]
EXEMPT = {"PLAN.md", "tools/lint_words.py", "tools/lint_allow.txt"}
TEXT = {".md", ".lean", ".json", ".html", ".css", ".js", ".py", ".sh", ".tsv", ".txt", ".toml", ".yml"}


def main() -> int:
    allow = {l.strip() for l in (ROOT / "tools/lint_allow.txt").read_text(encoding="utf-8").split("\n") if l.strip()}
    files = subprocess.run(["git", "ls-files", "--cached", "--others", "--exclude-standard"], cwd=ROOT,
                           capture_output=True, text=True, check=True).stdout.split("\n")
    pat = re.compile("|".join(re.escape(b) for b in BANNED), re.I)
    hits, n = [], 0
    for f in files:
        p = ROOT / f
        if not f or f in EXEMPT or p.suffix not in TEXT or not p.exists():
            continue
        n += 1
        for i, line in enumerate(p.read_text(encoding="utf-8", errors="replace").split("\n"), 1):
            m = pat.search(line)
            if m and line.strip() not in allow:
                hits.append(f"{f}:{i}: {m.group(0)!r}")
    if hits:
        print("❌ banned wording (show readings side by side, with no verdict):")
        for h in hits:
            print("  ", h)
        return 1
    print(f"✅ wording lint: {n} files, no banned phrase")
    return 0


if __name__ == "__main__":
    sys.exit(main())
