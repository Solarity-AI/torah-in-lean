/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import Scripture.Kernel.Tension
import Scripture.Kernel.Text
/-!
  Everything 1 repo shows, in 1 value: the site and the text dump are printed
  from it, so a page can only show what Lean has compiled.
-/
namespace Scripture

structure School where
  id   : String
  name : String
  deriving Repr, Inhabited

/-- A table of results computed in Lean, shown on the site. -/
structure Table where
  id      : String
  title   : String
  note    : String
  columns : List String
  rows    : List (List String)
  deriving Repr, Inhabited

structure Repo where
  canon   : Canon
  texts   : List Text
  schools : List School
  topics  : List Topic
  tables  : List Table
  deriving Inhabited

/-- The chapters of book `b` (from chapter `n` on) whose opening verse or verse count differs. -/
def differing (b : Nat) : Nat → List Chapter → List TextChapter → List (Nat × Nat)
  | _, [], [] => []
  | n, c :: cs, t :: ts =>
    let rest := differing b (n + 1) cs ts
    if c == Chapter.mk t.start t.verses.length then rest else (b, n) :: rest
  | n, _, _ => [(b, n)]

def differingFrom : Nat → Canon → List (List TextChapter) → List (Nat × Nat)
  | _, [], [] => []
  | b, c :: cs, t :: ts => differing b 1 c.chapters t ++ differingFrom (b + 1) cs ts
  | b, _, _ => [(b, 0)]

/-- The text has the canon's chapters, with the same opening verse and count in each,
    except in exactly the chapters it names in `own`. -/
def Text.matchesCanon (c : Canon) (t : Text) : Bool :=
  differingFrom 0 c t.books == t.own.map fun o => (o.1, o.2.1)

/-- The text counts this verse in its own way, so its verse with the same number says something else. -/
def Text.ownNumber (t : Text) (r : Ref) : Bool :=
  t.own.any fun o => o.1 == r.book && o.2.1 == r.chapter && o.2.2 ≤ r.verse

/-- The verse at a reference, where the text shares the canon's numbers. -/
def Text.verse? (t : Text) (r : Ref) : Option String := do
  let b ← t.books[r.book]?
  let ch ← b[r.chapter - 1]?
  if t.aligned && !t.ownNumber r && !t.absent.contains (r.book, r.chapter, r.verse) && r.chapter ≥ 1 && r.verse ≥ ch.start then ch.verses[r.verse - ch.start]? else none

end Scripture
