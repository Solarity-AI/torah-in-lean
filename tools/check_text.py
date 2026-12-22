#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
# SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
"""Round trip: the verses Lean holds must equal the pinned files, byte for byte.

  python3 tools/check_text.py   # after `lake build`
"""
import subprocess
import sys

from config import CONFIG, ROOT, TEXT


def main() -> int:
    bad = 0
    for t in CONFIG["texts"]:
        got = subprocess.run(["lake", "exe", "scripture", "text", t["id"]], cwd=ROOT,
                             capture_output=True, check=True).stdout
        raw = (TEXT / f"{t['id']}.tsv").read_bytes()
        want = b"".join(l + b"\n" for l in raw.split(b"\n") if l and not l.startswith(b"#"))
        ok = got == want
        bad += not ok
        print("✅" if ok else "❌", f"{t['id']}: {got.count(10)} lines in Lean, {want.count(10)} in the pinned file")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
