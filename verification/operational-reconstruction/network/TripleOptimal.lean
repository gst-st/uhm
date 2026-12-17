import TripleCeiling
import TripleBalanced
import TripleSharpness

/-! Exact summed gain and minimax guarantee for the balanced 21 settings. -/
set_option autoImplicit false
namespace UHM.Triples
open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add add_left_comm)

attribute [local instance] Semiring.natCast Ring.intCast
variable {F : Type} [Field F]
open Balanced
variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F]
variable [DecidableEq F] {x y r g : F}

omit [DecidableEq F] in
private theorem distinct_high (hx : 0 < x) (hy : 0 < y) (h : x ≠ y) :
    a x - b x y ≠ 0 := by
  intro zero
  have eq := cancel (nzprod (nz hx) (nz hx)) (sub_eq_zero_iff.mp zero)
  have nx := nz (pos_sum (pos_sum hx hx) hx)
  have ny := nz (pos_sum (pos_sum hx hx) hy)
  have inv : (1 : F) / (x+x+x) ≠ 0 := by
    intro bad
    have h1 := div_out (1 : F) nx
    rw [bad, mul_zero] at h1
    exact Field.zero_ne_one h1
  apply h
  apply (add_right_inj (x+x) x y).mp
  apply cancel inv
  rw [Field.div_mul_cancel nx, eq, Field.div_mul_cancel ny]

theorem balanced_positive (hx : 0 < x) (hy : 0 < y) (h : x ≠ y) :
    0 < balancedG x y := by
  have p9 : (0 : F) < 9 := by
    rw [← natCast_eq_ofNat 9]; exact OrderedRing.pos_natCast_of_pos _ (by decide)
  have p6 : (0 : F) < 6 := by
    rw [← natCast_eq_ofNat 6]; exact OrderedRing.pos_natCast_of_pos _ (by decide)
  rw [balancedG_squares]
  have l := OrderedRing.mul_pos p9 (positive_square (distinct_high hx hy h))
  have u := nonneg_prod (Preorder.le_of_lt p6) (square_nonneg (c x y - d x y))
  have v := (OrderedAdd.add_le_right_iff (9 * ((a x - b x y)*(a x - b x y)))).mp u
  rw [add_zero] at v
  exact Preorder.lt_of_lt_of_le l v

theorem balanced_optimal (hx : 0 < x) (hy : 0 < y) :
    Gain (balanced x y) g ↔ g ≤ balancedG x y := by
  constructor
  · intro gain
    have h := gain (octad 0) (octad_node _)
    rw [octad_norm, orbit_attains (balanced_gram _ _)] at h
    rcases Std.IsLinearPreorder.le_total g (balancedG x y) with le | ge
    · exact le
    by_cases eq : balancedG x y = g
    · rw [eq]; exact Std.IsPreorder.le_refl _
    have gt : balancedG x y < g := Std.lt_iff_le_and_not_ge.mpr
      ⟨ge, fun hh => eq (Std.IsPartialOrder.le_antisymm _ _ ge hh)⟩
    have p8 : (0 : F) < 8 := by
      rw [← natCast_eq_ofNat 8]; exact OrderedRing.pos_natCast_of_pos _ (by decide)
    exact False.elim ((Std.lt_iff_le_and_not_ge.mp
      (OrderedRing.mul_lt_mul_of_pos_right gt p8)).2 h)
  · intro le z hz
    have h := nonneg_prod (OrderedAdd.sub_nonneg_iff.mpr le) (sqNorm_nonneg z)
    rw [sub_mul, OrderedAdd.sub_nonneg_iff] at h
    exact Std.IsPreorder.le_trans _ _ _ h (balanced_gain hx hy z hz)

/-- A certificate for the very same raw observations and the same
normalizations used by the least-squares estimator. -/
theorem balanced_fit (hx : 0 < x) (hy : 0 < y) (hn : 5*x + 2*y = 1) (hr : 0 < r)
    {w v : Fin 35 → F} (hv : Cover v) (hw : Cover w) (data : Fin 21 → Fin 21 → F)
    (fit : ∀ u, Cover u → discrepancy (record r (balanced x y) v) data ≤
      discrepancy (record r (balanced x y) u) data) :
    discrepancy (record r (balanced x y) v) data +
      r * r * balancedG x y * sqNorm (fun i => v i - w i) ≤
    discrepancy (record r (balanced x y) w) data :=
  least_squares_bound hr (balanced_prepared hx hy hn) (balanced_gain hx hy) hv hw data fit

theorem balanced_minimax (hx : 0 < x) (hy : 0 < y) (hn : 5*x + 2*y = 1)
    (hr : 0 < r) (hg : 0 < g) (estimate : (Fin 21 → Fin 21 → F) → Fin 35 → F)
    (guarantee : ∀ data w, Cover w → (∀ b, 0 < w b) →
      r * r * g * sqNorm (fun b => estimate data b - w b) ≤
        discrepancy data (record r (balanced x y) w)) :
    g ≤ balancedG x y :=
  (balanced_optimal hx hy).mp (gain_necessary hr (balanced_prepared hx hy hn) hg _
    (guarantee (record r (balanced x y) center)))

end UHM.Triples
