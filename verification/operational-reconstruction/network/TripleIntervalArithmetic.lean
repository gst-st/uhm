import TripleEnclosure
import TripleCeiling

/-! Soundness of the signed dyadic boxes used by the Schur evaluator.
All rounded operations below are the definitions of B in TripleEnclosure.
The scale is an integer. No casts of real-valued floors are needed. -/
set_option autoImplicit false
namespace UHM.Triples.Enclosure
open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add)
open scoped UHM.Triples.Blind
attribute [local instance] Semiring.natCast Ring.intCast

variable {F : Type} [Field F]

def B.Encloses [LE F] (a : B) (x : F) : Prop :=
  (a.m : F) - (a.r : F) ≤ (unit : F)*x ∧ (unit : F)*x ≤ (a.m : F) + (a.r : F)

def Bound [LE F] (x r : F) : Prop := 0 ≤ r-x ∧ 0 ≤ r+x

theorem unit_pos : 0 < unit := by decide +kernel

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F]

-- The Std signed-cast order lemmas use classical reasoning. Move only
-- the nonnegative integers to Nat and use the constructive cast rule.
theorem positive_int (i : Int) (hi : 0 < i) : 0 < (i : F) := by
  rw [← Int.toNat_of_nonneg (Int.le_of_lt hi), Ring.intCast_natCast]
  exact OrderedRing.pos_natCast_of_pos _ (by omega)

private theorem nn_int (i : Int) (hi : 0 ≤ i) : 0 ≤ (i : F) := by
  by_cases zero : i = 0
  · rw [zero, Ring.intCast_zero]; exact Std.IsPreorder.le_refl _
  exact Preorder.le_of_lt (positive_int i (by omega))

theorem scale_pos : 0 < (unit : F) := positive_int unit unit_pos

private theorem lift_le {i j : Int} (h : i ≤ j) : (i : F) ≤ (j : F) := by
  have p : 0 ≤ ((j-i : Int) : F) := nn_int _ (by omega)
  rw [Ring.intCast_sub, OrderedAdd.sub_nonneg_iff] at p
  exact p

omit [Std.LawfulOrderLT F] in
private theorem plus_nn {a b : F} (ha : 0 ≤ a) (hb : 0 ≤ b) : 0 ≤ a+b := by
  simpa only [add_zero] using OrderedAdd.add_le_add ha hb

variable {x y r s : F} {a b : B}

omit [Std.LawfulOrderLT F] in
theorem encloses_iff : a.Encloses x ↔ Bound ((unit : F)*x - (a.m : F)) (a.r : F) := by
  unfold B.Encloses Bound
  rw [← OrderedAdd.sub_nonneg_iff, ← OrderedAdd.sub_nonneg_iff (a := (a.m : F)+(a.r : F)),
      show (a.r : F) - ((unit : F)*x - (a.m : F)) =
        (a.m : F)+(a.r : F)-(unit : F)*x by blind_ring,
      show (a.r : F) + ((unit : F)*x - (a.m : F)) =
        (unit : F)*x - ((a.m : F)-(a.r : F)) by blind_ring]
  exact And.comm

omit [Std.LawfulOrderLT F] in
theorem Bound.add (hx : Bound x r) (hy : Bound y s) : Bound (x+y) (r+s) := by
  unfold Bound
  rw [show r+s-(x+y) = (r-x)+(s-y) by blind_ring, show r+s+(x+y) = (r+x)+(s+y) by ac_rfl]
  exact ⟨plus_nn hx.1 hy.1, plus_nn hx.2 hy.2⟩

omit [Std.LawfulOrderLT F] in
theorem Bound.weaken (hx : Bound x r) (rs : r ≤ s) : Bound x s := by
  have p := OrderedAdd.sub_nonneg_iff.mpr rs
  unfold Bound
  rw [show s-x=(s-r)+(r-x) by blind_ring, show s+x=(s-r)+(r+x) by blind_ring]
  exact ⟨plus_nn p hx.1, plus_nn p hx.2⟩

theorem bound_int (m : Int) : Bound (m : F) (absI m : F) := by
  constructor
  · exact OrderedAdd.sub_nonneg_iff.mpr (lift_le Int.le_natAbs)
  · rw [← Ring.intCast_add]
    exact nn_int _ (by unfold absI; omega)

variable [DecidableEq F]

