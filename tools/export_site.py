#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
# SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
"""Write docs/site.json, the site's data, from the compiled Lean code.

  python3 tools/export_site.py           # write
  python3 tools/export_site.py --check   # fail when the committed file differs (CI)
"""
import json
import subprocess
import sys

from config import ROOT, sync


def main() -> int:
    out = subprocess.run(["lake", "exe", "scripture", "site"], cwd=ROOT, capture_output=True,
                         check=True).stdout.decode("utf-8")
    json.loads(out)
    return sync({ROOT / "docs/site.json": out}, "--check" in sys.argv, "site data")


if __name__ == "__main__":
    sys.exit(main())
