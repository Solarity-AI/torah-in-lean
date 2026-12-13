/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import TorahLean.Inheritance.Shares
/-! Worked cases, each checked by Lean's kernel. -/
namespace TorahLean.Inheritance

/-- A family, written positionally: sons, daughters, father, brothers, father's brothers,
    kinsmen, firstborn among the sons. -/
def fam (s d : Nat) (fa : Bool) (b fb k : Nat) (fst : Bool) : Family := ⟨s, d, fa, b, fb, k, fst⟩

/-- The daughters of Zelophehad (26:33, 27:1–7): no sons, 5 daughters. Each gets 1/5,
    in both readings. -/
example : distribute .plain .twoShares (fam 0 5 false 0 0 1 false) =
    ⟨5, List.replicate 5 (.daughter, 1)⟩ := by decide
example : heir .mishnah (fam 0 5 false 0 0 1 false) = .daughters := by decide

/-- 3 sons, the firstborn among them, `twoShares` reading: 2/4, 1/4, 1/4. -/
example : distribute .plain .twoShares (fam 3 2 true 1 0 1 true) =
    ⟨4, [(.firstborn, 2), (.son, 1), (.son, 1)]⟩ := by decide

/-- The same 3 sons, `twoThirds` reading: 4/6, 1/6, 1/6. -/
example : distribute .plain .twoThirds (fam 3 2 true 1 0 1 true) =
    ⟨6, [(.firstborn, 4), (.son, 1), (.son, 1)]⟩ := by decide

/-- 2 sons, the firstborn among them: both readings give 2/3 and 1/3. -/
example : distribute .plain .twoShares (fam 2 0 false 0 0 1 true) = ⟨3, [(.firstborn, 2), (.son, 1)]⟩ := by
  decide
example : distribute .plain .twoThirds (fam 2 0 false 0 0 1 true) = ⟨3, [(.firstborn, 2), (.son, 1)]⟩ := by
  decide

/-- Daughters share alike even when the firstborn flag is set: the double portion is a son's (21:17). -/
example : distribute .plain .twoShares (fam 0 2 false 0 0 1 true) = ⟨2, [(.daughter, 1), (.daughter, 1)]⟩ := by
  decide

/-- No children, the father and 2 brothers alive: the readings differ.
    The verses' list names the brothers (27:9); the Mishnah names the father. -/
example : heir .plain (fam 0 0 true 2 0 1 false) = .brothers := by decide
example : heir .mishnah (fam 0 0 true 2 0 1 false) = .father := by decide

/-- No children, no father, no brothers, 1 father's brother: he takes all (27:10). -/
example : distribute .mishnah .twoShares (fam 0 0 false 0 1 1 false) = ⟨1, [(.fathersBrother, 1)]⟩ := by decide

/-- Nobody in the first classes: the nearest kinsman takes all (27:11). -/
example : distribute .plain .twoShares (fam 0 0 false 0 0 1 false) = ⟨1, [(.kinsman, 1)]⟩ := by decide

end TorahLean.Inheritance