private theorem twice_nn {z : F} (h : 0 ≤ z+z) : 0 ≤ z := by
  apply cancel_order (pos_sum (OrderedRing.zero_lt_one (R := F)) OrderedRing.zero_lt_one)
  rw [mul_zero, right_distrib, one_mul]
  exact h

theorem Bound.mul (hx : Bound x r) (hy : Bound y s) : Bound (x*y) (r*s) := by
  constructor
  · apply twice_nn
    rw [show r*s-x*y+(r*s-x*y) = (r-x)*(s+y)+(r+x)*(s-y) by blind_ring]
    exact plus_nn (nonneg_prod hx.1 hy.2) (nonneg_prod hx.2 hy.1)
  · apply twice_nn
    rw [show r*s+x*y+(r*s+x*y) = (r-x)*(s-y)+(r+x)*(s+y) by blind_ring]
    exact plus_nn (nonneg_prod hx.1 hy.1) (nonneg_prod hx.2 hy.2)


section Linear
omit [DecidableEq F] [Std.LawfulOrderLT F]

omit [LT F] [OrderedRing F] in
theorem zero_box : (0 : B).Encloses (0 : F) := by
  change (⟨0,0⟩ : B).Encloses (0 : F)
  unfold B.Encloses
  simp only [Ring.intCast_zero, mul_zero, sub_self, add_zero]
  exact ⟨Std.IsPreorder.le_refl _, Std.IsPreorder.le_refl _⟩

omit [LT F] [OrderedRing F] in
theorem one_box : (1 : B).Encloses (1 : F) := by
  change (⟨unit,0⟩ : B).Encloses (1 : F)
  unfold B.Encloses
  simp only [Ring.intCast_zero, mul_one, sub_eq_add_neg, neg_zero, add_zero]
  exact ⟨Std.IsPreorder.le_refl _, Std.IsPreorder.le_refl _⟩

theorem B.Encloses.add (hx : a.Encloses x) (hy : b.Encloses y) : (a+b).Encloses (x+y) := by
  apply encloses_iff.mpr
  change Bound ((unit : F)*(x+y)-((a.m+b.m : Int) : F)) ((a.r+b.r : Int) : F)
  rw [Ring.intCast_add, Ring.intCast_add,
    show (unit : F)*(x+y)-((a.m : F)+(b.m : F)) =
      ((unit : F)*x-(a.m : F)) + ((unit : F)*y-(b.m : F)) by blind_ring]
  exact (encloses_iff.mp hx).add (encloses_iff.mp hy)

theorem B.Encloses.neg (hx : a.Encloses x) : (-a).Encloses (-x) := by
  apply encloses_iff.mpr
  change Bound ((unit : F)*(-x)-((-a.m : Int) : F)) (a.r : F)
  unfold Bound
  rw [Ring.intCast_neg,
    show (a.r : F) - ((unit : F)*(-x)-(-(a.m : F))) =
      (a.r : F) + ((unit : F)*x-(a.m : F)) by blind_ring,
    show (a.r : F) + ((unit : F)*(-x)-(-(a.m : F))) =
      (a.r : F) - ((unit : F)*x-(a.m : F)) by blind_ring]
  exact ⟨(encloses_iff.mp hx).2, (encloses_iff.mp hx).1⟩

theorem B.Encloses.sub (hx : a.Encloses x) (hy : b.Encloses y) : (a-b).Encloses (x-y) := by
  rw [sub_eq_add_neg]
  exact hx.add hy.neg

end Linear

omit [DecidableEq F] in
theorem B.Encloses.mag (hx : a.Encloses x) : Bound ((unit : F)*x) (a.mag : F) := by
  have h := (bound_int a.m).add (encloses_iff.mp hx)
  rw [show (a.m : F) + ((unit : F)*x-(a.m : F)) = (unit : F)*x by blind_ring] at h
  rw [B.mag, Ring.intCast_add]
  exact h

theorem B.Encloses.times (hx : a.Encloses x) (k : Int) :
    (a.times k).Encloses (x*(k : F)) := by
  apply encloses_iff.mpr
  simp only [B.times, Ring.intCast_mul]
  rw [show (unit : F)*(x*(k : F)) - (a.m : F)*(k : F) =
    ((unit : F)*x-(a.m : F))*(k : F) by blind_ring]
  exact (encloses_iff.mp hx).mul (bound_int k)

