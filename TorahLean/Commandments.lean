/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import TorahLean.generated.Commandments
import TorahLean.generated.Texts
/-!
  The 613 commandments in 2 lists: Maimonides' Book of Commandments, entry by entry, and the
  changes Nachmanides makes to it, as he adds them up at the end of his notes on that book.

  Lean checks the counting. Which list counts rightly is not a question it can answer.
-/
namespace TorahLean
open Scripture

/-- **Maimonides: 248 positive commandments, numbered 1 to 248 with none missing or doubled.** -/
theorem maimonides_positive : positive.map (·.number) = List.range' 1 248 := by decide +kernel

/-- **Maimonides: 365 negative commandments, numbered 1 to 365 with none missing or doubled.** -/
theorem maimonides_negative : negative.map (·.number) = List.range' 1 365 := by decide +kernel

/-- **248 and 365 are 613.** -/
theorem maimonides_total : positive.length = 248 ∧ negative.length = 365 ∧ positive.length + negative.length = 613 := by
  decide +kernel

def verseExists (r : Option Ref) : Bool := r.all (·.valid canon)

/-- Every verse that either list names exists in the pinned text. -/
theorem commandment_verses_exist :
    (positive ++ negative).all (verseExists ·.verse) = true ∧
    (positiveForgotten ++ positiveSplit ++ negativeForgotten ++ negativeSplit ++ negativeSingle).all (verseExists ·.verse) = true := by
  decide +kernel

/-- 595 of the 613 entries name a verse; the other 18 rest on a passage or on several. -/
theorem with_a_verse : ((positive ++ negative).filter (·.verse.isSome)).length = 595 := by decide +kernel

def increasing : List Nat → Bool
  | a :: b :: l => a < b && increasing (b :: l)
  | _ => true

/-- The numbers Nachmanides takes out are 26 different positive and 22 different negative entries of the list. -/
theorem removed_from_the_list :
    positiveRemoved.length = 26 ∧ increasing positiveRemoved = true ∧ positiveRemoved.all (· ≤ 248) = true ∧
    negativeRemoved.length = 22 ∧ increasing negativeRemoved = true ∧ negativeRemoved.all (· ≤ 365) = true := by
  decide +kernel

/-- What he adds, entry by entry. His sum counts the forgotten positive ones as 16; the printed essay on them has 17 sections. -/
theorem added_entries :
    positiveForgotten.length = 17 ∧ positiveSplit.length = 9 ∧
    negativeForgotten.length = 17 ∧ negativeSplit.length = 7 ∧ negativeSingle.length = 7 := by decide +kernel

/-- A step of Nachmanides' sum: what it is, and whether it adds or takes away. -/
structure Step where
  what : String
  adds : Bool
  many : Nat

def total : Nat → List Step → Nat
  | n, [] => n
  | n, s :: l => total (if s.adds then n + s.many else n - s.many) l

/-- His sum of the positive commandments, as he states it. -/
def positiveSteps : List Step := [
  ⟨"Entries of Maimonides he does not count", false, positiveRemoved.length⟩,
  ⟨"Commandments Maimonides left out, as he counts them", true, 16⟩,
  ⟨"Commandments he counts apart from others", true, positiveSplit.length⟩,
  ⟨"The question put to the Urim and Thummim, or the rule that one who drank wine gives no ruling: he leaves open which", true, 1⟩]

/-- His sum of the negative commandments, as he states it. -/
def negativeSteps : List Step := [
  ⟨"What the count in the book he had before him fell short", false, 7⟩,
  ⟨"Entries of Maimonides he does not count", false, negativeRemoved.length⟩,
  ⟨"2 more on idolatry, which he names without a number", false, 2⟩,
  ⟨"Commandments Maimonides left out", true, negativeForgotten.length⟩,
  ⟨"Commandments he counts as 2, or adds to a pair", true, negativeSplit.length⟩,
  ⟨"Single commandments he names in the sum", true, negativeSingle.length⟩]

/-- **Nachmanides: his changes, too, come to 248, 365 and 613.** -/
theorem nachmanides_total :
    total 248 positiveSteps = 248 ∧ total 365 negativeSteps = 365 ∧
    total 248 positiveSteps + total 365 negativeSteps = 613 := by decide +kernel

/-- The 2 lists differ: the numbers he takes out leave 222 of the 248 and 343 of the 365. With the 9 more
    that his sum takes away without a number, 334 negative ones are left (the first 3 `negativeSteps`). -/
theorem kept_entries :
    (positive.filter fun c => !positiveRemoved.contains c.number).length = 222 ∧
    (negative.filter fun c => !negativeRemoved.contains c.number).length = 343 ∧
    total 365 (negativeSteps.take 3) = 343 - 9 := by decide +kernel

end TorahLean
