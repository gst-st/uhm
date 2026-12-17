import TripleAmbiguity

/-! Stability for measurement errors in the raw, off-diagonal covariances.
All norms are squared; the sum over experiments is not averaged. The field
has decidable equality so that positivity needs no choice principle. -/
set_option autoImplicit false

namespace UHM.Triples

open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add add_left_comm)
open scoped UHM.Triples.Blind

variable {F : Type} [Field F]
variable {n m : Nat}

def sqNorm (z : Fin m → F) : F := total fun i => z i * z i

def response (p : Fin 7 → F) (z : Fin 35 → F) (e : Fin 21) : F :=
  p (pair e).1 * p (pair e).2 * table p z e

def energy (d : Fin n → Fin 7 → F) (z : Fin 35 → F) : F :=
  total fun j => sqNorm (response (d j) z)

/-- Squared minimum gain at unit rate, restricted to the tangent space
of the seven affine normalization conditions. -/
def Gain [LE F] (d : Fin n → Fin 7 → F) (g : F) : Prop :=
  ∀ z, (∀ i, nodeSum z i = 0) → g * sqNorm z ≤ energy d z

def record (r : F) (d : Fin n → Fin 7 → F) (w : Fin 35 → F) (j : Fin n) (e : Fin 21) : F :=
  covariance r (d j) w (pair e).1 (pair e).2

def discrepancy (x y : Fin n → Fin 21 → F) : F :=
  total fun j => sqNorm (fun e => x j e - y j e)

theorem discrepancy_self (x : Fin n → Fin 21 → F) : discrepancy x x = 0 := by
  simp only [discrepancy, sqNorm, sub_self, zero_mul, sum_zero]

theorem sqNorm_scale (c : F) (z : Fin m → F) :
    sqNorm (fun i => c * z i) = c * c * sqNorm z := by
  unfold sqNorm
  rw [← sum_mul]
  apply sum_eq
  intro i
  change c * z i * (c * z i) = c * c * (z i * z i)
  ac_rfl

theorem table_sub (p : Fin 7 → F) (w v : Fin 35 → F) (e : Fin 21) :
    table p (fun b => w b - v b) e = table p w e - table p v e := by
  unfold table
  simp only [Field.div_eq_mul_inv, sub_mul, pair_sub]

theorem table_scale (p : Fin 7 → F) (c : F) (w : Fin 35 → F) (e : Fin 21) :
    table p (fun b => c * w b) e = c * table p w e := by
  unfold table
  simp only [Field.div_eq_mul_inv, mul_assoc, pair_scale]

theorem energy_scale (d : Fin n → Fin 7 → F) (c : F) (z : Fin 35 → F) :
    energy d (fun b => c * z b) = (c * c) * energy d z := by
  have h (p : Fin 7 → F) :
      response p (fun b => c * z b) = fun i => c * response p z i := by
    funext i
    unfold response
    rw [table_scale]
    ac_rfl
  simp only [energy, h, sqNorm_scale, sum_mul]

variable [LE F]

theorem tangent {w v : Fin 35 → F} (hw : Cover w) (hv : Cover v) (i : Fin 7) :
    nodeSum (fun b => w b - v b) i = 0 := by rw [node_sub, hw.2, hv.2, sub_self]

variable [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F]
variable {r g : F} {d : Fin n → Fin 7 → F} {w v : Fin 35 → F}

theorem record_diff (r : F) (hd : ∀ j, Prepared (d j)) (hw : Cover w) (hv : Cover v)
    (j : Fin n) (e : Fin 21) :
    record r d w j e - record r d v j e = r * response (d j) (fun b => w b - v b) e := by
  unfold record response
  rw [edge_formula _ (hd j) hw, edge_formula _ (hd j) hv, table_sub]
  blind_ring

theorem discrepancy_energy (r : F) (hd : ∀ j, Prepared (d j)) (hw : Cover w) (hv : Cover v) :
    discrepancy (record r d w) (record r d v) =
      (r * r) * energy d (fun b => w b - v b) := by
  simp only [discrepancy, energy, record_diff r hd hw hv, sqNorm_scale, sum_mul]

theorem positive_square {x : F} (hx : x ≠ 0) : 0 < x * x := by
  rcases Std.IsLinearPreorder.le_total 0 x with h | h
  · have hp : 0 < x := Std.lt_iff_le_and_not_ge.mpr ⟨h, fun h' =>
      hx (Std.IsPartialOrder.le_antisymm _ _ h' h)⟩
    exact OrderedRing.mul_pos hp hp
  · have hn : x < 0 := Std.lt_iff_le_and_not_ge.mpr ⟨h, fun h' =>
      hx (Std.IsPartialOrder.le_antisymm _ _ h h')⟩
    exact OrderedRing.mul_pos_of_neg_of_neg hn hn

theorem square_nonneg [DecidableEq F] (x : F) : 0 ≤ x * x := by
  by_cases h : x = 0
  · rw [h, zero_mul]; exact Std.IsPreorder.le_refl _
  · exact Preorder.le_of_lt (positive_square h)

variable [DecidableEq F]

theorem scale_ineq {x y a : F} (ha : 0 < a) (h : x ≤ y) : a * x ≤ a * y := by
  by_cases he : x = y
  · rw [he]; exact Std.IsPreorder.le_refl _
  · have hlt : x < y := Std.lt_iff_le_and_not_ge.mpr ⟨h, fun h' =>
      he (Std.IsPartialOrder.le_antisymm _ _ h h')⟩
    exact Preorder.le_of_lt (OrderedRing.mul_lt_mul_of_pos_left hlt ha)

theorem cover_gap (hr : 0 < r) (hd : ∀ j, Prepared (d j)) (hg : Gain d g)
    (hw : Cover w) (hv : Cover v) :
    r * r * g * sqNorm (fun b => w b - v b) ≤ discrepancy (record r d w) (record r d v) := by
  rw [discrepancy_energy r hd hw hv, mul_assoc (r * r)]
  exact scale_ineq (OrderedRing.mul_pos hr hr) (hg _ (tangent hw hv))

end UHM.Triples