private theorem rounded_int (m : Int) : 0 ≤ m-unit*(m/unit) ∧ m-unit*(m/unit) ≤ unit := by
  have eq : m-unit*(m/unit) = m%unit := Int.sub_eq_iff_eq_add.mpr (by
    rw [Int.mul_comm unit, Int.emod_add_ediv_mul])
  rw [eq]
  exact ⟨Int.emod_nonneg m (Int.ne_of_gt unit_pos), Int.le_of_lt (Int.emod_lt_of_pos m unit_pos)⟩

omit [DecidableEq F] in
private theorem rounding (m : Int) :
    Bound ((m : F)-(unit : F)*((m/unit : Int) : F)) (unit : F) := by
  simp only [← Ring.intCast_mul, ← Ring.intCast_sub]
  have hm := rounded_int m
  constructor
  · exact OrderedAdd.sub_nonneg_iff.mpr (lift_le hm.2)
  · exact plus_nn (Preorder.le_of_lt scale_pos) (nn_int _ hm.1)

theorem Bound.unscale (hx : Bound ((unit : F)*x) ((unit : F)*r)) : Bound x r := by
  constructor
  · apply cancel_order scale_pos
    rw [mul_zero, mul_sub]
    exact hx.1
  · apply cancel_order scale_pos
    rw [mul_zero, left_distrib]
    exact hx.2

