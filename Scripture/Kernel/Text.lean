/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
/-!
  How a pinned text is held in Lean.

  `strings` texts are lists of string literals. `codes` texts hold every letter as
  its Unicode number, because the Lean kernel counts numbers fast and string
  letters slowly; proofs about letters (a meter, for example) read these numbers.
  `lake exe scripture text <id>` prints both forms back, and `tools/check_text.py`
  compares the result with the pinned file byte for byte.
-/
namespace Scripture

/-- The letters of a verse, as Unicode numbers. -/
abbrev Codes := List Nat

def Codes.toText (c : Codes) : String := String.ofList (c.map Char.ofNat)

/-- 1 chapter of a pinned text: its opening verse number and its verses in order. -/
structure TextChapter where
  start  : Nat
  verses : List String
  deriving Inhabited

/-- A pinned text: for each book of the canon, its chapters. -/
structure Text where
  id       : String
  name     : String
  language : String
  /-- The text shares the canon's verse numbers. -/
  aligned  : Bool
  /-- Where an aligned text counts in its own way: (place of the book from 0, chapter, verse from which its numbers differ). -/
  own      : List (Nat × Nat × Nat) := []
  /-- Verses without a line of their own, left out or printed with the verse before: (place of the book from 0, chapter, verse). Their places stand empty in `books`. -/
  absent   : List (Nat × Nat × Nat) := []
  books    : List (List TextChapter)
  deriving Inhabited

/-- The verses the edition has: all places less the ones it leaves empty. -/
def Text.verseCount (t : Text) : Nat :=
  t.books.foldl (fun n b => b.foldl (fun m ch => m + ch.verses.length) n) 0 - t.absent.length

end Scripture
