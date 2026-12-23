<p align="center"><a href="https://solarityai.com"><img src="docs/assets/solarity-ai-logo.png" alt="Solarity AI" height="44"></a></p>

# Torah in Lean

**Live demo:** https://solarity-ai.github.io/torah-in-lean/

<!-- solarity-loc:start -->
![~1,600 lines of code](.github/badges/lines-of-code.svg)
<!-- solarity-loc:end -->

The Torah in Hebrew and English, pinned unchanged, with facts that Lean 4 (a proof language in which a machine checks every step) proves about its festival calendar, its 613 counted commandments and its inheritance law. Beside them, 47 cited readings from rabbinic sources, Maimonides and Nachmanides on 7 topics.

> ⚠ **Draft, not yet checked by scholars.** Readings are paraphrases of their sources, shown with no verdict. Do not use the inheritance page to divide a real estate.

## Start

```sh
git clone https://github.com/Solarity-AI/torah-in-lean && cd torah-in-lean && bash start.sh
```

It builds the proofs and runs every check. `bash start.sh --serve` also shows the site at http://localhost:8000. You need git, Python 3.9 or newer, and Lean ([elan](https://github.com/leanprover/elan); `start.sh` prints the install line when it is missing).

## The 3 headline proofs

1. **The year.** In the fixed Hebrew calendar a year has 353, 354, 355, 383, 384 or 385 days and no other length, in every year from 2 on. [Hebrew.lean](Scripture/Calendar/Hebrew.lean)

2. **The festivals.** The New Year never falls on a Sunday, a Wednesday or a Friday; the Day of Atonement, Booths, Passover and Weeks have such weekdays too. [Festivals.lean](TorahLean/Festivals.lean)

3. **The 613 commandments.** Maimonides' list has 248 positive and 365 negative entries, and the changes Nachmanides makes to it come to 248 and 365 again. [Commandments.lean](TorahLean/Commandments.lean)

## What is proven, and what is not

<!-- claims:start -->
| Claim | Theorem | File | State |
| --- | --- | --- | --- |
| In the fixed Hebrew calendar every year from 2 on has 353, 354 or 355 days, or 383, 384 or 385 in a leap year | `year_lengths` | [TorahLean/Festivals.lean](TorahLean/Festivals.lean) | proven |
| In the same calendar the New Year never falls on a Sunday, Wednesday or Friday; the Day of Atonement, the 1st day of Booths, the 1st day of Passover and the Feast of Weeks have such weekdays too | `festival_weekdays` | [TorahLean/Festivals.lean](TorahLean/Festivals.lean) | proven |
| Maimonides' list has 248 positive and 365 negative commandments, 613 together | `maimonides_total` | [TorahLean/Commandments.lean](TorahLean/Commandments.lean) | proven |
| Nachmanides' sum, as he states it, also comes to 248, 365 and 613, with other entries | `nachmanides_total` | [TorahLean/Commandments.lean](TorahLean/Commandments.lean) | proven |

| Claim | Why | State |
| --- | --- | --- |
| Which list of the 613 is right | Both are shown; Lean checks the counting only | not proven |
| That the 613 titles match the 2 books | They are short labels of our own, with a verse where the book names 1, and wait for a 2nd reader | not proven |
| Why Nachmanides counts 16 forgotten positive commandments | The printed essay on them has 17 sections; his sum is used as he states it | not proven |
| Every item of Nachmanides' negative sum | The 7 by which the count fell short and 2 entries on idolatry are numbers in his text, not a list | not proven |
| That the 2 rarer delays are written as the tradition writes them | Lean states them by the year lengths they prevent, 356 and 382 days; Maimonides gives the weekday and hour of the new moon (Sanctification of the New Month 7:4-5) | not proven |
| That the fixed calendar was used in every century | Lean proves what the rules give; history says since when they were used | not proven |
| Which school reads the text rightly | Readings are shown side by side, with no verdict | not proven |
| That a paraphrase matches its source | Lean cannot read the source; each reading links to it and waits for a 2nd reader | not proven |

All 14 claims with their proofs: [docs/what-is-proven.md](docs/what-is-proven.md).
<!-- claims:end -->

## The inheritance law

