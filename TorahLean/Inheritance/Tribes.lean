/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import TorahLean.Inheritance.Order
/-
  Numbers 36:6–9: a daughter who inherits marries within her father's tribe,
  "So shall no inheritance remove from one tribe to another tribe" (36:9).

  The worry of 36:3: if an heiress marries into another tribe, her land "will be added to the
  inheritance of the tribe whereunto they shall belong" (her husband's tribe).
  Every other heir the order names (son, father, brother, father's brother, kinsman "of his
  family") is of the deceased's own tribe, so only an heiress's marriage can move the land.

  Lean proves: if every heiress follows 36:8, land stays in its tribe forever, over any number
  of generations; without 36:8 it can move in 1 generation.
-/
namespace TorahLean.Inheritance

/-- The 12 tribes that received land (Levi received none and is not listed). -/
inductive Tribe
  | reuben | simeon | judah | issachar | zebulun | ephraim
  | manasseh | benjamin | dan | naphtali | gad | asher
  deriving DecidableEq, Repr, Inhabited

/-- 1 generation of a piece of land. -/
inductive Step
  | kin                      -- it passes to a son, father, brother, father's brother or kinsman: same tribe
  | heiress (husband : Tribe) -- it passes to a daughter, and after her to her husband's house (36:3)
  deriving DecidableEq, Repr

/-- The tribe that holds the land after 1 generation. -/
def Step.next : Tribe → Step → Tribe
  | t, .kin       => t
  | _, .heiress h => h

/-- Numbers 36:8: "every daughter, that possesseth an inheritance in any tribe of the children of
    Israel, shall be wife unto one of the family of the tribe of her father". -/
def Step.lawful : Tribe → Step → Prop
  | _, .kin       => True
  | t, .heiress h => h = t

/-- The tribe that holds the land after many generations. -/
def run (t : Tribe) (steps : List Step) : Tribe := steps.foldl Step.next t

/-- Every heiress along the way followed 36:8. -/
def allLawful : Tribe → List Step → Prop
  | _, []      => True
  | t, s :: ss => Step.lawful t s ∧ allLawful (Step.next t s) ss

/-- The order of heirs gives the land to an heiress only when there is no son. -/
theorem heiress_only_without_sons (r : Reading) (f : Family) (h : heir r f = .daughters) :
    f.sons = 0 := daughters_only_without_sons r f h

/-- Theorem 5 (36:7, 36:9): when every heiress follows 36:8, the land never leaves its tribe. -/
theorem tribe_kept (t : Tribe) (steps : List Step) (h : allLawful t steps) : run t steps = t := by
  induction steps generalizing t with
  | nil => rfl
  | cons s ss ih =>
    obtain ⟨hs, hss⟩ := h
    cases s with
    | kin => simpa [run, Step.next] using ih t hss
    | heiress u =>
      simp only [Step.lawful] at hs; subst hs
      simpa [run, Step.next] using ih u hss

/-- 36:3, the case the rule answers: an heiress of Manasseh (like the daughters of Zelophehad,
    27:1) who marries into Judah would move her land to Judah. -/
theorem without_rule_land_moves : run .manasseh [.heiress .judah] ≠ .manasseh := by decide

/-- 36:11–12: the daughters of Zelophehad married within Manasseh, so their land stayed there. -/
theorem zelophehad_land_stayed : run .manasseh [.heiress .manasseh] = .manasseh := rfl

end TorahLean.Inheritance
