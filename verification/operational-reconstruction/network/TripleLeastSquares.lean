import TripleStability

/-! Exact deterministic stability statements for the constrained fit.
No stochastic noise model, interior minimizer or invertibility of all
35 ambient coordinates is assumed. -/
set_option autoImplicit false

namespace UHM.Triples

open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add add_left_comm)
open scoped UHM.Triples.Blind

variable {F : Type} [Field F]
variable {n m : Nat}

section OrderedSums
variable [LE F] [Std.IsPreorder F] [OrderedAdd F]

theorem sum_mono {u v : Fin m → F} (h : ∀ i, u i ≤ v i) : total u ≤ total v := by
  induction m with
  | zero => exact Std.IsPreorder.le_refl (0 : F)
  | succ m ih =>
    rw [step, step v]
    exact OrderedAdd.add_le_add (h 0) (ih (fun i => h i.succ))

theorem total_nonneg {u : Fin m → F} (h : ∀ i, 0 ≤ u i) : 0 ≤ total u := by
  rw [← sum_zero m]
  exact sum_mono h

end OrderedSums

/-- Chord in the normalized parameter space. -/
def chord (t : F) (v w : Fin 35 → F) (b : Fin 35) : F := v b - t * (v b - w b)

private theorem square_chord (t x y z : F) :
    (x - t * (x - y) - z) * (x - t * (x - y) - z) =
      (x-z)*(x-z) + t * ((y-z)*(y-z) - (x-z)*(x-z) - (1-t)*((x-y)*(x-y))) := by
  rw [show x - t * (x - y) - z = (x-z) - t * (x-y) by blind_ring,
    show y-z = (x-z) - (x-y) by blind_ring]
  generalize x-z = a, x-y = b
  blind_ring

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F]
variable [DecidableEq F] {r g : F} {d : Fin n → Fin 7 → F} {w v : Fin 35 → F}

theorem sqNorm_nonneg (u : Fin m → F) : 0 ≤ sqNorm u :=
  total_nonneg fun _ => square_nonneg _

theorem discrepancy_nonneg (x y : Fin n → Fin 21 → F) : 0 ≤ discrepancy x y :=
  total_nonneg fun _ => sqNorm_nonneg _

theorem sqNorm_nonpos {u : Fin m → F} (h : sqNorm u ≤ 0) (i : Fin m) : u i = 0 := by
  have le : total (fun j => if j = i then u j * u j else 0) ≤ sqNorm u := by
    apply sum_mono
    intro j
    by_cases he : j = i
    · rw [ite_eq_left he]; exact Std.IsPreorder.le_refl _
    · rw [ite_eq_right he]; exact square_nonneg _
  rw [sum_delta (fun j => u j * u j)] at le
  apply Decidable.byContradiction
  intro ne
  exact (Std.lt_iff_le_and_not_ge.mp (positive_square ne)).2 (Std.IsPreorder.le_trans _ _ _ le h)

theorem gain_identifies (hr : 0 < r) (hd : ∀ j, Prepared (d j)) (hp : 0 < g) (hg : Gain d g)
    (hw : Cover w) (hv : Cover v) (h : record r d w = record r d v) : w = v := by
  have le := cover_gap hr hd hg hw hv
  rw [h, discrepancy_self] at le
  have nonpos : sqNorm (fun b => w b - v b) ≤ 0 := by
    apply (OrderedAdd.sub_nonneg_iff.mp)
    have k := OrderedRing.mul_pos (OrderedRing.mul_pos hr hr) hp
    have eq := Std.IsPartialOrder.le_antisymm _ _ le
      (by simpa only [mul_zero] using scale_ineq k (sqNorm_nonneg (fun b => w b - v b)))
    rw [vanishes (nz k) eq, sub_self]
    exact Std.IsPreorder.le_refl _
  funext b
  exact sub_eq_zero_iff.mp (sqNorm_nonpos nonpos b)

/-- Even repetitions cannot restore a positive gain for a uniform
preparation and just one arbitrary other preparation. -/
theorem uniform_no_gain [IsCharP F 0] {p : Fin 7 → F} (hp : Prepared p)
    (hd : ∀ j, d j = uniform ∨ d j = p) (hg : 0 < g) : ¬ Gain d g := by
  intro h
  have valid : ∀ j, Prepared (d j) := by
    intro j
    rcases hd j with a | a
    · rw [a]; exact uniform_prepared
    · rw [a]; exact hp
  have h1 := OrderedRing.zero_lt_one (R := F)
  obtain ⟨w, hw, _, ne, hu, hq⟩ := uniform_obstruction h1 hp
  apply ne
  apply gain_identifies h1 valid hg h hw center_cover
  funext j e
  unfold record
  rcases hd j with a | a
  · rw [a, hu]
  · rw [a, hq]

