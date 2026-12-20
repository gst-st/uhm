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

private theorem sum_cases {a b c : F} (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c) :
    0 < a+b+c ∨ a = 0 := by
  by_cases h : a = 0
  · exact Or.inr h
  have hp : 0 < a := Std.lt_iff_le_and_not_ge.mpr
    ⟨ha, fun le => h (Std.IsPartialOrder.le_antisymm _ _ le ha)⟩
  have s := OrderedAdd.add_le_add (Std.IsPreorder.le_refl a) (nn_sum hb hc)
  rw [add_zero, ← add_assoc] at s
  exact Or.inl (Preorder.lt_of_lt_of_le hp s)

private theorem coeff_bounds {a b c : F} (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c) :
    0 ≤ qcoeff a b c ∧ qcoeff a b c ≤ a := by
  rcases sum_cases ha hb hc with s | eq
  · constructor
    · apply cancel_order s
      rw [mul_zero,mul_comm, coeff_cancel (nz s)]
      exact nonneg_prod ha hb
    · apply cancel_order s
      rw [mul_comm, coeff_cancel (nz s), mul_comm _ a]
      apply OrderedAdd.sub_nonneg_iff.mp
      rw [show a*(a+b+c)-a*b = a*(a+c) by blind_ring]
      exact nonneg_prod ha (nn_sum ha hc)
  · rw [eq,qcoeff,zero_mul,zero_mul]
    exact ⟨Std.IsPreorder.le_refl _,Std.IsPreorder.le_refl _⟩

/-- The mixed mass factors give a positive decomposition of the
one-sided slack, including when two or more populations coincide. -/
theorem qcoeff_step_closed {a b c u v w h : F}
    (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c)
    (hu : 0 ≤ u) (hv : 0 ≤ v) (hw : 0 ≤ w)
    (hh : 0 ≤ h) (da : a-u ≤ h) (db : b-v ≤ h) (dc : w-c ≤ h) :
    qcoeff a b c - qcoeff u v w ≤ h := by
  rcases sum_cases ha hb hc with s | e
  case inr =>
    rw [e, qcoeff, zero_mul, zero_mul]
    apply OrderedAdd.sub_nonneg_iff.mp
    rw [show ∀ x : F, h-(0-x) = h+x by intros; blind_ring]
    exact nn_sum hh (coeff_bounds hu hv hw).1
  rcases sum_cases hu hv hw with t | e
  case inr =>
    rw [show qcoeff u v w = 0 by rw [e, qcoeff, zero_mul, zero_mul], sub_eq_add_neg, neg_zero, add_zero]
    rw [e, sub_eq_add_neg, neg_zero, add_zero] at da
    exact Std.IsPreorder.le_trans _ _ _ (coeff_bounds ha hb hc).2 da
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
        (nonneg_prod (nonneg_prod hb (nn_sum hv hw))
          (OrderedAdd.sub_nonneg_iff.mpr da))
        (nonneg_prod (nonneg_prod hu (nn_sum ha hc))
          (OrderedAdd.sub_nonneg_iff.mpr db))
    · exact nonneg_prod (nonneg_prod hu hb)
        (OrderedAdd.sub_nonneg_iff.mpr dc)
  · exact nonneg_prod (nonneg_prod (nn_sum ha hc) (nn_sum hv hw)) hh

theorem qcoeff_step {a b c u v w h : F}
    (ha : 0 < a) (hb : 0 < b) (hc : 0 < c)
    (hu : 0 < u) (hv : 0 < v) (hw : 0 < w)
    (hh : 0 ≤ h) (da : a-u ≤ h) (db : b-v ≤ h) (dc : w-c ≤ h) :
    qcoeff a b c - qcoeff u v w ≤ h :=
  qcoeff_step_closed (Preorder.le_of_lt ha) (Preorder.le_of_lt hb) (Preorder.le_of_lt hc)
    (Preorder.le_of_lt hu) (Preorder.le_of_lt hv) (Preorder.le_of_lt hw) hh da db dc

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

private theorem entry_bound (hp : ∀ i, 0 ≤ p i) (hq : ∀ i, 0 ≤ q i)
    (hh : 0 ≤ h) (near : ∀ i, p i-q i ≤ h ∧ q i-p i ≤ h)
    (z : Fin 35 → F) {e b i} (ok : aligned e b i) :
    z b*(rawCoeff p e b - rawCoeff q e b) * (z b*(rawCoeff p e b - rawCoeff q e b))
       ≤ h*h*(z b*z b) := by
  rw [incident_coeff p ok, incident_coeff q ok]
  have le := qcoeff_step_closed (hp (pair e).1) (hp (pair e).2) (hp i)
    (hq _) (hq _) (hq _) hh (near _).1 (near _).1 (near _).2
  have ge := qcoeff_step_closed (hq (pair e).1) (hq (pair e).2) (hq i)
    (hp _) (hp _) (hp _) hh (near _).2 (near _).2 (near _).1
  apply OrderedAdd.sub_nonneg_iff.mp
  have sq := nonneg_prod (nonneg_prod (OrderedAdd.sub_nonneg_iff.mpr le)
      (OrderedAdd.sub_nonneg_iff.mpr ge)) (square_nonneg (z b))
  exact Eq.mp (congrArg (fun t => 0 ≤ t) (by blind_ring)) sq

