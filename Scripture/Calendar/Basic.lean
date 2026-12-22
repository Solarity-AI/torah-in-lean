/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
/-!
  1 shape for every calculated calendar, and 1 proof that its dates and day numbers match.

  A day is its Julian Day Number, a plain count of days. A calendar is the day number on which
  each year starts and the lengths of that year's months. From these 2, `toDay` and `ofDay`
  are the same for all calendars, and each undoes the other.
-/
namespace Scripture.Calendar

structure Date where
  year  : Nat
  month : Nat
  day   : Nat
  deriving DecidableEq, Repr, Inhabited

structure Cal where
  /-- The earliest year the calendar is used for. -/
  first    : Nat
  /-- The day number of the 1st day of a year. -/
  start    : Nat → Nat
  /-- The lengths of a year's months, in order. -/
  months   : Nat → List Nat
  /-- No year is shorter than this. -/
  shortest : Nat
  positive : 0 < shortest
  adds     : ∀ y, first ≤ y → start (y + 1) = start y + (months y).sum
  long     : ∀ y, first ≤ y → shortest ≤ (months y).sum

/-- The month and the day in it exist in a year with these month lengths. -/
def validIn : List Nat → Nat → Nat → Bool
  | l :: _, 1, d => 1 ≤ d && d ≤ l
  | _ :: ls, m + 2, d => validIn ls (m + 1) d
  | _, _, _ => false

/-- Days of the year before this day. -/
def before : List Nat → Nat → Nat → Nat
  | l :: ls, m + 2, d => l + before ls (m + 1) d
  | _, _, d => d - 1

/-- The month and the day that have `k` days of the year before them. -/
def walk : List Nat → Nat → Nat × Nat
  | [], k => (1, k + 1)
  | l :: ls, k => if k < l then (1, k + 1) else ((walk ls (k - l)).1 + 1, (walk ls (k - l)).2)

theorem walk_pos (ls : List Nat) (k : Nat) : 1 ≤ (walk ls k).1 := by
  cases ls with
  | nil => simp [walk]
  | cons l ls => simp only [walk]; split <;> simp

theorem before_walk (ls : List Nat) (k : Nat) (h : k < ls.sum) :
    before ls (walk ls k).1 (walk ls k).2 = k ∧ validIn ls (walk ls k).1 (walk ls k).2 = true := by
  induction ls generalizing k with
  | nil => simp at h
  | cons l ls ih =>
    simp only [walk]
    split
    · next hk => simp [before, validIn]; omega
    · next hk =>
      have hs : k - l < ls.sum := by simp only [List.sum_cons] at h; omega
      have i := ih (k - l) hs
      have p := walk_pos ls (k - l)
      generalize walk ls (k - l) = w at i p ⊢
      obtain ⟨m, d⟩ := w
      cases m with
      | zero => simp at p
      | succ m =>
        simp only [before, validIn] at i ⊢
        exact ⟨by omega, i.2⟩

theorem walk_before (ls : List Nat) (m d : Nat) (h : validIn ls m d = true) :
    walk ls (before ls m d) = (m, d) ∧ before ls m d < ls.sum := by
  induction ls generalizing m with
  | nil => simp [validIn] at h
  | cons l ls ih =>
    match m, h with
    | 1, h =>
      simp only [validIn, Bool.and_eq_true, decide_eq_true_eq] at h
      have : d - 1 < l := by omega
      simp only [before, walk, this, ite_true, List.sum_cons]
      exact ⟨by simp; omega, by omega⟩
    | m + 2, h =>
      simp only [validIn] at h
      have i := ih (m + 1) h
      have hn : ¬ l + before ls (m + 1) d < l := by omega
      simp only [before, walk, hn, ite_false, Nat.add_sub_cancel_left, i.1, List.sum_cons]
      exact ⟨trivial, by omega⟩

namespace Cal

/-- A date the calendar has. -/
def valid (c : Cal) (d : Date) : Bool := c.first ≤ d.year && validIn (c.months d.year) d.month d.day

/-- The day number of a date. -/
def toDay (c : Cal) (d : Date) : Nat := c.start d.year + before (c.months d.year) d.month d.day

/-- The latest of the years `first … first + k` that has started by day `n`. -/
def find (c : Cal) (n : Nat) : Nat → Nat
  | 0 => c.first
  | k + 1 => if c.start (c.first + k + 1) ≤ n then c.first + k + 1 else c.find n k

def yearOf (c : Cal) (n : Nat) : Nat := c.find n ((n - c.start c.first) / c.shortest)

/-- The date of a day number. -/
def ofDay (c : Cal) (n : Nat) : Date :=
  let y := c.yearOf n
  let w := walk (c.months y) (n - c.start y)
  ⟨y, w.1, w.2⟩

