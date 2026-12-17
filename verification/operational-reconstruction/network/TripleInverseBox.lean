import TripleRows

/-! A finite inverse certificate. A residual of row norm below one
excludes a kernel. Elimination supplies the inverse over the field itself.
Two applications of X = R + (I-RA)X give the enclosure, without an
infinite series or an assumption of completeness. -/
set_option autoImplicit false
namespace UHM.Triples.Enclosure
open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add)
open scoped UHM.Triples.Blind
attribute [local instance] Ring.intCast

variable {F : Type} [Field F] {n m : Nat}
abbrev Col (n : Nat) (F : Type) := Fin n → F

def actCol (a : Dense n n F) (x : Col n F) : Col n F :=
  fun i => total (fun j => a i j*x j)

def basisCol (j : Fin n) : Col n F := fun i => if i = j then 1 else 0

def IsInverse (a x : Dense n n F) : Prop :=
  (∀ j, actCol a (fun i => x i j) = basisCol j) ∧
  (∀ j, actCol x (fun i => a i j) = basisCol j)

def Regular (a : Dense n n F) : Prop :=
  ∀ x, actCol a x = (fun _ => 0) → x = (fun _ => 0)

private theorem act_basis (a : Dense n n F) (i j : Fin n) :
    actCol a (basisCol j) i = a i j := by
  unfold actCol basisCol
  rw [sum_only _ j, ite_eq_left rfl, mul_one]
  intro k hk
  rw [ite_eq_right hk, mul_zero]

private theorem act_sub (a : Dense n n F) (x y : Col n F) :
    actCol a (fun i => x i-y i) = (fun i => actCol a x i-actCol a y i) := by
  funext i
  simp only [actCol, mul_sub, sum_sub]

private def omitted (p : Fin (n+1)) (i : Fin n) : Fin (n+1) :=
  if i.succ = p then 0 else i.succ

omit [Field F] in
private theorem cover {p : Fin (n+1)} {x y : Col (n+1) F}
    (atPivot : x p = y p) (rest : ∀ i, x (omitted p i) = y (omitted p i)) :
    x = y := by
  funext j
  cases j using Fin.cases with
  | zero =>
    cases p using Fin.cases with
    | zero => exact atPivot
    | succ k =>
      have h := rest k
      rw [omitted, ite_eq_left rfl] at h
      exact h
  | succ k =>
    by_cases h : k.succ = p
    · rw [h]; exact atPivot
    have eq := rest k
    rw [omitted, ite_eq_right h] at eq
    exact eq

section Elimination
variable (a : Dense (n+1) (n+1) F) (p : Fin (n+1))

private def ratio (i : Fin (n+1)) := a i 0 / a p 0
private def tail (x : Col n F) (i : Fin (n+1)) := total fun j => a i j.succ * x j
private def eliminate : Dense n n F :=
  fun i j => a (omitted p i) j.succ - ratio a p (omitted p i) * a p j.succ
private def extend (y : Col (n+1) F) (x : Col n F) : Col (n+1) F :=
  Fin.cases ((y p-tail a x p)/a p 0) x

private theorem extend_solve (pivot : a p 0 ≠ 0) (y : Col (n+1) F) (x : Col n F)
    (sol : actCol (eliminate a p) x = (fun i => y (omitted p i)-ratio a p (omitted p i)*y p)) :
    actCol a (extend a p y x) = y := by
  have expansion (i : Fin (n+1)) :
      actCol a (extend a p y x) i = a i 0*((y p-tail a x p)/a p 0) + tail a x i := by
    rw [actCol, step]
    rfl
  apply cover (p := p)
  · rw [expansion, div_out _ pivot]
    blind_ring
  intro i
  have eq := congrFun sol i
  have red : actCol (eliminate a p) x i =
      tail a x (omitted p i) - ratio a p (omitted p i)*tail a x p := by
    simp only [actCol, eliminate, tail, sub_mul, mul_assoc, sum_sub, sum_mul]
  rw [red] at eq
  rw [expansion, show a (omitted p i) 0*((y p-tail a x p)/a p 0) =
    ratio a p (omitted p i)*(y p-tail a x p) by
      simp only [ratio, Field.div_eq_mul_inv]; ac_rfl]
  rw [show ratio a p (omitted p i)*(y p-tail a x p) + tail a x (omitted p i) =
    (tail a x (omitted p i)-ratio a p (omitted p i)*tail a x p) +
       ratio a p (omitted p i)*y p by blind_ring, eq]
  blind_ring