theorem discrepancy_triangle (x y z : Fin n → Fin 21 → F) :
    discrepancy x y ≤ (1+1) * (discrepancy x z + discrepancy y z) := by
  have elementary (a b c : F) :
      (a-b)*(a-b) ≤ (1+1)*((a-c)*(a-c) + (b-c)*(b-c)) := by
    rw [← OrderedAdd.sub_nonneg_iff,
      show (1+1)*((a-c)*(a-c) + (b-c)*(b-c)) - (a-b)*(a-b) =
        (a-c+(b-c))*(a-c+(b-c)) by blind_ring]
    exact square_nonneg _
  unfold discrepancy sqNorm
  rw [← sum_add, ← sum_mul]
  apply sum_mono
  intro j
  rw [← sum_add, ← sum_mul]
  exact sum_mono (fun _ => elementary _ _ _)

/-- An a posteriori bound valid for any admissible reconstruction,
including incomplete numerical solves. The second term can be replaced
with a certified noise budget. -/
theorem residual_bound (hr : 0 < r) (hd : ∀ j, Prepared (d j)) (hg : Gain d g)
    (hv : Cover v) (hw : Cover w) (y : Fin n → Fin 21 → F) :
    r * r * g * sqNorm (fun b => v b - w b) ≤
      (1+1) * (discrepancy (record r d v) y + discrepancy (record r d w) y) :=
  Std.IsPreorder.le_trans _ _ _ (cover_gap hr hd hg hv hw) (discrepancy_triangle _ _ _)

