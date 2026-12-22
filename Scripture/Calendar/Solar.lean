/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import Scripture.Calendar.Basic
/-!
  Calendars that follow the sun, or a plain count of 365 days: Gregorian, Julian, Revised Julian,
  the Indian national (Saka) calendar, the Thai solar calendar and the 3 Zoroastrian ones.
-/
namespace Scripture.Calendar

/-- 12 months with 28 or 29 days in the 2nd. -/
def romanMonths (leap : Bool) : List Nat := [31, if leap then 29 else 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]

theorem romanMonths_sum (b : Bool) : (romanMonths b).sum = 365 + b.toNat := by cases b <;> decide

/-- 1 when `p` holds, else 0. -/
theorem toNat_decide (p : Prop) [Decidable p] : (decide p).toNat = if p then 1 else 0 := by
  by_cases h : p <;> simp [h]

namespace Gregorian

/-- Every 4th year, except the century years that 400 does not divide. -/
def leap (y : Nat) : Bool := decide (y % 4 = 0 ∧ (y % 100 ≠ 0 ∨ y % 400 = 0))

/-- 1 January. -/
def start (y : Nat) : Nat := 1721060 + 365 * y + (y + 3) / 4 + (y + 399) / 400 - (y + 99) / 100

theorem start_succ (y : Nat) : start (y + 1) = start y + (365 + (leap y).toNat) := by
  have a : (y + 1 + 3) / 4 = (y + 3) / 4 + if y % 4 = 0 then 1 else 0 := by split <;> omega
  have b : (y + 1 + 99) / 100 = (y + 99) / 100 + if y % 100 = 0 then 1 else 0 := by split <;> omega
  have c : (y + 1 + 399) / 400 = (y + 399) / 400 + if y % 400 = 0 then 1 else 0 := by split <;> omega
  have small : (y + 99) / 100 ≤ y + 1 := by omega
  have p : y % 100 = 0 → y % 4 = 0 := by omega
  have q : y % 400 = 0 → y % 100 = 0 := by omega
  unfold start leap
  rw [toNat_decide, a, b, c]
  generalize (y + 3) / 4 = A
  generalize (y + 99) / 100 = B at small
  generalize (y + 399) / 400 = C
  generalize y % 400 = n at q
  generalize y % 100 = m at p q
  generalize y % 4 = k at p
  clear a b c
  -- 1 case at a time keeps this fast: every split at once would be 16 cases
  by_cases h : n = 0
  · have := q h; have := p this; simp [*]; omega
  by_cases h1 : m = 0
  · have := p h1; simp [*]; omega
  by_cases h4 : k = 0
  · simp [*]; omega
  · simp [*]; omega

end Gregorian

def gregorian : Cal where
  first := 1
  start := Gregorian.start
  months y := romanMonths (Gregorian.leap y)
  shortest := 365
  positive := by decide
  adds y _ := by rw [romanMonths_sum]; exact Gregorian.start_succ y
  long y _ := by rw [romanMonths_sum]; omega

namespace Julian

/-- Every 4th year, with no exception. -/
def leap (y : Nat) : Bool := decide (y % 4 = 0)

def start (y : Nat) : Nat := 1721058 + 365 * y + (y + 3) / 4

theorem start_succ (y : Nat) : start (y + 1) = start y + (365 + (leap y).toNat) := by
  unfold start leap
  rw [toNat_decide]; split <;> omega

end Julian

def julian : Cal where
  first := 1
  start := Julian.start
  months y := romanMonths (Julian.leap y)
  shortest := 365
  positive := by decide
  adds y _ := by rw [romanMonths_sum]; exact Julian.start_succ y
  long y _ := by rw [romanMonths_sum]; omega

namespace RevisedJulian

/-- Every 4th year; a century year only when 900 leaves 200 or 600. -/
def leap (y : Nat) : Bool := decide (y % 4 = 0 ∧ (y % 100 ≠ 0 ∨ y % 900 = 200 ∨ y % 900 = 600))

def start (y : Nat) : Nat := 1721061 + 365 * y + (y + 3) / 4 + (y + 699) / 900 + (y + 299) / 900 - (y + 99) / 100

theorem start_succ (y : Nat) : start (y + 1) = start y + (365 + (leap y).toNat) := by
  have a : (y + 1 + 3) / 4 = (y + 3) / 4 + if y % 4 = 0 then 1 else 0 := by split <;> omega
  have b : (y + 1 + 99) / 100 = (y + 99) / 100 + if y % 100 = 0 then 1 else 0 := by split <;> omega
  have c : (y + 1 + 699) / 900 = (y + 699) / 900 + if y % 900 = 200 then 1 else 0 := by split <;> omega
  have d : (y + 1 + 299) / 900 = (y + 299) / 900 + if y % 900 = 600 then 1 else 0 := by split <;> omega
  have small : (y + 99) / 100 ≤ y + 1 := by omega
  have p : y % 100 = 0 → y % 4 = 0 := by omega
  have q : y % 900 = 200 → y % 100 = 0 := by omega
  have r : y % 900 = 600 → y % 100 = 0 := by omega
  unfold start leap
  rw [toNat_decide, a, b, c, d]
  generalize (y + 3) / 4 = A
  generalize (y + 99) / 100 = B at small
  generalize (y + 699) / 900 = C
  generalize (y + 299) / 900 = D
  generalize y % 900 = n at q r
  generalize y % 100 = m at p q r
  generalize y % 4 = k at p
  clear a b c d
  by_cases h2 : n = 200
  · have := q h2; have := p this; subst h2; simp [*]; omega
  by_cases h6 : n = 600
  · have := r h6; have := p this; subst h6; simp [*]; omega
  by_cases h1 : m = 0
  · have := p h1; simp [*]; omega
  by_cases h4 : k = 0
  · simp [*]; omega
  · simp [*]; omega