private theorem reduce_regular (reg : Regular a) (pivot : a p 0 ≠ 0) :
    Regular (eliminate a p) := by
  intro x h
  have ext := extend_solve a p pivot (fun _ => 0) x (by simpa only [mul_zero, sub_self] using h)
  funext i
  exact congrFun (reg _ ext) i.succ

end Elimination

theorem solve_all [DecidableEq F] (a : Dense n n F) (reg : Regular a) :
    ∃ solve : Col n F → Col n F, ∀ y, actCol a (solve y) = y := by
  induction n with
  | zero => exact ⟨id, fun _ => funext fun i => Fin.elim0 i⟩
  | succ n ih =>
    have pivot : ∃ i, a i 0 ≠ 0 := by
      apply Decidable.byContradiction
      intro bad
      have eq : actCol a (basisCol 0) = (fun _ => 0) := by
        funext i
        rw [act_basis]
        exact Decidable.byContradiction fun h => bad ⟨i, h⟩
      have v := congrFun (reg _ eq) 0
      rw [basisCol, ite_eq_left rfl] at v
      exact Field.zero_ne_one v.symm
    obtain ⟨p,hp⟩ := pivot
    obtain ⟨solve,correct⟩ := ih (eliminate a p) (reduce_regular a p reg hp)
    exact ⟨fun y => extend a p y (solve (fun i => y (omitted p i)-ratio a p (omitted p i)*y p)),
      fun y => extend_solve a p hp y _ (correct _)⟩


private def product (a b : Dense n n F) : Dense n n F :=
  fun i j => total fun k => a i k * b k j

theorem act_product (a b : Dense n n F) (z : Col n F) (i : Fin n) :
    actCol (product a b) z i = actCol a (actCol b z) i := by
  simp only [product, actCol, ← sum_mul]
  rw [sum_swap (fun j t => a i j*(b j t*z t))]
  apply sum_eq
  intro j
  rw [mul_comm, ← sum_mul]
  apply sum_eq
  intro k
  ac_rfl

private theorem delta_mul (z : Col n F) (i : Fin n) :
    total (fun j => (if i = j then (1 : F) else 0)*z j) = z i := by
  rw [sum_only _ i, ite_eq_left rfl, one_mul]
  intro j h
  rw [ite_eq_right h.symm, zero_mul]

private theorem inverse_exists [DecidableEq F] {a : Dense n n F} (reg : Regular a) :
    ∃ x, IsInverse a x := by
  obtain ⟨solve,correct⟩ := solve_all a reg
  let x := fun i j => solve (basisCol j) i
  have right (j : Fin n) : actCol a (fun i => x i j) = basisCol j := correct _
  have fixed (z : Col n F) : actCol a (actCol x z) = z := by
    have eq : product a x = fun i j => if i=j then 1 else 0 := by
      funext i j
      exact congrFun (right j) i
    funext i
    rw [← act_product, eq]
    exact delta_mul z i
  refine ⟨x,right,?_⟩
  intro j
  let z := fun i => a i j
  have t : actCol a (fun i => actCol x z i - basisCol j i) = fun _ => 0 := by
    rw [act_sub, fixed]
    funext i
    rw [act_basis]
    exact sub_self _
  exact funext fun i => sub_eq_zero_iff.mp (congrFun (reg _ t) i)

def defect (a r : Dense n n F) : Dense n n F :=
  fun i j => (if i=j then 1 else 0) - product r a i j

theorem defect_action (a r : Dense n n F) (x : Col n F) (i : Fin n) :
    actCol (defect a r) x i = x i - actCol r (actCol a x) i := by
  rw [← act_product]
  simp only [actCol, defect, sub_mul, sum_sub, delta_mul]