private theorem row_bound (hp : ∀ i, 0 ≤ p i) (hq : ∀ i, 0 ≤ q i)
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
theorem response_perturbation_closed (hp : ∀ i, 0 ≤ p i) (hq : ∀ i, 0 ≤ q i)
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

theorem response_perturbation (hp : Prepared p) (hq : Prepared q)
    (hh : 0 ≤ h) (near : ∀ i, p i-q i ≤ h ∧ q i-p i ≤ h)
    (z : Fin 35 → F) :
    sqNorm (fun e => response p z e - response q z e) ≤ 15 * (h*h) * sqNorm z :=
  response_perturbation_closed (fun i => Preorder.le_of_lt (hp.1 i))
    (fun i => Preorder.le_of_lt (hq.1 i)) hh near z

/-- Weighted triangle estimate in squared units. No norm, root or
spectral decomposition is needed. -/
private theorem weighted {n : Nat} (a b : F) (u v : Fin n → F) :
    a*b*sqNorm u ≤ (a+b)*b*sqNorm v +
      (a+b)*a*sqNorm (fun i => u i-v i) := by
  unfold sqNorm
  rw [← sum_mul, ← sum_mul, ← sum_mul, ← sum_add]
  apply sum_mono
  intro i
  apply OrderedAdd.sub_nonneg_iff.mp
  have s := square_nonneg (b*v i - a*(u i-v i))
  exact Eq.mp (congrArg (fun x => 0 ≤ x) (by blind_ring)) s

private theorem per_shot {a b : F} (ha : 0 < a) (hb : 0 < b)
    (hp : ∀ i, 0 ≤ p i) (hq : ∀ i, 0 ≤ q i)
    (hh : 0 ≤ h) (err : 15*(h*h) ≤ b*b)
    (near : ∀ i, p i-q i ≤ h ∧ q i-p i ≤ h) (z : Fin 35 → F) :
    a*b*sqNorm (response p z) ≤ (a+b)*b*sqNorm (response q z) +
      (a+b)*a*(b*b*sqNorm z) := by
  have d := response_perturbation_closed hp hq hh near z
  have e := nonneg_prod (OrderedAdd.sub_nonneg_iff.mpr err) (sqNorm_nonneg z)
  rw [sub_mul,OrderedAdd.sub_nonneg_iff] at e
  refine Std.IsPreorder.le_trans _ _ _ (weighted a b (response p z) (response q z)) ?_
  exact OrderedAdd.add_le_add (Std.IsPreorder.le_refl _)
    (scale_ineq (OrderedRing.mul_pos (pos_sum ha hb) ha)
      (Std.IsPreorder.le_trans _ _ _ d e))

/-- A strict exclusion at RMS threshold a extends to an entire closed
tube at threshold a+b. Zero populations and zero triple masses are allowed.
Here b can be any positive rational majorant of sqrt(15) times the radius. -/
theorem tube_exclusion {a b : F} (ha : 0 < a) (hb : 0 < b)
    {d c : Fin 2 → Fin 7 → F}
    (hd : ∀ j i, 0 ≤ d j i) (hc : ∀ j i, 0 ≤ c j i)
    (hh : 0 ≤ h) (err : 15*(h*h) ≤ b*b)
    (near : ∀ j i, d j i-c j i ≤ h ∧ c j i-d j i ≤ h)
    (base : ¬ Gain c (2*(a*a))) : ¬ Gain d (2*((a+b)*(a+b))) := by
  intro hg
  apply base
  intro z hz
  have t := sum_mono (fun j => per_shot ha hb (hd j) (hc j) hh err (near j) z)
  have two (x : F) : total (fun _ : Fin 2 => x) = 2*x := by
    simp only [total, Fin.foldr_succ, Fin.foldr_zero, add_zero]
    rw [show (2 : F) = 1+1 from ofNat_add 1 1, right_distrib, one_mul]
  rw [sum_add, sum_mul, sum_mul, two] at t
  have le := Std.IsPreorder.le_trans _ _ _
    (scale_ineq (OrderedRing.mul_pos ha hb) (hg z hz)) t
  apply cancel_order (OrderedRing.mul_pos (pos_sum ha hb) hb)
  apply OrderedAdd.sub_nonneg_iff.mp
  have slack := OrderedAdd.sub_nonneg_iff.mpr le
  unfold energy at slack ⊢
  exact Eq.mp (congrArg (fun x => 0 ≤ x) (by blind_ring)) slack

end UHM.Triples
