/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import Scripture.Calendar.Basic
/-!
  The fixed Hebrew calendar, by arithmetic only.

  A day is its Julian Day Number, a plain count of days (2026-09-12 is 2461296).
  Weekdays: 0 is Sunday, 6 is Saturday.

  The rules: the mean new moon (molad) of each month is 29 days 12 hours 793 parts after the
  one before (1 hour = 1080 parts); 7 of 19 years have a 13th month; and the New Year (1 Tishri)
  waits when the molad falls at noon or later, and is moved off Sunday, Wednesday and Friday,
  with the 2 rarer delays that keep every year to a length the calendar allows.
-/
namespace Scripture.Calendar.Hebrew

/-- Months from the calendar's start to the start of year `y`. -/
def months (y : Nat) : Nat := (235 * y - 234) / 19

/-- 7 of 19 years are leap years, with 13 months. -/
def leap (y : Nat) : Bool := (7 * y + 1) % 19 < 7

/-- Parts (1/25920 day) from the start to the molad of year `y`, moved by 6 hours so that a molad at noon counts for the next day. -/
def molad (y : Nat) : Nat := 12084 + 765433 * months y

/-- The New Year never stands on a Sunday, Wednesday or Friday: it moves on by 1 day. -/
def offForbidden (d : Nat) : Nat :=
  if (d + 1) % 7 = 0 ∨ (d + 1) % 7 = 3 ∨ (d + 1) % 7 = 5 then d + 1 else d

/-- Days from the start to the New Year of `y`, before the 2 rarer delays. -/
def elapsed (y : Nat) : Nat := offForbidden (molad y / 25920)

/-- The 2 rarer delays: 2 days when the year would have 356 days, 1 day when the year before
    would have 382. `e0`, `e1` and `e2` are the New Years of the year before, this year and the next. -/
def rarer (e0 e1 e2 : Nat) : Nat := if e2 - e1 = 356 then 2 else if e1 - e0 = 382 then 1 else 0

def delay (y : Nat) : Nat := rarer (elapsed (y - 1)) (elapsed y) (elapsed (y + 1))

/-- The day of 1 Tishri, the New Year. -/
def newYear (y : Nat) : Nat := 347998 + elapsed y + delay y

def yearLength (y : Nat) : Nat := newYear (y + 1) - newYear y

def weekday (day : Nat) : Nat := (day + 1) % 7

theorem months_succ (y : Nat) (h : 1 ≤ y) :
    months (y + 1) = months y + (if leap y then 13 else 12) := by
  obtain ⟨x, rfl⟩ : ∃ x, y = x + 1 := ⟨y - 1, by omega⟩
  have e (z : Nat) : months (z + 1) = 12 * z + (7 * z + 1) / 19 := by simp only [months]; omega
  have l : 7 * (x + 1) + 1 = 7 * x + 8 := by omega
  rw [e x, e (x + 1), l]
  simp only [leap, l, decide_eq_true_eq]
  generalize 7 * x = u
  split <;> omega

theorem leap_cycle (y k : Nat) : leap (y + k) = leap (y % 19 + k) := by
  have : 7 * (y + k) + 1 = 19 * (7 * (y / 19)) + (7 * (y % 19 + k) + 1) := by omega
  simp only [leap, this, Nat.mul_add_mod]

/-- A leap year is never followed by another, and 1 of any 3 years in a row is a leap year. -/
theorem leap_spacing (y : Nat) :
    ¬(leap y = true ∧ leap (y + 1) = true) ∧ (leap y || leap (y + 1) || leap (y + 2)) = true := by
  have all : ∀ r < 19, ¬(leap (r + 0) = true ∧ leap (r + 1) = true) ∧
      (leap (r + 0) || leap (r + 1) || leap (r + 2)) = true := by decide
  have := all (y % 19) (Nat.mod_lt _ (by decide))
  rwa [← leap_cycle, ← leap_cycle, ← leap_cycle] at this

/-- What every year must satisfy, from 4 New Years in a row (before the rarer delays):
    an allowed length, and a New Year on an allowed weekday. -/