end RevisedJulian

def revisedJulian : Cal where
  first := 1
  start := RevisedJulian.start
  months y := romanMonths (RevisedJulian.leap y)
  shortest := 365
  positive := by decide
  adds y _ := by rw [romanMonths_sum]; exact RevisedJulian.start_succ y
  long y _ := by rw [romanMonths_sum]; omega

/-- The Revised Julian and the Gregorian calendar agree on every day from 1 March 1600 to 28 February 2800. -/
theorem revised_agrees : ∀ k < 1200, RevisedJulian.start (1601 + k) = Gregorian.start (1601 + k) := by decide +kernel

/-- 2800 is a leap year in the Gregorian calendar only. -/
theorem revised_parts : Gregorian.leap 2800 = true ∧ RevisedJulian.leap 2800 = false := by decide

/-- The Indian national calendar: 22 March, or 21 March in a leap year, of the Gregorian year 78 later. -/
def saka : Cal where
  first := 1
  start y := Gregorian.start (y + 78) + 80
  months y := [if Gregorian.leap (y + 78) then 31 else 30, 31, 31, 31, 31, 31, 30, 30, 30, 30, 30, 30]
  shortest := 365
  positive := by decide
  adds y _ := by
    have := Gregorian.start_succ (y + 78)
    rw [show y + 1 + 78 = y + 78 + 1 by omega, this]
    cases Gregorian.leap (y + 78) <;> simp <;> omega
  long y _ := by cases Gregorian.leap (y + 78) <;> simp

/-- The Thai solar calendar: Gregorian months, years counted 543 higher. Its year opens on 1 January since 2484 (1941). -/
def thai : Cal where
  first := 2484
  start y := Gregorian.start (y - 543)
  months y := romanMonths (Gregorian.leap (y - 543))
  shortest := 365
  positive := by decide
  adds y h := by rw [romanMonths_sum, show y + 1 - 543 = y - 543 + 1 by omega]; exact Gregorian.start_succ _
  long y _ := by rw [romanMonths_sum]; omega

/-- 12 months of 30 days, then the 5 Gatha days as a 13th part of the year. -/
def zoroastrianMonths (gatha : Nat) : List Nat := [30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, gatha]

/-- A Zoroastrian calendar with no leap day, from the day number on which its year 1 starts. -/
def plain365 (epoch : Nat) : Cal where
  first := 1
  start y := epoch + 365 * y - 365
  months _ := zoroastrianMonths 5
  shortest := 365
  positive := by decide
  adds y h := by simp only [zoroastrianMonths, List.sum_cons, List.sum_nil]; omega
  long y _ := by decide

/-- Qadimi: year 1 starts on 16 June 632 (Julian), the year Yazdegerd III was crowned. -/
def qadimi : Cal := plain365 1952063

/-- Shahanshahi: 30 days behind the Qadimi calendar. -/
def shahanshahi : Cal := plain365 1952093

/-- Fasli: 1 Frawardin is always 21 March; the leap day follows the Gregorian calendar. -/
def fasli : Cal where
  first := 1
  start y := Gregorian.start (y + 630) + 79 + (Gregorian.leap (y + 630)).toNat
  months y := zoroastrianMonths (5 + (Gregorian.leap (y + 631)).toNat)
  shortest := 365
  positive := by decide
  adds y _ := by
    have := Gregorian.start_succ (y + 630)
    rw [show y + 1 + 630 = y + 630 + 1 by omega, this]
    simp only [zoroastrianMonths, List.sum_cons, List.sum_nil]; omega
  long y _ := by simp only [zoroastrianMonths, List.sum_cons, List.sum_nil]; omega

/-- **The same Zoroastrian date falls exactly 30 days later in the Shahanshahi than in the Qadimi calendar**, in every year. -/
theorem shahanshahi_offset (d : Date) (h : 1 ≤ d.year) : shahanshahi.toDay d = qadimi.toDay d + 30 := by
  simp only [Cal.toDay, shahanshahi, qadimi, plain365]; omega

/-- The new years of 2026 as published: 16 July, 15 August and 21 March. -/
theorem zoroastrian_2026 :
    gregorian.ofDay (qadimi.toDay ⟨1396, 1, 1⟩) = ⟨2026, 7, 16⟩ ∧
    gregorian.ofDay (shahanshahi.toDay ⟨1396, 1, 1⟩) = ⟨2026, 8, 15⟩ ∧
    gregorian.ofDay (fasli.toDay ⟨1396, 1, 1⟩) = ⟨2026, 3, 21⟩ := by decide +kernel

/-- Day numbers of known days: 1 January 2000 is 2451545, and 4 October 1582 (Julian) was followed by 15 October (Gregorian). -/
theorem known_days :
    gregorian.toDay ⟨2000, 1, 1⟩ = 2451545 ∧
    gregorian.toDay ⟨1582, 10, 15⟩ = julian.toDay ⟨1582, 10, 4⟩ + 1 := by decide +kernel

end Scripture.Calendar
