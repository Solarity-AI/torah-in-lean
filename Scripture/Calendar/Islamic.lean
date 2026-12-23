/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import Scripture.Calendar.Basic
/-!
  The counted (tabular) Islamic calendar: 12 months of 30 and 29 days in turn, and 11 years of
  every 30 with 1 more day at the end. It is not the observed calendar, in which a month begins
  with the new crescent; the 2 can differ by a day or 2.
-/
namespace Scripture.Calendar

namespace Islamic

/-- `shift` picks the list of leap years; see `leap_lists`. -/
def leap (shift y : Nat) : Bool := decide (19 ≤ (11 * y + shift) % 30)

/-- 1 Muharram, from the day number of 1 Muharram of year 1. -/
def start (epoch shift y : Nat) : Nat := epoch + 354 * y + (11 * y + shift) / 30 - 354 - (11 + shift) / 30

def months (leap : Bool) : List Nat := [30, 29, 30, 29, 30, 29, 30, 29, 30, 29, 30, if leap then 30 else 29]

theorem months_sum (b : Bool) : (months b).sum = 354 + b.toNat := by cases b <;> decide

theorem start_succ (epoch shift y : Nat) (h : 1 ≤ y) :
    start epoch shift (y + 1) = start epoch shift y + (354 + (leap shift y).toNat) := by
  have e : (11 * (y + 1) + shift) / 30 = (11 * y + shift) / 30 + if 19 ≤ (11 * y + shift) % 30 then 1 else 0 := by
    split <;> omega
  have m : (11 + shift) / 30 ≤ (11 * y + shift) / 30 := Nat.div_le_div_right (by omega)
  have t : (leap shift y).toNat = if 19 ≤ (11 * y + shift) % 30 then 1 else 0 := by
    unfold leap; by_cases p : 19 ≤ (11 * y + shift) % 30 <;> simp [p]
  unfold start
  rw [t, e]
  generalize (11 * y + shift) / 30 = q at m
  generalize (11 + shift) / 30 = r at m
  split <;> omega

end Islamic

/-- A tabular calendar from its 1st day and its list of leap years. -/
def islamic (epoch shift : Nat) : Cal where
  first := 1
  start := Islamic.start epoch shift
  months y := Islamic.months (Islamic.leap shift y)
  shortest := 354
  positive := by decide
  adds y h := by rw [Islamic.months_sum]; exact Islamic.start_succ epoch shift y h
  long y _ := by rw [Islamic.months_sum]; omega

/-- Friday 16 July 622 in the Julian calendar, the epoch most tables use. -/
def fridayEpoch : Nat := 1948440

/-- Thursday 15 July 622, the epoch of the astronomers. -/
def thursdayEpoch : Nat := 1948439

/-- The most used list of leap years, with the Friday epoch. -/
def tabular : Cal := islamic fridayEpoch 3

/-- The 4 lists of 11 leap years in use: the years 2, 5, 13, 21 and 24 are in all 4, the other 6 differ. -/
theorem leap_lists :
    ((List.range' 1 30).filter (Islamic.leap 4)) = [2, 5, 7, 10, 13, 15, 18, 21, 24, 26, 29] ∧
    ((List.range' 1 30).filter (Islamic.leap 3)) = [2, 5, 7, 10, 13, 16, 18, 21, 24, 26, 29] ∧
    ((List.range' 1 30).filter (Islamic.leap 0)) = [2, 5, 8, 10, 13, 16, 19, 21, 24, 27, 29] ∧
    ((List.range' 1 30).filter (Islamic.leap 28)) = [2, 5, 8, 11, 13, 16, 19, 21, 24, 27, 30] := by decide +kernel

/-- Every list has 11 leap years in 30, so 30 years always have 10,631 days. -/
theorem thirty_years (epoch shift y : Nat) (h : 1 ≤ y) :
    Islamic.start epoch shift (y + 30) = Islamic.start epoch shift y + 10631 := by
  have e : (11 * (y + 30) + shift) / 30 = (11 * y + shift) / 30 + 11 := by omega
  have m : (11 + shift) / 30 ≤ (11 * y + shift) / 30 := Nat.div_le_div_right (by omega)
  unfold Islamic.start
  rw [e]
  generalize (11 * y + shift) / 30 = q at m
  generalize (11 + shift) / 30 = r at m
  omega

end Scripture.Calendar
