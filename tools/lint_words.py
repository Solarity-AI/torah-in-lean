#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
# SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
"""Wording check: readings stand side by side with no verdict, so a phrase that
judges a scripture, a religion or a reading fails the build in every tracked text file.

The shared list is below; data/repo.json adds the repo's own phrases ("banned").
Pinned texts and this list are exempt. A line in tools/lint_allow.txt is allowed as it is.

  python3 tools/lint_words.py
"""
import re
import subprocess
import sys

from config import CONFIG, ROOT

NAMES = sorted({w.lower() for w in CONFIG["scripture_names"]})
JUDGED = ["error in the {}", "errors in the {}", "contradiction in the {}", "contradictions in the {}",
          "mistake in the {}", "mistakes in the {}", "the {} is wrong", "the {} is false", "the {} is true",
          "the {} is right", "{} is inconsistent", "{} proved consistent", "proves the {}", "proved the {}",
          "disproves the {}"]
SHARED = ["barbaric", "primitive religion", "true religion", "false religion", "heretic", "heretical",
          "superstition", "superstitious", "proves god", "disproves god", "the correct reading is",
          "the wrong reading"]
EXEMPT = {"tools/lint_words.py", "tools/lint_allow.txt", "data/repo.json"}
# A pinned text keeps its words: its Lean files are skipped below, and so are the verses the site quotes from it.
QUOTED = re.compile(r'"verse": "(?:[^"\\]|\\.)*"')
SUFFIX = {".md", ".lean", ".json", ".jsonl", ".html", ".css", ".js", ".py", ".sh", ".csv", ".txt", ".toml", ".yml"}


def main() -> int:
    banned = [j.format(n) for j in JUDGED for n in NAMES] + SHARED + CONFIG["banned"]
    pat = re.compile(r"\b(?:" + "|".join(re.escape(b) for b in banned) + r")\b", re.I)
    allow = {l.strip() for l in (ROOT / "tools/lint_allow.txt").read_text(encoding="utf-8").split("\n") if l.strip()}
    files = subprocess.run(["git", "ls-files", "--cached", "--others", "--exclude-standard"], cwd=ROOT,
                           capture_output=True, text=True, check=True).stdout.split("\n")
    hits, n = [], 0
    for f in files:
        p = ROOT / f
        if not f or f in EXEMPT or p.suffix not in SUFFIX or "/generated/Text/" in f or not p.exists():
            continue
        n += 1
        text = p.read_text(encoding="utf-8", errors="replace")
        if f == "docs/site.json":
            text = QUOTED.sub('"verse": ""', text)
        for i, line in enumerate(text.split("\n"), 1):
            m = pat.search(line)
            if m and line.strip() not in allow:
                hits.append(f"{f}:{i}: {m.group(0)!r}")
    for h in hits:
        print("❌ wording:", h)
    if not hits:
        print(f"✅ wording: {n} files, none of {len(banned)} banned phrases")
    return 1 if hits else 0


if __name__ == "__main__":
    sys.exit(main())
