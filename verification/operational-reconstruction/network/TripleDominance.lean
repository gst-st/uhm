import TripleRows

/-! Diagonal dominance tested on signed dyadic intervals. Only the
enclosed values need be symmetric, the boxes may differ by orientation. -/
set_option autoImplicit false
namespace UHM.Triples.Enclosure
open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add)
open scoped UHM.Triples.Blind
attribute [local instance] Ring.intCast Semiring.natCast

variable {n : Nat} {F : Type} [Field F] [LE F] [LT F] [Std.IsLinearOrder F]
  [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F]

private theorem pair_cost {e p q : F} (hp : Bound e p) (hq : Bound e q) (x y : F) :
    0 ≤ (e*x*y+p*(x*x)) + (e*y*x+q*(y*y)) := by
  have cross : Bound (x*y+y*x) (x*x+y*y) := by
    constructor
    · rw [show x*x+y*y-(x*y+y*x) = (x-y)*(x-y) by blind_ring]
      exact square_nonneg _
    · rw [show x*x+y*y+(x*y+y*x) = (x+y)*(x+y) by blind_ring]
      exact square_nonneg _
  rcases Std.IsLinearPreorder.le_total p q with le | le
  · have slack := nonneg_prod (OrderedAdd.sub_nonneg_iff.mpr le) (square_nonneg y)
    have h := OrderedAdd.add_le_add (hp.mul cross).2 slack
    rw [add_zero, show p*(x*x+y*y)+e*(x*y+y*x)+(q-p)*(y*y) =
      (e*x*y+p*(x*x)) + (e*y*x+q*(y*y)) by blind_ring] at h
    exact h
  · have slack := nonneg_prod (OrderedAdd.sub_nonneg_iff.mpr le) (square_nonneg x)
    have h := OrderedAdd.add_le_add (hq.mul cross).2 slack
    rw [add_zero, show q*(x*x+y*y)+e*(x*y+y*x)+(p-q)*(x*x) =
      (e*x*y+p*(x*x)) + (e*y*x+q*(y*y)) by blind_ring] at h
    exact h

omit [DecidableEq F] in
private theorem shifted {b : B} {x : F} (hx : b.Encloses x) :
    Bound ((unit : F)*x-((b.m : F)+(b.m : F))) (b.mag : F) := by
  have sign : Bound (0-(b.m : F)) (absI b.m : F) := by
    unfold Bound
    rw [show (absI b.m : F) - (0-(b.m : F)) = (absI b.m : F) + (b.m : F) by blind_ring,
      show (absI b.m : F) + (0-(b.m : F)) = (absI b.m : F) - (b.m : F) by blind_ring]
    exact ⟨(bound_int b.m).2, (bound_int b.m).1⟩
  have h := sign.add (encloses_iff.mp hx)
  rw [show 0-(b.m : F)+((unit : F)*x-(b.m : F)) =
    (unit : F)*x-((b.m : F)+(b.m : F)) by blind_ring] at h
  rw [B.mag, Ring.intCast_add]
  exact h

def diagShift (a : Mat n n) (i : Fin n) : F :=
  (a[i][i].m : F) + (a[i][i].m : F)

def remainder (a : Mat n n) (v : Dense n n F) (i j : Fin n) : F :=
  (unit : F)*v i j - if i=j then diagShift a i else 0

omit [DecidableEq F] in
private theorem entry {a : Mat n n} {v : Dense n n F} (hv : Boxes a v) (i j : Fin n) :
    Bound (remainder a v i j) (a[i][j].mag : F) := by
  by_cases h : i = j
  · subst j; rw [remainder, ite_eq_left rfl]; exact shifted (hv i i)
  · rw [remainder, ite_eq_right h, sub_eq_add_neg, neg_zero, add_zero]
    exact (hv i j).mag

def cost (a : Mat n n) (v : Dense n n F) (z : Fin n → F) (i j : Fin n) : F :=
  remainder a v i j*z i*z j + (a[i][j].mag : F)*(z i*z i)

private theorem cost_nn {a : Mat n n} {v : Dense n n F} (hv : Boxes a v)
    (symm : ∀ i j, v i j = v j i) (z : Fin n → F) :
    0 ≤ total (fun i => total (cost a v z i)) := by
  have pair (i j : Fin n) : 0 ≤ cost a v z i j + cost a v z j i := by
    have e : remainder a v j i = remainder a v i j := by
      by_cases eq : i=j
      · subst j; rfl
      · rw [remainder, remainder, symm j i, ite_eq_right (show j ≠ i from fun h => eq h.symm), ite_eq_right eq]
    have h := entry hv j i
    rw [e] at h
    rw [cost, cost, e]
    exact pair_cost (entry hv i j) h (z i) (z j)
  have h := total_nonneg (fun i => total_nonneg (pair i))
  simp only [sum_add] at h
  rw [← sum_swap (cost a v z)] at h
  apply cancel_order (pos_sum (OrderedRing.zero_lt_one (R := F)) OrderedRing.zero_lt_one)
  rw [mul_zero, right_distrib, one_mul]
  exact h

