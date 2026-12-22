#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
# SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
"""The shared files are the same in every repo made from the template.

tools/shared.sha256 lists each shared file with its SHA-256 hash. Change a shared
file in scripture-in-lean-template only, then copy the files and this list over.

  python3 tools/check_shared.py           # compare (CI)
  python3 tools/check_shared.py --write   # in the template, after a change
  python3 tools/check_shared.py --copy <folder of another repo>
"""
import hashlib
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LIST = ROOT / "tools/shared.sha256"
PATTERNS = ["Scripture.lean", "Scripture/**/*.lean", "tools/*.py", "tools/*.sh", "tools/page.html", "start.sh",
            "docs/app.js", "docs/style.css", "docs/assets/solarity-ai-logo.png", "docs/.nojekyll", "lean-toolchain",
            "LICENSE", "TRADEMARKS.md", ".gitignore", ".gitattributes", ".github/workflows/lean.yml",
            ".github/PULL_REQUEST_TEMPLATE.md", "data/readings/README.md"]


def digest(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def main() -> int:
    if "--write" in sys.argv:
        files = sorted({p for pat in PATTERNS for p in ROOT.glob(pat)})
        LIST.write_text("".join(f"{digest(p)}  {p.relative_to(ROOT)}\n" for p in files), encoding="utf-8")
        print(f"✅ listed {len(files)} shared files")
        return 0
    rows = [l.split("  ", 1) for l in LIST.read_text(encoding="utf-8").splitlines()]
    if "--copy" in sys.argv:
        to = Path(sys.argv[sys.argv.index("--copy") + 1]).resolve()
        for name in [n for _, n in rows] + ["tools/shared.sha256"]:
            (to / name).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy(ROOT / name, to / name)
        print(f"✅ copied {len(rows) + 1} files")
        return 0
    bad = [n for d, n in rows if not (ROOT / n).exists() or digest(ROOT / n) != d]
    for n in bad:
        print(f"❌ {n} differs from the template: change it in scripture-in-lean-template, then copy it")
    if not bad:
        print(f"✅ {len(rows)} shared files are the template's")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