def Good (thirteen : Bool) (e0 e1 e2 e3 : Nat) : Bool :=
  let n := (e2 + rarer e1 e2 e3) - (e1 + rarer e0 e1 e2)
  let w := (e1 + rarer e0 e1 e2 + 1) % 7
  (bif thirteen then n == 383 || n == 384 || n == 385 else n == 353 || n == 354 || n == 355) &&
    !(w == 0 || w == 3 || w == 5)

theorem off_shift (q d : Nat) : offForbidden (7 * q + d) = 7 * q + offForbidden d := by
  simp only [offForbidden]; split <;> split <;> omega

theorem rarer_shift (q e0 e1 e2 : Nat) : rarer (q + e0) (q + e1) (q + e2) = rarer e0 e1 e2 := by
  simp only [rarer, Nat.add_sub_add_left]

theorem good_shift (b : Bool) (q e0 e1 e2 e3 : Nat) :
    Good b (7 * q + e0) (7 * q + e1) (7 * q + e2) (7 * q + e3) = Good b e0 e1 e2 e3 := by
  simp only [Good, rarer_shift]
  have hn (x y : Nat) : (7 * q + e2 + x) - (7 * q + e1 + y) = (e2 + x) - (e1 + y) := by omega
  have hw (y : Nat) : (7 * q + e1 + y + 1) % 7 = (e1 + y + 1) % 7 := by omega
  rw [hn, hw]

/-- The part of a molad past the full days, after `k` more months. -/
def over (k : Nat) : Nat := 765433 * k % 25920

/-- The carries `c`, `d` of 2 sums can only differ in the order of what was added. -/
def Fits (j k c d : Nat) : Bool := decide (c < d → over j < over k) && decide (d < c → over k < over j)

def patterns : List (Nat × Nat × Nat) := [(12, 12, 13), (12, 13, 12), (13, 12, 12), (13, 12, 13)]

def caseOk (p : Nat × Nat × Nat) (w c1 c2 c3 : Nat) : Bool :=
  let j := p.1; let k := j + p.2.1; let l := k + p.2.2
  !(Fits j k c1 c2 && Fits j l c1 c3 && Fits k l c2 c3) ||
    Good (p.2.1 == 13) (offForbidden w) (offForbidden (w + (765433 * j / 25920 + c1)))
      (offForbidden (w + (765433 * k / 25920 + c2))) (offForbidden (w + (765433 * l / 25920 + c3)))

/-- Every weekday `w` of the 1st molad, every run of year lengths (3 years of 12 or 13 months) and
    every way the parts of a day can carry over (`c1`, `c2`, `c3`): a check of 224 cases. -/
theorem all_cases : ∀ p ∈ patterns, ∀ w < 7, ∀ c1 < 2, ∀ c2 < 2, ∀ c3 < 2,
    caseOk p w c1 c2 c3 = true := by decide +kernel

/-- Whatever the molad `t` before the year, 4 New Years in a row are as they should be. -/
theorem window (t : Nat) (p : Nat × Nat × Nat)
    (hp : p ∈ patterns) :
    Good (p.2.1 == 13) (offForbidden (t / 25920)) (offForbidden ((t + 765433 * p.1) / 25920))
      (offForbidden ((t + 765433 * (p.1 + p.2.1)) / 25920))
      (offForbidden ((t + 765433 * (p.1 + p.2.1 + p.2.2)) / 25920)) = true := by
  have carry (k : Nat) : (t + k) / 25920 = 7 * (t / 25920 / 7) +
      (t / 25920 % 7 + (k / 25920 + (t % 25920 + k % 25920) / 25920)) := by omega
  have h0 : t / 25920 = 7 * (t / 25920 / 7) + t / 25920 % 7 := by omega
  have lt (k : Nat) : (t % 25920 + k % 25920) / 25920 < 2 := by omega
  have fits (j k : Nat) : Fits j k ((t % 25920 + 765433 * j % 25920) / 25920)
      ((t % 25920 + 765433 * k % 25920) / 25920) = true := by
    simp only [Fits, over, Bool.and_eq_true]
    constructor <;> (apply decide_eq_true; intro h; omega)
  rw [carry, carry, carry]
  conv => lhs; arg 2; rw [h0]
  simp only [off_shift, good_shift]
  have c := all_cases p hp _ (Nat.mod_lt (t / 25920) (by decide)) _ (lt (765433 * p.1))
    _ (lt (765433 * (p.1 + p.2.1))) _ (lt (765433 * (p.1 + p.2.1 + p.2.2)))
  simp only [caseOk, fits, Bool.and_self, Bool.not_true, Bool.false_or] at c
  exact c

