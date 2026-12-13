/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import TorahLean.Text.Verses
/-
  Which verses each encoded rule rests on, and a proof that every one of them is in the text.
-/
namespace TorahLean.Text

def num (c v : Nat) : Ref := ⟨.num, c, v⟩
def deut (c v : Nat) : Ref := ⟨.deut, c, v⟩

/-- Each rule of the encoding, with the verses it cites. -/
def citations : List (String × List Ref) := [
  ("sons before daughters",            [num 27 8]),
  ("daughters before brothers",        [num 27 8, num 27 9]),
  ("brothers before father's brothers", [num 27 9, num 27 10]),
  ("father's brothers before kinsman", [num 27 10, num 27 11]),
  ("daughters of Zelophehad",          [num 26 33, num 27 1, num 27 7]),
  ("heiress marries within the tribe", [num 36 6, num 36 7, num 36 8, num 36 9]),
  ("why: land would move tribe",       [num 36 3]),
  ("Zelophehad's daughters complied",  [num 36 10, num 36 11, num 36 12]),
  ("firstborn by birth, not favour",   [deut 21 15, deut 21 16]),
  ("firstborn's double portion",       [deut 21 17]),
  ("pi shnayim as two thirds",         [⟨.zech, 13, 8⟩]),
  ("pi shnayim elsewhere",             [⟨.kgs2, 2, 9⟩])
]

/-- Every cited verse is in the pinned text. -/
theorem citations_exist :
    citations.all (fun (_, rs) => rs.all fun r => verses.any (·.ref == r)) = true := by decide

/-- The text holds 29 verses (the cited passages in full), in both translations. -/
theorem verse_count : verses.length = 29 := by decide

end TorahLean.Text
