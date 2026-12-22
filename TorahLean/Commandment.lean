/-
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-/
import Scripture.Kernel.Ref
/-! 1 entry of a list of commandments. The titles are short labels of our own, not quotations. -/
namespace TorahLean
open Scripture

structure Commandment where
  number : Nat
  /-- The verse the list rests it on; none when the list names no single verse. -/
  verse  : Option Ref
  title  : String
  deriving Repr

/-- A commandment that Nachmanides counts and Maimonides does not. -/
structure Added where
  verse : Option Ref
  title : String
  deriving Repr

end TorahLean
