/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import TorahLean.generated.Topics
import TorahLean.Commandments
import TorahLean.Festivals
import Scripture.Calendar.Print
/-! Everything the site shows. The numbers in the tables are computed by the code the theorems are about. -/
namespace TorahLean
open Scripture Scripture.Calendar

def lengthTable : Table where
  id := "lengths"
  title := "The 6 lengths a Hebrew year can have"
  note := "Proven for every year from 2 on, not only for the ones listed. 5787 began on 12 September 2026."
  columns := ["Year", "Months", "Days", "New Year (1 Tishri)", "Passover (15 Nisan)"]
  rows := (List.range' 5786 12).map fun y =>
    [toString y, toString (Hebrew.monthCount y), toString (Hebrew.yearLength y), printed (Hebrew.newYear y), printed (Hebrew.passover y)]

def festivalTable : Table where
  id := "festivals"
  title := "Weekdays on which a festival can never begin"
  note := "The festival's daytime is meant; each begins on the evening before."
  columns := ["Festival", "Date", "Never on"]
  rows := [["New Year", "1 Tishri", "Sunday, Wednesday, Friday"], ["Day of Atonement", "10 Tishri", "Sunday, Tuesday, Friday"],
    ["Booths", "15 Tishri", "Sunday, Wednesday, Friday"], ["Passover", "15 Nisan", "Monday, Wednesday, Friday"],
    ["Weeks", "6 Sivan", "Tuesday, Thursday, Saturday"]]

def listTable : Table where
  id := "commandments"
  title := "613 commandments in 2 lists"
  note := "Both lists come to 248 positive and 365 negative commandments, with different entries."
  columns := ["List", "Positive", "Negative", "Together"]
  rows :=
    let p := total 248 positiveSteps
    let n := total 365 negativeSteps
    [["Maimonides, Book of Commandments", toString positive.length, toString negative.length, toString (positive.length + negative.length)],
     ["Nachmanides, notes on that book", toString p, toString n, toString (p + n)]]

def stepRows (kind : String) : Nat → List Step → List (List String)
  | _, [] => []
  | n, s :: l =>
    let m := total n [s]
    [kind, s.what, (if s.adds then "+ " else "− ") ++ toString s.many, toString m] :: stepRows kind m l

def stepTable : Table where
  id := "nachmanides"
  title := "How Nachmanides reaches 248 and 365"
  note := "The steps of his own sum at the end of his notes, starting from the 248 and 365 of Maimonides."
  columns := ["Kind", "Step", "Change", "Count"]
  rows := stepRows "Positive" 248 positiveSteps ++ stepRows "Negative" 365 negativeSteps

def repo : Repo :=
  { canon, texts, schools, topics
    tables := [lengthTable, festivalTable, listTable, stepTable] }

end TorahLean
