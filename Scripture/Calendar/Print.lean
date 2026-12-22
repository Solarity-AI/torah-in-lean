/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import Scripture.Calendar.Solar
/-! How the tables of a site write a day. -/
namespace Scripture.Calendar

/-- The weekday of a day number, 0 for Sunday. -/
def weekdayName (d : Nat) : String :=
  ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"].getD ((d + 1) % 7) ""

def two (n : Nat) : String := if n < 10 then s!"0{n}" else toString n

/-- A day number as a Gregorian date: 2026-04-05. -/
def isoDate (d : Nat) : String :=
  let g := gregorian.ofDay d
  s!"{g.year}-{two g.month}-{two g.day}"

/-- A day number as a Gregorian date with its weekday: 2026-04-05, Sunday. -/
def printed (d : Nat) : String := s!"{isoDate d}, {weekdayName d}"

/-- Easter 2026 was printed in calendars as Sunday 5 April. -/
example : printed 2461136 = "2026-04-05, Sunday" := by decide +kernel

end Scripture.Calendar
