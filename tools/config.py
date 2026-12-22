# SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
# SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
"""Shared settings: every tool reads data/repo.json through this file."""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CONFIG = json.loads((ROOT / "data/repo.json").read_text(encoding="utf-8"))
LIB = CONFIG["lib"]
GEN = ROOT / LIB / "generated"
TEXT = ROOT / "data/text"
READINGS = ROOT / "data/readings"
BOOKS = [b["id"] for b in CONFIG["books"]]
SCHOOLS = [s["id"] for s in CONFIG["schools"]]
SPDX = """/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/"""


def lean_str(x: str) -> str:
    return '"' + x.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n").replace("\t", "\\t") + '"'


def parse_ref(s: str) -> tuple[int, int, int]:
    """`gita 2:47` -> (book place from 0, chapter, verse)."""
    m = re.fullmatch(r"([a-z0-9-]+) (\d+):(\d+)", s)
    if not m or m[1] not in BOOKS:
        raise ValueError(f"bad reference {s!r} (want '<book> <chapter>:<verse>', book in {BOOKS})")
    return BOOKS.index(m[1]), int(m[2]), int(m[3])


def lean_ref(s: str) -> str:
    return "⟨%d, %d, %d⟩" % parse_ref(s)


def load_text(tid: str) -> list[tuple[tuple[int, int, int], str]]:
    rows = []
    for i, line in enumerate((TEXT / f"{tid}.tsv").read_text(encoding="utf-8").split("\n"), 1):
        if line and not line.startswith("#"):
            ref, _, verse = line.partition("\t")
            try:
                rows.append((parse_ref(ref), verse))
            except ValueError as e:
                raise SystemExit(f"❌ {tid}.tsv:{i}: {e}")
    return rows


def absent(tid: str) -> list[tuple[int, int, int]]:
    """The verses with no line of their own, as data/repo.json lists them: the edition leaves them out ("absent")
    or prints them together with the verse before ("joined")."""
    return sorted(parse_ref(x) for t in CONFIG["texts"] if t["id"] == tid for x in t.get("absent", []) + t.get("joined", []))


def skipped(b: int) -> set[int]:
    """The chapters a book of data/repo.json does not hold, such as "skip": ["1-27", "52"] for a book that opens at chapter 28."""
    ends = [x.split("-") for x in CONFIG["books"][b].get("skip", [])]
    return {c for e in ends for c in range(int(e[0]), int(e[-1]) + 1)}


def chapters(tid: str) -> dict[int, dict[int, tuple[int, list[str]]]]:
    """book -> chapter -> (opening verse, verses). Verse numbers must run without a gap, except at the
    verses that data/repo.json lists as "absent" or "joined"; those are "". A skipped chapter is there with no verses."""
    out: dict[int, dict[int, tuple[int, list[str]]]] = {}
    rows = load_text(tid)
    gone = absent(tid)
    if both := {r for r, _ in rows} & set(gone):
        raise SystemExit(f"❌ {tid}: listed as absent but in the file: {sorted(both)}")
    if gone:
        if [r for r, _ in rows] != sorted(r for r, _ in rows):
            raise SystemExit(f"❌ {tid}: the verses are out of order")
        rows = sorted(rows + [(r, "") for r in gone])
    for (b, c, v), verse in rows:
        book = out.setdefault(b, {})
        if c not in book:
            while len(book) + 1 < c and len(book) + 1 in skipped(b):
                book[len(book) + 1] = (1, [])
            if c != len(book) + 1:
                raise SystemExit(f"❌ {tid}: {BOOKS[b]} chapter {c} is out of order")
            book[c] = (v, [])
        start, verses = book[c]
        if v != start + len(verses):
            raise SystemExit(f"❌ {tid}: {BOOKS[b]} {c}:{v} does not follow the verse before it")
        verses.append(verse)
    if sorted(out) != list(range(len(BOOKS))):
        raise SystemExit(f"❌ {tid}: books {sorted(out)} are not all of {BOOKS}")
    return out


def load_topic(topic: str) -> list[dict]:
    rows = []
    for i, line in enumerate((READINGS / f"{topic}.jsonl").read_text(encoding="utf-8").split("\n"), 1):
        if line.strip():
            try:
                rows.append(json.loads(line))
            except json.JSONDecodeError as e:
                raise SystemExit(f"❌ {topic}.jsonl:{i}: {e}")
    return rows


def sync(files: dict[Path, str], check: bool, label: str) -> int:
    """Write the generated files, or with `check` fail when 1 of them is out of date."""
    stale = [p for p, t in files.items() if not p.exists() or p.read_text(encoding="utf-8") != t]
    if check:
        for p in stale:
            print(f"❌ out of date: {p.relative_to(ROOT)}")
        if not stale:
            print(f"✅ {label}: {len(files)} generated files up to date")
        return 1 if stale else 0
    for p in stale:
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(files[p], encoding="utf-8")
    print(f"✅ {label}: wrote {len(stale)} of {len(files)} files")
    return 0
