#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
# SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
"""Start a new repo from the template.

  python3 tools/new_repo.py <folder> <repo-name> <LeanName> "<Title>"

Copies the shared files and writes the small files that carry the repo's name.
Then add data/text, data/readings, data/claims.json and your proofs in <LeanName>/.
"""
import json
import subprocess
import sys
from pathlib import Path

from config import ROOT, SPDX


def main() -> int:
    if len(sys.argv) != 5:
        print(__doc__)
        return 1
    to, repo, lib, title = Path(sys.argv[1]).resolve(), *sys.argv[2:]
    to.mkdir(parents=True, exist_ok=True)
    subprocess.run([sys.executable, str(ROOT / "tools/check_shared.py"), "--copy", str(to)], check=True)
    config = json.loads((ROOT / "data/repo.json").read_text(encoding="utf-8"))
    config.update(repo=repo, lib=lib, title=title, site=f"https://solarity-ai.github.io/{repo}/", min_readings=40)
    files = {
        "lakefile.toml": (ROOT / "lakefile.toml").read_text(encoding="utf-8")
            .replace("scripture-in-lean-template", repo).replace("SampleLean", lib),
        "Main.lean": (ROOT / "Main.lean").read_text(encoding="utf-8").replace("SampleLean", lib),
        "lake-manifest.json": (ROOT / "lake-manifest.json").read_text(encoding="utf-8")
            .replace("scripture-in-lean-template", repo),
        f"{lib}.lean": f"{SPDX}\nimport {lib}.Repo\n",
        f"{lib}/Repo.lean": (ROOT / "SampleLean/Repo.lean").read_text(encoding="utf-8").replace("SampleLean", lib),
        "data/repo.json": json.dumps(config, ensure_ascii=False, indent=2) + "\n",
        "data/claims.json": '{"proved": [], "not_proved": []}\n',
        "tools/lint_allow.txt": "",
    }
    for name, text in files.items():
        p = to / name
        if not p.exists():
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_text(text, encoding="utf-8")
    print(f"✅ {repo} started in {to}: next, edit data/repo.json and add the texts")
    return 0


if __name__ == "__main__":
    sys.exit(main())
