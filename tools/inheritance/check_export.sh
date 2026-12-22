#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
# SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
# The committed site data must equal what `lake exe export` makes now.
set -u
tmp=$(mktemp -d)
lake exe export > "$tmp/cases.json" && lake exe export verses > "$tmp/verses.json" &&
  lake exe export differences > "$tmp/differences.csv" || exit 1
bad=0
for f in cases.json verses.json; do
  if cmp -s "$tmp/$f" "docs/inheritance/$f"; then echo "✅ docs/inheritance/$f matches lake exe export"
  else echo "❌ docs/inheritance/$f is out of date: run bash tools/inheritance/export_site.sh"; bad=1; fi
done
if cmp -s "$tmp/differences.csv" results/differences.csv; then
  echo "✅ results/differences.csv matches lake exe export differences"
else echo "❌ results/differences.csv is out of date: run bash tools/inheritance/export_site.sh"; bad=1; fi
exit $bad
