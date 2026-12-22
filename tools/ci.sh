#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
# SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
# Every check CI runs after `lake build`. Run it locally the same way: bash tools/ci.sh
set -u
cd "$(dirname "$0")/.." || exit 1
fail=0
run() { echo "▶ $*"; "$@" || { echo "❌ failed: $*"; fail=1; }; }
run python3 tools/check_shared.py
run python3 tools/test_checks.py
run python3 tools/pin.py
run python3 tools/gen_text.py --check
run python3 tools/check_readings.py
run python3 tools/gen_readings.py --check
run python3 tools/gen_docs.py --check
run python3 tools/lint_words.py
run python3 tools/audit.py
run python3 tools/check_text.py
run python3 tools/export_site.py --check
for extra in tools/ci.d/*; do [ -e "$extra" ] && run bash "$extra"; done
if [ "$fail" = 0 ]; then echo "✅ all checks passed"; else echo "❌ some checks failed"; fi
exit $fail
