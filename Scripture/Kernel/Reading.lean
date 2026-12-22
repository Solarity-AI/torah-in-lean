/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import Scripture.Kernel.Ref
/-!
  A reading: 1 source's position on 1 or more verses, paraphrased in 1 to 3
  sentences and cited, never copied. A reading may carry typed rules, so Lean can
  check that the rules of 1 reading can all be followed together.

  A reading is data with a citation, never an `axiom`: Lean checks the encoding
  of a reading, never the scripture itself.
-/
namespace Scripture

/-- The 5 values a rule can give an act. -/
inductive Value | required | recommended | permitted | discouraged | forbidden
  deriving DecidableEq, Repr, Inhabited

def Value.name : Value → String
  | .required => "required" | .recommended => "recommended" | .permitted => "permitted"
  | .discouraged => "discouraged" | .forbidden => "forbidden"

/-- A condition: the named fact holds (`true`) or does not (`false`). -/
structure Lit where
  atom  : String
  holds : Bool
  deriving DecidableEq, Repr, Inhabited

/-- A typed rule: for `who`, doing `act` has `value` when every condition holds. -/
structure Norm where
  who   : String
  act   : String
  value : Value
  conds : List Lit
  deriving DecidableEq, Repr, Inhabited

/-- `agreed` when an independent 2nd reader of the cited source agreed with the
    paraphrase, `open` until then. -/
inductive CheckState | agreed | «open»
  deriving DecidableEq, Repr, Inhabited

def CheckState.name : CheckState → String
  | .agreed => "agreed" | .open => "open"

structure Reading where
  id      : String
  verses  : List Ref
  /-- The school's place in the repo's list of schools, from 0. -/
  school  : Nat
  scholar : String
  work    : String
  locator : String
  url     : String
  claim   : String
  rules   : List Norm
  check   : CheckState
  deriving Repr, Inhabited

/-- Both condition lists can hold at once: no fact is needed both true and false. -/
def compatible (a b : List Lit) : Bool :=
  a.all fun l => b.all fun m => !(l.atom == m.atom && l.holds != m.holds)

/-- 2 rules clash when they address the same person and act, 1 makes it required
    and the other forbidden, and both can apply at once. -/
def Norm.clash (a b : Norm) : Bool :=
  ((a.value == .required && b.value == .forbidden) ||
   (a.value == .forbidden && b.value == .required)) &&
  a.who == b.who && a.act == b.act && compatible a.conds b.conds

/-- Followable: no 2 rules of the reading demand opposite things in the same case. -/
def Reading.followable (r : Reading) : Bool :=
  r.rules.all fun a => r.rules.all fun b => !a.clash b

/-- The reading cites at least 1 verse, and every verse it cites exists. -/
def Reading.citesValid (c : Canon) (r : Reading) : Bool :=
  !r.verses.isEmpty && r.verses.all (Ref.valid c)

/-- The same act, required and forbidden, both possible at once. -/
example : Norm.clash ⟨"x", "a", .required, [⟨"p", true⟩]⟩ ⟨"x", "a", .forbidden, [⟨"q", true⟩]⟩
    = true := by decide
/-- Opposite conditions keep them apart. -/
example : Norm.clash ⟨"x", "a", .required, [⟨"p", true⟩]⟩ ⟨"x", "a", .forbidden, [⟨"p", false⟩]⟩
    = false := by decide

end Scripture