private def height (r : Vector B n) := r.foldl (fun t b => t+b.mag) (0 : Int)

private theorem row_max (l : List (Vector B n)) (b : Int) :
    b ≤ l.foldl (fun t r => max t (height r)) b ∧
    ∀ r, r ∈ l → height r ≤ l.foldl (fun t r => max t (height r)) b := by
  induction l generalizing b with
  | nil => exact ⟨Int.le_refl _, fun _ h => nomatch h⟩
  | cons r l ih =>
    obtain ⟨lo,rows⟩ := ih (max b (height r))
    rw [List.foldl_cons]
    refine ⟨Int.le_trans (Int.le_max_left _ _) lo, ?_⟩
    intro t h
    rcases List.mem_cons.mp h with eq|tail
    · subst t
      exact Int.le_trans (Int.le_max_right _ _) lo
    exact rows _ tail

theorem norm_nonneg (a : Mat m n) : 0 ≤ norm a := by
  rw [norm, ← Vector.foldl_toList]
  exact (row_max a.toList 0).1

theorem row_le_norm (a : Mat m n) (i : Fin m) : (rowSizes a)[i] ≤ norm a := by
  change (rowSizes a)[i.val] ≤ norm a
  rw [rowSizes, Vector.getElem_map, norm, ← Vector.foldl_toList (xs := a)]
  apply (row_max a.toList 0).2
  have h : i.val < a.toList.length := by rw [Vector.length_toList]; exact i.isLt
  have mem := List.getElem_mem (l := a.toList) h
  rw [Vector.getElem_toList] at mem
  exact mem

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F]

omit [Field F] [LT F] [Std.LawfulOrderLT F] [OrderedRing F] in
private theorem join (a b : F) : ∃ r, a ≤ r ∧ b ≤ r ∧ ∀ t, a ≤ t → b ≤ t → r ≤ t := by
  rcases Std.IsLinearPreorder.le_total a b with h | h
  · exact ⟨b, h, Std.IsPreorder.le_refl _, fun _ _ hb => hb⟩
  · exact ⟨a, Std.IsPreorder.le_refl _, h, fun _ ha _ => ha⟩

structure Peak (x : Col n F) (p : F) : Prop where
  nn : 0 ≤ p
  covers : ∀ i, Bound (x i) p
  least : ∀ t, 0 ≤ t → (∀ i, Bound (x i) t) → p ≤ t

omit [Std.LawfulOrderLT F] in
private theorem bound_iff {x r : F} : Bound x r ↔ x ≤ r ∧ 0-x ≤ r := by
  rw [Bound, OrderedAdd.sub_nonneg_iff, ← OrderedAdd.sub_nonneg_iff (a := r) (b := 0-x),
      show r-(0-x) = r+x by blind_ring]

omit [Std.LawfulOrderLT F] in
theorem peak_exists (x : Col n F) : ∃ p, Peak x p := by
  induction n with
  | zero => exact ⟨0, Std.IsPreorder.le_refl _, fun i => Fin.elim0 i, fun _ h _ => h⟩
  | succ n ih =>
    obtain ⟨p,hp⟩ := ih (fun i => x i.succ)
    obtain ⟨q,l,r,w⟩ := join (x 0) (0-x 0)
    obtain ⟨u,pu,qu,minimal⟩ := join p q
    refine ⟨u, Std.IsPreorder.le_trans _ _ _ hp.nn pu, ?_, ?_⟩
    · intro i
      cases i using Fin.cases with
      | zero => exact (bound_iff.mpr ⟨l,r⟩).weaken qu
      | succ k => exact (hp.covers k).weaken pu
    · intro t nn ht
      exact minimal _ (hp.least t nn (fun k => ht k.succ))
        (w t (bound_iff.mp (ht 0)).1 (bound_iff.mp (ht 0)).2)

private theorem cast_nn {a : Int} (h : 0 ≤ a) : (0 : F) ≤ (a : F) := by
  by_cases z : a = 0
  · rw [z, Ring.intCast_zero]; exact Std.IsPreorder.le_refl _
  exact Preorder.le_of_lt (positive_int a (by omega))