theorem nonneg_prod {a b : F} (ha : 0 ≤ a) (hb : 0 ≤ b) : 0 ≤ a * b := by
  by_cases hz : a = 0
  · rw [hz, zero_mul]; exact Std.IsPreorder.le_refl _
  · have ap : 0 < a := Std.lt_iff_le_and_not_ge.mpr ⟨ha, fun h' =>
      hz (Std.IsPartialOrder.le_antisymm _ _ h' ha)⟩
    simpa only [mul_zero] using scale_ineq ap hb

/-- A diagonal minorant or a residual sum of squares suffices to certify
the gain. Terms may depend on the direction in the normalization kernel. -/
theorem gain_of_squares {coeff : Fin m → F}
    (positive : ∀ i, 0 ≤ coeff i)
    (certificate : ∀ z, (∀ i, nodeSum z i = 0) →
      ∃ x : Fin m → F, energy d z = g * sqNorm z + total (fun i => coeff i * (x i * x i))) :
    Gain d g := by
  intro z hz
  obtain ⟨x, hx⟩ := certificate z hz
  rw [hx]
  have rem := total_nonneg (u := fun i => coeff i * (x i * x i))
    (fun i => nonneg_prod (positive i) (square_nonneg _))
  simpa only [add_zero] using (OrderedAdd.add_le_right_iff (g * sqNorm z)).mp rem

private theorem chord_cover {t : F} (ht : 0 < t) (ht' : t ≤ 1)
    (hv : Cover v) (hw : Cover w) : Cover (chord t v w) := by
  constructor
  · intro b
    have h1 := nonneg_prod (OrderedAdd.sub_nonneg_iff.mpr ht') (hv.1 b)
    have h2 := nonneg_prod (Preorder.le_of_lt ht) (hw.1 b)
    rw [chord, show v b - t * (v b - w b) = (1-t)*v b + t*w b by blind_ring]
    simpa only [add_zero] using OrderedAdd.add_le_add h1 h2
  · intro i
    unfold chord
    rw [node_sub, node_scale, tangent hv hw, hv.2, mul_zero, sub_eq_add_neg, neg_zero, add_zero]

private theorem record_chord {t : F} (ht : 0 < t) (ht' : t ≤ 1)
    (hd : ∀ j, Prepared (d j)) (hv : Cover v) (hw : Cover w) (j : Fin n) (e : Fin 21) :
    record r d (chord t v w) j e = record r d v j e - t * (record r d v j e - record r d w j e) := by
  unfold record
  rw [edge_formula _ (hd j) (chord_cover ht ht' hv hw), edge_formula _ (hd j) hv,
    edge_formula _ (hd j) hw]
  unfold chord
  rw [table_sub, table_scale, table_sub]
  blind_ring

private theorem chord_loss {t : F} (ht : 0 < t) (ht' : t ≤ 1)
    (hd : ∀ j, Prepared (d j)) (hv : Cover v) (hw : Cover w) (y : Fin n → Fin 21 → F) :
    discrepancy (record r d (chord t v w)) y =
      discrepancy (record r d v) y +
      t * (discrepancy (record r d w) y - discrepancy (record r d v) y -
        (1-t) * discrepancy (record r d v) (record r d w)) := by
  simp only [discrepancy, sqNorm, record_chord ht ht' hd hv hw, square_chord, sum_add, sum_mul, sum_sub]

/-- If the squared residual cannot be improved along the segment toward
the true cover, the linear term has the correct sign. The test step is
explicit and needs no limit, differentiability or compactness. -/
private theorem quadratic_min {a b q : F} (hq : 0 ≤ q)
    (h : ∀ t : F, 0 < t → t ≤ 1 → a ≤ a + t * (b - a - (1-t)*q)) :
    a + q ≤ b := by
  rcases Std.IsLinearPreorder.le_total (a+q) b with le | ge
  · exact le
  by_cases eq : a+q = b
  · rw [eq]; exact Std.IsPreorder.le_refl _
  have pos : 0 < a+q-b := OrderedAdd.sub_pos_iff.mpr
    (Std.lt_iff_le_and_not_ge.mpr ⟨ge,fun l => eq (Std.IsPartialOrder.le_antisymm _ _ l ge)⟩)
  let c := a + q - b
  have cp : 0 < c + q := by
    have le : c ≤ c + q := by
      simpa only [add_zero] using (OrderedAdd.add_le_right_iff c).mp hq
    exact Preorder.lt_of_lt_of_le pos le
  let t := c / (c + q)
  have tp : 0 < t := by
    unfold t
    rw [Field.div_eq_mul_inv]
    exact OrderedRing.mul_pos pos (pos_inv cp)
  have tc : t * (c + q) = c := Field.div_mul_cancel (nz cp)
  have tl : t ≤ 1 := by
    have le : c ≤ c + q := by
      simpa only [add_zero] using (OrderedAdd.add_le_right_iff c).mp hq
    have h' := scale_ineq (pos_inv cp) le
    rw [Field.inv_mul_cancel (nz cp), mul_comm] at h'
    simpa only [t, Field.div_eq_mul_inv] using h'
  have positive : 0 ≤ t * (b-a-(1-t)*q) :=
    (OrderedAdd.add_le_right_iff a).mpr (by rw [add_zero]; exact h t tp tl)
  have neg : b-a-(1-t)*q = 0 - t*c := by
    calc
      b-a-(1-t)*q = t*q-c := by unfold c; blind_ring
      _ = t*q-t*(c+q) := congrArg (t*q - ·) tc.symm
      _ = _ := by blind_ring
  have harm : 0 < t*c := OrderedRing.mul_pos tp pos
  have bad : 0 - t*c < 0 := by
    have e := OrderedAdd.add_lt_left harm (-(t*c))
    simpa only [sub_eq_add_neg, add_neg_cancel] using e
  rw [neg] at positive
  exact absurd positive (Std.lt_iff_le_and_not_ge.mp (OrderedRing.mul_neg_of_pos_of_neg tp bad)).2

/-- Sharp deterministic least-squares bound. The right side is exactly
the squared measurement error. The nonnegative squared fit residual can
be retained, including for minimizers on a face of the cover polytope. -/
theorem least_squares_bound (hr : 0 < r) (hd : ∀ j, Prepared (d j)) (hg : Gain d g)
    (hv : Cover v) (hw : Cover w) (y : Fin n → Fin 21 → F)
    (fit : ∀ u, Cover u → discrepancy (record r d v) y ≤ discrepancy (record r d u) y) :
    discrepancy (record r d v) y + r * r * g * sqNorm (fun b => v b - w b) ≤
      discrepancy (record r d w) y := by
  refine Std.IsPreorder.le_trans _ _ _ ((OrderedAdd.add_le_right_iff _).mp
    (cover_gap hr hd hg hv hw)) (quadratic_min (discrepancy_nonneg _ _) ?_)
  intro t ht ht'
  rw [← chord_loss ht ht' hd hv hw]
  exact fit _ (chord_cover ht ht' hv hw)

end UHM.Triples
