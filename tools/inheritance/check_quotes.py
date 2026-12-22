#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
# SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
"""No invented quotes: every quoted passage of 20 or more characters must be verse text.

Checked places: quotes in Lean comments, and curly-quoted text (“…”) in the Markdown files (outside code)
and the HTML pages. Each quote must be a substring of 1 verse in data/verses/ (JPS 1917 or WEB), after white space
is collapsed (letter case is ignored, so a quote may start mid-sentence). A quote may skip words with "..." or "…": each piece is checked on its own.

  python3 tools/inheritance/check_quotes.py
"""
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
GENERATED = {"TorahLean/Text/Verses.lean", "Export.lean"}
MIN = 20


def verses():
    out = []
    for name in ("jps1917.tsv", "web.tsv"):
        for line in (ROOT / "data" / "verses" / name).read_text(encoding="utf-8").splitlines():
            out.append(re.sub(r"\s+", " ", line.split("\t")[3]))
    return out


def lean_comments(text: str) -> str:
    out, depth = [], 0
    i = 0
    while i < len(text):
        if text.startswith("/-", i):
            depth += 1; i += 2; continue
        if depth and text.startswith("-/", i):
            depth -= 1; i += 2; out.append("\n"); continue
        if not depth and text.startswith("--", i):
            j = text.find("\n", i)
            j = len(text) if j < 0 else j
            out.append(text[i + 2:j] + "\n"); i = j; continue
        if depth:
            out.append(text[i])
        i += 1
    return "".join(out)


def quotes(text: str, straight: bool):
    pats = [r"“([^”]+)”"] + ([r'"([^"\n]+(?:\n[^"\n]+)*)"'] if straight else [])
    for p in pats:
        for m in re.finditer(p, text):
            yield re.sub(r"\s+", " ", m.group(1)).strip()


def main() -> int:
    vs = verses()
    files = subprocess.run(["git", "ls-files", "--cached", "--others", "--exclude-standard"], cwd=ROOT,
                           capture_output=True, text=True, check=True).stdout.split("\n")
    bad, n = [], 0
    for f in files:
        p = ROOT / f
        if not f or f in GENERATED or not p.exists():
            continue
        if f.endswith(".lean"):
            text, straight = lean_comments(p.read_text(encoding="utf-8")), True
        elif f.endswith(".md"):
            raw = p.read_text(encoding="utf-8")
            text, straight = re.sub(r"```.*?```|`[^`\n]*`", "", raw, flags=re.S), False
        elif f.endswith(".html"):
            text, straight = re.sub(r"<[^>]+>", "", p.read_text(encoding="utf-8")), False
        else:
            continue
        for q in quotes(text, straight):
            for piece in re.split(r"\s*(?:\.\.\.|…)\s*", q):
                piece = piece.strip(" ,;:")
                if len(piece) < MIN:
                    continue
                n += 1
                if not any(piece.casefold() in v.casefold() for v in vs):
                    bad.append(f"{f}: “{piece[:70]}”")
    if bad:
        print("❌ quoted text not found in data/verses/ (quote verses exactly, or do not use quotation marks):")
        for b in bad:
            print("  ", b)
        return 1
    print(f"✅ quotes: {n} quoted passages, each found verbatim in data/verses/")
    return 0


if __name__ == "__main__":
    sys.exit(main())