private theorem cast_le {a b : Int} (h : a ≤ b) : (a : F) ≤ (b : F) := by
  rw [← OrderedAdd.sub_nonneg_iff, ← Ring.intCast_sub]
  exact cast_nn (by omega)

omit [Std.LawfulOrderLT F] in
private theorem bound_total {x y : Col n F} (h : ∀ i, Bound (x i) (y i)) :
    Bound (total x) (total y) := by
  induction n with
  | zero =>
    change Bound (0 : F) 0
    unfold Bound
    rw [sub_self, add_zero]
    exact ⟨Std.IsPreorder.le_refl _, Std.IsPreorder.le_refl _⟩
  | succ n ih =>
    rw [step, step y]
    exact (h 0).add (ih (x := fun i => x i.succ) (y := fun i => y i.succ)
      (fun i => h i.succ))

variable [DecidableEq F]

private theorem mul_le_right {p q h : F} (le : p ≤ q) (nn : 0 ≤ h) : p*h ≤ q*h := by
  have ok := nonneg_prod (OrderedAdd.sub_nonneg_iff.mpr le) nn
  rw [sub_mul, OrderedAdd.sub_nonneg_iff] at ok
  exact ok

theorem Boxes.norm_action {a : Mat n n} {A : Dense n n F} (ha : Boxes a A)
    {z : Col n F} {t : F} (nn : 0 ≤ t) (hz : ∀ i, Bound (z i) t) (i : Fin n) :
    Bound ((unit : F)*actCol A z i) ((norm a : F)*t) := by
  have h := bound_total (fun j => (ha i j).mag.mul (hz j))
  have sum : Bound ((unit : F)*actCol A z i) (((rowSizes a)[i] : F)*t) := by
    rw [actCol, Contraction.row_sum, mul_comm _ t, ← sum_mul, ← sum_mul]
    simp only [mul_assoc, mul_comm t] at h ⊢
    exact h
  exact sum.weaken (mul_le_right (cast_le (row_le_norm _ _)) nn)

omit [DecidableEq F] in
private theorem gap_pos {e : Int} (small : e < unit) : (0 : F) < (unit : F)-(e : F) := by
  rw [← Ring.intCast_sub]
  exact positive_int _ (by omega)

private theorem peak_scaled {x : Col n F} {p r : F} (hp : Peak x p)
    (nn : 0 ≤ r) (hx : ∀ i, Bound ((unit : F)*x i) r) : (unit : F)*p ≤ r := by
  have eq := div_out r (nz (scale_pos (F := F)))
  have pos : 0 ≤ r/(unit : F) := by
    apply cancel_order scale_pos
    rw [eq, mul_zero]
    exact nn
  have b (i : Fin n) : Bound (x i) (r/(unit : F)) := by
    apply Bound.unscale
    rw [eq]
    exact hx i
  have le := scale_ineq scale_pos (hp.least _ pos b)
  rwa [eq] at le

variable {a r e : Mat n n} {A R : Dense n n F}

private theorem regular_of_defect (he : Boxes e (defect A R)) (small : norm e < unit) :
    Regular A := by
  intro x kernel
  obtain ⟨p,hp⟩ := peak_exists x
  have le : (unit : F)*p ≤ (norm e : F)*p := by
    apply peak_scaled hp (nonneg_prod (cast_nn (norm_nonneg _)) hp.nn)
    intro i
    have h := he.norm_action hp.nn hp.covers i
    rw [defect_action, kernel, show actCol R (fun _ => 0) i = 0 by
      simp only [actCol, mul_zero, sum_zero], sub_eq_add_neg, neg_zero, add_zero] at h
    exact h
  have eq : p ≤ 0 := by
    apply cancel_order (gap_pos small)
    rw [sub_mul, mul_zero]
    apply OrderedAdd.sub_nonneg_iff.mp
    rw [show (0:F)-((unit:F)*p-(norm e:F)*p) = (norm e:F)*p-(unit:F)*p by blind_ring]
    exact OrderedAdd.sub_nonneg_iff.mpr le
  funext i
  have h := (hp.covers i).weaken eq
  rw [Bound, zero_add, OrderedAdd.sub_nonneg_iff] at h
  exact Std.IsPartialOrder.le_antisymm _ _ h.1 h.2

