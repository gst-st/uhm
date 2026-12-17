import TripleLeastSquares

/-! The normalization-kernel gain is sharp even for estimators that are
nonlinear or return inadmissible weights. For every tangent direction the
same observed data are compatible with two strictly positive covers. -/
set_option autoImplicit false

namespace UHM.Triples

open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add add_left_comm)
open scoped UHM.Triples.Blind

variable {F : Type} [Field F]
variable {n m : Nat}

/-- A constructive, direction-dependent safe radius about the central cover. -/
def safeRadius (z : Fin 35 → F) : F := center 0 / (1 + sqNorm z)
def rival (k : F) (z : Fin 35 → F) (b : Fin 35) : F := center b - k * z b

private theorem sq_neg (a : F) : -a * -a = a * a := by
  rw [Ring.neg_mul, Ring.mul_neg, neg_neg]

private theorem sqNorm_neg (z : Fin 35 → F) :
    sqNorm (fun b => -z b) = sqNorm z := by
  simp only [sqNorm, sq_neg]

private theorem symm_loss (k : F) (z v : Fin 35 → F) :
    sqNorm (fun b => v b - rival k z b) + sqNorm (fun b => v b - rival k (fun i => -z i) b)
    = (1 + 1) * sqNorm (fun b => v b - center b) + (1 + 1) * (k*k * sqNorm z) := by
  rw [← sqNorm_scale]
  unfold sqNorm
  rw [← sum_mul, ← sum_mul, ← sum_add, ← sum_add]
  apply sum_eq
  intro i
  unfold rival
  blind_ring

private theorem minus_energy (d : Fin n → Fin 7 → F) (z : Fin 35 → F) :
    energy d (fun b => -z b) = energy d z := by
  rw [show (fun b => -z b) = (fun b => (-1 : F) * z b) by
    funext b; rw [Ring.neg_mul, one_mul], energy_scale, sq_neg, one_mul, one_mul]

private theorem minus_normalized {z : Fin 35 → F} (hz : ∀ i, nodeSum z i = 0)
    (i : Fin 7) : nodeSum (fun b => -z b) i = 0 := by
  rw [show (fun b => -z b) = (fun b => (-1 : F) * z b) by
    funext b; rw [Ring.neg_mul, one_mul], node_scale, hz, mul_zero]

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F]
variable [DecidableEq F] {r g : F} {d : Fin n → Fin 7 → F} {w v : Fin 35 → F}

private theorem shifted_pos (z : Fin 35 → F) : 0 < 1 + sqNorm z := by
  have h := (OrderedAdd.add_le_right_iff (1 : F)).mp (sqNorm_nonneg z)
  rw [add_zero] at h
  exact Preorder.lt_of_lt_of_le OrderedRing.zero_lt_one h

theorem safeRadius_pos (z : Fin 35 → F) : 0 < safeRadius z := by
  rw [safeRadius, Field.div_eq_mul_inv]
  exact OrderedRing.mul_pos (center_pos 0) (pos_inv (shifted_pos z))

private theorem bounding (z : Fin 35 → F) (b : Fin 35) : z b < 1 + sqNorm z := by
  rcases Std.IsLinearPreorder.le_total (z b) 0 with lo | hi
  · exact Preorder.lt_of_le_of_lt lo (shifted_pos z)
  have le : total (fun j => if j = b then z j*z j else 0) ≤ sqNorm z := by
    apply sum_mono
    intro j
    by_cases h : j = b
    · rw [ite_eq_left h]; exact Std.IsPreorder.le_refl _
    · rw [ite_eq_right h]; exact square_nonneg _
  rw [sum_delta (fun j => z j*z j)] at le
  have step : z b < 1 + z b * z b := by
    rcases Std.IsLinearPreorder.le_total 1 (z b) with ge | lt
    · have hp := Preorder.lt_of_lt_of_le OrderedRing.zero_lt_one ge
      have h := scale_ineq hp ge
      rw [mul_one] at h
      have rise := OrderedAdd.add_lt_left (OrderedRing.zero_lt_one (R := F)) (z b * z b)
      rw [zero_add] at rise
      exact Preorder.lt_of_le_of_lt h rise
    · by_cases h : z b = 0
      · rw [h, zero_mul, add_zero]
        exact OrderedRing.zero_lt_one
      · have rise := OrderedAdd.add_lt_right (1 : F) (positive_square h)
        rw [add_zero] at rise
        exact Preorder.lt_of_le_of_lt lt rise
  exact Preorder.lt_of_lt_of_le step ((OrderedAdd.add_le_right_iff _).mp le)

