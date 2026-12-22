/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import TorahLean
/-!
  Writes the website's data from the proved Lean code.

    lake exe export          -- docs/inheritance/cases.json: the order of heirs and every division, 1–12 heirs per class
    lake exe export verses   -- docs/inheritance/verses.json: the cited verses in both translations
    lake exe export differences -- results/differences.csv: every case where the encoded readings differ
-/
open TorahLean.Inheritance TorahLean.Text

def jsonStr (s : String) : String :=
  let esc := s.foldl (fun acc c =>
    acc ++ (match c with
      | '"' => "\\\"" | '\\' => "\\\\" | '\n' => "\\n" | '\t' => "\\t"
      | c => c.toString)) ""
  "\"" ++ esc ++ "\""

def className : Class → String
  | .sons => "sons" | .daughters => "daughters" | .father => "father"
  | .brothers => "brothers" | .fathersBrothers => "fathersBrothers" | .kinsman => "kinsman"

def heirName : Heir → String
  | .firstborn => "firstborn" | .son => "son" | .daughter => "daughter" | .father => "father"
  | .brother => "brother" | .fathersBrother => "fathersBrother" | .kinsman => "kinsman"

def readingName : Reading → String
  | .plain => "plain" | .mishnah => "mishnah"

def doubleName : Double → String
  | .twoShares => "twoShares" | .twoThirds => "twoThirds"

def bit (b : Bool) : String := if b then "1" else "0"
def bools : List Bool := [false, true]

/-- Shares grouped as [heir, parts, how many heirs get that many parts]. -/
def group (l : List (Heir × Nat)) : List (Heir × Nat × Nat) :=
  l.foldl (fun acc (h, p) =>
    match acc.reverse with
    | (h', p', k) :: rest => if h' == h && p' == p then (rest.reverse ++ [(h, p, k + 1)]) else acc ++ [(h, p, 1)]
    | [] => [(h, p, 1)]) []

def resultJson (r : Result) : String :=
  let sh := (group r.shares).map (fun (h, p, k) => s!"[\"{heirName h}\",{p},{k}]")
  s!"\{\"d\":{r.denom},\"s\":[{",".intercalate sh}]}"

/-- The order depends only on which classes have members: sons, daughters, father, brothers,
    father's brothers (1 = present). -/
def orderRows (r : Reading) : List String :=
  bools.flatMap fun s => bools.flatMap fun d => bools.flatMap fun fa => bools.flatMap fun b =>
  bools.map fun fb =>
    let f : Family := ⟨if s then 1 else 0, if d then 1 else 0, fa, if b then 1 else 0,
      if fb then 1 else 0, 1, false⟩
    s!"\"{bit s}{bit d}{bit fa}{bit b}{bit fb}\":\"{className (heir r f)}\""

def ns : List Nat := (List.range 12).map (· + 1)

/-- Every division, per class and number of heirs, computed by `distribute` itself. -/
def shareRows : List String :=
  let sons := Double.all.flatMap fun d => bools.flatMap fun fst => ns.map fun n =>
    s!"\"sons|{n}|{bit fst}|{doubleName d}\":{resultJson (distribute .plain d ⟨n, 0, false, 0, 0, 1, fst⟩)}"
  let one (c : Class) (mk : Nat → Family) := ns.map fun n =>
    s!"\"{className c}|{n}\":{resultJson (distribute .mishnah .twoShares (mk n))}"
  sons ++ one .daughters (fun n => ⟨0, n, false, 0, 0, 1, false⟩)
    ++ [s!"\"father|1\":{resultJson (distribute .mishnah .twoShares ⟨0, 0, true, 0, 0, 1, false⟩)}"]
    ++ one .brothers (fun n => ⟨0, 0, false, n, 0, 1, false⟩)
    ++ one .fathersBrothers (fun n => ⟨0, 0, false, 0, n, 1, false⟩)
    ++ one .kinsman (fun n => ⟨0, 0, false, 0, 0, n, false⟩)

def casesJson : String :=
  let order := Reading.all.map fun r =>
    s!"\"{readingName r}\":\{\n" ++ ",\n".intercalate (orderRows r) ++ "}"
  "{\"order\":{\n" ++ ",\n".intercalate order ++ "},\n\"shares\":{\n" ++
    ",\n".intercalate shareRows ++ "}}"

def bookName : Book → String
  | .num => "Numbers" | .deut => "Deuteronomy" | .kgs2 => "2 Kings" | .zech => "Zechariah"

def versesJson : String :=
  let rows := verses.map fun v =>
    s!"\{\"ref\":{jsonStr s!"{bookName v.ref.book} {v.ref.chapter}:{v.ref.verse}"},\"jps\":{jsonStr v.jps},\"web\":{jsonStr v.web}}"
  "[\n" ++ ",\n".intercalate rows ++ "\n]"

/-- Every place the encoded readings differ, as CSV: the order (per which classes have members)
    and the firstborn's fraction (per number of sons). -/
def differencesCsv : String :=
  let order := bools.flatMap fun s => bools.flatMap fun d => bools.flatMap fun fa => bools.flatMap fun b =>
    bools.filterMap fun fb =>
      let f : Family := ⟨if s then 1 else 0, if d then 1 else 0, fa, if b then 1 else 0,
        if fb then 1 else 0, 1, false⟩
      if heir .plain f == heir .mishnah f then none
      else some s!"order,sons={bit s} daughters={bit d} father={bit fa} brothers={bit b} fathersBrothers={bit fb},{className (heir .plain f)},{className (heir .mishnah f)}"
  let double := ns.filterMap fun n =>
    let (a, b) := firstbornFrac .twoShares n
    let (c, e) := firstbornFrac .twoThirds n
    if a * e == c * b then none else some s!"double portion,sons={n},{a}/{b},{c}/{e}"
  "topic,case,plain or twoShares,mishnah or twoThirds\n" ++ "\n".intercalate (order ++ double)

def main (args : List String) : IO Unit := do
  match args with
  | ["verses"] => IO.println versesJson
  | ["differences"] => IO.println differencesCsv
  | _ => IO.println casesJson