private theorem entry_bound (hr : Boxes r R) (i j : Fin n) :
    Bound ((unit : F)*R i j) (norm r : F) := by
  have hb (k : Fin n) : Bound (basisCol (F := F) j k) 1 := by
    unfold basisCol Bound
    have pos := OrderedRing.zero_lt_one (R := F)
    by_cases eq : k = j
    · rw [ite_eq_left eq, sub_self]
      exact ⟨Std.IsPreorder.le_refl _, Preorder.le_of_lt (pos_sum pos pos)⟩
    · rw [ite_eq_right eq, sub_eq_add_neg, neg_zero, add_zero]
      exact ⟨Preorder.le_of_lt pos, Preorder.le_of_lt pos⟩
  have h := hr.norm_action (Preorder.le_of_lt OrderedRing.zero_lt_one) hb i
  rw [act_basis, mul_one] at h
  exact h

private theorem product_bound {x : Col n F} {p : F} (hp : Peak x p)
    (he : Boxes e (defect A R)) (hr : Boxes r R) (j : Fin n)
    (solution : actCol A x = basisCol j) :
    ((unit : F)-(norm e : F))*p ≤ (norm r : F) := by
  have le : (unit : F)*p ≤ (norm r : F) + (norm e:F)*p := by
    have nn := nonneg_prod (cast_nn (norm_nonneg e)) hp.nn
    have h := OrderedAdd.add_le_add (cast_nn (norm_nonneg r)) nn
    rw [add_zero] at h
    apply peak_scaled hp h
    intro i
    have bound := (entry_bound hr i j).add (he.norm_action hp.nn hp.covers i)
    rw [defect_action, solution, act_basis, show (unit : F)*R i j + (unit:F)*(x i-R i j) =
      (unit : F)*x i by blind_ring] at bound
    exact bound
  rw [sub_mul, ← OrderedAdd.sub_nonneg_iff, show (norm r:F) -
    ((unit:F)*p-(norm e:F)*p) = (norm r:F) + (norm e:F)*p - (unit:F)*p by blind_ring]
  exact OrderedAdd.sub_nonneg_iff.mpr le

private theorem round_up (t d : Int) (hd : 0 < d) : t ≤ d*(t/d+1) := by
  have le := Int.add_le_add_left (Int.le_of_lt (Int.emod_lt_of_pos t hd)) (d*(t/d))
  rw [Int.mul_ediv_add_emod] at le
  rw [Int.mul_add, Int.mul_one]
  exact le

def errorUnits (e r : Int) := e*e*r/(unit*(unit-e)) + 1

omit [DecidableEq F] in
private theorem ceil_error {e : Int} (r : Int) (small : e < unit) :
    (e:F)*(e:F)*(r:F) ≤ (unit:F)*((unit:F)-(e:F))*((errorUnits e r:Int):F) := by
  have pos := Int.mul_pos unit_pos (show 0 < unit-e by omega)
  have h := cast_le (F := F) (round_up (e*e*r) _ pos)
  rw [Ring.intCast_mul, Ring.intCast_mul, Ring.intCast_mul, Ring.intCast_mul, Ring.intCast_sub] at h
  exact h

private theorem remove_factor {u x y : F} (pos : 0 < u) (h : Bound (u*x) (u*y)) :
    Bound x y := by
  constructor
  · apply cancel_order pos
    rw [mul_zero,mul_sub]
    exact h.1
  · apply cancel_order pos
    rw [mul_zero,left_distrib]
    exact h.2

