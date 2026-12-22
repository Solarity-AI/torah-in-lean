#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
# SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
# 1 command from a fresh clone: build the proofs, run every check, say how to see the site.
#   bash start.sh           build and check
#   bash start.sh --serve   the same, then serve the site at http://localhost:8000
set -eu
cd "$(dirname "$0")"
PATH="$HOME/.elan/bin:$PATH"
if ! command -v lake >/dev/null 2>&1; then
  echo "Lean is not installed. Install it with the official installer, then run this again:"
  echo "  curl https://elan.lean-lang.org/elan-init.sh -sSf | sh"
  exit 1
fi
lake build
bash tools/ci.sh
if [ "${1:-}" = "--serve" ]; then
  echo "The site: http://localhost:8000 (stop with Ctrl+C)"
  exec python3 -m http.server 8000 --bind 127.0.0.1 --directory docs
fi
echo "To see the site: bash start.sh --serve"
