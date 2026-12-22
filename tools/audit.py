#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
# SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
"""The proof audit, after `lake build`:

1. no sorry, admit, native_decide or axiom in any tracked Lean file;
2. every claim in data/claims.json rests on Lean's 3 standard axioms at most.

  python3 tools/audit.py
"""
import re
import subprocess
import sys

from config import ROOT

ALLOWED = {"propext", "Classical.choice", "Quot.sound"}
FORBIDDEN = re.compile(
    r"\b(?:sorry|sorryAx|admit|native_decide|ofReduceBool|ofReduceNat|implemented_by|skipKernelTC)\b|\+\s*native\b|"
    r"^\s*(?:@\[[^\]]*\]\s*)?(?:(?:private|protected|noncomputable|unsafe)\s+)*axiom\b|^\s*unsafe\b", re.M)


def without_comments(src: str) -> str:
    """Blank out comments and strings, so prose may name the words, keeping line numbers."""
    pat = re.compile(r'"(?:\\.|[^"\\])*"|--[^\n]*|/-(?:[^-/]|-(?!/)|/(?!-))*-/')
    return pat.sub(lambda m: "\n" * m.group(0).count("\n"), src)


def forbidden(src: str) -> list[int]:
    """The line numbers with a word that leaves a proof open."""
    text = without_comments(src)
    return [text.count("\n", 0, m.end()) + 1 for m in FORBIDDEN.finditer(text)]


def axioms(output: str) -> list[tuple[str, set[str]]]:
    """(theorem, its axioms) for each answer to `#print axioms`."""
    flat = " ".join(output.split())
    found = re.findall(r"'(\S+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)", flat)
    return [(n, {a.strip() for a in xs.split(",") if a.strip()}) for n, xs in found]


def main() -> int:
    bad = 0
    files = [f for f in subprocess.run(
        ["git", "ls-files", "--cached", "--others", "--exclude-standard", "*.lean"], cwd=ROOT,
        capture_output=True, text=True, check=True).stdout.split("\n") if f and (ROOT / f).exists()]
    for f in files:
        for n in forbidden((ROOT / f).read_text(encoding="utf-8")):
            print(f"❌ {f}:{n}: sorry, admit, native_decide, axiom or unsafe code")
            bad += 1
    if not files:
        print("❌ no Lean file found")
        return 1
    if not bad:
        print(f"✅ audit: no sorry, native_decide or axiom in {len(files)} Lean files")
    run = subprocess.run(["lake", "env", "lean", "Claims.lean"], cwd=ROOT, capture_output=True, text=True)
    want = re.findall(r"^#print axioms (\S+)", (ROOT / "Claims.lean").read_text(encoding="utf-8"), re.M)
    got = axioms(run.stdout)
    if run.returncode or [n for n, _ in got] != want or not want:
        print(f"❌ Claims.lean: {len(got)} of {len(want)} claims answered\n{run.stdout}{run.stderr}")
        return 1
    for name, used in got:
        if used - ALLOWED:
            print(f"❌ {name} rests on {', '.join(sorted(used - ALLOWED))}")
            bad += 1
    if not bad:
        print(f"✅ axioms: {len(want)} claims rest on {', '.join(sorted(ALLOWED))} at most")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
