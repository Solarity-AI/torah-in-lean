/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
/-!
  Verse references for any scripture.

  A canon lists books, each with its chapters. A chapter keeps its opening verse
  number and its number of verses, so texts with running numbers fit too (in the
  Dhammapada, chapter 2 opens at verse 21).
-/
namespace Scripture

/-- 1 chapter: the number of its opening verse and how many verses it has. -/
structure Chapter where
  start : Nat
  count : Nat
  deriving DecidableEq, Repr, Inhabited

structure Book where
  id       : String
  name     : String
  chapters : List Chapter
  deriving Repr, Inhabited

abbrev Canon := List Book

/-- A verse: the book's place in the canon (from 0), the chapter (from 1) and the
    verse number as printed. -/
structure Ref where
  book    : Nat
  chapter : Nat
  verse   : Nat
  deriving DecidableEq, Repr, Inhabited

/-- The chapter a reference points into, when it exists. -/
def Canon.chapter? (c : Canon) (r : Ref) : Option Chapter :=
  match c[r.book]?, r.chapter with
  | some b, n + 1 => b.chapters[n]?
  | _, _ => none

/-- The reference names a verse that exists. -/
def Ref.valid (c : Canon) (r : Ref) : Bool :=
  match c.chapter? r with
  | some ch => Nat.ble ch.start r.verse && Nat.blt r.verse (ch.start + ch.count)
  | none => false

/-- `gita 2:47` -/
def Ref.key (c : Canon) (r : Ref) : String :=
  s!"{((c[r.book]?).map (·.id)).getD "?"} {r.chapter}:{r.verse}"

/-- The chapters that hold verses. A book that opens at chapter 28 has empty chapters 1 to 27. -/
def Book.filled (b : Book) : List Chapter := b.chapters.filter (·.count != 0)

def Book.verses (b : Book) : Nat := b.chapters.foldl (fun n ch => n + ch.count) 0

def Canon.verses (c : Canon) : Nat := c.foldl (fun n b => n + b.verses) 0

/-- 2 chapters of 3 and 2 verses, numbered 1 to 5 without a restart. -/
example : Ref.valid [⟨"b", "B", [⟨1, 3⟩, ⟨4, 2⟩]⟩] ⟨0, 2, 5⟩ = true := by decide
example : Ref.valid [⟨"b", "B", [⟨1, 3⟩, ⟨4, 2⟩]⟩] ⟨0, 2, 3⟩ = false := by decide
example : Ref.valid [⟨"b", "B", [⟨1, 3⟩, ⟨4, 2⟩]⟩] ⟨0, 0, 1⟩ = false := by decide
example : Ref.valid [⟨"b", "B", [⟨1, 3⟩, ⟨4, 2⟩]⟩] ⟨1, 1, 1⟩ = false := by decide

end Scripture
