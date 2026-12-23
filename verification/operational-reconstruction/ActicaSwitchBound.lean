import ActicaSwitchOrder
set_option autoImplicit false

namespace UHM.Switch
open OperationalNetwork.WordResponse
variable {A : Type} {q : List A → Int} {s t : A → List A}

def observe (q : List A → Int) (s : A → List A) (x : List A) :=
  effect q (wire s x) x

def Disk (q : List A → Int) (s t : A → List A) :=
  ∀ x, observe q s x * observe q s x + observe q t x * observe q t x ≤ sq q x * sq q x

variable (h : Experiment q)
include h

/-- Project using physical integer repetitions, including erasing words.
No real completion, Hilbert space, or probability postulate. -/
theorem projection (x a b : List A) (orth : effect q a b = 0) (same : sq q a = sq q b) :
    effect q a x * effect q a x + effect q b x * effect q b x ≤ sq q a * sq q x := by
  obtain ⟨u,hu⟩ := h.signed a (effect q a x)
  obtain ⟨v,hv⟩ := h.signed b (effect q b x)
  let z := u ++ v
  let c := effect q a x * effect q a x + effect q b x * effect q b x
  have hit : effect q z x = c := by rw [show z = u ++ v from rfl,h.left,hu,hv]
  have uv : effect q u v = 0 := by rw [hu,h.symm a v,hv,h.symm b a,orth,Int.mul_zero,Int.mul_zero]
  have cost : sq q z = sq q a * c := by
    dsimp only [z,c]
    rw [h.plus,h.normMul hu,h.normMul hv,uv,← same,Int.mul_zero,Int.add_zero,
      Int.mul_add,Int.mul_assoc,Int.mul_assoc]
  have k := h.cauchy z x
  rw [hit,cost,Int.mul_comm (sq q a),Int.mul_assoc] at k
  change c ≤ _
  by_cases p : 0 < c
  · exact Int.le_of_mul_le_mul_left k p
  exact Int.le_trans (Int.le_of_not_gt p) (Int.mul_nonneg (h.positive _) (h.positive _))

variable (l : SwitchTest q s) (r : SwitchTest q t)
include l r

theorem disk (m : Independent q s t) : Disk q s t := by
  intro x
  have f := projection h x _ _ (perpendicular h m x) ((size h l x).trans (size h r x).symm)
  rw [size h l] at f
  exact f

/-- The real and quadrature readings obey complex Cauchy on the same apparatus. -/
theorem quadrature (m : Independent q s t) (x y : List A) :
    effect q x y * effect q x y +
    effect q (wire s (wire t x)) y * effect q (wire s (wire t x)) y ≤ sq q x * sq q y := by
  have k := converse h l r m x x
  rw [h.symm _ x] at k
  exact projection h y _ _ (by omega) (by rw [size h l,size h r])

omit r in
theorem diagonal (x y : List A) :
    observe q s (x ++ y) = observe q s x + observe q s y + 2 * effect q (wire s x) y := by
  unfold observe
  rw [join,h.left,h.right,h.right,adj h l y x,h.symm y (wire s x)]
  omega

omit h l r in
theorem saturated (d : Disk q s t) (x : List A)
    (sat : observe q s x = sq q x ∨ observe q s x = -sq q x) : observe q t x = 0 := by
  have a := d x
  have e : observe q s x * observe q s x = sq q x * sq q x := by
    rcases sat with b|b
    · rw [b]
    rw [b,Int.neg_mul,Int.mul_neg,Int.neg_neg]
  have pos := Int.sq_nonneg (observe q t x)
  simp only [Int.pow_succ,Int.pow_zero,Int.one_mul] at pos
  exact or_self_iff.mp (Int.mul_eq_zero.mp (show observe q t x * observe q t x = 0 by omega))

omit r in
theorem negative {x y : List A} (u : Undo q x y) :
    observe q s y = observe q s x := by
  unfold observe
  rw [u.last h.toPairLaw,adj h l,u.first h.toPairLaw,Int.neg_neg,h.symm]

theorem diskIff : Disk q s t ↔ Independent q s t := by
  refine ⟨fun d x _ => ?_, disk h l r⟩
  obtain ⟨y,hy⟩ := h.inverse (wire s x)
  have u : Undo q (wire s x) y := hy
  have pos : observe q t (x ++ wire s x) = 0 := by
    apply saturated d
    left
    rw [diagonal h l,h.plus]
    unfold observe
    rw [twice h l, size h l,h.symm x (wire s x)]
    unfold sq
    rw [iso h l]
    omega
  have neg : observe q t (x ++ y) = 0 := by
    apply saturated d
    right
    rw [diagonal h l,negative h l u,h.plus,h.normMul
      (x := wire s x) (u := y) (n := -1) (by intro z; rw [u.first h.toPairLaw,Int.neg_one_mul]),
      u.last h.toPairLaw,u.last h.toPairLaw,size h l,Int.mul_neg_one,Int.mul_neg_one]
    unfold observe
    rw [twice h l,h.symm x (wire s x)]
    unfold sq
    rw [iso h l]
    omega
  rw [diagonal h r] at pos
  rw [diagonal h r,negative h r u,u.last h.toPairLaw] at neg
  rw [h.plus,h.symm (wire s x)]
  omega

end UHM.Switch
