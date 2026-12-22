#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
# SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
# Write every generated file: Lean texts and readings, claims, pages and site data.
set -eu
cd "$(dirname "$0")/.."
python3 tools/gen_text.py
python3 tools/gen_readings.py
python3 tools/gen_docs.py
lake build
python3 tools/export_site.py
