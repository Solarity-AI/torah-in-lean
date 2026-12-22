#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
# SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
# The checks of the inheritance page and its own pinned verses.
set -u
fail=0
for check in "python3 tools/inheritance/fetch_verses.py --check" "python3 tools/inheritance/gen_text.py --check" \
  "bash tools/inheritance/check_export.sh" "python3 tools/inheritance/check_text.py" "python3 tools/inheritance/check_quotes.py"; do
  $check || { echo "❌ failed: $check"; fail=1; }
done
exit $fail
