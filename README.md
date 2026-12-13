<p align="center"><a href="https://solarityai.com"><img src="docs/assets/solarity-ai-logo.png" alt="Solarity AI" height="44"></a></p>

# Torah in Lean

<!-- solarity-loc:start -->
![~1,600 lines of code](.github/badges/lines-of-code.svg)
<!-- solarity-loc:end -->

The Torah's inheritance law, written in Lean 4: the order of heirs (Numbers 27:8–11), heiresses who marry within the tribe (Numbers 36:6–9) and the firstborn's double portion (Deuteronomy 21:15–17).

Lean proves that for every family, with any number of heirs, the verses name exactly 1 class of heirs and the shares add up to the whole estate.

Website: https://torah-in-lean.solarityai.com

> ⚠ **Draft, not yet checked by scholars.** Where traditions read the verses differently, both readings are encoded side by side, with no verdict. Do not use it to divide a real estate.

## What Lean checks, and what it does not

| Lean checks | Lean does not check |
| --- | --- |
| That this written-down reading always works | The Torah itself |
| That exactly 1 class is named and the shares add up | Which tradition's reading is right |
| That the worked cases come out as described | Heirs beyond these classes, wills, gifts, debts, a widow's claims |

A difference between 2 readings is shown as a difference between readings, with its source.

It is never called an error in the Torah.

## The readings encoded

| Question | Reading A | Reading B |
| --- | --- | --- |
| The order of heirs | The verses' own list: son, daughter, brothers, father's brothers, nearest kinsman | Mishnah Bava Batra 8:2: the same, with the father before the brothers, and each son, daughter or brother standing for his line |
| The firstborn's double portion (pi shnayim) | 2 shares: twice each other son (rabbinic, Rashi on Deut 21:17) | Two thirds of the estate, the meaning of the same phrase in Zechariah 13:8 |

Other readings are noted, not encoded: Numbers 36 as binding only its own generation (Talmud Ta'anit 30b, Bava Batra 120a), a husband inheriting his wife (Mishnah Bava Batra 8:1), and Christian views of these laws (for example the Westminster Confession 19.4). Sources and links: [data/SOURCES.md](data/SOURCES.md).

## What is proved

| Result | Where |
| --- | --- |
| For every family, exactly 1 clause of 27:8–11 applies, in both readings | `exactly_one_class`, `applies_unique`, `heir_applies` in `TorahLean/Inheritance/Order.lean` |
| The 2 orders agree except when the father is alive and there are no children; then the Mishnah names the father | `readings_agree`, `readings_differ` in the same file |
| A son comes first; a daughter inherits only without a son; brothers only without children | `sons_first`, `daughters_only_without_sons`, `brothers_only_without_children` |
| The shares always add up to exactly the whole estate, for any number of heirs, in both double-portion readings | `distribute_sound` in `TorahLean/Inheritance/Shares.lean` |
| Under the 2-shares reading the firstborn gets exactly twice each brother; the 2 readings agree exactly when there are at most 2 sons | `firstborn_twice`, `double_readings_agree_iff`, `firstbornFrac_matches` |
| The double portion goes to the son born first, whichever wife is loved (Deut 21:16) | `double_ignores_favour`, `firstOf_least`, `deut21_16_rules_out_favour` |
| If every heiress marries within her father's tribe, land stays in its tribe over any number of generations; without the rule 1 marriage moves it | `tribe_kept`, `without_rule_land_moves` in `TorahLean/Inheritance/Tribes.lean` |
| Every cited verse is in the pinned text | `citations_exist`, `verse_count` in `TorahLean/Text/Citations.lean` |
| 11 worked cases, among them the daughters of Zelophehad | `TorahLean/Inheritance/Examples.lean` |
| Every case where the encoded readings differ | `results/differences.csv`, made by `lake exe export differences` |

30 theorems and 11 checked examples. No `sorry`, no `native_decide`, no axioms.

The model's 1 assumption: when the order reaches the nearest kinsman of 27:11, at least 1 kinsman exists. The verses do not say what happens otherwise.

The verse text is JPS 1917 and the World English Bible, both public domain, SHA-256 pinned; `tools/check_quotes.py` fails the build on any quote that is not verse text.

## Build

```
lake build                    # checks every proof
bash tools/export_site.sh     # docs/cases.json, docs/verses.json and results/differences.csv, from the proved code
bash tools/ci.sh              # hashes, generated files, export, text round trip, quotes, wording lint, audit
python3 tools/fetch_verses.py # downloads the verse text again (needs the network)
```

Toolchain: `leanprover/lean4:v4.35.0` (see `lean-toolchain`).

The site is served from `docs/` by a Cloudflare Worker (`wrangler.toml`): `npx wrangler@4 deploy`.

Design: [DESIGN.md](DESIGN.md). Plan: [PLAN.md](PLAN.md).

## Coming next

Grandparents and the line beyond the father in the Mishnah's order, a son's line split among his heirs, and the Hebrew text.

A sibling of [Quran in Lean](https://github.com/Solarity-AI/quran-in-lean). Inspired by [lean-us-law](https://github.com/lexifina/lean-us-law).

## License

Free to download and use, personally or inside your organization, under the [Solarity AI Use License](LICENSE). Selling, redistributing or publishing modified versions needs written permission from Solarity AI LLC.

---
Made by [Solarity AI](https://solarityai.com) · Always Better.
© 2026 Solarity AI LLC. Solarity AI™ and the Solarity AI logo are trademarks of Solarity AI LLC. Free to use under the [Solarity AI Use License](LICENSE); see [TRADEMARKS.md](TRADEMARKS.md).
