import InquiryConflict
import InquiryTransport
set_option autoImplicit false

/-! A single family of fixtures chosen before the readings. The two
contacts have opposite orientations. Response codes never see which
side is in use except through the preparation itself. -/
namespace OperationalNetwork.Inquiry.Brood.Contact
open Refinement
variable {W R : Type}

def pair : Bed Bool Bool Unit where
  sites := [false,true]
  slots port turn := if port = turn then [()] else []

def display (r : W → R) (x y : W) (side : Bool) := r (if side then y else x)

variable (r : W → R) (x y : W)
def Both := ∃ p, pair.count (display r x y) p = 2

theorem separate (p : R → Bool) :
    pair.count (display r x y) p = 2 ↔ p (r x) = false ∧ p (r y) = true := by
  simp [pair,Bed.count,Bed.children,display]
  cases p (r x) <;> cases p (r y) <;> decide

theorem bound (p : R → Bool) : pair.count (display r x y) p ≤ 2 := by
  simp [pair,Bed.count,Bed.children,display]
  cases p (r x) <;> cases p (r y) <;> decide

theorem blind (eq : r x = r y) (p : R → Bool) : pair.count (display r x y) p = 1 := by
  simp [pair,Bed.count,Bed.children,display,eq]
  cases p (r y) <;> decide

variable [DecidableEq R]

theorem bothIff : Both r x y ↔ r x ≠ r y := by
  constructor
  · rintro ⟨p,h⟩ e
    rw [blind r x y e] at h
    contradiction
  intro h
  exact ⟨fun a => decide (a = r y),(separate r x y _).mpr ⟨decide_eq_false h,decide_eq_true rfl⟩⟩

/-- Complete family of separating tests for the preorder of records.
The newly attainable tests and the loss of any old test are independent. -/
theorem tests (s : W → R) :
    (Retains r s ↔ ∀ u v, Both r u v → Both s u v) ∧
    (Splits r s ↔ ∃ u v, ¬ Both r u v ∧ Both s u v) := by
  simp only [bothIff,ne_eq,Decidable.not_not]
  refine ⟨⟨fun keep u v sep eq => sep (keep u v eq),?_⟩,Iff.rfl⟩
  intro h u v eq
  exact Decidable.byContradiction fun diff => h u v diff eq

/-- The controller of the selection theorem opens access to a newly
solvable physical pair in every block. The witness depends on the branch. -/
theorem block {X A H : Type} [DecidableEq X] {g : Arena X A}
    (m : g.Instrument H W R) {start : X} {a : A}
    (win : g.selected start = true) (t : g.Play (g.direct a) start) (i : Nat) :
    (∀ j ≥ i, ∀ u v, Both (m.view t i) u v → Both (m.view t j) u v) ∧
    ∃ u v, ¬ Both (m.view t i) u v ∧ ∀ j ≥ i + g.size, Both (m.view t j) u v := by
  obtain ⟨safe,prompt⟩ := Arena.guaranteed win t
  have ok := fun j => (safe j).1
  have keep := (m.transport t ok).2.1.mp safe
  refine ⟨fun j h => (tests _ _).1.mp (keep.later h),?_⟩
  obtain ⟨q,lower,upper,fresh⟩ := prompt i
  obtain ⟨u,v,tie,diff⟩ := (m.soundStep t ok q).2.2.mp fresh
  refine ⟨u,v,fun h => (bothIff _ _ _).mp h (keep.later lower _ _ tie),?_⟩
  intro j le
  exact (bothIff _ _ _).mpr (fun e => diff (keep.later (Nat.le_trans upper le) u v e))

#print axioms bothIff
#print axioms tests
#print axioms block
end OperationalNetwork.Inquiry.Brood.Contact
