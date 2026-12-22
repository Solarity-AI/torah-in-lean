#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
# SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
"""Rebuild data/text/*.tsv from the published sources and compare with the pinned files.

  python3 data/fetch.py           # compare (needs the network)
  python3 data/fetch.py --write   # write the files, then run tools/pin.py --write
"""
import json
import sys
import urllib.parse
import urllib.request
import xml.etree.ElementTree as ET
from pathlib import Path

TEXT = Path(__file__).resolve().parent / "text"
BOOKS = [("gen", "Genesis"), ("exod", "Exodus"), ("lev", "Leviticus"), ("num", "Numbers"), ("deut", "Deuteronomy")]
JPS = "english|The Holy Scriptures: A New Translation (JPS 1917)"


def get(url: str) -> bytes:
    with urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": "text-check/1.0"}), timeout=60) as r:
        return r.read()


def letters(e: ET.Element) -> str:
    """The word without the markers of the transcription notes (<x>)."""
    return (e.text or "") + "".join(("" if k.tag == "x" else letters(k)) + (k.tail or "") for k in e)


def hebrew() -> str:
    """1 line per verse. Where the manuscript writes 1 word and reads another, the line keeps both:
    (written) [read]. The marks between paragraphs are left out."""
    out = []
    for book, name in BOOKS:
        for c in ET.fromstring(get(f"https://tanach.us/Books/{name}.xml")).iter("c"):
            for v in c.iter("v"):
                line = ""
                for e in v:
                    if e.tag in ("w", "k", "q"):
                        w = " ".join(letters(e).split())
                        w = {"w": w, "k": f"({w})", "q": f"[{w}]"}[e.tag]
                        line += w if not line or line.endswith("\u05be") else " " + w
                out.append(f"{book} {c.get('n')}:{v.get('n')}\t{line}\n")
    return "".join(out)


def jps() -> str:
    out = []
    for book, name in BOOKS:
        url = f"https://www.sefaria.org/api/v3/texts/{name}?version={urllib.parse.quote(JPS)}"
        version = json.loads(get(url))["versions"][0]
        assert version["license"] == "Public Domain", version["license"]
        out += [f"{book} {c}:{v}\t{' '.join(t.split())}\n"
                for c, chapter in enumerate(version["text"], 1) for v, t in enumerate(chapter, 1)]
    return "".join(out)


def main() -> int:
    bad = 0
    for name, make in (("hebrew", hebrew), ("jps1917", jps)):
        path, text = TEXT / f"{name}.tsv", make()
        if "--write" in sys.argv:
            path.write_text(text, encoding="utf-8")
        same = path.exists() and path.read_text(encoding="utf-8") == text
        bad += not same
        print("✅" if same else "❌", f"{name}: {text.count(chr(10))} lines", "match the source" if same else "differ")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