/-- Both floors use Euclidean division. One extra lattice unit covers
the error of the midpoint, the other covers flooring the radius. -/
theorem B.Encloses.mul (hx : a.Encloses x) (hy : b.Encloses y) :
    (a*b).Encloses (x*y) := by
  let m := a.m*b.m
  let e := absI a.m*b.r + a.r*(absI b.m+b.r)
  have prodErr : Bound ((unit : F)*x*((unit : F)*y)-(m : F)) (e : F) := by
    simp only [m, e, Ring.intCast_mul, Ring.intCast_add]
    rw [show (unit : F)*x*((unit : F)*y)-(a.m : F)*(b.m : F) =
      (a.m : F)*((unit : F)*y-(b.m : F)) +
      ((unit : F)*x-(a.m : F))*((unit : F)*y) by blind_ring]
    have by' := hy.mag
    rw [B.mag, Ring.intCast_add] at by'
    exact ((bound_int a.m).mul (encloses_iff.mp hy)).add ((encloses_iff.mp hx).mul by')
  have combine := prodErr.add (rounding m)
  rw [show (unit : F)*x*((unit : F)*y)-(m : F) +
      ((m : F)-(unit : F)*((m/unit : Int) : F)) =
      (unit : F)*((unit : F)*(x*y)-((m/unit : Int) : F)) by blind_ring] at combine
  apply encloses_iff.mpr
  apply Bound.unscale
  apply combine.weaken
  change (e : F) + (unit : F) ≤ (unit : F)*((e/unit + 2 : Int) : F)
  rw [← Ring.intCast_mul, ← Ring.intCast_add]
  apply lift_le
  have h := (rounded_int e).2
  rw [Int.mul_add]
  omega

private theorem pos_right {u v : F} (hu : 0 < u) (h : 0 < u*v) : 0 < v := by
  have no : ¬ v ≤ 0 := by
    intro bad
    have le := scale_ineq hu bad
    rw [mul_zero] at le
    exact (Std.lt_iff_le_and_not_ge.mp h).2 le
  exact Std.lt_iff_le_and_not_ge.mpr
    ⟨(Std.IsLinearPreorder.le_total 0 v).resolve_right no, no⟩

private theorem mul_le_right {u v c : F} (h : u ≤ v) (hc : 0 ≤ c) : u*c ≤ v*c := by
  have prod := nonneg_prod (OrderedAdd.sub_nonneg_iff.mpr h) hc
  rw [sub_mul, OrderedAdd.sub_nonneg_iff] at prod
  exact prod

theorem B.Encloses.pos (hx : a.Encloses x) (ha : 0 < a.m-a.r) : 0 < x := by
  apply pos_right scale_pos
  apply Preorder.lt_of_lt_of_le _ hx.1
  rw [← Ring.intCast_sub]
  exact positive_int _ ha

omit [DecidableEq F] in
theorem B.Encloses.valid (hx : a.Encloses x) : 0 ≤ a.r := by
  by_cases ok : 0 ≤ a.r
  · exact ok
  have lt : 0 < ((a.m-a.r-(a.m+a.r) : Int) : F) :=
    positive_int _ (by omega)
  rw [Ring.intCast_sub, Ring.intCast_sub, Ring.intCast_add, OrderedAdd.sub_pos_iff] at lt
  exact False.elim ((Std.lt_iff_le_and_not_ge.mp lt).2 (Std.IsPreorder.le_trans _ _ _ hx.1 hx.2))

private theorem reciprocal_endpoints (hx : a.Encloses x) (ha : 0 < a.m-a.r) :
    ((unit*unit/(a.m+a.r) : Int) : F) ≤ (unit : F)*x⁻¹ ∧
    (unit : F)*x⁻¹ ≤ ((-((-unit*unit)/(a.m-a.r)) : Int) : F) := by
  let lo := unit*unit/(a.m+a.r)
  let hi := -((-unit*unit)/(a.m-a.r))
  have rightPos : 0 < a.m+a.r := by have := hx.valid; omega
  have ls : 0 ≤ (lo : F) := by
    have hu := Int.le_of_lt unit_pos
    exact nn_int _
      (Int.ediv_nonneg (Int.mul_nonneg hu hu) (Int.le_of_lt rightPos))
  have le : ((a.m+a.r : Int) : F)*(lo : F) ≤ (unit : F)*(unit : F) := by
    rw [mul_comm, ← Ring.intCast_mul, ← Ring.intCast_mul]
    exact lift_le (Int.ediv_mul_le _ (Int.ne_of_gt rightPos))
  have ge : (unit : F)*(unit : F) ≤ ((a.m-a.r : Int) : F)*(hi : F) := by
    rw [mul_comm _ (hi : F), ← Ring.intCast_mul, ← Ring.intCast_mul]
    apply lift_le
    have h := Int.ediv_mul_le (-unit*unit) (Int.ne_of_gt ha)
    unfold hi
    rw [Int.neg_mul]
    rw [Int.neg_mul] at h
    rw [Int.neg_mul unit unit]
    omega
  have up : 0 < (unit : F) := scale_pos
  have xp := OrderedRing.mul_pos up (hx.pos ha)
  have hs : 0 < (hi : F) := pos_right (positive_int _ ha)
    (Preorder.lt_of_lt_of_le (OrderedRing.mul_pos up up) ge)
  have inv : (unit : F)*x*((unit : F)*x⁻¹) = (unit : F)*(unit : F) := by
    rw [show (unit : F)*x*((unit : F)*x⁻¹) =
      ((unit : F)*(unit : F))*(x*x⁻¹) by ac_rfl, Field.mul_inv_cancel (nz (hx.pos ha)), mul_one]
  rw [Ring.intCast_add] at le
  rw [Ring.intCast_sub] at ge
  constructor
  · apply cancel_order xp
    rw [inv]
    exact Std.IsPreorder.le_trans _ _ _ (mul_le_right hx.2 ls) le
  · apply cancel_order xp
    rw [inv]
    exact Std.IsPreorder.le_trans _ _ _ ge
      (mul_le_right hx.1 (Preorder.le_of_lt hs))

/-- The rounded midpoint can shift the lower endpoint down by one unit.
The upper endpoint remains exactly the signed ceiling. -/
theorem B.Encloses.inv (hx : a.Encloses x) (ha : 0 < a.m-a.r) :
    a.inv.Encloses x⁻¹ := by
  obtain ⟨le, ge⟩ := reciprocal_endpoints hx ha
  unfold B.Encloses
  rw [← Ring.intCast_sub, ← Ring.intCast_add]
  constructor
  · refine Std.IsPreorder.le_trans _ _ _ (lift_le ?_) le
    simp only [B.inv]
    omega
  · refine Std.IsPreorder.le_trans _ _ _ ge (lift_le ?_)
    simp only [B.inv]
    omega


section Matrices
variable {m n k : Nat}
abbrev Dense (m n : Nat) (F : Type) := Fin m → Fin n → F
def Boxes (boxes : Mat m n) (values : Dense m n F) : Prop :=
  ∀ (i : Fin m) (j : Fin n), (boxes[i][j]).Encloses (values i j)

-- Preserve the initialized prefix. This avoids the classical split in
-- the library's general lookup lemma for arbitrary array prefixes.
private theorem initialized {α : Type} (f : Fin n → α) (acc : Array α) (k : Nat)
    (hk : k ≤ n) (size : acc.size+k = n)
    (init : ∀ (i : Fin n) (h : i.val < acc.size), acc[i.val] = f i)
    (i : Fin n) (h : i.val < (Array.ofFn.go f acc k hk).size) :
    (Array.ofFn.go f acc k hk)[i.val] = f i := by
  induction k generalizing acc with
  | zero => exact init i h
  | succ k ih =>
    unfold Array.ofFn.go
    apply ih
    · rw [Array.size_push]; omega
    · intro j hj
      rw [Array.size_push] at hj
      rw [Array.getElem_push]
      by_cases lt : j.val < acc.size
      · rw [dite_eq_left lt]; exact init j lt
      · rw [dite_eq_right lt]
        apply congrArg f
        apply Fin.ext
        simp only
        omega

theorem vector_lookup {α : Type} (f : Fin n → α) (i : Fin n) :
    (Vector.ofFn f)[i.val] = f i := by
  exact initialized f (Array.emptyWithCapacity n) n (Nat.le_refl _)
    (Nat.zero_add _) (fun j h => False.elim (Nat.not_lt_zero _ h)) i
    (by change i.val < (Array.ofFn f).size; rw [Array.size_ofFn]; exact i.isLt)

omit [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F] in
theorem boxes_make {f : Fin m → Fin n → B} {v : Dense m n F}
    (ok : ∀ i j, (f i j).Encloses (v i j)) : Boxes (make f) v := by
  intro i j
  change B.Encloses ((make f)[i.val][j.val]) _
  unfold make
  rw [vector_lookup, vector_lookup]
  exact ok i j

section Linear
omit [Std.LawfulOrderLT F] [DecidableEq F]

private theorem accumulate {f : Fin n → B} {v : Fin n → F} (ok : ∀ i, (f i).Encloses (v i))
    (hx : a.Encloses x) :
    (Fin.foldl n (fun b i => b + f i) a).Encloses (x + total v) := by
  induction n generalizing a x with
  | zero =>
    rw [Fin.foldl_zero, show total v = 0 from rfl, add_zero]
    exact hx
  | succ n ih =>
    rw [Fin.foldl_succ, step, ← add_assoc]
    exact ih (f := fun i => f i.succ) (v := fun i => v i.succ)
      (fun i => ok i.succ) (hx.add (ok 0))

theorem summ_encloses {f : Fin n → B} {v : Fin n → F} (ok : ∀ i, (f i).Encloses (v i)) :
    (summ n f).Encloses (total v) := by
  simpa only [summ, zero_add] using accumulate ok zero_box

variable {a b : Mat m n} {x y : Dense m n F}

theorem Boxes.plus (hx : Boxes a x) (hy : Boxes b y) :
    Boxes (plus a b) (fun i j => x i j + y i j) :=
  boxes_make fun i j => (hx i j).add (hy i j)

theorem Boxes.minus (hx : Boxes a x) (hy : Boxes b y) :
    Boxes (minus a b) (fun i j => x i j - y i j) :=
  boxes_make fun i j => (hx i j).sub (hy i j)

omit [LT F] [Std.IsLinearOrder F] [OrderedRing F] in
theorem Boxes.tr (hx : Boxes a x) : Boxes (tr a) (fun i j => x j i) :=
  boxes_make fun i j => hx j i

omit [LT F] [OrderedRing F] in
theorem boxes_eye : Boxes (eye n) (fun i j => if i = j then (1 : F) else 0) := by
  apply boxes_make
  intro i j
  by_cases h : i = j
  · rw [ite_eq_left h, ite_eq_left h]; exact one_box
  · rw [ite_eq_right h, ite_eq_right h]; exact zero_box

end Linear

theorem Boxes.times {a : Mat m n} {v : Dense m n F} (hv : Boxes a v) (c : Int) :
    Boxes (times a c) (fun i j => v i j * (c : F)) :=
  boxes_make fun i j => (hv i j).times c

theorem Boxes.mul {a : Mat m k} {b : Mat k n} {v : Dense m k F} {w : Dense k n F}
    (hv : Boxes a v) (hw : Boxes b w) :
    Boxes (mul a b) (fun i j => total fun t => v i t * w t j) :=
  boxes_make fun i j => summ_encloses fun t => (hv i t).mul (hw t j)

theorem Boxes.prod {a b : Mat m n} {v w : Dense m n F} (hv : Boxes a v) (hw : Boxes b w) :
    (prod a b).Encloses (total fun i => total fun j => v i j*w i j) :=
  summ_encloses fun i => summ_encloses fun j => (hv i j).mul (hw i j)

end Matrices
end UHM.Triples.Enclosure
