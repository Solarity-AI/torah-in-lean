/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import TorahLean.Inheritance.Order
/-
  How the named class divides the estate.

  * The members of a class share equally (the verses give no other proportion).
  * Deuteronomy 21:17: the firstborn son gets "a double portion of all that he hath".
    The Hebrew phrase is pi shnayim. 2 readings are encoded side by side, with no verdict:
    - `twoShares`: twice the share of each other son (the rabbinic reading, for example
      Rashi on Deuteronomy 21:17): with n sons, the firstborn gets 2 parts of n + 1.
    - `twoThirds`: two thirds of the estate, the meaning the same phrase has in Zechariah 13:8
      ("Two parts therein shall be cut off and die; But the third shall be left therein").
      The Talmud (Bava Batra 122b-123a) asks whether Deuteronomy means this, and answers no.
  * Deuteronomy 21:16: the father "may not make the son of the beloved the first-born before
    the son of the hated, who is the first-born".

  Shares are whole numbers of parts out of a denominator, so every check is exact.
-/
namespace TorahLean.Inheritance

/-- Who receives a part of the estate. -/
inductive Heir
  | firstborn | son | daughter | father | brother | fathersBrother | kinsman
  deriving DecidableEq, Repr, Inhabited

/-- A division of the estate: each heir gets `parts / denom`. -/
structure Result where
  denom  : Nat
  shares : List (Heir × Nat)
  deriving DecidableEq, Repr

def total (l : List (Heir × Nat)) : Nat := (l.map Prod.snd).foldr (· + ·) 0

/-- The shares add up to exactly the whole estate: nothing is lost and nothing is given twice. -/
def Result.sound (r : Result) : Prop := r.denom > 0 ∧ total r.shares = r.denom

/-- The 2 encoded readings of the firstborn's "double portion" (Deut 21:17). -/
inductive Double
  | twoShares  -- twice each other son's share
  | twoThirds  -- two thirds of the estate
  deriving DecidableEq, Repr, Inhabited

def Double.all : List Double := [.twoShares, .twoThirds]

/-- `n` heirs of 1 kind, 1 part each. -/
def equal (h : Heir) (n : Nat) : Result := ⟨n, List.replicate n (h, 1)⟩

/-- The sons' division. `fb` says the firstborn is among them. -/
def sonsShares : Double → Bool → Nat → Result
  | _,          false, n => equal .son n
  | .twoShares, true,  n => ⟨n + 1, (.firstborn, 2) :: List.replicate (n - 1) (.son, 1)⟩
  | .twoThirds, true,  n =>
    if n ≤ 1 then ⟨1, [(.firstborn, 1)]⟩
    else ⟨3 * (n - 1), (.firstborn, 2 * (n - 1)) :: List.replicate (n - 1) (.son, 1)⟩

/-- The whole division: first the class the order names, then its members' shares. -/
def distribute (r : Reading) (d : Double) (f : Family) : Result :=
  match heir r f with
  | .sons            => sonsShares d (f.firstborn && decide (f.sons > 0)) f.sons
  | .daughters       => equal .daughter f.daughters
  | .father          => ⟨1, [(.father, 1)]⟩
  | .brothers        => equal .brother f.brothers
  | .fathersBrothers => equal .fathersBrother f.fathersBrothers
  | .kinsman         => equal .kinsman f.kinsmen

theorem total_cons (h : Heir) (n : Nat) (l : List (Heir × Nat)) :
    total ((h, n) :: l) = n + total l := by
  simp [total]

theorem total_replicate (h : Heir) (n : Nat) : total (List.replicate n (h, 1)) = n := by
  induction n with
  | zero => rfl
  | succ k ih => rw [List.replicate_succ, total_cons, ih]; omega

theorem equal_sound (h : Heir) (n : Nat) (hn : n > 0) : (equal h n).sound :=
  ⟨hn, total_replicate h n⟩

