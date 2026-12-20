import TripleHull

/-! Lower Schur matrices with entrywise rounding. The numerical replay
constructs B and checks the pivots. This lemma explains the diagonal charge
and the induction step, independently of symmetry reduction. -/
set_option autoImplicit false
namespace UHM.Triples.Pivot
open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add)
open OrderedAdd (add_le_add sub_nonneg_iff)
open scoped UHM.Triples.Blind
open Hull
attribute [local instance] Semiring.natCast

variable {F : Type} [Field F] [LE F] [LT F] [Std.IsLinearOrder F]
  [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F] {m n d : Nat}

abbrev Mat (F : Type) (m : Nat) := Fin m → Fin m → F

def form (a : Mat F m) (y : Fin m → F) :=
  total fun i => total fun j => a i j * (y i * y j)

private theorem unscale {k x y : F} (pos : 0 < k) (h : k*x ≤ k*y) : x ≤ y := by
  have t := scale_ineq (pos_inv pos) h
  simpa only [← mul_assoc, Field.inv_mul_cancel (nz pos),one_mul] using t

/-- A matrix with entries between zero and p costs at most mp times
the squared norm. No ordering of the off-diagonal signs is needed. -/
theorem rounding (r : Mat F m) (y : Fin m → F) {p : F}
    (rem : ∀ i j, 0 ≤ r i j ∧ r i j ≤ p) :
    form r y ≤ p*((m : F)*sqNorm y) := by
  have term (i j) : r i j*(y i*y j) + r i j*(y i*y j) ≤
      p*(y i*y i) + p*(y j*y j) := by
    apply sub_nonneg_iff.mp
    have h := add_le_add (nonneg_prod (rem i j).1 (square_nonneg (y i-y j)))
      (nonneg_prod (sub_nonneg_iff.mpr (rem i j).2)
        (show 0 ≤ y i*y i+y j*y j from by
          simpa only [zero_add] using add_le_add (square_nonneg (y i)) (square_nonneg (y j))))
    rw [zero_add] at h
    rw [show p*(y i*y i)+p*(y j*y j)-(r i j*(y i*y j)+r i j*(y i*y j)) =
      r i j*((y i-y j)*(y i-y j))+(p-r i j)*(y i*y i+y j*y j) by blind_ring]
    exact h
  have h := sum_mono fun i => sum_mono (term i)
  simp only [sum_add, sum_const, sum_mul] at h
  have two : (0:F) < 2 := by
    rw [← natCast_eq_ofNat 2]
    exact OrderedRing.pos_natCast_of_pos 2 (by decide)
  apply unscale two
  rw [show (2:F)=1+1 from ofNat_add 1 1,right_distrib,
      right_distrib,one_mul,one_mul]
  unfold form sqNorm
  rw [CommSemiring.mul_left_comm p (↑m : F)]
  exact h

/-- p is the pivot, a is the diagonal block after it, v is the cross
column and b is the conservative rounded Schur complement. -/
theorem eliminate (a b r : Mat F m) (v : Fin m → F) {p : F}
    (hp : 0 < p) (rem : ∀ i j, 0 ≤ r i j ∧ r i j ≤ p)
    (entry : ∀ i j, p*a i j =
        p*b i j + v i*v j + p*(if i=j then (m:F) else 0) - r i j)
    (lower : ∀ y, form b y ≤ 0 → ∀ i, y i=0)
    (x : F) (y : Fin m → F)
    (h : p*(x*x)+x*inner v y+x*inner v y+form a y ≤ 0) :
    x = 0 ∧ ∀ i, y i = 0 := by
  have quad : p * form a y =
      p * form b y + inner v y * inner v y + p*((m:F)*sqNorm y) - form r y := by
    unfold form sqNorm inner
    have mulsum (f : Fin m → F) (k : F) :
        total f*k = total (fun i => f i*k) := by
      rw [mul_comm,←sum_mul]; exact sum_eq fun _ => mul_comm _ _
    rw [mulsum (fun i => v i*y i)]
    simp only [←sum_mul,←sum_add,←sum_sub]
    apply sum_eq
    intro i
    rw [←sum_delta (fun j => p*((m:F)*(y i*y j))) i,←sum_add,←sum_sub]
    apply sum_eq
    intro j
    rw [←mul_assoc,entry]
    by_cases h : i = j
    · rw [ite_eq_left h,ite_eq_left h.symm]; blind_ring
    · rw [ite_eq_right h,ite_eq_right (Ne.symm h)]; blind_ring
  have h1 := scale_ineq hp h
  rw [mul_zero, left_distrib, quad] at h1
  have le := add_le_add h1 (rounding r y rem)
  rw [zero_add,
      show p*(p*(x*x)+x*inner v y+x*inner v y)+
        (p*form b y+inner v y*inner v y+p*((m:F)*sqNorm y)-form r y)+form r y =
        p*form b y+(p*x+inner v y)*(p*x+inner v y)+p*((m:F)*sqNorm y) by blind_ring] at le
  have step1 := (OrderedAdd.add_le_left_iff (p*((m:F)*sqNorm y))).mpr
      (show p*form b y+(p*x+inner v y)*(p*x+inner v y)+p*((m:F)*sqNorm y) ≤
        0+p*((m:F)*sqNorm y) by rwa [zero_add])
  have pb := Std.IsPreorder.le_trans _ _ _ (add_le_add (Std.IsPreorder.le_refl (p*form b y))
      (square_nonneg (p*x+inner v y))) step1
  rw [add_zero] at pb
  have ey := lower y (unscale hp (by rwa [mul_zero]))
  refine ⟨?_,ey⟩
  simp only [form,inner,ey,mul_zero,sum_zero,add_zero] at h
  by_cases zero : x = 0
  · exact zero
  exact False.elim ((Std.lt_iff_le_and_not_ge.mp
    (OrderedRing.mul_pos hp (positive_square zero))).2 h)

omit [Std.LawfulOrderLT F] [DecidableEq F] in
/-- If the assembled energy excess is strictly positive on each nonzero
column, no number of columns can satisfy the trace cap at every sample. -/
theorem trace_obstruction (a : Mat F m) (z : Fin d → Fin m → F)
    (excess : Fin d → Fin n → F)
    (strict : ∀ y, form a y ≤ 0 → ∀ i, y i=0)
    (identity : ∀ j, total (excess j) = form a (z j))
    (cap : ∀ i, total (fun j => excess j i) ≤ 0) :
    ∀ j k, z j k = 0 := by
  have all := sum_mono cap
  rw [sum_zero,←sum_swap excess] at all
  have nn (j) : 0 ≤ total (excess j) := by
    rw [identity]
    rcases Std.IsLinearPreorder.le_total 0 (form a (z j)) with h | h
    · exact h
    simp only [form,strict (z j) h,mul_zero,sum_zero]
    exact Std.IsPreorder.le_refl _
  intro j
  apply strict
  rw [←identity,←sum_delta (fun k => total (excess k)) j]
  refine Std.IsPreorder.le_trans _ _ _ (sum_mono ?_) all
  intro k
  split
  · exact Std.IsPreorder.le_refl _
  · exact nn k

end UHM.Triples.Pivot