A page of its own shows who inherits by Numbers 27:8–11, Numbers 36:6–9 and Deuteronomy 21:15–17: [the inheritance calculator](https://solarity-ai.github.io/torah-in-lean/inheritance/).

### The readings encoded

| Question | Reading A | Reading B |
| --- | --- | --- |
| The order of heirs | The verses' own list: son, daughter, brothers, father's brothers, nearest kinsman | Mishnah Bava Batra 8:2: the same, with the father before the brothers, and each son, daughter or brother standing for his line |
| The firstborn's double portion (pi shnayim) | 2 shares: twice each other son (rabbinic, Rashi on Deut 21:17) | Two thirds of the estate, the meaning of the same phrase in Zechariah 13:8; the Talmud asks about it and answers no (Bava Batra 122b–123a) |

Other readings are noted, not encoded: Numbers 36 as binding only its own generation (Talmud Ta'anit 30b, Bava Batra 120a), a husband inheriting his wife (Mishnah Bava Batra 8:1), and Christian views of these laws (for example the Westminster Confession 19.4). Sources and links: [data/SOURCES.md](data/SOURCES.md).

### What is proved there

| Result | Where |
| --- | --- |
| For every family, exactly 1 clause of 27:8–11 applies, in both readings | `exactly_one_class`, `applies_unique`, `heir_applies` in `TorahLean/Inheritance/Order.lean` |
| The 2 orders agree except when the father is alive and there are no children; then the Mishnah names the father | `readings_agree`, `readings_differ` in the same file |
| A son comes first; a daughter inherits only without a son; brothers only without children | `sons_first`, `daughters_only_without_sons`, `brothers_only_without_children` |
| The shares add up to exactly the whole estate, for any number of heirs, in both double-portion readings, with the 1 assumption below | `distribute_sound` in `TorahLean/Inheritance/Shares.lean` |
| Under the 2-shares reading the firstborn gets exactly twice each brother; the 2 readings agree exactly when there are at most 2 sons | `firstborn_twice`, `double_readings_agree_iff`, `firstbornFrac_matches` |
| The double portion goes to the son born first, whichever wife is loved (Deut 21:16) | `double_ignores_favour`, `firstOf_least`, `deut21_16_rules_out_favour` |
| If every heiress marries within her father's tribe, land stays in its tribe over any number of generations; without the rule 1 marriage moves it | `tribe_kept`, `without_rule_land_moves` in `TorahLean/Inheritance/Tribes.lean` |
| Every cited verse is in the pinned text | `citations_exist`, `verse_count` in `TorahLean/Text/Citations.lean` |
| 11 worked cases, among them the daughters of Zelophehad | `TorahLean/Inheritance/Examples.lean` |
| Where the encoded readings differ: the order for every family, the double portion for 3 to 12 sons | `results/differences.csv`, made by `lake exe export differences` |

30 theorems and 11 checked examples. No `sorry`, no `native_decide`, no axioms.

The model's 1 assumption: when the order reaches the nearest kinsman of 27:11, at least 1 kinsman exists. The verses do not say what happens otherwise.

The verse text is JPS 1917 and the World English Bible, both public domain, SHA-256 pinned; `tools/check_quotes.py` fails the build on any quote that is not verse text.

Not covered yet: grandparents and the line beyond the father in the Mishnah's order, and a son's line split among his heirs.

## Where things are

| Part | Where |
| --- | --- |
| The pinned texts, their hashes and licenses | [data/SOURCES.md](data/SOURCES.md) |
| The readings | [data/readings](data/readings) |
| The 2 lists of commandments | [data/commandments](data/commandments) |
| The proofs | [TorahLean](TorahLean), [Scripture/Calendar](Scripture/Calendar) |
| The checks CI runs | [tools/ci.sh](tools/ci.sh), [tools/ci.d](tools/ci.d) |
| The site | [docs](docs), served by GitHub Pages |

The shared parts come from [scripture-in-lean-template](https://github.com/Solarity-AI/scripture-in-lean-template).

## License

Free to download and use, personally or inside your organization, under the [Solarity AI Use License](LICENSE). Selling, redistributing or publishing modified versions needs written permission from Solarity AI LLC.

---
Made by [Solarity AI](https://solarityai.com) · Always Better.
© 2026 Solarity AI LLC. Solarity AI™ and the Solarity AI logo are trademarks of Solarity AI LLC. Free to use under the [Solarity AI Use License](LICENSE); see [TRADEMARKS.md](TRADEMARKS.md).
