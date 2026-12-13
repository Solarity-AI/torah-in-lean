#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
# SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
# No sorry, no native_decide, no axiom declarations in any Lean file.
set -u
hits=$(grep -rnE '\bsorry\b|native_decide|^\s*(private\s+)?axiom\b' --include='*.lean' TorahLean *.lean || true)
if [ -n "$hits" ]; then echo "❌ audit:"; echo "$hits"; exit 1; fi
echo "✅ audit: no sorry, native_decide or axiom"