theorem sonsShares_sound (d : Double) (fb : Bool) (n : Nat) (hn : n > 0) :
    (sonsShares d fb n).sound := by
  cases fb with
  | false => cases d <;> exact equal_sound _ _ hn
  | true =>
    cases d with
    | twoShares =>
      show n + 1 > 0 ∧ total ((.firstborn, 2) :: List.replicate (n - 1) (.son, 1)) = n + 1
      rw [total_cons, total_replicate]; omega
    | twoThirds =>
      by_cases h1 : n ≤ 1
      · rw [show sonsShares .twoThirds true n = ⟨1, [(.firstborn, 1)]⟩ by simp [sonsShares, h1]]
        exact ⟨Nat.one_pos, rfl⟩
      · rw [show sonsShares .twoThirds true n =
            ⟨3 * (n - 1), (.firstborn, 2 * (n - 1)) :: List.replicate (n - 1) (.son, 1)⟩ by
              simp [sonsShares, h1]]
        show 3 * (n - 1) > 0 ∧
          total ((.firstborn, 2 * (n - 1)) :: List.replicate (n - 1) (.son, 1)) = 3 * (n - 1)
        exact ⟨by omega, by rw [total_cons, total_replicate]; omega⟩

/-- Theorem 3: whenever the named class has a member, the shares add up to exactly the whole estate.
    For every class but the nearest kinsman, the order itself guarantees a member (`heir_present`);
    for the kinsman of 27:11 it is the model's 1 assumption: when he is named, `f.kinsmen > 0`. -/
theorem distribute_sound (r : Reading) (d : Double) (f : Family)
    (hk : heir r f = .kinsman → f.kinsmen > 0) :
    (distribute r d f).sound := by
  have hp := heir_present r f
  unfold distribute
  cases h : heir r f with
  | sons => simp only [h, Family.count] at hp ⊢; exact sonsShares_sound _ _ _ (hp (by decide))
  | daughters => simp only [h, Family.count] at hp ⊢; exact equal_sound _ _ (hp (by decide))
  | father => exact ⟨Nat.one_pos, rfl⟩
  | brothers => simp only [h, Family.count] at hp ⊢; exact equal_sound _ _ (hp (by decide))
  | fathersBrothers => simp only [h, Family.count] at hp ⊢; exact equal_sound _ _ (hp (by decide))
  | kinsman => exact equal_sound _ _ (hk h)

/-- The firstborn's fraction of the estate, reduced, under each reading (n sons, n ≥ 1). -/
def firstbornFrac : Double → Nat → Nat × Nat
  | .twoShares, n => (2, n + 1)
  | .twoThirds, n => if n ≤ 1 then (1, 1) else (2, 3)

/-- The fraction above is the one the division really gives (parts / denom, cross-multiplied). -/
theorem firstbornFrac_matches (d : Double) (n : Nat) :
    ∃ p, (sonsShares d true n).shares.head? = some (.firstborn, p) ∧
      p * (firstbornFrac d n).2 = (firstbornFrac d n).1 * (sonsShares d true n).denom := by
  cases d with
  | twoShares => exact ⟨2, rfl, by simp [firstbornFrac, sonsShares] <;> omega⟩
  | twoThirds =>
    by_cases h1 : n ≤ 1
    · exact ⟨1, by simp [sonsShares, h1], by simp [firstbornFrac, sonsShares, h1]⟩
    · exact ⟨2 * (n - 1), by simp [sonsShares, h1], by simp [firstbornFrac, sonsShares, h1] <;> omega⟩

/-- Under the `twoShares` reading, the firstborn gets exactly twice what each other son gets. -/
theorem firstborn_twice (n : Nat) :
    (sonsShares .twoShares true n).shares.head? = some (.firstborn, 2) ∧
    ∀ e ∈ (sonsShares .twoShares true n).shares.tail, e = (.son, 1) := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp [sonsShares] at he
  exact he.2

