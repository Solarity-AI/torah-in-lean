/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import Scripture.Calendar.Solar
/-!
  The date of Easter: the Sunday after the calculated full moon of spring, by the Western
  (Gregorian) and by the Eastern (Julian) rule.

  `fullMoon` counts days from the last day of February, so 21 is 21 March and 49 is 18 April.
  The Western dates are in the Gregorian calendar and the Eastern dates in the Julian one.
-/
namespace Scripture.Calendar

/-- The Sunday after day `n`. A day number plus 1 leaves 0 on a Sunday when divided by 7. -/
def sundayAfter (n : Nat) : Nat := n + 7 - (n + 1) % 7

theorem sundayAfter_spec (n : Nat) : (sundayAfter n + 1) % 7 = 0 ∧ n + 1 ≤ sundayAfter n ∧ sundayAfter n ≤ n + 7 := by
  unfold sundayAfter; omega

/-- A month and a day from a count of days since the last day of February. -/
def fromMarch (n : Nat) : Nat × Nat := if n ≤ 31 then (3, n) else (4, n - 31)

namespace Western

/-- The age of the moon (epact) of the Gregorian tables, before their 2 corrections. -/
def age (y : Nat) : Nat := (11 * (y % 19 + 1) + 27 + (8 * (y / 100 + 1) + 5) / 25 + 29 * (3 * (y / 100 + 1) / 4)) % 30

/-- The epact: 24 is raised to 25, and 25 to 26 in the last 8 years of the 19-year cycle. -/
def epact (y : Nat) : Nat := if age y = 24 ∨ (age y = 25 ∧ 11 < y % 19 + 1) then age y + 1 else age y

def fullMoon (y : Nat) : Nat := if 23 < epact y then 74 - epact y else 44 - epact y

theorem fullMoon_range (y : Nat) : 21 ≤ fullMoon y ∧ fullMoon y ≤ 49 := by
  have a : age y < 30 := Nat.mod_lt _ (by decide)
  unfold fullMoon epact
  generalize age y = e at a
  generalize y % 19 = g
  split <;> split at * <;> omega

/-- The last day of February. -/
def february (y : Nat) : Nat := Gregorian.start y + 58 + (Gregorian.leap y).toNat

def easter (y : Nat) : Nat := sundayAfter (february y + fullMoon y)

/-- **The Western Easter always falls from 22 March to 25 April** (day 56 after February), on a Sunday. -/
theorem easter_range (y : Nat) :
    (easter y + 1) % 7 = 0 ∧ february y + 22 ≤ easter y ∧ easter y ≤ february y + 56 := by
  have f := fullMoon_range y
  have s := sundayAfter_spec (february y + fullMoon y)
  unfold easter; omega

/-- Both ends are reached: 22 March in 1818 and 25 April in 2038. -/
theorem ends_reached : easter 1818 = february 1818 + 22 ∧ easter 2038 = february 2038 + 56 := by decide +kernel

end Western

namespace Eastern

/-- The full moon of the 19-year cycle, in the Julian calendar. -/
def fullMoon (y : Nat) : Nat := 21 + (19 * (y % 19) + 15) % 30

theorem fullMoon_range (y : Nat) : 21 ≤ fullMoon y ∧ fullMoon y ≤ 49 := by
  have k : ∀ a < 19, 21 ≤ 21 + (19 * a + 15) % 30 ∧ 21 + (19 * a + 15) % 30 ≤ 49 := by decide
  exact k (y % 19) (Nat.mod_lt _ (by decide))

/-- The last day of February in the Julian calendar. -/
def february (y : Nat) : Nat := Julian.start y + 58 + (Julian.leap y).toNat

def easter (y : Nat) : Nat := sundayAfter (february y + fullMoon y)

/-- **The Eastern Easter always falls from 22 March to 25 April of the Julian calendar**, on a Sunday. -/
theorem easter_range (y : Nat) :
    (easter y + 1) % 7 = 0 ∧ february y + 22 ≤ easter y ∧ easter y ≤ february y + 56 := by
  have f := fullMoon_range y
  have s := sundayAfter_spec (february y + fullMoon y)
  unfold easter; omega

/-- Both ends are reached: 22 March in 1915 and 25 April in 1983, both Julian. -/
theorem ends_reached : easter 1915 = february 1915 + 22 ∧ easter 1983 = february 1983 + 56 := by decide +kernel

end Eastern

/-- The dates of 2026 and 2027 as published, all in the Gregorian calendar. -/
theorem published_easters :
    gregorian.ofDay (Western.easter 2026) = ⟨2026, 4, 5⟩ ∧ gregorian.ofDay (Eastern.easter 2026) = ⟨2026, 4, 12⟩ ∧
    gregorian.ofDay (Western.easter 2027) = ⟨2027, 3, 28⟩ ∧ gregorian.ofDay (Eastern.easter 2027) = ⟨2027, 5, 2⟩ := by
  decide +kernel

/-- From 1583 to 2582 the Eastern Easter is never earlier than the Western one. -/
theorem eastern_not_earlier : ∀ k < 1000, Western.easter (1583 + k) ≤ Eastern.easter (1583 + k) := by decide +kernel

end Scripture.Calendar
