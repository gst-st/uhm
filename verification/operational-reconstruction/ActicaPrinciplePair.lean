import ActicaPrincipleForce
set_option autoImplicit false

namespace UHM.Principle
open Criterion

/-- Two minimum-size books taken at the same physical state. The next
real contact is identical. It makes their judgments disagree both ways
before the following review. Neither book prejudges the new verdicts. -/
theorem matched_rules :
    let r := orbit 3
    let w : Book := [(0,2),(0,1),(0,0)]
    let s : Book := [(1,0),(0,1),(0,0)]
    ExactOn w r ∧ ExactOn s r ∧ w.length = r.length ∧ s.length = r.length ∧
    tick (r,w) = (orbit 4,w) ∧ tick (r,s) = (orbit 4,s) ∧
    law w (orbit 4) (2,0) (1,0) ∧ ¬ law s (orbit 4) (2,0) (1,0) ∧
    ¬ law w (orbit 4) (1,0) (0,0) ∧ law s (orbit 4) (1,0) (0,0) := by
  intro r w s
  have a : inspect w r = none := by decide
  have b : inspect s r = none := by decide
  refine ⟨(silent (w:=w) (by decide)).mp a,(silent (w:=s) (by decide)).mp b,rfl,rfl,
    by rw [tick,a]; rfl,by rw [tick,b]; rfl,?_⟩
  simp only [← judged]
  decide

/-- Any fixed finite test book eventually fails the local test
on *every* sufficiently large valid book, independent of its producer. -/
theorem eventual_fault {w r : Book} (zero : (0,0) ∈ w) (good : valid r)
    (size : w.length < r.length) : ∃ z, inspect w r = some z := by
  cases h : inspect w r with
  | some z => exact ⟨z,rfl⟩
  | none => exact False.elim (Nat.not_le_of_gt size (history_bound good ((silent zero).mp h)))

end UHM.Principle
