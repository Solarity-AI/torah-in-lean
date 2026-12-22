/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import Scripture.Kernel.Reading
/-!
  An apparent tension between 2 readings, and how sources resolve it.
  A tension is between encoded readings, never in the text itself.
-/
namespace Scripture

/-- How a tension is resolved: each verse has its own setting (`context`), a
    specific verse narrows a general one (`specific`), a condition limits a rule
    (`condition`), both are read so they fit (`harmony`), or 1 reading is
    preferred with a reason (`preference`). -/
inductive ResolutionKind | context | specific | condition | harmony | preference
  deriving DecidableEq, Repr, Inhabited

def ResolutionKind.name : ResolutionKind → String
  | .context => "context" | .specific => "specific" | .condition => "condition"
  | .harmony => "harmony" | .preference => "preference"

/-- 1 way to resolve a tension, held by the reading at place `by_` in the topic. -/
structure Resolution where
  kind : ResolutionKind
  by_  : Nat
  note : String
  deriving Repr, Inhabited

inductive TensionState | resolved | «open»
  deriving DecidableEq, Repr, Inhabited

def TensionState.name : TensionState → String
  | .resolved => "resolved" | .open => "open"

/-- `a` and `b` are the places of the 2 readings in the topic's list, from 0. -/
structure Tension where
  id          : String
  a           : Nat
  b           : Nat
  summary     : String
  resolutions : List Resolution
  state       : TensionState
  deriving Repr, Inhabited

/-- Both sides and every resolver are readings of the topic (`n` of them), and a
    `resolved` tension has at least 1 resolution. -/
def Tension.wellFormed (n : Nat) (t : Tension) : Bool :=
  Nat.blt t.a n && Nat.blt t.b n && t.a != t.b &&
  t.resolutions.all (fun r => Nat.blt r.by_ n) &&
  (t.state == .open || !t.resolutions.isEmpty)

/-- A topic: its key verses, its readings and the tensions between them. -/
structure Topic where
  id        : String
  title     : String
  summary   : String
  keyVerses : List Ref
  readings  : List Reading
  tensions  : List Tension
  deriving Repr, Inhabited

/-- Each of the repo's `schools` has at least 1 reading in the topic. -/
def Topic.covered (schools : Nat) (t : Topic) : Bool :=
  (List.range schools).all fun s => t.readings.any (fun r => Nat.beq r.school s)

/-- Everything Lean checks about a topic's data. -/
def Topic.ok (c : Canon) (schools : Nat) (t : Topic) : Bool :=
  t.keyVerses.all (Ref.valid c) &&
  t.readings.all (Reading.citesValid c) &&
  t.readings.all Reading.followable &&
  t.readings.all (fun r => Nat.blt r.school schools) &&
  t.tensions.all (Tension.wellFormed t.readings.length) &&
  t.covered schools

end Scripture
