#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
# SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
"""Downloads the cited verses in 2 public-domain English translations, or checks the pinned copies.

  python3 tools/inheritance/fetch_verses.py           # download into data/verses/ (needs the network)
  python3 tools/inheritance/fetch_verses.py --check   # offline: the files match the SHA-256 pinned in data/SOURCES.md

JPS 1917 comes from Sefaria's API (version "The Holy Scriptures: A New Translation (JPS 1917)", public domain).
The World English Bible (WEB, public domain) comes from api.getbible.net.
The text is stored exactly as served, except that HTML tags are removed and white space is collapsed.
"""
import hashlib
import html
import json
import re
import sys
import subprocess
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
OUT = ROOT / "data" / "verses"

# (book, chapter, first verse, last verse): every passage the project cites.
PASSAGES = [
    ("Numbers", 26, 33, 33),
    ("Numbers", 27, 1, 11),
    ("Numbers", 36, 1, 12),
    ("Deuteronomy", 21, 15, 17),
    ("II Kings", 2, 9, 9),
    ("Zechariah", 13, 8, 8),
]
WEB_BOOK = {"Numbers": 4, "Deuteronomy": 5, "II Kings": 12, "Zechariah": 38}
SHORT = {"Numbers": "Num", "Deuteronomy": "Deut", "II Kings": "2Kgs", "Zechariah": "Zech"}
FILES = ["jps1917.tsv", "web.tsv"]
JPS = "The Holy Scriptures: A New Translation (JPS 1917)"
UA = {"User-Agent": "torah-in-lean-fetch/1.0"}


def clean(s: str) -> str:
    s = re.sub(r"<sup[^>]*>.*?</sup>", "", s)
    s = re.sub(r"<i class=\"footnote\">.*?</i>", "", s)
    s = re.sub(r"<[^>]+>", "", s)
    return re.sub(r"\s+", " ", html.unescape(s)).strip()


def get(url: str):
    try:
        with urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=60) as r:
            return json.loads(r.read().decode("utf-8"))
    except urllib.error.URLError:  # an old local certificate store: let curl use the system's
        out = subprocess.run(["curl", "-sSfL", "-A", UA["User-Agent"], url], capture_output=True, check=True)
        return json.loads(out.stdout.decode("utf-8"))


def fetch_jps():
    rows = []
    for book, ch, a, b in PASSAGES:
        ref = f"{book.replace(' ', '_')}.{ch}.{a}-{b}"
        url = f"https://www.sefaria.org/api/v3/texts/{urllib.parse.quote(ref)}?version=" + urllib.parse.quote(f"english|{JPS}")
        v = get(url)["versions"][0]
        assert v["versionTitle"] == JPS, v["versionTitle"]
        text = v["text"] if isinstance(v["text"], list) else [v["text"]]
        assert len(text) == b - a + 1, (ref, len(text))
        rows += [(SHORT[book], ch, a + i, clean(t)) for i, t in enumerate(text)]
    return rows


def fetch_web():
    rows = []
    for book, ch, a, b in PASSAGES:
        j = get(f"https://api.getbible.net/v2/web/{WEB_BOOK[book]}/{ch}.json")
        vs = [v for v in j["verses"] if a <= v["verse"] <= b]
        assert len(vs) == b - a + 1, (book, ch, len(vs))
        rows += [(SHORT[book], ch, v["verse"], clean(v["text"])) for v in vs]
    return rows


def write(name, rows):
    body = "".join(f"{b}\t{c}\t{v}\t{t}\n" for b, c, v, t in rows)
    (OUT / name).write_bytes(body.encode("utf-8"))


def sha(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def pinned():
    txt = (ROOT / "data" / "SOURCES.md").read_text(encoding="utf-8")
    return dict(re.findall(r"^\| data/verses/([\w.]+) \|.*\| ([0-9a-f]{64}) \|$", txt, re.M))


def main() -> int:
    if "--check" in sys.argv:
        pins, bad = pinned(), 0
        for f in FILES:
            got = sha(OUT / f)
            if pins.get(f) == got:
                print(f"✅ data/verses/{f} matches its pinned SHA-256")
            else:
                print(f"❌ data/verses/{f}: SHA-256 {got} is not the one pinned in data/SOURCES.md")
                bad = 1
        return bad
    OUT.mkdir(parents=True, exist_ok=True)
    write("jps1917.tsv", fetch_jps())
    write("web.tsv", fetch_web())
    for f in FILES:
        print(f"data/verses/{f}  {sha(OUT / f)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
