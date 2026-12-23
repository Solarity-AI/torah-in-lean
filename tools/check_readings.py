#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
# SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
"""Check every row of data/readings/*.jsonl against its format and the pinned text.

Lean proves the verse checks again (`topics_ok`); this script gives readable
messages and checks what Lean does not see (links, sentence counts, unique ids).

  python3 tools/check_readings.py
"""
import re
import sys

from config import CONFIG, READINGS, ROOT, SCHOOLS, chapters, load_topic, parse_ref

VALUES = {"required", "recommended", "permitted", "discouraged", "forbidden"}
KINDS = {"context", "specific", "condition", "harmony", "preference"}
FIELDS = {
    "topic": {"type", "id", "title", "summary", "key_verses"},
    "reading": {"type", "id", "topic", "verses", "school", "scholar", "work", "locator", "url", "claim",
                "rules", "check", "check_note"},
    "tension": {"type", "id", "topic", "a", "b", "summary", "resolutions", "state"},
}
errors: list[str] = []


def err(where: str, msg: str):
    errors.append(f"{where}: {msg}")


def sentences(text: str) -> int:
    return len([x for x in re.split(r"(?<=[.!?])\s+(?=[A-Z\"'(])", text.strip()) if x])


def main() -> int:
    canon = chapters(CONFIG["canon_text"])

    def verse_ok(where: str, ref: str):
        try:
            b, c, v = parse_ref(ref)
        except ValueError as e:
            return err(where, str(e))
        start, verses = canon[b].get(c, (0, []))
        if not start <= v < start + len(verses):
            err(where, f"{ref} is not a verse")

    seen: set[str] = set()
    total = pairs = 0
    claims = (ROOT / "data/claims.json").read_text(encoding="utf-8")
    topics = [t if isinstance(t, str) else t["id"] for t in CONFIG["topics"]]
    extra = {p.stem for p in READINGS.glob("*.jsonl")} - set(topics)
    if extra:
        err("data/readings", f"files not in data/repo.json: {sorted(extra)}")
    for topic in topics:
        rows = load_topic(topic)
        if [r.get("type") for r in rows].count("topic") != 1:
            err(topic, "needs exactly 1 topic row")
        ids = {r.get("id") for r in rows if r.get("type") == "reading"}
        for i, r in enumerate(rows, 1):
            where = f"{topic}.jsonl:{i}"
            kind = r.get("type")
            if kind not in FIELDS or set(r) != FIELDS[kind]:
                err(where, f"fields of a {kind} row must be {sorted(FIELDS.get(kind, []))}")
                continue
            if kind == "topic":
                for v in r["key_verses"]:
                    verse_ok(where, v)
                continue
            if r["topic"] != topic:
                err(where, f"topic {r['topic']!r} is not {topic!r}")
            if not re.fullmatch(r"[a-z0-9][a-z0-9-]*", r["id"]) or r["id"] in seen:
                err(where, f"id {r['id']!r} is used twice or has other characters than a-z, 0-9 and -")
            seen.add(r["id"])
            if kind == "tension":
                if r["a"] not in ids or r["b"] not in ids or r["a"] == r["b"]:
                    err(where, "a and b must be 2 readings of this topic")
                if r["state"] not in ("open", "resolved") or (r["state"] == "resolved" and not r["resolutions"]):
                    err(where, "state must be open, or resolved with a resolution")
                for x in r["resolutions"]:
                    if set(x) != {"kind", "by", "note"} or x["kind"] not in KINDS or x["by"] not in ids:
                        err(where, "a resolution needs a kind, a reading of this topic and a note")
                continue
            total += 1
            pairs += len(r["rules"]) > 1
            if not r["verses"]:
                err(where, "cites no verse")
            for v in r["verses"]:
                verse_ok(where, v)
            if r["school"] not in SCHOOLS:
                err(where, f"school {r['school']!r} is not in {SCHOOLS}")
            if not r["url"].startswith("https://"):
                err(where, "needs a public https link")
            n = sentences(r["claim"])
            if not 1 <= n <= 3 or len(r["claim"]) > 700:
                err(where, f"claim must be a paraphrase of 1 to 3 sentences (found {n}, {len(r['claim'])} letters)")
            if re.search(r"[\"“”]", r["claim"]):
                err(where, "claim must be a paraphrase, without quotation marks")
            if r["check"] not in ("open", "agreed") or not r["check_note"]:
                err(where, "check must be open or agreed, with a check_note")
            for x in r["rules"]:
                if set(x) != {"who", "act", "value", "conds"} or x["value"] not in VALUES:
                    err(where, "a rule needs who, act, value and conds")
    # 1 rule cannot clash with itself: without a 2nd one Lean has compared nothing
    if not pairs and re.search(r"(?:rules?|readings?) can (?:all )?be followed|rules .*clash", claims):
        err("data/claims.json", "says the rules of a reading fit together, but no reading has 2 typed rules")
    if total < CONFIG["min_readings"]:
        err("data/readings", f"{total} readings, at least {CONFIG['min_readings']} needed")
    for e in errors:
        print("❌", e)
    if not errors:
        print(f"✅ {total} cited readings on {len(topics)} topics, each with a link and verses that exist")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
