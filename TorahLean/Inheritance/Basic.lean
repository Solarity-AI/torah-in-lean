/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
/-
  The order of heirs of Numbers 27:8–11, written down so that Lean can check it.

  Lean checks this encoding, never the Torah itself.

  2 readings are encoded side by side, with no verdict:

  * `plain`: the order exactly as the verses list it
    (son, then daughter 27:8, brothers 27:9, father's brothers 27:10, nearest kinsman 27:11).
  * `mishnah`: the order of Mishnah Bava Batra 8:2, which keeps that list and places the
    father before the brothers (the father comes before all his offspring).
    In this reading a "son" or "brother" also stands for his line: his descendants take his place.

  Both readings treat the nearest kinsman of 27:11 as the last, catch-all class.
  The verses do not say what happens when no kinsman can be found; the model does not either.
-/
namespace TorahLean.Inheritance

/-- Who survives the deceased. Numbers 27:8 speaks of "a man" who dies. -/
structure Family where
  sons            : Nat   -- living sons (in the Mishnah reading: sons' lines)
  daughters       : Nat   -- living daughters (in the Mishnah reading: daughters' lines)
  father          : Bool  -- the deceased's father is alive
  brothers        : Nat   -- the deceased's brothers (his father's sons)
  fathersBrothers : Nat   -- the deceased's father's brothers
  kinsmen         : Nat   -- the nearest kinsmen "of his family" (27:11), equally near
  firstborn       : Bool  -- the father's firstborn son is among the living sons (Deut 21:17)
  deriving DecidableEq, Repr, Inhabited

/-- The classes of heirs the verses (and the Mishnah) name. -/
inductive Class
  | sons | daughters | father | brothers | fathersBrothers | kinsman
  deriving DecidableEq, Repr, Inhabited

def Class.all : List Class := [.sons, .daughters, .father, .brothers, .fathersBrothers, .kinsman]

/-- The 2 encoded readings of the order of heirs. -/
inductive Reading
  | plain    -- the verses' own list
  | mishnah  -- Mishnah Bava Batra 8:2
  deriving DecidableEq, Repr, Inhabited

def Reading.all : List Reading := [.plain, .mishnah]

/-- How many members of a class are alive. -/
def Family.count (f : Family) : Class → Nat
  | .sons            => f.sons
  | .daughters       => f.daughters
  | .father          => if f.father then 1 else 0
  | .brothers        => f.brothers
  | .fathersBrothers => f.fathersBrothers
  | .kinsman         => f.kinsmen

/-! ### Each clause of the verses, as its own condition

`applies r c f` says: under reading `r`, the clause for class `c` gives the estate to `c` in family `f`.
Each line is 1 clause, written separately, so that "exactly 1 class" is a theorem, not a definition. -/

/-- The verses' own list, clause by clause. -/
def plainApplies : Class → Family → Prop
  -- 27:8: the daughter inherits only "if a man die, and have no son", so a son comes first.
  | .sons,            f => f.sons > 0
  -- 27:8: "If a man die, and have no son, then ye shall cause his inheritance to pass unto his daughter."
  | .daughters,       f => f.sons = 0 ∧ f.daughters > 0
  -- The verses do not name the father.
  | .father,          _ => False
  -- 27:9: "And if he have no daughter, then ye shall give his inheritance unto his brethren."
  | .brothers,        f => f.sons = 0 ∧ f.daughters = 0 ∧ f.brothers > 0
  -- 27:10: "And if he have no brethren, then ye shall give his inheritance unto his father’s brethren."
  | .fathersBrothers, f => f.sons = 0 ∧ f.daughters = 0 ∧ f.brothers = 0 ∧ f.fathersBrothers > 0
  -- 27:11: "And if his father have no brethren, then ye shall give his inheritance unto his kinsman ..."
  | .kinsman,         f => f.sons = 0 ∧ f.daughters = 0 ∧ f.brothers = 0 ∧ f.fathersBrothers = 0

/-- Mishnah Bava Batra 8:2: the same list, with the father before his offspring (the brothers). -/
def mishnahApplies : Class → Family → Prop
  | .sons,            f => f.sons > 0
  | .daughters,       f => f.sons = 0 ∧ f.daughters > 0
  | .father,          f => f.sons = 0 ∧ f.daughters = 0 ∧ f.father = true
  | .brothers,        f => f.sons = 0 ∧ f.daughters = 0 ∧ f.father = false ∧ f.brothers > 0
  | .fathersBrothers, f => f.sons = 0 ∧ f.daughters = 0 ∧ f.father = false ∧ f.brothers = 0 ∧
                           f.fathersBrothers > 0
  | .kinsman,         f => f.sons = 0 ∧ f.daughters = 0 ∧ f.father = false ∧ f.brothers = 0 ∧
                           f.fathersBrothers = 0

def applies : Reading → Class → Family → Prop
  | .plain   => plainApplies
  | .mishnah => mishnahApplies

instance (r : Reading) (c : Class) (f : Family) : Decidable (applies r c f) := by
  cases r <;> cases c <;> simp only [applies, plainApplies, mishnahApplies] <;> infer_instance

/-- The class each reading names, as a function (used by the website and the shares). -/
def heir : Reading → Family → Class
  | .plain, f =>
    if f.sons > 0 then .sons
    else if f.daughters > 0 then .daughters
    else if f.brothers > 0 then .brothers
    else if f.fathersBrothers > 0 then .fathersBrothers
    else .kinsman
  | .mishnah, f =>
    if f.sons > 0 then .sons
    else if f.daughters > 0 then .daughters
    else if f.father then .father
    else if f.brothers > 0 then .brothers
    else if f.fathersBrothers > 0 then .fathersBrothers
    else .kinsman

end TorahLean.Inheritance
