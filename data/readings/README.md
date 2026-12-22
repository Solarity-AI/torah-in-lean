<!-- SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com> -->
<!-- SPDX-License-Identifier: LicenseRef-Solarity-AI-Use -->
# Readings: the format

1 file per topic, named in `data/repo.json`. Each line is 1 JSON object: 1 topic row, then readings, then tensions. `tools/check_readings.py` checks the format, `tools/gen_readings.py` writes the Lean files.

| Row | Fields |
| --- | --- |
| `topic` | `id`, `title`, `summary`, `key_verses` |
| `reading` | `id`, `topic`, `verses`, `school`, `scholar`, `work`, `locator`, `url`, `claim`, `rules`, `check`, `check_note` |
| `tension` | `id`, `topic`, `a`, `b`, `summary`, `resolutions` (`kind`, `by`, `note`), `state` |

- A verse is written `<book> <chapter>:<verse>`, for example `gita 2:47`; the books are listed in `data/repo.json`.

- `claim` is a paraphrase of 1 to 3 sentences, attributed to its source, without quotation marks. It never says whether a reading, a text or a religion is right.

- `url` is a public https page that shows the passage.

- `rules` may be empty. A rule has `who`, `act`, `value` (required, recommended, permitted, discouraged or forbidden) and `conds` (a leading `!` means the condition does not hold).

- `check` is `open` until a 2nd reader has compared the claim with its source, then `agreed`.

- `state` is `resolved` only when a cited reading itself resolves the tension.
