#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
# SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
# Writes the website's data from the proved Lean code.
set -euo pipefail
lake exe export > docs/cases.json
lake exe export verses > docs/verses.json
mkdir -p results
lake exe export differences > results/differences.csv
echo "✅ wrote docs/cases.json, docs/verses.json and results/differences.csv"