theorem rival_admissible {k : F} {z : Fin 35 → F} (hz : ∀ i, nodeSum z i = 0)
    (hk : 0 < k) (bound : k ≤ safeRadius z) : Cover (rival k z) ∧ ∀ b, 0 < rival k z b := by
  have p (b) : 0 < rival k z b := by
    have h := scale_ineq (shifted_pos z) bound
    rw [safeRadius, div_out _ (nz (shifted_pos z)), mul_comm] at h
    exact OrderedAdd.sub_pos_iff.mpr
      (Preorder.lt_of_lt_of_le (OrderedRing.mul_lt_mul_of_pos_left (bounding z b) hk) h)
  refine ⟨⟨fun b => Preorder.le_of_lt (p b), ?_⟩, p⟩
  intro i
  unfold rival
  rw [node_sub, node_scale, hz, mul_zero, sub_eq_add_neg, neg_zero, add_zero, center_cover.2]

omit [DecidableEq F] in
private theorem rival_gap (hd : ∀ j, Prepared (d j)) (k : F) (z : Fin 35 → F)
    (hv : Cover (rival k z)) :
    discrepancy (record r d center) (record r d (rival k z)) =
      r * r * (k * k * energy d z) := by
  rw [discrepancy_energy _ hd center_cover hv]
  have eq : (fun b => center b - rival k z b) = (fun b => k*z b) := by
    funext b
    unfold rival
    blind_ring
  rw [eq, energy_scale]

omit [Std.LawfulOrderLT F] [DecidableEq F] in
private theorem bigger {x y t : F} (h : t + t ≤ x + y) : t ≤ x ∨ t ≤ y := by
  have half {a : F} (le : t + t ≤ a + a) : t ≤ a := by
    rcases Std.IsLinearPreorder.le_total t a with low | high
    · exact low
    · exact (OrderedAdd.add_le_left_iff t).mpr
        (Std.IsPreorder.le_trans _ _ _ le ((OrderedAdd.add_le_right_iff a).mp high))
  rcases Std.IsLinearPreorder.le_total x y with low | high
  · exact Or.inr (half (Std.IsPreorder.le_trans _ _ _ h (OrderedAdd.add_le_left low y)))
  · exact Or.inl (half (Std.IsPreorder.le_trans _ _ _ h ((OrderedAdd.add_le_right_iff x).mp high)))

/-- At the data of the central cover, any proposed output v must incur
at least the squared perturbation size in some strictly positive model.
The exact squared data error of that model is part of the witness.
k can be taken as small as desired. -/
theorem indistinguishable_noise (r : F) (hd : ∀ j, Prepared (d j))
    {k : F} {z : Fin 35 → F} (hz : ∀ i, nodeSum z i = 0)
    (hk : 0 < k) (bound : k ≤ safeRadius z) (v : Fin 35 → F) :
    ∃ w, Cover w ∧ (∀ b, 0 < w b) ∧
    discrepancy (record r d center) (record r d w) = r * r * (k * k * energy d z) ∧
    k * k * sqNorm z ≤ sqNorm (fun b => v b - w b) := by
  have ht := (OrderedAdd.add_le_left_iff ((1+1)*(k*k*sqNorm z))).mp
    (nonneg_prod (Preorder.le_of_lt (pos_sum OrderedRing.zero_lt_one OrderedRing.zero_lt_one))
      (sqNorm_nonneg (fun b => v b - center b)))
  rw [zero_add, ← symm_loss, right_distrib, one_mul] at ht
  rcases bigger ht with h | h
  · obtain ⟨hw, pos⟩ := rival_admissible hz hk bound
    exact ⟨_, hw, pos, rival_gap hd _ _ hw, h⟩
  · have bound' : k ≤ safeRadius (fun b => -z b) := by
      rw [safeRadius, sqNorm_neg]; exact bound
    obtain ⟨hw, pos⟩ := rival_admissible (minus_normalized hz) hk bound'
    refine ⟨_, hw, pos, ?_, h⟩
    rw [rival_gap hd _ _ hw, minus_energy]

