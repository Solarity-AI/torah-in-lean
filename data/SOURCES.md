<!-- SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com> -->
<!-- SPDX-License-Identifier: LicenseRef-Solarity-AI-Use -->
# Sources and licenses

## Verse text

| File | Translation | License | SHA-256 |
| --- | --- | --- | --- |
| `data/verses/jps1917.tsv` | The Holy Scriptures: A New Translation (JPS 1917) | Public domain | `010d5b3ff24d1225fa7c090375aa57a23d733a273210558552919fe5b67822c7` |
| `data/verses/web.tsv` | World English Bible (WEB) | Public domain | `368db0bb197c7b621a84a96beebeede42aff9e4b1a0ab1407449de1b66a68dee` |

JPS 1917 was downloaded from the Sefaria API (https://www.sefaria.org/api/v3/texts/Numbers.27.8-11), version "The Holy Scriptures: A New Translation (JPS 1917)", which Sefaria marks as public domain.

The WEB was downloaded from https://api.getbible.net/v2/web/4/27.json and the matching chapters; the WEB is public domain (https://worldenglish.bible).

Each file holds 1 verse per line: book, chapter, verse, text, separated by tabs.

The text is stored exactly as served, with HTML tags removed and white space collapsed; nothing else is changed (JPS 1917's typesetting, such as "fathers’houses" in Numbers 36:1, is kept).

`python3 tools/fetch_verses.py` downloads the files again; `python3 tools/fetch_verses.py --check` checks the hashes above, and CI runs it.

The Hebrew text is not stored here: read it at https://www.sefaria.org/Numbers.27.8 (Numbers 27), https://www.sefaria.org/Numbers.36.6 (Numbers 36) and https://www.sefaria.org/Deuteronomy.21.15 (Deuteronomy 21).

Verse numbers are the same in the Hebrew and in both translations for every verse cited.

## Passages

| Passage | Why it is here |
| --- | --- |
| Numbers 26:33 | The 5 daughters of Zelophehad, by name |
| Numbers 27:1–11 | Their case and the order of heirs (27:8–11) |
| Numbers 36:1–12 | Heiresses marry within the tribe (36:6–9) |
| Deuteronomy 21:15–17 | The firstborn's double portion |
| 2 Kings 2:9 | The same Hebrew phrase for "double portion" (pi shnayim) |
| Zechariah 13:8 | The same phrase, where it means two thirds |

## Traditions cited (not stored, linked)

| Source | Where to read it | Used for |
| --- | --- | --- |
| Mishnah Bava Batra 8:1–2 | https://www.sefaria.org/Mishnah_Bava_Batra.8.1 | The rabbinic order: a son's line before a daughter, the father before the brothers; a husband inherits his wife |
| Babylonian Talmud Bava Batra 120a | https://www.sefaria.org/Bava_Batra.120a | Shmuel: the daughters of Zelophehad could marry into any tribe; 36:6 gave them advice |
| Babylonian Talmud Ta'anit 30b | https://www.sefaria.org/Taanit.30b | Numbers 36 read as binding only that generation; the 15th of Av, when the tribes were allowed to marry one another |
| Rashi on Deuteronomy 21:17 | https://www.sefaria.org/Rashi_on_Deuteronomy.21.17 | The double portion as the share of 2 brothers |
| Mishnah Bekhorot 8:9 | https://www.sefaria.org/Mishnah_Bekhorot.8.9 | The double portion comes from the father's estate, not the mother's |
| Westminster Confession of Faith 19.4 (1646) | https://www.opc.org/wcf.html (chapter 19, section 4) | A Reformed Protestant view: Israel's judicial laws ended with that state, binding others only by their general equity |
