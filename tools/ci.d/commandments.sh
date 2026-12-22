#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
# SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
# The Lean lists of commandments are the pinned ones.
exec python3 tools/gen_commandments.py --check