/-- Theorem 4: the 2 readings of "double portion" give the firstborn the same fraction
    exactly when there are at most 2 sons. With 3 or more they differ. -/
theorem double_readings_agree_iff (n : Nat) (hn : n > 0) :
    (firstbornFrac .twoShares n).1 * (firstbornFrac .twoThirds n).2 =
      (firstbornFrac .twoThirds n).1 * (firstbornFrac .twoShares n).2 ↔ n ≤ 2 := by
  by_cases h1 : n ≤ 1 <;> simp [firstbornFrac, h1] <;> omega

/-! ### Deuteronomy 21:15–16: the firstborn by birth, not by favour -/

/-- A son of a man with 2 wives (Deut 21:15): his place in birth order and his mother. -/
structure Son where
  born   : Nat
  mother : Bool  -- the 2 wives: `true` the beloved, `false` the hated
  deriving DecidableEq, Repr

/-- The first-born: the son with the lowest birth order. -/
def firstOf : List Son → Option Son
  | [] => none
  | s :: rest =>
    match firstOf rest with
    | none => some s
    | some t => if s.born ≤ t.born then some s else some t

/-- The rule of 21:16: the double portion goes to the first-born whichever wife is beloved. -/
def doubleGoesTo (_beloved : Bool) (sons : List Son) : Option Son := firstOf sons

/-- The rule 21:16 forbids: the double portion to the beloved wife's eldest son. -/
def byFavour (beloved : Bool) (sons : List Son) : Option Son :=
  firstOf (sons.filter (·.mother == beloved))

/-- The encoding never reads which wife is beloved (true by construction; stated so it stays true). -/
theorem double_ignores_favour (sons : List Son) (b b' : Bool) :
    doubleGoesTo b sons = doubleGoesTo b' sons := rfl

theorem firstOf_some (s : Son) (l : List Son) : firstOf (s :: l) ≠ none := by
  simp only [firstOf]
  cases firstOf l with
  | none => simp
  | some t => by_cases h : s.born ≤ t.born <;> simp [h]

/-- The first-born is a son, born no later than any other son. -/
theorem firstOf_least (sons : List Son) (s : Son) (h : firstOf sons = some s) :
    s ∈ sons ∧ ∀ t ∈ sons, s.born ≤ t.born := by
  induction sons generalizing s with
  | nil => simp [firstOf] at h
  | cons x rest ih =>
    cases hr : firstOf rest with
    | none =>
      have hnil : rest = [] := by
        cases rest with
        | nil => rfl
        | cons y ys => exact absurd hr (firstOf_some y ys)
      subst hnil
      simp only [firstOf] at h
      injection h with h; subst h
      simp
    | some t =>
      obtain ⟨ht, hmin⟩ := ih t hr
      simp only [firstOf, hr] at h
      by_cases hle : x.born ≤ t.born
      · simp only [hle, ↓reduceIte] at h
        injection h with h; subst h
        refine ⟨by simp, fun u hu => ?_⟩
        rcases List.mem_cons.mp hu with rfl | hu
        · exact Nat.le_refl _
        · exact Nat.le_trans hle (hmin u hu)
      · simp only [hle, ↓reduceIte] at h
        injection h with h; subst h
        refine ⟨List.mem_cons_of_mem _ ht, fun u hu => ?_⟩
        rcases List.mem_cons.mp hu with rfl | hu
        · omega
        · exact hmin u hu

/-- The case of 21:15: the hated wife's son was born first, the beloved wife's son second.
    The verse's rule gives him the double portion; the forbidden rule would not. -/
def deut21_15 : List Son := [⟨1, false⟩, ⟨2, true⟩]

theorem deut21_16_firstborn_of_hated : doubleGoesTo true deut21_15 = some ⟨1, false⟩ := by decide

theorem deut21_16_rules_out_favour : byFavour true deut21_15 ≠ doubleGoesTo true deut21_15 := by
  decide

end TorahLean.Inheritance