/-- A uniform deterministic error guarantee with squared gain g for
*any* estimator forces the same lower bound on the normalization kernel.
Only the response at the central cover and positive rivals is needed. -/
theorem gain_necessary (hr : 0 < r) (hd : ∀ j, Prepared (d j)) (hg : 0 < g)
    (v : Fin 35 → F)
    (h : ∀ w, Cover w → (∀ b, 0 < w b) →
      r * r * g * sqNorm (fun b => v b - w b) ≤
        discrepancy (record r d center) (record r d w)) : Gain d g := by
  intro z hz
  let k := safeRadius z
  have hk : 0 < k := safeRadius_pos z
  obtain ⟨w,hw,hw',eq,lo⟩ :=
    indistinguishable_noise r hd hz hk (Std.IsPreorder.le_refl k) v
  have hr2 := OrderedRing.mul_pos hr hr
  have hprod := OrderedRing.mul_pos hr2 (OrderedRing.mul_pos hk hk)
  have scaled := Std.IsPreorder.le_trans _ _ _ (scale_ineq (OrderedRing.mul_pos hr2 hg) lo)
    (h w hw hw')
  rw [eq, show r*r*g*(k*k*sqNorm z) = (r*r*(k*k))*(g*sqNorm z) by ac_rfl,
    ← mul_assoc (r*r) (k*k)] at scaled
  have unscaled := scale_ineq (pos_inv hprod) scaled
  rw [← mul_assoc _ _ (g*sqNorm z), ← mul_assoc _ _ (energy d z),
    Field.inv_mul_cancel (nz hprod), one_mul, one_mul] at unscaled
  exact unscaled

/-- The gain condition is equivalent to uniform robustness of *every*
exact constrained least-squares fit. Necessity uses only the trivial fit
at the central cover, so the statement never relies on vacuous existence
of an optimizer. -/
theorem sharp_gain_iff (hr : 0 < r) (hd : ∀ j, Prepared (d j)) (hg : 0 < g) :
    Gain d g ↔
    ∀ (y : Fin n → Fin 21 → F) v w, Cover v → Cover w →
      (∀ u, Cover u → discrepancy (record r d v) y ≤ discrepancy (record r d u) y) →
      r * r * g * sqNorm (fun b => v b - w b) ≤ discrepancy (record r d w) y := by
  constructor
  · intro gain y v w hv hw fit
    have le := OrderedAdd.add_le_left (discrepancy_nonneg (record r d v) y)
      (r*r*g*sqNorm (fun b => v b - w b))
    rw [zero_add] at le
    exact Std.IsPreorder.le_trans _ _ _ le (least_squares_bound hr hd gain hv hw y fit)
  · intro h
    apply gain_necessary hr hd hg center
    intro w hw _
    have fit (u) (_ : Cover u) :
        discrepancy (record r d center) (record r d center) ≤
        discrepancy (record r d u) (record r d center) := by
      rw [discrepancy_self]
      exact discrepancy_nonneg _ _
    have le := h _ _ _ center_cover hw fit
    have eq : discrepancy (record r d center) (record r d w) =
        discrepancy (record r d w) (record r d center) := by
      apply sum_eq
      intro j
      apply sum_eq
      intro e
      exact (congrArg (fun x : F => x*x) (neg_sub
        (record r d w j e) (record r d center j e))).symm.trans (sq_neg _)
    rw [eq]
    exact le

end UHM.Triples