/-- The months of a year. -/
def monthCount (y : Nat) : Nat := if leap y then 13 else 12

theorem pattern (y : Nat) : (monthCount y, monthCount (y + 1), monthCount (y + 2)) ∈ patterns := by
  have h1 := (leap_spacing y).1
  have h2 := (leap_spacing (y + 1)).1
  have h3 := (leap_spacing y).2
  simp only [monthCount, patterns]
  cases ha : leap y <;> cases hb : leap (y + 1) <;> cases hc : leap (y + 2) <;> simp_all

theorem good_year (y : Nat) (h : 1 ≤ y) :
    Good (leap (y + 1)) (elapsed y) (elapsed (y + 1)) (elapsed (y + 2)) (elapsed (y + 3)) = true := by
  have w := window (molad y) _ (pattern y)
  have m1 : molad (y + 1) = molad y + 765433 * monthCount y := by
    simp only [molad, months_succ y h, monthCount]; omega
  have m2 : molad (y + 2) = molad y + 765433 * (monthCount y + monthCount (y + 1)) := by
    have := months_succ (y + 1) (by omega)
    simp only [molad, monthCount, this, months_succ y h]; omega
  have m3 : molad (y + 3) = molad y + 765433 * (monthCount y + monthCount (y + 1) + monthCount (y + 2)) := by
    have a := months_succ (y + 2) (by omega)
    have b := months_succ (y + 1) (by omega)
    simp only [molad, monthCount, a, b, months_succ y h]; omega
  have hb : (monthCount (y + 1) == 13) = leap (y + 1) := by
    simp only [monthCount]; cases leap (y + 1) <;> rfl
  simp only [elapsed, m1, m2, m3]
  simp only [hb] at w
  exact w

/-- **Only 6 year lengths.** A common year has 353, 354 or 355 days, a leap year 383, 384 or 385. -/
theorem year_lengths (y : Nat) (h : 2 ≤ y) :
    if leap y then yearLength y = 383 ∨ yearLength y = 384 ∨ yearLength y = 385
    else yearLength y = 353 ∨ yearLength y = 354 ∨ yearLength y = 355 := by
  obtain ⟨x, rfl⟩ : ∃ x, y = x + 1 := ⟨y - 1, by omega⟩
  have g := good_year x (by omega)
  have e : yearLength (x + 1) = (elapsed (x + 2) + rarer (elapsed (x + 1)) (elapsed (x + 2)) (elapsed (x + 3)))
      - (elapsed (x + 1) + rarer (elapsed x) (elapsed (x + 1)) (elapsed (x + 2))) := by
    simp only [yearLength, newYear, delay, Nat.add_sub_cancel, show x + 1 + 1 = x + 2 from rfl,
      show x + 2 - 1 = x + 1 from rfl, show x + 2 + 1 = x + 3 from rfl]
    omega
  rw [e]
  simp only [Good, Bool.and_eq_true] at g
  cases hl : leap (x + 1) <;> simp_all [or_assoc]

