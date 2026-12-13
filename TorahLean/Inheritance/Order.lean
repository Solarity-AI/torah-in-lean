/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import TorahLean.Inheritance.Basic
/-
  What Lean proves about the order of heirs (Numbers 27:8–11).
  Every theorem holds for every family, with any number of heirs in each class:
  Lean's kernel checks each proof, with no unproved steps and no extra axioms.
-/
namespace TorahLean.Inheritance

/-- At most 1 clause applies: no 2 classes are ever both given the estate. -/
theorem applies_unique {r : Reading} {c c' : Class} {f : Family}
    (h : applies r c f) (h' : applies r c' f) : c = c' := by
  rcases f with ⟨s, d, fa, b, fb, k, fst⟩
  cases r <;> cases c <;> cases c' <;>
    simp only [applies, plainApplies, mishnahApplies] at h h' <;>
    first | rfl | omega | (cases fa <;> simp_all) | (exfalso; omega)

/-- The class `heir` returns is one whose clause applies. -/
theorem heir_applies (r : Reading) (f : Family) : applies r (heir r f) f := by
  rcases f with ⟨s, d, fa, b, fb, k, fst⟩
  cases r <;> cases fa <;>
    simp only [heir, applies, plainApplies, mishnahApplies] <;>
    by_cases hs : s > 0 <;> by_cases hd : d > 0 <;> by_cases hb : b > 0 <;> by_cases hf : fb > 0 <;>
    simp [hs, hd, hb, hf] <;> omega

/-- Theorem 1: for every family, the verses name exactly 1 class of heirs. -/
theorem exactly_one_class (r : Reading) (f : Family) :
    ∃ c, applies r c f ∧ ∀ c', applies r c' f → c' = c :=
  ⟨heir r f, heir_applies r f, fun _ h => applies_unique h (heir_applies r f)⟩

/-- `heir` is that class, and no other. -/
theorem heir_iff (r : Reading) (f : Family) (c : Class) : applies r c f ↔ heir r f = c :=
  ⟨fun h => applies_unique (heir_applies r f) h, fun h => h ▸ heir_applies r f⟩

/-- The named class is never empty, except the catch-all nearest kinsman of 27:11. -/
theorem heir_present (r : Reading) (f : Family) (h : heir r f ≠ .kinsman) :
    f.count (heir r f) > 0 := by
  have ha := heir_applies r f
  revert h ha
  cases heir r f <;> cases r <;> cases hfa : f.father <;>
    simp [applies, plainApplies, mishnahApplies, Family.count, hfa] <;> omega

/-- A son, when there is one, always inherits (27:8). -/
theorem sons_first (r : Reading) (f : Family) (h : f.sons > 0) : heir r f = .sons := by
  cases r <;> simp [heir, h]

/-- A daughter inherits only when there is no son (27:8). -/
theorem daughters_only_without_sons (r : Reading) (f : Family) (h : heir r f = .daughters) :
    f.sons = 0 := by
  have := (heir_iff r f .daughters).2 h
  cases r <;> simp [applies, plainApplies, mishnahApplies] at this <;> omega

/-- Brothers inherit only when there is neither son nor daughter (27:9). -/
theorem brothers_only_without_children (r : Reading) (f : Family) (h : heir r f = .brothers) :
    f.sons = 0 ∧ f.daughters = 0 := by
  have := (heir_iff r f .brothers).2 h
  cases r <;> simp [applies, plainApplies, mishnahApplies] at this <;> omega

/-- The plain reading never names the father. -/
theorem plain_never_father (f : Family) : heir .plain f ≠ .father := by
  intro h
  have := (heir_iff .plain f .father).2 h
  simp [applies, plainApplies] at this

/-- Theorem 2: the 2 readings name the same class unless the father is alive and there are no children. -/
theorem readings_agree (f : Family) (h : ¬ (f.father = true ∧ f.sons = 0 ∧ f.daughters = 0)) :
    heir .plain f = heir .mishnah f := by
  rcases f with ⟨s, d, fa, b, fb, k, fst⟩
  simp only at h
  simp only [heir]
  by_cases hs : 0 < s
  · simp [hs]
  · by_cases hd : 0 < d
    · simp [hs, hd]
    · have hfa : fa = false := by cases fa <;> simp_all <;> omega
      subst hfa; simp [hs, hd]

/-- …and in exactly that case they differ: the Mishnah names the father, the plain list does not. -/
theorem readings_differ (f : Family) (h : f.father = true ∧ f.sons = 0 ∧ f.daughters = 0) :
    heir .mishnah f = .father ∧ heir .plain f ≠ .father := by
  obtain ⟨hf, hs, hd⟩ := h
  exact ⟨by simp [heir, hf, hs, hd], plain_never_father f⟩

end TorahLean.Inheritance
