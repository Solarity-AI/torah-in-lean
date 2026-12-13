#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
# SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
# Every check CI runs after `lake build`. Run it locally the same way: bash tools/ci.sh
set -u
fail=0
PY=${PYTHON:-python3}
run() { echo "▶ $*" >&2; "$@" || { echo "❌ failed: $*"; fail=1; }; }
run $PY tools/fetch_verses.py --check
run $PY tools/gen_text.py --check
run bash tools/audit.sh
run bash tools/check_export.sh
run $PY tools/check_text.py
run $PY tools/check_quotes.py
run $PY tools/lint_words.py
if [ "$fail" = 0 ]; then echo "✅ all checks passed"; else echo "❌ some checks failed"; fi
exit $fail
