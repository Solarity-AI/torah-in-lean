/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import Scripture.Kernel.Repo
/-!
  The command line of every repo built on the template:

      lake exe scripture text <id>   prints a pinned text back, 1 verse per line
      lake exe scripture site        prints the site's data as JSON
-/
namespace Scripture.Cli

def hex (n : Nat) : String :=
  let d := Nat.toDigits 16 n
  String.ofList (List.replicate (4 - d.length) '0' ++ d)

/-- A JSON string literal. -/
def str (s : String) : String :=
  "\"" ++ s.foldl (fun o c =>
    if c == '"' then o ++ "\\\"" else if c == '\\' then o ++ "\\\\"
    else if c == '\n' then o ++ "\\n" else if c == '\t' then o ++ "\\t"
    else if c.toNat < 32 then o ++ "\\u" ++ hex c.toNat else o.push c) "" ++ "\""

def arr (xs : List String) : String := "[" ++ ", ".intercalate xs ++ "]"
def lines (xs : List String) : String := "[\n" ++ ",\n".intercalate xs ++ "\n]"
def obj (xs : List (String × String)) : String :=
  "{" ++ ", ".intercalate (xs.map fun (k, v) => str k ++ ": " ++ v) ++ "}"

def norm (n : Norm) : String :=
  obj [("who", str n.who), ("act", str n.act), ("value", str n.value.name),
    ("conds", arr (n.conds.map fun l => str ((if l.holds then "" else "not ") ++ l.atom)))]

def reading (r : Repo) (x : Reading) : String :=
  obj [("id", str x.id), ("verses", arr (x.verses.map fun v => str (v.key r.canon))),
    ("school", str (((r.schools[x.school]?).map (·.id)).getD "?")), ("scholar", str x.scholar),
    ("work", str x.work), ("locator", str x.locator), ("url", str x.url), ("claim", str x.claim),
    ("rules", arr (x.rules.map norm)), ("check", str x.check.name)]

def tension (t : Topic) (x : Tension) : String :=
  let id (n : Nat) := str (((t.readings[n]?).map (·.id)).getD "?")
  obj [("id", str x.id), ("a", id x.a), ("b", id x.b), ("summary", str x.summary),
    ("state", str x.state.name),
    ("resolutions", arr (x.resolutions.map fun s =>
      obj [("kind", str s.kind.name), ("by", id s.by_), ("note", str s.note)]))]

def topic (r : Repo) (t : Topic) : String :=
  obj [("id", str t.id), ("title", str t.title), ("summary", str t.summary),
    ("keyVerses", arr (t.keyVerses.map fun v => str (v.key r.canon))),
    ("readings", lines (t.readings.map (reading r))),
    ("tensions", arr (t.tensions.map (tension t)))]

def table (t : Table) : String :=
  obj [("id", str t.id), ("title", str t.title), ("note", str t.note),
    ("columns", arr (t.columns.map str)), ("rows", lines (t.rows.map fun x => arr (x.map str)))]

/-- Every verse a topic or a reading names, 1 time each, in canon order of 1st use. -/
def cited (r : Repo) : List Ref :=
  (r.topics.flatMap fun t => t.keyVerses ++ t.readings.flatMap (·.verses)).eraseDups

def verse (r : Repo) (v : Ref) : String × String :=
  (v.key r.canon, arr (r.texts.filterMap fun t => (t.verse? v).map fun s =>
    obj [("text", str t.id), ("verse", str s)]))

def site (r : Repo) : String :=
  let readings := r.topics.flatMap (·.readings)
  "{\n" ++ ",\n".intercalate ([
    ("totals", obj [("verses", toString r.canon.verses),
      ("chapters", toString (r.canon.foldl (fun n b => n + b.chapters.length) 0)),
      ("books", toString r.canon.length), ("topics", toString r.topics.length),
      ("readings", toString readings.length),
      ("agreed", toString (readings.filter (·.check == .agreed)).length),
      ("tensions", toString (r.topics.flatMap (·.tensions)).length)]),
    ("books", arr (r.canon.map fun b => obj [("id", str b.id), ("name", str b.name),
      ("chapters", toString b.chapters.length), ("verses", toString b.verses)])),
    ("texts", arr (r.texts.map fun t => obj [("id", str t.id), ("name", str t.name),
      ("language", str t.language), ("units", toString t.verseCount)])),
    ("schools", arr (r.schools.map fun s => obj [("id", str s.id), ("name", str s.name)])),
    ("tables", lines (r.tables.map table)),
    ("topics", lines (r.topics.map (topic r))),
    ("verses", obj ((cited r).map (verse r)))].map fun (k, v) => str k ++ ": " ++ v) ++ "\n}"

/-- `ref<TAB>verse` lines, exactly as in `data/text/<id>.tsv`. -/
def dump (r : Repo) (t : Text) (out : IO.FS.Stream) : IO Unit := do
  let mut b := 0
  for book in t.books do
    let mut c := 1
    for ch in book do
      let mut v := ch.start
      for s in ch.verses do
        if !t.absent.contains (b, c, v) then out.putStrLn (Ref.key r.canon ⟨b, c, v⟩ ++ "\t" ++ s)
        v := v + 1
      c := c + 1
    b := b + 1

def run (r : Repo) (args : List String) : IO UInt32 := do
  let out ← IO.getStdout
  match args with
  | ["site"] => out.putStrLn (site r); return 0
  | ["text", id] =>
    match r.texts.find? (·.id == id) with
    | some t => dump r t out; return 0
    | none => IO.eprintln s!"no text {id}"; return 1
  | _ => IO.eprintln "usage: scripture (site | text <id>)"; return 1

end Scripture.Cli
