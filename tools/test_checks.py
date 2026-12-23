#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
# SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
"""The checks must fail when they should: each test feeds 1 bad input to 1 check.

  python3 tools/test_checks.py
"""
import json
import re
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

import audit
import config
from config import CONFIG, ROOT


class Audit(unittest.TestCase):
    def test_open_proofs_are_found(self):
        for src in ["theorem a : True := by sorry", "theorem a : 1 = 1 := by native_decide",
                    "theorem a : 1 = 1 := by decide +native", "axiom a : False", "private axiom a : False",
                    "@[simp] axiom a : False", "x\nunsafe def f := 1"]:
            self.assertTrue(audit.forbidden(src), src)

    def test_words_in_comments_and_strings_pass(self):
        for src in ["-- no sorry here", "/- never an `axiom` -/", '/-- 0 "sorry" -/\ndef a := "native_decide"',
                    "theorem axiomatic : True := trivial"]:
            self.assertEqual(audit.forbidden(src), [], src)

    def test_line_numbers(self):
        self.assertEqual(audit.forbidden("/- 1\n2 -/\n\ntheorem a : True := sorry"), [4])

    def test_axioms_are_read_across_lines(self):
        out = "'A.b' depends on axioms: [propext,\n Lean.ofReduceBool,\n Quot.sound]\n'A.c' does not depend on any axioms\n"
        self.assertEqual(audit.axioms(out), [("A.b", {"propext", "Lean.ofReduceBool", "Quot.sound"}), ("A.c", set())])


class Chapters(unittest.TestCase):
    def test_a_missing_chapter_must_be_named(self):
        rows = [((0, 3, 1), "x"), ((0, 5, 1), "y")]
        for skip, holds in ((["1-2", "4"], True), (["1-2"], False), ([], False)):
            book = {"id": "a", "name": "A", "skip": skip}
            with mock.patch.multiple(config, CONFIG={"books": [book], "texts": []}, BOOKS=["a"], load_text=lambda _: rows):
                if holds:
                    self.assertEqual(config.chapters("t"), {0: {1: (1, []), 2: (1, []), 3: (1, ["x"]), 4: (1, []), 5: (1, ["y"])}})
                else:
                    self.assertRaises(SystemExit, config.chapters, "t")


class Files(unittest.TestCase):
    """Each test changes 1 thing in a copy of the repo; the named check must then fail."""

    def setUp(self):
        self.dir = Path(tempfile.mkdtemp())
        for f in ["tools", "data", "docs", CONFIG["lib"], "Scripture"]:
            shutil.copytree(ROOT / f, self.dir / f, ignore=shutil.ignore_patterns("__pycache__"))
        for f in ["README.md", "Claims.lean", "Scripture.lean"]:
            shutil.copy(ROOT / f, self.dir / f)
        subprocess.run(["git", "init", "-q", str(self.dir)], check=True)

    def tearDown(self):
        shutil.rmtree(self.dir)

    def check(self, *cmd) -> int:
        return subprocess.run([sys.executable, *cmd], cwd=self.dir, capture_output=True).returncode

    def change(self, path: Path, old: str, new: str):
        text = path.read_text(encoding="utf-8")
        self.assertIn(old, text)
        path.write_text(text.replace(old, new, 1), encoding="utf-8")

    def topic(self) -> Path:
        return sorted((self.dir / "data/readings").glob("*.jsonl"))[0]

    def test_a_changed_text_fails(self):
        self.assertEqual(self.check("tools/pin.py"), 0)
        text = self.dir / f"data/text/{CONFIG['canon_text']}.tsv"
        text.write_bytes(text.read_bytes().replace(b"\t", b"\t ", 1))
        self.assertEqual(self.check("tools/pin.py"), 1)
        self.assertEqual(self.check("tools/gen_text.py", "--check"), 1)

    def test_a_verse_listed_as_absent_must_be_absent(self):
        text = (self.dir / f"data/text/{CONFIG['canon_text']}.tsv").read_text(encoding="utf-8")
        ref = next(l for l in text.split("\n") if l and not l.startswith("#")).split("\t")[0]
        repo = self.dir / "data/repo.json"
        config = json.loads(repo.read_text(encoding="utf-8"))
        next(t for t in config["texts"] if t["id"] == CONFIG["canon_text"])["absent"] = [ref]
        repo.write_text(json.dumps(config, ensure_ascii=False), encoding="utf-8")
        self.assertEqual(self.check("tools/gen_text.py", "--check"), 1)

    def test_a_verse_that_does_not_exist_fails(self):
        self.assertEqual(self.check("tools/check_readings.py"), 0)
        ref = re.search(r'"verses": \["([^"]+)"', self.topic().read_text(encoding="utf-8"))[1]
        self.change(self.topic(), f'"verses": ["{ref}"', f'"verses": ["{ref}999"')
        self.assertEqual(self.check("tools/check_readings.py"), 1)

    def test_a_reading_without_a_public_link_fails(self):
        self.change(self.topic(), '"url": "https://', '"url": "http://')
        self.assertEqual(self.check("tools/check_readings.py"), 1)

    def test_rules_that_fit_together_need_2_rules(self):
        self.change(self.dir / "data/claims.json", '"claim": "', '"claim": "The rules of a reading can be followed together. ')
        for f in (self.dir / "data/readings").glob("*.jsonl"):
            f.write_text(re.sub(r'"rules": \[.*?\], "check"', '"rules": [], "check"', f.read_text(encoding="utf-8")), encoding="utf-8")
        self.assertEqual(self.check("tools/check_readings.py"), 1)

    def test_a_judging_phrase_fails(self):
        self.assertEqual(self.check("tools/lint_words.py"), 0)
        (self.dir / "note.md").write_text(f"There is an error in the {CONFIG['scripture_names'][0]}.\n", encoding="utf-8")
        self.assertEqual(self.check("tools/lint_words.py"), 1)

    def test_the_words_of_a_pinned_text_are_not_judged(self):
        word = "here" + "tic"  # in 2 parts, so that this file passes the check itself
        self.change(self.dir / "docs/site.json", '"verse": "', f'"verse": "The {word} said \\"no\\". ')
        self.assertEqual(self.check("tools/lint_words.py"), 0)
        self.change(self.dir / "docs/site.json", '"claim": "', f'"claim": "The {word} said no. ')
        self.assertEqual(self.check("tools/lint_words.py"), 1)

    def test_a_claim_without_its_theorem_fails(self):
        self.assertEqual(self.check("tools/gen_docs.py", "--check"), 0)
        self.change(self.dir / "data/claims.json", '"theorem": "', '"theorem": "Nowhere.no_such_')
        self.assertEqual(self.check("tools/gen_docs.py", "--check"), 1)


class Page(unittest.TestCase):
    def test_a_table_fits_a_phone(self):
        """On a phone a row becomes a small card: each cell names its column, and a date never breaks."""
        js, css = ((ROOT / "docs" / f).read_text(encoding="utf-8") for f in ("app.js", "style.css"))
        self.assertIn('"scroll stack"', js)
        self.assertIn("td.dataset.label = columns[i]", js)
        self.assertIn('el("span", "whole", x)', js)
        self.assertRegex(css, r"\.stack td::before \{[^}]*attr\(data-label\)")
        self.assertRegex(css, r"\.whole \{ white-space: nowrap; \}")


if __name__ == "__main__":
    unittest.main(verbosity=1)