def margin (a : Mat n n) (i : Fin n) : F :=
  diagShift a i - ((rowSizes a)[i] : F)

omit [DecidableEq F] in
theorem margin_pos {a : Mat n n} (pass : pd a = true) (i : Fin n) : (0 : F) < margin a i := by
  have h := Vector.all_eq_true.mp pass i i.isLt
  simp only [decide_eq_true_eq] at h
  rw [margins, vector_lookup] at h
  have hi : 0 < a[i][i].m+a[i][i].m-(rowSizes a)[i] := by
    change 0 < a[i.val][i.val].m+a[i.val][i.val].m-(rowSizes a)[i.val]
    rw [rowSizes, Vector.getElem_map]
    change 0 < 2*a[i.val][i.val].m - a[i.val].foldl (fun t b => t+b.mag) 0 at h
    omega
  have cast {k : Int} (hk : 0 < k) : (0 : F) < (k : F) := by
    rw [← Int.toNat_of_nonneg (Int.le_of_lt hk), Ring.intCast_natCast]
    exact OrderedRing.pos_natCast_of_pos _ (by omega)
  rw [margin, diagShift, ← Ring.intCast_add, ← Ring.intCast_sub]
  exact cast hi

omit [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F] in
private theorem cost_row (a : Mat n n) (v : Dense n n F) (z : Fin n → F) (i : Fin n) :
    total (cost a v z i) =
    (unit : F)*total (fun j => v i j*z i*z j) - margin a i*(z i*z i) := by
  have d : total (fun j => (if i=j then diagShift a i else (0:F))*z i*z j) =
      diagShift a i*(z i*z i) := by
    rw [sum_only _ i, ite_eq_left rfl, mul_assoc]
    intro j h
    rw [ite_eq_right h.symm, zero_mul, zero_mul]
  have c : total (fun j : Fin n => (a[i][j].mag : F)*(z i*z i)) =
      ((rowSizes a)[i] : F)*(z i*z i) := by
    rw [Contraction.row_sum, mul_comm _ (z i*z i), ← sum_mul]
    exact sum_eq fun j => mul_comm _ _
  change total (fun j => remainder a v i j*z i*z j + (a[i][j].mag:F)*(z i*z i)) = _
  simp only [remainder, sub_mul, sum_add, sum_sub]
  rw [d, c, margin, sub_mul, ← sum_mul,
    show total (fun j => (unit : F)*v i j*z i*z j) =
      total (fun j => (unit : F)*(v i j*z i*z j)) from sum_eq (fun j => by ac_rfl)]
  blind_ring

theorem margin_bound {a : Mat n n} {v : Dense n n F} (hv : Boxes a v)
    (symm : ∀ i j, v i j = v j i) (z : Fin n → F) :
    total (fun i => margin a i*(z i*z i)) ≤
      (unit : F)*total (fun i => total (fun j => v i j*z i*z j)) := by
  have h := cost_nn hv symm z
  simp only [cost_row, sum_sub, sum_mul, OrderedAdd.sub_nonneg_iff] at h
  exact h

/-- The actual pd test certifies strict positivity for every symmetric
realization of a box. No symmetric rounding or eigendecomposition is used. -/
theorem pd_positive {a : Mat n n} {v : Dense n n F} (hv : Boxes a v)
    (pass : pd a = true) (symm : ∀ i j, v i j = v j i) (z : Fin n → F)
    (hz : z ≠ fun _ => 0) : 0 < total (fun i => total (fun j => v i j * z i * z j)) := by
  let d := fun i => margin a i*(z i*z i)
  have none : ¬ total (fun i => total (fun j => v i j * z i * z j)) ≤ 0 := by
    intro le
    have scaled := scale_ineq scale_pos le
    rw [mul_zero] at scaled
    have neg : total d ≤ 0 := Std.IsPreorder.le_trans _ _ _ (margin_bound hv symm z) scaled
    apply hz
    funext i
    have cmp : total (fun j => if j=i then d j else 0) ≤ total d := by
      apply sum_mono
      intro j
      by_cases eq : j=i
      · rw [ite_eq_left eq]; exact Std.IsPreorder.le_refl _
      · rw [ite_eq_right eq]
        exact nonneg_prod (Preorder.le_of_lt (margin_pos pass j)) (square_nonneg _)
    rw [sum_delta] at cmp
    by_cases h : z i = 0
    · exact h
    have pos : 0 < d i := OrderedRing.mul_pos (margin_pos pass i) (positive_square h)
    exact False.elim ((Std.lt_iff_le_and_not_ge.mp pos).2 (Std.IsPreorder.le_trans _ _ _ cmp neg))
  exact Std.lt_iff_le_and_not_ge.mpr ⟨(Std.IsLinearPreorder.le_total 0 _).resolve_right none, none⟩

end UHM.Triples.Enclosure
