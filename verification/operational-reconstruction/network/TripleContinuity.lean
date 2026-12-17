import TripleClear

/-! A finite-difference modulus for the *measured* operator.
No differential calculus, spectral decomposition or lower bound on
the individual populations is needed. -/
set_option autoImplicit false
namespace UHM.Triples
open Lean.Grind Semiring CommRing AddCommGroup
open scoped UHM.Triples.Blind
open Regroup

variable {F : Type} [Field F]
variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F]
variable [DecidableEq F]

omit [Std.LawfulOrderLT F] [DecidableEq F] in
private theorem nn_sum {x y : F} (hx : 0 ≤ x) (hy : 0 ≤ y) : 0 ≤ x+y := by
  simpa only [add_zero] using OrderedAdd.add_le_add hx hy

/-- The mixed mass factors give a positive decomposition of the
one-sided slack, including when two or more populations coincide. -/
theorem qcoeff_step {a b c u v w h : F}
    (ha : 0 < a) (hb : 0 < b) (hc : 0 < c)
    (hu : 0 < u) (hv : 0 < v) (hw : 0 < w)
    (hh : 0 ≤ h) (da : a-u ≤ h) (db : b-v ≤ h) (dc : w-c ≤ h) :
    qcoeff a b c - qcoeff u v w ≤ h := by
  have s := pos_sum (pos_sum ha hb) hc
  have t := pos_sum (pos_sum hu hv) hw
  apply cancel_order (OrderedRing.mul_pos s t)
  rw [mul_comm _ (_ - _), sub_mul, ← mul_assoc, coeff_cancel (Preorder.ne_of_gt s),
    mul_comm (a+b+c) (u+v+w), ← mul_assoc (qcoeff u v w), coeff_cancel (Preorder.ne_of_gt t)]
  apply OrderedAdd.sub_nonneg_iff.mp
  have eq : (u+v+w)*(a+b+c)*h - (a*b*(u+v+w)-u*v*(a+b+c)) =
      b*(v+w)*(h-(a-u)) + u*(a+c)*(h-(b-v)) +
        u*b*(h-(w-c)) + (a+c)*(v+w)*h := by blind_ring
  rw [eq]
  apply nn_sum
  · apply nn_sum
    · exact nn_sum
        (nonneg_prod (Preorder.le_of_lt (OrderedRing.mul_pos hb (pos_sum hv hw)))
          (OrderedAdd.sub_nonneg_iff.mpr da))
        (nonneg_prod (Preorder.le_of_lt (OrderedRing.mul_pos hu (pos_sum ha hc)))
          (OrderedAdd.sub_nonneg_iff.mpr db))
    · exact nonneg_prod (Preorder.le_of_lt (OrderedRing.mul_pos hu hb))
        (OrderedAdd.sub_nonneg_iff.mpr dc)
  · exact nonneg_prod (Preorder.le_of_lt (OrderedRing.mul_pos (pos_sum ha hc) (pos_sum hv hw))) hh

private theorem five_bound (v : Fin 35 → F) (e : Fin 21) :
    pairSum v e * pairSum v e ≤ 5 * pairSum (fun b => v b * v b) e := by
  apply OrderedAdd.sub_nonneg_iff.mp
  rw [Blind.expand, Blind.expand, five]
  unfold diff
  repeat' first | apply nn_sum | exact square_nonneg _

attribute [local instance] Semiring.natCast

omit [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F] in
private theorem three (v : Fin 35 → F) : total (pairSum v) = 3 * total v := by
  have h : ∀ b, total (fun e => if hits e b then 1 else 0) = (3 : Nat) := by decide +kernel
  have cast {n : Nat} (x : Fin n → Nat) : total (fun i => (x i : F)) = ((total x : Nat) : F) := by
    induction n with
    | zero => exact Semiring.natCast_zero.symm
    | succ n ih =>
      rw [step, ih (fun i => x i.succ)]
      unfold total
      rw [Fin.foldr_succ (n := n)]
      exact (Semiring.natCast_add (x 0) (total (fun i : Fin n => x i.succ))).symm
  unfold pairSum
  rw [sum_swap, ← sum_mul]
  apply sum_eq
  intro b
  have u := cast (fun e => if hits e b then 1 else 0)
  rw [h] at u
  have uc : total (fun i => ((if hits i b then 1 else 0 : Nat) : F)) = 3 :=
    u.trans (Semiring.natCast_eq_ofNat 3)
  rw [mul_comm (3 : F), ← uc, ← sum_mul]
  apply sum_eq
  intro e
  cases hits e b <;> simp [Semiring.natCast_zero, Semiring.natCast_one, mul_one, mul_zero]