/-- **The New Year never falls on a Sunday, a Wednesday or a Friday.** -/
theorem new_year_weekday (y : Nat) (h : 2 ≤ y) :
    weekday (newYear y) ≠ 0 ∧ weekday (newYear y) ≠ 3 ∧ weekday (newYear y) ≠ 5 := by
  obtain ⟨x, rfl⟩ : ∃ x, y = x + 1 := ⟨y - 1, by omega⟩
  have g := good_year x (by omega)
  have e : weekday (newYear (x + 1)) =
      (elapsed (x + 1) + rarer (elapsed x) (elapsed (x + 1)) (elapsed (x + 2)) + 1) % 7 := by
    simp only [weekday, newYear, delay, Nat.add_sub_cancel, show x + 1 + 1 = x + 2 from rfl]
    omega
  rw [e]
  simp only [Good, Bool.and_eq_true] at g
  simp_all

/-- The New Year stands where the published calendars print it: 5786 on 2025-09-23, 5787 on 2026-09-12
    and 5788 on 2027-10-02. -/
theorem published_new_years :
    newYear 5786 = 2460942 ∧ newYear 5787 = 2461296 ∧ newYear 5788 = 2461681 := by decide +kernel

/-- Each of the 6 lengths really occurs. -/
theorem lengths_occur :
    ([5781, 5786, 5783, 5784, 5782, 5787].map yearLength) = [353, 354, 355, 383, 384, 385] := by decide +kernel

/-- 15 Nisan, the 1st day of Passover: the last 6 months of a year always have 177 days. -/
def passover (y : Nat) : Nat := newYear (y + 1) - 163

/-- 10 Tishri, the Day of Atonement. -/
def atonement (y : Nat) : Nat := newYear y + 9

/-- 6 Sivan, the Feast of Weeks: 50 days after 15 Nisan. -/
def weeks (y : Nat) : Nat := passover y + 50

theorem newYear_late (y : Nat) : 347998 ≤ newYear y := by unfold newYear; omega

/-- Passover never begins on a Monday, a Wednesday or a Friday. -/
theorem passover_weekday (y : Nat) (h : 1 ≤ y) :
    weekday (passover y) ≠ 1 ∧ weekday (passover y) ≠ 3 ∧ weekday (passover y) ≠ 5 := by
  have a := new_year_weekday (y + 1) (by omega)
  have b := newYear_late (y + 1)
  unfold passover weekday at *
  omega

/-- The Day of Atonement never falls on a Friday, a Sunday or a Tuesday. -/
theorem atonement_weekday (y : Nat) (h : 2 ≤ y) :
    weekday (atonement y) ≠ 5 ∧ weekday (atonement y) ≠ 0 ∧ weekday (atonement y) ≠ 2 := by
  have a := new_year_weekday y h
  unfold atonement weekday at *
  omega

/-- The months from Tishri, for a year of `len` days: the 2nd and 3rd month take up the difference, and a leap year has 1 more of 30 days. -/
def monthsOf (len : Nat) : List Nat :=
  [30, if len % 10 = 5 then 30 else 29, if len % 10 = 3 then 29 else 30, 29, 30] ++ (if 380 < len then [30] else []) ++
    [29, 30, 29, 30, 29, 30, 29]

theorem monthsOf_sum : ∀ n ∈ [353, 354, 355, 383, 384, 385], (monthsOf n).sum = n := by decide

theorem lengths_mem (y : Nat) (h : 2 ≤ y) : yearLength y ∈ [353, 354, 355, 383, 384, 385] := by
  have l := year_lengths y h
  split at l <;> simp only [List.mem_cons, List.not_mem_nil, or_false] <;> omega

end Scripture.Calendar.Hebrew

/-- The fixed Hebrew calendar, with its months counted from Tishri. -/
def Scripture.Calendar.hebrew : Scripture.Calendar.Cal where
  first := 2
  start := Hebrew.newYear
  months y := Hebrew.monthsOf (Hebrew.yearLength y)
  shortest := 353
  positive := by decide
  adds y h := by
    have m := Hebrew.lengths_mem y h
    rw [Hebrew.monthsOf_sum _ m]
    simp only [List.mem_cons, List.not_mem_nil, or_false] at m
    unfold Hebrew.yearLength at *; omega
  long y h := by
    have m := Hebrew.lengths_mem y h
    rw [Hebrew.monthsOf_sum _ m]
    simp only [List.mem_cons, List.not_mem_nil, or_false] at m
    omega