private theorem tail_radius {e r : Int} {p t : F} (small : e < unit)
    (hp : ((unit:F)-(e:F))*p ≤ (r:F))
    (ht : Bound ((unit:F)*t) ((e:F)*((e:F)*p))) :
    Bound t ((errorUnits e r : Int) : F) := by
  let d : F := (unit:F)-(e:F)
  have pos : 0 < d := gap_pos small
  have ss := square_nonneg (e:F)
  have dr : Bound d d := by
    exact ⟨OrderedAdd.sub_nonneg_iff.mpr (Std.IsPreorder.le_refl _),
      Preorder.le_of_lt (pos_sum pos pos)⟩
  have magnitude := ht.mul dr
  apply remove_factor (OrderedRing.mul_pos scale_pos pos)
  rw [show (unit:F)*d*t = (unit:F)*t*d by ac_rfl]
  apply magnitude.weaken
  have cmp := mul_le_right hp ss
  rw [mul_comm (r:F) ((e:F)*(e:F))] at cmp
  have le := Std.IsPreorder.le_trans _ _ _ cmp (ceil_error r small)
  rw [show (e:F)*((e:F)*p)*d = d*p*((e:F)*(e:F)) by ac_rfl]
  exact le

omit [DecidableEq F] [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] in
private theorem act_scaled (M : Dense n n F) (z : Col n F) (u : F) (i : Fin n) :
    actCol M (fun t => u*z t) i = u*actCol M z i := by
  rw [actCol, actCol, ← sum_mul]
  apply sum_eq
  intro t
  ac_rfl

/-- The residual test bounds the exact error of the first correction
in the very lattice units used by the executable. -/
theorem tail_enclosed (he : Boxes e (defect A R)) (hr : Boxes r R)
    (small : norm e < unit) {x : Col n F} (j : Fin n)
    (solution : actCol A x = basisCol j) (i : Fin n) :
    (⟨0, errorUnits (norm e) (norm r)⟩ : B).Encloses
      (actCol (defect A R) (actCol (defect A R) x) i) := by
  obtain ⟨p,hp⟩ := peak_exists x
  have est := he.norm_action (nonneg_prod (cast_nn (norm_nonneg _)) hp.nn)
    (he.norm_action hp.nn hp.covers) i
  rw [act_scaled] at est
  rw [encloses_iff]
  simp only [Ring.intCast_zero, sub_eq_add_neg, neg_zero, add_zero]
  exact tail_radius small (product_bound hp he hr j solution) est


omit [DecidableEq F] [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] in
theorem finite_remainder {x : Col n F} (A R : Dense n n F) (j : Fin n)
    (solution : actCol A x = basisCol j) (i : Fin n) :
    R i j + actCol (defect A R) (fun k => R k j) i +
      actCol (defect A R) (actCol (defect A R) x) i = x i := by
  have eq : actCol (defect A R) x = fun k => x k-R k j := by
    funext k
    rw [defect_action, solution, act_basis]
  rw [eq, act_sub, eq]
  blind_ring

theorem inverse_encloses (ha : Boxes a A) (hr : Boxes r R)
    (ok : (inverse a r).2 = true) {X : Dense n n F} (inv : IsInverse A X) :
    Boxes (inverse a r).1 X := by
  let e := minus (eye n) (mul r a)
  have he : Boxes e (defect A R) := boxes_eye.minus (hr.mul ha)
  have small : norm e < unit := of_decide_eq_true ok
  have h := hr.plus (he.mul hr)
  apply boxes_make
  intro i j
  have tail := tail_enclosed he hr small j (inv.1 j) i
  exact (finite_remainder A R j (inv.1 j) i) ▸ (h i j).add tail

/-- A passing test gives a two-sided inverse inside the returned box.
Neither an inverse witness nor estimates on its size are required. -/
theorem inverse_sound (ha : Boxes a A) (hr : Boxes r R)
    (ok : (inverse a r).2 = true) :
    ∃ X, IsInverse A X ∧ Boxes (inverse a r).1 X := by
  let e := minus (eye n) (mul r a)
  have he : Boxes e (defect A R) := boxes_eye.minus (hr.mul ha)
  have small : norm e < unit := of_decide_eq_true ok
  obtain ⟨X,inv⟩ := inverse_exists (regular_of_defect he small)
  exact ⟨X,inv,inverse_encloses ha hr ok inv⟩

end UHM.Triples.Enclosure