variable {p q : Fin 7 → F} {h : F}

private theorem entry_bound (hp : Prepared p) (hq : Prepared q)
    (hh : 0 ≤ h) (near : ∀ i, p i-q i ≤ h ∧ q i-p i ≤ h)
    (z : Fin 35 → F) {e b i} (ok : aligned e b i) :
    z b*(rawCoeff p e b - rawCoeff q e b) * (z b*(rawCoeff p e b - rawCoeff q e b))
       ≤ h*h*(z b*z b) := by
  rw [incident_coeff p ok, incident_coeff q ok]
  have le := qcoeff_step (hp.1 (pair e).1) (hp.1 (pair e).2) (hp.1 i)
    (hq.1 _) (hq.1 _) (hq.1 _) hh (near _).1 (near _).1 (near _).2
  have ge := qcoeff_step (hq.1 (pair e).1) (hq.1 (pair e).2) (hq.1 i)
    (hp.1 _) (hp.1 _) (hp.1 _) hh (near _).2 (near _).2 (near _).1
  apply OrderedAdd.sub_nonneg_iff.mp
  have sq := nonneg_prod (nonneg_prod (OrderedAdd.sub_nonneg_iff.mpr le)
      (OrderedAdd.sub_nonneg_iff.mpr ge)) (square_nonneg (z b))
  exact Eq.mp (congrArg (fun t => 0 ≤ t) (by blind_ring)) sq

private theorem row_bound (hp : Prepared p) (hq : Prepared q)
    (hh : 0 ≤ h) (near : ∀ i, p i-q i ≤ h ∧ q i-p i ≤ h)
    (z : Fin 35 → F) (e : Fin 21) :
    (response p z e - response q z e)*(response p z e - response q z e) ≤
      5 * (h*h * pairSum (fun b => z b*z b) e) := by
  let v := fun b => z b*(rawCoeff p e b - rawCoeff q e b)
  have eq : response p z e - response q z e = pairSum v e := by
    rw [response_dot,response_dot, ← sum_sub]
    apply sum_eq
    intro b
    unfold v rawCoeff
    cases hits e b <;> simp [mul_sub,sub_self]
  rw [eq]
  refine Std.IsPreorder.le_trans _ _ _ (five_bound v e) ?_
  apply scale_ineq (by rw [← natCast_eq_ofNat 5]; exact OrderedRing.pos_natCast_of_pos _ (by decide))
  rw [← pair_scale, Blind.expand, Blind.expand]
  obtain ⟨a,b,c,d,f⟩ := alignment e
  have u := @entry_bound F _ _ _ _ _ _ _ p q h hp hq hh near z
  exact OrderedAdd.add_le_add (OrderedAdd.add_le_add
    (OrderedAdd.add_le_add (OrderedAdd.add_le_add (u a) (u b)) (u c)) (u d)) (u f)

/-- The same modulus holds on the node kernel and after averaging any
number of preparations. No independence of preparation errors is assumed. -/
theorem response_perturbation (hp : Prepared p) (hq : Prepared q)
    (hh : 0 ≤ h) (near : ∀ i, p i-q i ≤ h ∧ q i-p i ≤ h)
    (z : Fin 35 → F) :
    sqNorm (fun e => response p z e - response q z e) ≤ 15 * (h*h) * sqNorm z := by
  have r := sum_mono (row_bound hp hq hh near z)
  rw [sum_mul, sum_mul, three] at r
  unfold sqNorm
  refine Std.IsPreorder.le_trans _ _ _ r ?_
  rw [Semiring.ofNat_mul 5 3]
  rw [← mul_assoc (h*h) (3 : F), mul_comm (h*h) (3 : F), ← mul_assoc 5, ← mul_assoc]
  exact Std.IsPreorder.le_refl _

end UHM.Triples
