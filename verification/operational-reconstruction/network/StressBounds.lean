import TripleBlindRing

/-! The entries are the surpluses xᵢ = 7pᵢ - 1 at zero stress readings.
The lower bound is stated without division by the number of such readings. -/
set_option autoImplicit false

namespace UHM.Stress

open UHM.Triples
open scoped UHM.Triples.Blind
open Lean.Grind Semiring
open AddCommMonoid (zero_add)
attribute [local instance] Semiring.natCast

variable {F : Type} [CommRing F] {r : Nat}

def squares (x : Fin r → F) := total fun i => x i * x i

private theorem headSum (x : Fin (r+1) → F) :
    total x = x 0 + total (fun i : Fin r => x i.succ) := Fin.foldr_succ _ _

private theorem headSquares (x : Fin (r+1) → F) :
    squares x = x 0 * x 0 + squares (fun i : Fin r => x i.succ) :=
  headSum (fun i => x i * x i)

section Bounds
variable [LE F]

private theorem transport {a b : F} (h : 0 ≤ a) (e : a = b) : 0 ≤ b := e ▸ h

variable [LT F] [Std.IsLinearOrder F] [OrderedRing F]

private theorem addNN {a b : F} (ha : 0 ≤ a) (hb : 0 ≤ b) : 0 ≤ a + b := by
  simpa only [zero_add] using OrderedAdd.add_le_add ha hb

variable [Std.LawfulOrderLT F] [DecidableEq F]

private theorem mulNN {a b : F} (ha : 0 ≤ a) (hb : 0 ≤ b) : 0 ≤ a * b := by
  by_cases ea : a = 0
  · rw [ea, zero_mul]; exact Std.IsPreorder.le_refl _
  by_cases eb : b = 0
  · rw [eb, mul_zero]; exact Std.IsPreorder.le_refl _
  exact Preorder.le_of_lt (OrderedRing.mul_pos
    (Std.lt_iff_le_and_not_ge.mpr ⟨ha, fun h => ea (Std.IsPartialOrder.le_antisymm _ _ h ha)⟩)
    (Std.lt_iff_le_and_not_ge.mpr ⟨hb, fun h => eb (Std.IsPartialOrder.le_antisymm _ _ h hb)⟩))

private theorem sqNN (a : F) : 0 ≤ a * a := by
  rcases Std.IsLinearPreorder.le_total 0 a with h | h
  · exact mulNN h h
  · have n := OrderedAdd.neg_nonneg_iff.mpr h
    simpa only [Ring.neg_mul, Ring.mul_neg, AddCommGroup.neg_neg] using mulNN n n

/-- Sum the squared differences between one new entry and each old entry. -/
private theorem gaps (a : F) (x : Fin r → F) :
    0 ≤ (r : F) * (a*a) + squares x - a * total x - a * total x := by
  induction r with
  | zero =>
    change 0 ≤ ((0 : Nat) : F) * (a*a) + 0 - a*0 - a*0
    rw [natCast_zero, zero_mul, add_zero, mul_zero, AddCommGroup.sub_self, AddCommGroup.sub_self]
    exact Std.IsPreorder.le_refl _
  | succ r ih =>
    let y := fun i : Fin r => x i.succ
    rw [headSum, headSquares, natCast_succ]
    refine transport (addNN (sqNN (a - x 0)) (ih y)) ?_
    unfold y; blind_ring

theorem lower (x : Fin r → F) : total x * total x ≤ (r : F) * squares x := by
  induction r with
  | zero =>
    change (0 : F)*0 ≤ ((0 : Nat) : F)*0
    rw [zero_mul, mul_zero]; exact Std.IsPreorder.le_refl _
  | succ r ih =>
    let y := fun i : Fin r => x i.succ
    rw [← OrderedAdd.sub_nonneg_iff, headSum, headSquares, natCast_succ]
    have h := addNN (OrderedAdd.sub_nonneg_iff.mpr (ih y)) (gaps (x 0) y)
    refine transport h ?_
    unfold y; blind_ring

theorem upper (x : Fin r → F) (hx : ∀ i, 0 ≤ x i) :
    0 ≤ total x ∧ squares x ≤ total x * total x := by
  induction r with
  | zero =>
    change (0 : F) ≤ 0 ∧ (0 : F) ≤ 0 * 0
    rw [zero_mul]
    exact ⟨Std.IsPreorder.le_refl _, Std.IsPreorder.le_refl _⟩
  | succ r ih =>
    let y := fun i : Fin r => x i.succ
    obtain ⟨hy, bound⟩ := ih y (fun i => hx i.succ)
    rw [headSum, headSquares, ← OrderedAdd.sub_nonneg_iff (a := _ * _)]
    refine ⟨addNN (hx 0) hy, ?_⟩
    have cross := mulNN (hx 0) hy
    have h := addNN (OrderedAdd.sub_nonneg_iff.mpr bound) (addNN cross cross)
    refine transport h ?_
    unfold y; blind_ring

theorem bounds (x : Fin r → F) {B : F} (hx : ∀ i, 0 ≤ x i) (budget : total x = B) :
    B * B ≤ (r : F) * squares x ∧ squares x ≤ B * B := by
  rw [← budget]
  exact ⟨lower x, (upper x hx).2⟩

end Bounds

private theorem uniformSum (a : F) (r : Nat) :
    total (fun _ : Fin r => a) = (r : F) * a := by
  induction r with
  | zero => rw [natCast_zero, zero_mul]; rfl
  | succ r ih =>
    rw [headSum, ih, natCast_succ, right_distrib, one_mul, add_comm]

/-- For equal entries a, the budget B = r a attains the lower endpoint. -/
theorem equalAllocation (a : F) (r : Nat) :
    total (fun _ : Fin r => a) = (r : F) * a ∧
    (r : F) * squares (fun _ : Fin r => a) = ((r : F) * a) * ((r : F) * a) := by
  refine ⟨uniformSum a r, ?_⟩
  unfold squares
  rw [uniformSum]
  ac_rfl

/-- Any nonempty panel admits an allocation with all surplus at the first site. -/
theorem concentratedAllocation (B : F) (r : Nat) :
    let x := fun i : Fin (r+1) => if i = 0 then B else 0
    total x = B ∧ squares x = B * B := by
  dsimp only
  rw [headSum, headSquares]
  simp only [ite_true, Fin.succ_ne_zero, ite_false, squares, uniformSum,
    mul_zero, add_zero, and_self]

end UHM.Stress
