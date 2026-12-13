<!-- SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com> -->
<!-- SPDX-License-Identifier: LicenseRef-Solarity-AI-Use -->
# Torah in Lean: plan

Status: v0.1 built 2026-12-13, modeled on [quran-in-lean](https://github.com/Solarity-AI/quran-in-lean). Public under Solarity AI at https://torah-in-lean.solarityai.com.

Draft, not yet checked by scholars.

---

## 1. One-minute summary

```mermaid
flowchart LR
  T["Verse text<br/>JPS 1917 + WEB<br/>SHA-256 pinned"] --> C["Clauses<br/>Num 27:8–11, 36:6–9<br/>Deut 21:15–17"]
  C --> R["2 readings each<br/>order: verses / Mishnah<br/>double: 2 shares / 2/3"]
  R --> P["Proved by Lean<br/>exactly 1 class<br/>shares sum to 1"]
  P --> S["Website<br/>data from lake exe export"]
```

| Question | Answer |
| --- | --- |
| What is it? | The Torah's inheritance law as Lean 4 definitions, with proofs |
| What is proved? | Every family gets exactly 1 class of heirs; the shares always add up to the whole; land stays in its tribe under Numbers 36:8 |
| Whose reading? | 2 readings side by side for each disputed point, each with its source, no verdict |
| What is it not? | A ruling, a calculator for real estates, or a judgment on any tradition |

---

## 2. Five-minute summary

### How it works

```mermaid
flowchart TB
  subgraph Text["Text (no opinions)"]
    A1[data/verses/*.tsv<br/>pinned by hash] --> A2[TorahLean/Text/Verses.lean<br/>generated]
    A2 --> A3[citations_exist<br/>every cited verse is there]
  end
  subgraph Model["Encoding (cited)"]
    B1[Order.lean: 1 condition per clause<br/>plain and mishnah]
    B2[Shares.lean: equal shares<br/>firstborn: twoShares or twoThirds]
    B3[Tribes.lean: land over generations]
  end
  subgraph Out["Output"]
    C1[docs/cases.json, docs/verses.json]
    C2[results/differences.csv]
    C3[docs/index.html]
  end
  A3 --> B1 --> B2 --> C1 --> C3
  B1 --> C2
  B3 --> C3
```

### The readings

| Point | Encoded readings | Noted only |
| --- | --- | --- |
| Order of heirs | The verses' list; Mishnah Bava Batra 8:2 (father before brothers, lines stand in) | — |
| Double portion | 2 shares (Rashi, Mishnah Bekhorot 8:9); two thirds (Zech 13:8 sense) | — |
| Numbers 36 | The rule as written | Ta'anit 30b and Bava Batra 120a: that generation only |
| Spouses | — | Mishnah Bava Batra 8:1: a husband inherits his wife |
| Binding today | — | Westminster Confession 19.4 and other traditions |

### Main theorems

| Theorem | Says |
| --- | --- |
| `exactly_one_class` | For every family and reading, exactly 1 clause applies |
| `readings_agree`, `readings_differ` | The 2 orders differ only when the father is alive with no children |
| `distribute_sound` | The parts always add up to the whole (1 assumption: a kinsman exists when reached) |
| `double_readings_agree_iff` | 2 shares and two thirds agree exactly when there are at most 2 sons |
| `tribe_kept` | Under 36:8, land never changes tribe, over any number of generations |

### Options considered (best 3 of 8)

| Option | Gains | Costs and risks |
| --- | --- | --- |
| ⭐ General proofs over any number of heirs (reasoned) | Real theorems, not a finite sweep; short proofs | ~1 day; needs care with `omega` |
| Finite sweep with `decide`, as quran-in-lean v0.1 (reasoned) | Simple, mechanical | Proves only bounded cases |
| Encode only the verses' list, no tradition (reasoned; rarely suggested) | No interpretive risk | Hides the main way the law is read in practice |

Rejected: a single "correct" reading; Hebrew grammar analysis in phase 1; modern civil succession law; wills and gifts; the widow's ketubah.

### Phases

| Phase | Output | Status |
| --- | --- | --- |
| 0 | Repo, toolchain, text pinned, licenses | ✅ |
| 1 | Order, shares, tribes, citations, proofs | ✅ |
| 2 | Website, Worker, CI | ✅ |
| 3 | Grandparents and the line beyond the father; per-line division | next |
| 4 | Hebrew text (Westminster Leningrad Codex, public domain) | later |
| 5 | Scholar review; remove the draft note | needs reviewers |

---

## 3. Spec for agentic implementation

### 3.1 Hard rules

1. Verse text is never typed by hand. `tools/fetch_verses.py` downloads it; `data/SOURCES.md` pins each file's SHA-256; `tools/fetch_verses.py --check` fails the build on a mismatch.

2. Every quote of 20+ characters in a Lean comment, or in curly quotes in Markdown or HTML, must be verse text (`tools/check_quotes.py`). Paraphrase traditions without quotation marks and link the source.

3. No `sorry`, no `native_decide`, no `axiom` declarations (`tools/audit.sh`).

4. Every reading is a separate definition with its source in a comment; no reading is called correct, true or right.

5. Banned wording (`tools/lint_words.py`, case-insensitive): `error in the torah`, `errors in the torah`, `contradiction in the torah`, `contradictions in the torah`, `the torah is wrong`, `torah is inconsistent`, `torah proved consistent`, `proved the torah`, `error in the bible`, `the bible is wrong`, `barbaric`, `primitive law`, `the correct reading`, `the right reading`, `the true meaning`.

6. The site computes nothing: every order result and share comes from `lake exe export`, checked by `tools/check_export.sh`.

7. No personal data in the repo: no names of people other than the authors cited, no email addresses except the license contact, no local paths.

### 3.2 Files

| File | Role |
| --- | --- |
| `lean-toolchain` | `leanprover/lean4:v4.35.0` (same as quran-in-lean) |
| `lakefile.toml` | Library `TorahLean`, executable `export` (root `Export.lean`) |
| `TorahLean/Inheritance/Basic.lean` | `Family`, `Class`, `Reading`, `plainApplies`, `mishnahApplies`, `applies`, `heir` |
| `TorahLean/Inheritance/Order.lean` | Order theorems |
| `TorahLean/Inheritance/Shares.lean` | `Heir`, `Result`, `Double`, `sonsShares`, `distribute`, share theorems, `Son`, `firstOf` |
| `TorahLean/Inheritance/Tribes.lean` | `Tribe`, `Step`, `run`, `allLawful`, `tribe_kept` |
| `TorahLean/Inheritance/Examples.lean` | Worked cases by `decide` |
| `TorahLean/Text/Verses.lean` | Generated by `tools/gen_text.py` |
| `TorahLean/Text/Citations.lean` | `citations`, `citations_exist`, `verse_count` |
| `Export.lean` | `lake exe export [verses|differences]` |
| `docs/index.html` | The site; reads `cases.json` and `verses.json` |
| `wrangler.toml` | Worker `torah-in-lean`, assets `./docs`, custom domain `torah-in-lean.solarityai.com` |
| `.github/workflows/lean.yml` | `lake build` then `bash tools/ci.sh`, on pull requests |

### 3.3 Interfaces

- `heir : Reading → Family → Class` returns the class whose clause applies; `heir_iff` proves it is the only one.

- `distribute : Reading → Double → Family → Result`; `Result.sound` means `denom > 0` and the parts sum to `denom`.

- `docs/cases.json`: `order.<plain|mishnah>["<s><d><f><b><u>"]` (1 = class has members) gives a class name; `shares["sons|<n>|<firstborn 0/1>|<twoShares|twoThirds>"]` and `shares["<class>|<n>"]` give `{d, s: [[heir, parts, count]]}`, n = 1–12.

- `docs/verses.json`: `[{ref, jps, web}]` in source order.

### 3.4 Checks (CI runs all after `lake build`)

```
python3 tools/fetch_verses.py --check
python3 tools/gen_text.py --check
bash tools/audit.sh
bash tools/check_export.sh
python3 tools/check_text.py
python3 tools/check_quotes.py
python3 tools/lint_words.py
```

### 3.5 Deploy

After a merge to main: `CLOUDFLARE_API_TOKEN=<token> npx wrangler@4 deploy`, then `curl -sI https://torah-in-lean.solarityai.com` must return 200.