theorem grows (c : Cal) (y k : Nat) (h : c.first ≤ y) : c.start y + c.shortest * k ≤ c.start (y + k) := by
  induction k with
  | zero => simp
  | succ k ih =>
    have a := c.adds (y + k) (by omega)
    have b := c.long (y + k) (by omega)
    rw [Nat.mul_succ, ← Nat.add_assoc y k 1, a]
    omega

/-- A day belongs to 1 year only. -/
theorem year_unique (c : Cal) (n y z : Nat) (hy : c.first ≤ y) (hz : c.first ≤ z)
    (a : c.start y ≤ n) (b : n < c.start (y + 1)) (d : c.start z ≤ n) (e : n < c.start (z + 1)) : y = z := by
  have key : ∀ u v, c.first ≤ u → u < v → c.start (u + 1) ≤ c.start v := by
    intro u v hu huv
    have g := c.grows (u + 1) (v - (u + 1)) (by omega)
    have : u + 1 + (v - (u + 1)) = v := by omega
    rw [this] at g
    omega
  rcases Nat.lt_trichotomy y z with h | h | h
  · have := key y z hy h; omega
  · exact h
  · have := key z y hz h; omega

theorem find_spec (c : Cal) (n k : Nat) (lo : c.start c.first ≤ n) (hi : n < c.start (c.first + k + 1)) :
    c.first ≤ c.find n k ∧ c.start (c.find n k) ≤ n ∧ n < c.start (c.find n k + 1) := by
  induction k with
  | zero => exact ⟨Nat.le_refl _, lo, hi⟩
  | succ k ih =>
    simp only [find]
    split
    · next h => exact ⟨by omega, h, hi⟩
    · next h => exact ih (by omega)

theorem year_spec (c : Cal) (n : Nat) (lo : c.start c.first ≤ n) :
    c.first ≤ c.yearOf n ∧ c.start (c.yearOf n) ≤ n ∧ n < c.start (c.yearOf n + 1) := by
  apply c.find_spec n _ lo
  have g := c.grows c.first ((n - c.start c.first) / c.shortest + 1) (Nat.le_refl _)
  have b := Nat.lt_mul_div_succ (n - c.start c.first) c.positive
  rw [← Nat.add_assoc] at g
  omega

/-- **From a day number to a date and back.** -/
theorem toDay_ofDay (c : Cal) (n : Nat) (lo : c.start c.first ≤ n) :
    c.toDay (c.ofDay n) = n ∧ c.valid (c.ofDay n) = true := by
  have s := c.year_spec n lo
  have a := c.adds (c.yearOf n) s.1
  have w := before_walk (c.months (c.yearOf n)) (n - c.start (c.yearOf n)) (by omega)
  constructor
  · simp only [toDay, ofDay, w.1]; omega
  · simp only [valid, ofDay, w.2, Bool.and_true]; exact decide_eq_true s.1

theorem start_le_toDay (c : Cal) (d : Date) (v : c.valid d = true) : c.start c.first ≤ c.toDay d := by
  simp only [valid, Bool.and_eq_true, decide_eq_true_eq] at v
  have g := c.grows c.first (d.year - c.first) (Nat.le_refl _)
  have : c.first + (d.year - c.first) = d.year := by omega
  rw [this] at g
  simp only [toDay]; omega

/-- **From a date to its day number and back.** -/
theorem ofDay_toDay (c : Cal) (d : Date) (v : c.valid d = true) : c.ofDay (c.toDay d) = d := by
  have lo := c.start_le_toDay d v
  simp only [valid, Bool.and_eq_true, decide_eq_true_eq] at v
  have w := walk_before _ _ _ v.2
  have a := c.adds d.year v.1
  have s := c.year_spec (c.toDay d) lo
  have y : c.yearOf (c.toDay d) = d.year :=
    c.year_unique (c.toDay d) _ _ s.1 v.1 s.2.1 s.2.2 (by simp only [toDay]; omega) (by simp only [toDay]; omega)
  simp only [ofDay, y]
  have : c.toDay d - c.start d.year = before (c.months d.year) d.month d.day := by simp only [toDay]; omega
  rw [this, w.1]

/-- A date of calendar `a` as calendar `b` writes the same day. -/
def convert (a b : Cal) (d : Date) : Date := b.ofDay (a.toDay d)

/-- **Round trip.** A date taken to any other calendar and back is the same date, from the day both calendars have begun. -/
theorem round_trip (a b : Cal) (d : Date) (v : a.valid d = true) (lo : b.start b.first ≤ a.toDay d) :
    convert b a (convert a b d) = d := by
  simp only [convert, (b.toDay_ofDay _ lo).1, a.ofDay_toDay d v]

end Cal
end Scripture.Calendar
