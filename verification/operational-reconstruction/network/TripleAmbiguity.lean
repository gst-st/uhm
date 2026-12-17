import TripleBlind
import TripleInstrument

/-! Turn a common algebraic kernel direction into a pair of genuinely
different, strictly positive normalized models. The reference model is fixed
before the second experiment is selected. -/
set_option autoImplicit false
namespace UHM.Triples
open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add add_left_comm)

attribute [local instance] Semiring.natCast Ring.intCast
variable {F : Type} [Field F]

def uniform (_ : Fin 7) : F := (7 : F)⁻¹
def center (_ : Fin 35) : F := (15 : F)⁻¹

private theorem hidden {p : Fin 7 → F} {d : Fin 35 → F}
    (h : ∀ e, pairSum (fun b => d b / mass p b) e = 0) (k : F) :
    table p (fun b => center b - k * d b) = table p center := by
  funext e
  have eq : (fun b => (center b - k * d b) / mass p b) =
      (fun b => center b / mass p b - k * (d b / mass p b)) := by
    funext b
    rw [Field.div_eq_mul_inv, sub_mul, mul_assoc, ← Field.div_eq_mul_inv, ← Field.div_eq_mul_inv]
  unfold table
  rw [eq, pair_sub, pair_scale, h, mul_zero, sub_eq_add_neg, neg_zero, add_zero]

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F]

private theorem large {n : Nat} (f : Fin n → F) : ∃ m, 0 < m ∧ ∀ i, f i < m := by
  induction n with
  | zero => exact ⟨1, OrderedRing.zero_lt_one, fun i => Fin.elim0 i⟩
  | succ n ih =>
    obtain ⟨m, hm, lt⟩ := ih (fun i => f i.succ)
    have lift (x : F) : x < 1 + x := by
      simpa only [zero_add] using OrderedAdd.add_lt_left (OrderedRing.zero_lt_one (R := F)) x
    rcases Std.IsLinearPreorder.le_total (f 0) m with low | high
    · refine ⟨1 + m, Preorder.lt_trans hm (lift _), ?_⟩
      intro j
      cases j using Fin.cases with
      | zero => exact Preorder.lt_of_le_of_lt low (lift _)
      | succ i => exact Preorder.lt_trans (lt i) (lift _)
    · have gt := Preorder.lt_of_le_of_lt high (lift (f 0))
      refine ⟨1 + f 0, Preorder.lt_trans hm gt, ?_⟩
      intro j
      cases j using Fin.cases with
      | zero => exact lift _
      | succ i => exact Preorder.lt_trans (lt i) gt

theorem uniform_prepared : Prepared (uniform : Fin 7 → F) := by
  have p : (0 : F) < 7 := by
    rw [← natCast_eq_ofNat 7]
    exact OrderedRing.pos_natCast_of_pos 7 (by decide)
  refine ⟨fun _ => pos_inv p, ?_⟩
  unfold uniform
  rw [sum_const]
  exact (congrArg (fun x : F => x * (7 : F)⁻¹) (natCast_eq_ofNat 7)).trans (Field.mul_inv_cancel (nz p))

theorem center_pos (b : Fin 35) : (0 : F) < center b := by
  apply pos_inv
  rw [← natCast_eq_ofNat 15]
  exact OrderedRing.pos_natCast_of_pos 15 (by decide)

theorem center_cover : Cover (center : Fin 35 → F) := by
  refine ⟨fun b => Preorder.le_of_lt (center_pos b), ?_⟩
  intro i
  unfold center
  rw [count_site, Field.mul_inv_cancel]
  apply nz
  rw [← natCast_eq_ofNat 15]
  exact OrderedRing.pos_natCast_of_pos 15 (by decide)

variable [IsCharP F 0] [DecidableEq F] {r : F} {p : Fin 7 → F}

theorem uniform_obstruction (hr : 0 < r) (hp : Prepared p) :
    ∃ v, Cover v ∧ (∀ b, 0 < v b) ∧ v ≠ center ∧
      covariance r uniform v = covariance r uniform center ∧
      covariance r p v = covariance r p center := by
  obtain ⟨z, ⟨i, hi⟩, hk⟩ := blind p
  let d := fun b => mass p b * z b
  have hd : d i ≠ 0 := nzprod (nz (mass_pos hp i)) hi
  have hd0 : ∀ e, pairSum d e = 0 := fun e => (hk e).2
  obtain ⟨m, pos, bound⟩ := large d
  let k : F := center 0 / m
  let v := fun b => center b - k * d b
  have pk : 0 < k := by
    unfold k
    rw [Field.div_eq_mul_inv]
    exact OrderedRing.mul_pos (center_pos 0) (pos_inv pos)
  have pv (b) : 0 < v b := by
    have gt := OrderedRing.mul_lt_mul_of_pos_left (bound b) pk
    have eq : k * m = center b := Field.div_mul_cancel (nz pos)
    rw [eq] at gt
    exact OrderedAdd.sub_pos_iff.mpr gt
  have hv : Cover v := by
    refine ⟨fun b => Preorder.le_of_lt (pv b), ?_⟩
    intro j
    unfold v
    rw [node_sub, node_scale, pair_zero hd0, mul_zero, sub_eq_add_neg,
      neg_zero, add_zero, center_cover.2]
  refine ⟨v, hv, pv, ?_, (observable hr uniform_prepared hv center_cover).mpr ?_,
      (observable hr hp hv center_cover).mpr ?_⟩
  · intro eq
    have h := congrFun eq i
    have e : center i - k * d i = center i - 0 := by
      rw [sub_eq_add_neg (center i) 0, neg_zero, add_zero]
      exact h
    have ee := (add_right_inj (center i : F) _ _).mp (by
      rw [sub_eq_add_neg, sub_eq_add_neg] at e
      exact e : center i + -(k * d i) = center i + -(0 : F))
    rw [neg_zero] at ee
    exact nzprod (nz pk) hd ((neg_eq_zero _).mp ee)
  · apply hidden (d := d)
    intro e
    let c : F := mass uniform 0
    have eq : (fun b => d b / mass uniform b) = (fun b => c⁻¹ * d b) := by
      funext b
      rw [Field.div_eq_mul_inv, mul_comm]
      rfl
    rw [eq, pair_scale, hd0, mul_zero]
  · apply hidden (d := d)
    intro e
    have eq : (fun b => d b / mass p b) = z := by
      funext b
      apply cancel (nz (mass_pos hp b))
      rw [div_out _ (nz (mass_pos hp b))]
    rw [eq]
    exact (hk e).1

end UHM.Triples
