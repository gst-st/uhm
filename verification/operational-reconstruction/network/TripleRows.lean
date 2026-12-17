import TripleIntervalArithmetic
import TripleKrawczyk

/-! Exact row sums of the dyadic evaluator give sign-free bounds
for the correction map and for the reversed residual. -/
set_option autoImplicit false
namespace UHM.Triples.Contraction
open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add)
open UHM.Triples.Enclosure
open scoped UHM.Triples.Blind
attribute [local instance] Ring.intCast

variable {F : Type} [Field F] {n m : Nat}

private theorem list_row (l : List B) (size : l.length = n) (f : Fin n → F)
    (entries : ∀ i : Fin n, ((l[i.val]'(by rw [size]; exact i.isLt)).mag : F) = f i) (z : Int) :
    ((l.foldl (fun t b => t+b.mag) z : Int) : F) = (z : F) + total f := by
  induction n generalizing l z with
  | zero =>
    cases l with
    | nil =>
      rw [List.foldl_nil, show total f = 0 from rfl, add_zero]
    | cons => nomatch size
  | succ n ih =>
    cases l with
    | nil => nomatch size
    | cons b l =>
      have sz : l.length = n := Nat.succ.inj size
      have eq : (b.mag : F) = f 0 := entries 0
      rw [List.foldl_cons, ih l sz (fun i => f i.succ) (fun i => entries i.succ),
        Ring.intCast_add, eq, step f, add_assoc]

theorem row_sum (a : Mat m n) (i : Fin m) :
    ((rowSizes a)[i] : F) = total (fun j : Fin n => (a[i][j].mag : F)) := by
  change ((rowSizes a)[i.val] : F) = _
  rw [rowSizes, Vector.getElem_map, ← Vector.foldl_toList]
  rw [list_row _ Vector.length_toList (fun j : Fin n => (a[i][j].mag : F)),
    Ring.intCast_zero, zero_add]
  intro j
  rw [Vector.getElem_toList]
  rfl

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F]

omit [Std.LawfulOrderLT F] in
private theorem sum_bound {f g : Fin n → F} (h : ∀ i, Bound (f i) (g i)) :
    Bound (total f) (total g) := by
  induction n with
  | zero =>
    change Bound (0 : F) 0
    unfold Bound
    rw [sub_self, add_zero]
    exact ⟨Std.IsPreorder.le_refl _, Std.IsPreorder.le_refl _⟩
  | succ n ih =>
    rw [step f, step g]
    exact (h 0).add (ih (f := fun i => f i.succ) (g := fun i => g i.succ)
      (fun i => h i.succ))

omit [Std.LawfulOrderLT F] in
theorem Cube.coordinate (c : Cube F) (x y : V F) (i : Fin 15) :
    Bound (x i - y i) (c.d x y) := by
  constructor
  · exact OrderedAdd.sub_nonneg_iff.mpr (c.bounds x y i)
  · rw [show c.d x y + (x i-y i) = c.d y x - (y i-x i) by rw [c.symm x y]; blind_ring]
    exact OrderedAdd.sub_nonneg_iff.mpr (c.bounds y x i)

variable [DecidableEq F]

/-- Output coordinates may be certified by distinct secants. The entries
in each row are existential and no global selection principle is needed. -/
theorem rows_of_secants {a : Mat 15 n} {x y : V F} {v : Fin n → F} {h : F}
    (size : ∀ j, Bound (v j) h)
    (sec : ∀ i : Fin 15, ∃ u : Fin n → F,
      (∀ j : Fin n, (a[i][j]).Encloses (u j)) ∧ x i - y i = total (fun j => u j * v j)) :
    Rows (rowSizes a) x y h := by
  intro i
  obtain ⟨u,ok,eq⟩ := sec i
  have s := sum_bound (fun j => (ok j).mag.mul (size j))
  have q : Bound ((unit : F)*(x i - y i)) (((rowSizes a)[i] : F)*h) := by
    rw [eq, row_sum, mul_comm _ h, ← sum_mul, ← sum_mul]
    simp only [mul_assoc, mul_comm h] at s ⊢
    exact s
  constructor
  · exact OrderedAdd.sub_nonneg_iff.mp q.1
  · apply OrderedAdd.sub_nonneg_iff.mp
    rw [show ((rowSizes a)[i] : F)*h - (unit : F)*(y i-x i) =
      ((rowSizes a)[i] : F)*h + (unit : F)*(x i-y i) by blind_ring]
    exact q.2


theorem rows_secant {a : Mat 15 15} {x y u v : V F} (c : Cube F)
    (sec : ∀ i : Fin 15, ∃ s : V F,
      (∀ j : Fin 15, (a[i][j]).Encloses (s j)) ∧
      u i - v i = total (fun j => s j * (x j-y j))) :
    Rows (rowSizes a) u v (c.d x y) :=
  rows_of_secants (c.coordinate x y) sec

theorem rows_initial {a : Mat 15 1} {x u : V F}
    (inside : Boxes a (fun i _ => u i)) :
    Rows (rowSizes a) (fun i => x i-u i) x 1 := by
  apply rows_of_secants (v := fun _ => (0 : F)-1)
  · intro j
    unfold Bound
    rw [show (1 : F)-(0-1) = 1+1 by blind_ring, show (1 : F)+(0-1) = 0 by blind_ring]
    exact ⟨Preorder.le_of_lt (pos_sum OrderedRing.zero_lt_one OrderedRing.zero_lt_one),
      Std.IsPreorder.le_refl _⟩
  intro i
  refine ⟨fun _ => u i, inside i, ?_⟩
  rw [step, show total (fun _ : Fin 0 => u i*(0-1)) = 0 from rfl]
  blind_ring

theorem rows_reverse {a : Mat 15 15} {z u : V F} (c : Cube F)
    (sec : ∀ i : Fin 15, ∃ s : V F,
      (∀ j : Fin 15, (a[i][j]).Encloses (s j)) ∧
      z i - u i = total (fun j => s j * z j)) :
    Rows (rowSizes a) z u (c.d z (fun _ => 0)) := by
  apply rows_secant c
  intro i
  obtain ⟨s,ok,eq⟩ := sec i
  exact ⟨s,ok,by simpa only [sub_eq_add_neg, neg_zero, add_zero] using eq⟩


abbrev Square (F : Type) := Dense 15 15 F
def applyMatrix (a : Square F) (x : V F) : V F :=
  fun i => total fun j => a i j*x j

def residual (a b : Square F) : Square F :=
  fun i j => (if i = j then (1 : F) else 0) - total (fun t => a i t*b t j)

section Algebra
omit [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F]

theorem apply_zero (a : Square F) : applyMatrix a (fun _ => 0) = fun _ => 0 := by
  funext i
  simp only [applyMatrix, mul_zero, sum_zero]

theorem apply_sub (a : Square F) (x y : V F) :
    applyMatrix a (fun i => x i-y i) = fun i => applyMatrix a x i - applyMatrix a y i := by
  funext i
  simp only [applyMatrix, mul_sub, sum_sub]

theorem residual_action (a b : Square F) (z : V F) (i : Fin 15) :
    applyMatrix (residual a b) z i = z i - applyMatrix a (applyMatrix b z) i := by
  simp only [applyMatrix, residual, sub_mul, sum_sub]
  have one : total (fun j => (if i = j then (1 : F) else 0)*z j) = z i := by
    rw [sum_only _ i, ite_eq_left rfl, one_mul]
    intro j h
    rw [ite_eq_right h.symm, zero_mul]
  rw [one]
  apply congrArg (z i - ·)
  simp only [← sum_mul]
  rw [sum_swap (fun j t => a i j*(b j t*z t))]
  apply sum_eq
  intro j
  rw [mul_comm, ← sum_mul]
  apply sum_eq
  intro k
  ac_rfl
end Algebra

theorem rows_residual {a b : Mat 15 15} {r j : Square F}
    (hr : Boxes a r) (hj : Boxes b j) :
    Boxes (minus (eye 15) (mul a b)) (residual r j) :=
  boxes_eye.minus (hr.mul hj)

/-- Matrix values cover the preconditioner, centre residual and the
Jacobian at the centre. The last box also covers a secant of f for
each chord. A chart for f and its change are all the analytic input.
The support bounds of both matrix products are derived internally. -/
theorem of_matrix_boxes {s : Summary} {c : Cube F} {f : V F → V F}
    {a b : Mat 15 15} {v : Mat 15 1} {r j : Square F}
    (scale : (unit : F)*c.r = (radius : F))
    (centre : s.centreError = rowSizes (mul a v))
    (forward : s.defect = rowSizes (minus (eye 15) (mul a b)))
    (backward : s.reverse = rowSizes (minus (eye 15) (mul b a)))
    (hr : Boxes a r) (hj : Boxes b j) (hv : Boxes v (fun i _ => f c.centre i))
    (secant : ∀ x y, Inside c x → Inside c y → ∃ g : Square F,
      Boxes b g ∧ (fun i => f x i - f y i) = applyMatrix g (fun i => x i-y i)) :
    Encloses s c f (applyMatrix r) (applyMatrix j) := by
  refine ⟨scale, apply_zero j, apply_zero r, ?_, ?_, ?_⟩
  · rw [centre]
    exact rows_initial (u := applyMatrix r (f c.centre)) (hr.mul hv)
  · intro x y hx hy
    rw [forward]
    obtain ⟨g,hg,eq⟩ := secant x y hx hy
    apply rows_secant c
    intro i
    refine ⟨residual r g i, rows_residual hr hg i, ?_⟩
    change _ = applyMatrix (residual r g) (fun k => x k-y k) i
    rw [residual_action, ← eq, apply_sub, correction, correction]
    blind_ring
  · intro z
    rw [backward]
    apply rows_reverse c
    intro i
    exact ⟨residual j r i, rows_residual hj hr i, (residual_action j r z i).symm⟩

end UHM.Triples.Contraction
