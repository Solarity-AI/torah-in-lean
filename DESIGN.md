<!-- SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com> -->
<!-- SPDX-License-Identifier: LicenseRef-Solarity-AI-Use -->
# Design

The shared site of [scripture-in-lean-template](https://github.com/Solarity-AI/scripture-in-lean-template/blob/main/DESIGN.md): navy canvas, gold highlight, Newsreader and Manrope, collapsible cards.

- The 3 schools use the gold, teal and sky chips, in the order rabbinic sources, Maimonides, Nachmanides. The order is by time and is no ranking.

- Hebrew runs from right to left, in the reader's own system font.

- Check every change at 360, 1536 and 2560 px.

## The inheritance page

[docs/inheritance](docs/inheritance) keeps its own look:

The site is 1 deep cedar-green color world with parchment-amber highlights.

It is a sibling of quran-in-lean.solarityai.com: the same layout and quality, its own colors.

| Token | Value |
| --- | --- |
| Canvas | Cedar gradient `#0b1f1a` → `#0f2e26` → `#14302a` (never white) |
| Panels | `rgba(14, 44, 36, .80)`, alternate `rgba(20, 52, 40, .74)`, 1 px amber line at 24% |
| Highlight | Parchment amber `#F2C57C` (big numbers, the lit step of the order, verse references) |
| Verses' own list (plain reading) | Sky `#8ecae6` chip and left border |
| Mishnah reading | Olive `#b5d99c` chip and left border |
| Two-thirds reading of the double portion | Apricot `#f4a261` chip and left border |
| Readings differ | Apricot `#f4a261` "⚠ readings differ" chip |
| Proved | Mint `#7ee0b5` "✓ proved" chip |
| Headings | Fraunces 600 |
| Body | Figtree 400–800, 17 px (19 px at 2000 px and wider) |
| Secondary text | 14 px on phones, 15 px on laptops, 17 px at 2000 px and wider |
| Radius | 22 px panels, 16 px cards, pill chips |

Rules:

- No pink or magenta anywhere, and no white or near-white page background.

- 1 showpiece: the order of heirs drawn as a ladder of steps, with the step the family reaches lit in amber.

- Every theorem, verse passage and tradition note is a collapsible card: closed shows the verdict and 2–4 key facts, open shows the detail.

- Readings are shown side by side, each with its source, and never ranked: no "correct", "true" or "right" reading.

- Every order result and every share on the page comes from `docs/cases.json` (made by `lake exe export`) and every verse from `docs/verses.json` (made by `lake exe export verses`); the page computes nothing itself.

- Verses are quoted only from those files; `tools/check_quotes.py` fails the build on any other curly-quoted text that is not a verse.

- The draft note ("Draft, not yet checked by scholars") stays visible in the header until a scholar review is recorded.

- Data pages: a page whose list or table can grow past about 20 items ships with every data operation that fits its data: search, filters, sorting, grouping, paging or "show more", a count ("12 of 340"), bulk actions and filter state kept in the address; check this whenever such a page is built or changed.

- Check every change at 360, 1536 and 2560 px.
