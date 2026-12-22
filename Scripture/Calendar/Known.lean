/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import Scripture.Calendar.Easter
import Scripture.Calendar.Hebrew
import Scripture.Calendar.Islamic
/-!
  Known dates: what printed or official calendars and converters give, against what the
  definitions here give. A wrong epoch or leap rule would fail the build.
-/
namespace Scripture.Calendar

/-- A calendar, a date in it, and the Gregorian date published for the same day. Hebrew months count from Tishri. -/
def publishedDates : List (Cal × Date × Date) := [
  (hebrew, ⟨5784, 1, 1⟩, ⟨2023, 9, 16⟩),
  (hebrew, ⟨5785, 1, 1⟩, ⟨2024, 10, 3⟩),
  (hebrew, ⟨5786, 1, 1⟩, ⟨2025, 9, 23⟩),
  (hebrew, ⟨5787, 1, 1⟩, ⟨2026, 9, 12⟩),
  (hebrew, ⟨5788, 1, 1⟩, ⟨2027, 10, 2⟩),
  (hebrew, ⟨5789, 1, 1⟩, ⟨2028, 9, 21⟩),
  (hebrew, ⟨5785, 7, 15⟩, ⟨2025, 4, 13⟩),
  (hebrew, ⟨5786, 7, 15⟩, ⟨2026, 4, 2⟩),
  (tabular, ⟨1, 1, 1⟩, ⟨622, 7, 19⟩),
  (tabular, ⟨1446, 1, 1⟩, ⟨2024, 7, 8⟩),
  (tabular, ⟨1447, 1, 1⟩, ⟨2025, 6, 27⟩),
  (tabular, ⟨1447, 9, 1⟩, ⟨2026, 2, 18⟩),
  (tabular, ⟨1447, 10, 1⟩, ⟨2026, 3, 20⟩),
  (tabular, ⟨1448, 1, 1⟩, ⟨2026, 6, 17⟩),
  (shahanshahi, ⟨1370, 1, 1⟩, ⟨2000, 8, 21⟩),
  (shahanshahi, ⟨1276, 1, 1⟩, ⟨1906, 9, 14⟩),
  (qadimi, ⟨1370, 1, 1⟩, ⟨2000, 7, 22⟩),
  (qadimi, ⟨1276, 1, 1⟩, ⟨1906, 8, 15⟩),
  (fasli, ⟨1370, 1, 1⟩, ⟨2000, 3, 21⟩),
  (saka, ⟨1879, 1, 1⟩, ⟨1957, 3, 22⟩),
  (thai, ⟨2484, 1, 1⟩, ⟨1941, 1, 1⟩),
  (julian, ⟨1690, 7, 1⟩, ⟨1690, 7, 11⟩),
  (julian, ⟨1732, 2, 11⟩, ⟨1732, 2, 22⟩),
  (julian, ⟨1743, 4, 2⟩, ⟨1743, 4, 13⟩),
  (julian, ⟨1917, 10, 25⟩, ⟨1917, 11, 7⟩),
  (julian, ⟨2006, 4, 10⟩, ⟨2006, 4, 23⟩)]

theorem published_dates : ∀ r ∈ publishedDates, r.1.valid r.2.1 = true ∧ gregorian.ofDay (r.1.toDay r.2.1) = r.2.2 := by
  decide +kernel

/-- Western and Eastern Easter Sundays as published, in Gregorian dates. -/
def publishedWestern : List Date := [⟨2024, 3, 31⟩, ⟨2025, 4, 20⟩, ⟨2026, 4, 5⟩, ⟨2027, 3, 28⟩, ⟨2028, 4, 16⟩, ⟨2029, 4, 1⟩, ⟨2030, 4, 21⟩]
def publishedEastern : List Date := [⟨2024, 5, 5⟩, ⟨2025, 4, 20⟩, ⟨2026, 4, 12⟩, ⟨2027, 5, 2⟩, ⟨2028, 4, 16⟩, ⟨2029, 4, 8⟩, ⟨2030, 4, 28⟩]

theorem published_easter_dates :
    (∀ d ∈ publishedWestern, gregorian.ofDay (Western.easter d.year) = d) ∧
    (∀ d ∈ publishedEastern, gregorian.ofDay (Eastern.easter d.year) = d) := by decide +kernel

end Scripture.Calendar
