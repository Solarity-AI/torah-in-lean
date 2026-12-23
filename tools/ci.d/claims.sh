#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
# SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
# The claim about typed rules says how many readings have 2 or more: only those give Lean something to compare.
set -eu
exec python3 - <<'PY'
import json
import sys
from pathlib import Path

rows = [json.loads(l) for p in sorted(Path("data/readings").glob("*.jsonl"))
        for l in p.read_text(encoding="utf-8").splitlines() if l.strip()]
readings = [r for r in rows if "rules" in r]
want = f"({sum(len(r['rules']) > 1 for r in readings)} of the {len(readings)} readings have 2 or more)"
claims = json.loads(Path("data/claims.json").read_text(encoding="utf-8"))
claim = next(c["claim"] for c in claims["proved"] if c["theorem"].endswith(".topics_ok"))
if want not in claim:
    print(f"❌ data/claims.json: the claim topics_ok should say \"{want}\"")
    sys.exit(1)
print(f"✅ the claim topics_ok says what Lean compares: {want}")
PY
