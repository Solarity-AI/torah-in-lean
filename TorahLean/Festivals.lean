/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import Scripture.Calendar.Easter
import Scripture.Calendar.Hebrew
/-!
  The festivals of Leviticus 23 in the fixed Hebrew calendar, for every year from 2 on.
  The proofs about the calendar are in `Scripture/Calendar/Hebrew.lean`; this file reads them for the festivals.
-/
namespace TorahLean
open Scripture.Calendar

/-- **Only 6 year lengths**: 353, 354 or 355 days in a common year, 383, 384 or 385 in a leap year. -/
theorem year_lengths (y : Nat) (h : 2 ≤ y) :
    if Hebrew.leap y then Hebrew.yearLength y = 383 ∨ Hebrew.yearLength y = 384 ∨ Hebrew.yearLength y = 385
    else Hebrew.yearLength y = 353 ∨ Hebrew.yearLength y = 354 ∨ Hebrew.yearLength y = 355 :=
  Hebrew.year_lengths y h

/-- 15 Tishri, the 1st day of the Feast of Booths. -/
def booths (y : Nat) : Nat := Hebrew.newYear y + 14

/-- **Weekdays that no year allows** (0 is Sunday): the New Year never on 0, 3 or 5, the Day of Atonement never on
    5, 0 or 2, Booths as the New Year, Passover never on 1, 3 or 5, and the Feast of Weeks never on 2, 4 or 6. -/
theorem festival_weekdays (y : Nat) (h : 2 ≤ y) :
    Hebrew.weekday (Hebrew.newYear y) ∉ [0, 3, 5] ∧
    Hebrew.weekday (Hebrew.atonement y) ∉ [5, 0, 2] ∧
    Hebrew.weekday (booths y) ∉ [0, 3, 5] ∧
    Hebrew.weekday (Hebrew.passover y) ∉ [1, 3, 5] ∧
    Hebrew.weekday (Hebrew.weeks y) ∉ [2, 4, 6] := by
  have a := Hebrew.new_year_weekday y h
  have b := Hebrew.new_year_weekday (y + 1) (by omega)
  have c := Hebrew.newYear_late (y + 1)
  simp only [List.mem_cons, List.not_mem_nil, or_false, not_or]
  unfold Hebrew.atonement booths Hebrew.weeks Hebrew.passover Hebrew.weekday at *
  omega

def weekdayName (d : Nat) : String :=
  ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"].getD (Hebrew.weekday d) ""

def two (n : Nat) : String := if n < 10 then s!"0{n}" else toString n

/-- A day number as a Gregorian date with its weekday. -/
def printed (d : Nat) : String :=
  let g := gregorian.ofDay d
  s!"{g.year}-{two g.month}-{two g.day}, {weekdayName d}"

end TorahLean
