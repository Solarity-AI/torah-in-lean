#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
# SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
# Every file that data/SOURCES.md lists still has the SHA-256 written beside it.
set -eu
exec python3 - <<'PY'
import hashlib
import re
import sys
from pathlib import Path

rows = re.findall(r"^\| (data/\S+) \|.*\| ([0-9a-f]{64}) \|$", Path("data/SOURCES.md").read_text(encoding="utf-8"), re.M)
data = {str(p) for p in Path("data").rglob("*.tsv")}
bad = [f"{p}: the hash differs" for p, h in rows if not Path(p).exists() or hashlib.sha256(Path(p).read_bytes()).hexdigest() != h]
bad += [f"{p}: not listed" for p in sorted(data - {p for p, _ in rows})]
for b in bad:
    print(f"❌ data/SOURCES.md: {b}")
if not bad:
    print(f"✅ {len(rows)} pinned files match the hashes in data/SOURCES.md")
sys.exit(1 if bad else 0)
PY
