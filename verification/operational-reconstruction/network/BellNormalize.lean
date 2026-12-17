import BellPerfect
set_option autoImplicit false

/-! Each setting is normalized by its own measured total. Clear all
fractions with a common positive denominator, never by deleting events.
No independence or equality of the four settings' totals is needed. -/
namespace OperationalNetwork.Bell.Port
open WordResponse
variable {A : Type} {q : List A → Int}

private theorem diag (a b m W : Int) (p : m*(a+b) = W) :
    4*a*m*m*b + m*(a-b)*(m*(a-b)) = W*W := by
  rw [← p]
  simp only [Int.mul_add,Int.mul_sub,
    Int.mul_comm,Int.mul_left_comm]
  simp only [← Int.mul_assoc]
  omega

private theorem off (a b c m n W : Int) (p : m*(a+b) = W) (t : n*(a+c) = W) :
    2*a*m*n*(b+c) + m*(a-b)*(n*(a-c)) = W*W := by
  have z : m*(a+b)*(n*(a+c)) = W*W := by rw [p,t]
  rw [← z]
  simp only [Int.mul_add,Int.add_mul,Int.mul_sub,
    Int.mul_comm,Int.mul_left_comm]
  simp only [← Int.mul_assoc]
  omega

private theorem margin (B k u v : Int) (p : 0 ≤ B+2*k) (t : 0 ≤ B-2*k) :
    0 ≤ B*(u*u+v*v) + 4*k*(u*v) := by
  have h := Int.mul_nonneg p (Int.sq_nonneg (u+v))
  have g := Int.mul_nonneg t (Int.sq_nonneg (u-v))
  simp only [Int.pow_succ,Int.pow_zero,Int.one_mul,Int.mul_add,Int.add_mul,
    Int.mul_sub,Int.sub_mul,Int.mul_assoc,Int.mul_comm,Int.mul_left_comm] at h g ⊢
  simp only [← Int.mul_assoc] at h g ⊢
  omega

private theorem estimate (a b c k m n W r : Int) (p : m*(a+b) = W) (t : n*(a+c) = W)
    (plus : 0 ≤ (b+c)+2*k) (minus : 0 ≤ (b+c)-2*k)
    (bound : r*r ≤ a*(m*m*b+n*n*c+2*m*n*k)) :
    (b+c)*(2*r*(2*r)) ≤ (2*(b+c)+4*k)*(W*W) := by
  have g := margin (b+c) k (m*(a-b)) (n*(a-c)) plus minus
  have e := congrArg (fun v => (b+c)*v) (diag a b m W p)
  have f := congrArg (fun v => (b+c)*v) (diag a c n W t)
  have j := congrArg (fun v => 4*k*v) (off a b c m n W p t)
  have u := Int.mul_le_mul_of_nonneg_left bound (show 0 ≤ 4*(b+c) by omega)
  generalize b+c = B at g e f j u ⊢
  generalize m*(a-b) = x at g e j
  generalize n*(a-c) = y at g f j
  simp only [Int.mul_add,Int.add_mul,Int.mul_assoc,Int.mul_comm,
    Int.mul_left_comm] at g e f j u ⊢
  simp only [← Int.mul_assoc] at g e f j u ⊢
  omega

private theorem scaled (h : Experiment q) (x y z : List A) (m n W : Int)
    (p : m*(sq q x + sq q y) = W) (t : n*(sq q x + sq q z) = W) :
    let r := 2*(m*effect q x y + n*effect q x z)
    let B := sq q y + sq q z
    B*(r*r) ≤ (2*B+4*effect q y z)*(W*W) := by
  have hi : 0 ≤ sq q (y ++ z) := h.positive (y ++ z)
  rw [h.plus] at hi
  have lo := h.nonnegative y z
  obtain ⟨u,e⟩ := h.signed y m
  obtain ⟨v,f⟩ := h.signed z n
  have k := h.cauchy x (u ++ v)
  rw [h.right,h.plus,h.normMul e,h.normMul f,h.symm x u,h.symm x v,
    e,e,f,h.symm y v,f,h.symm z y,h.symm y x,h.symm z x] at k
  rw [show 2*(m*(n*effect q y z)) = 2*m*n*effect q y z by simp only [Int.mul_assoc]] at k
  apply estimate _ _ _ _ m n W _ p t hi lo
  simpa only [Int.mul_assoc,Int.mul_comm,Int.mul_left_comm] using k

private theorem join (B k W x y : Int) (pos : 0 < B)
    (l : B*(x*x) ≤ (2*B+4*k)*(W*W))
    (r : B*(y*y) ≤ (2*B-4*k)*(W*W)) :
    (x+y)*(x+y) ≤ 8*(W*W) := by
  apply Int.le_of_mul_le_mul_left _ pos
  have t := Int.mul_nonneg (Int.le_of_lt pos) (Int.sq_nonneg (x-y))
  simp only [Int.pow_succ,Int.pow_zero,Int.mul_add,Int.mul_sub,
    Int.sub_mul,Int.mul_assoc,Int.mul_left_comm,Int.mul_comm] at l r t ⊢
  simp only [← Int.mul_assoc] at l r t ⊢
  omega

def numerator (C : Box) (w : Bool → Bool → Int) :=
  (w false false * (C false false).cross + w false true * (C false true).cross) +
  (w true false * (C true false).cross - w true true * (C true true).cross)

/-- If W is any common denominator and wᵢⱼ = W / sizeᵢⱼ then
numerator / W is exactly the separately normalized CHSH value. -/
theorem normalized (h : Routing q) (a b : Bool → Port q)
    (w : Bool → Bool → Int) (W : Int)
    (clear : ∀ i j, w i j * (records h a b i j).size = W) :
    numerator (records h a b) w * numerator (records h a b) w ≤ 8*(W*W) := by
  have p (i j) : 2*w i j*(sq q (a i).up + sq q (b j).up) = W := by
    rw [Int.mul_comm 2,Int.mul_assoc,← clear i j,records,(totals h _ _).1]
    rfl
  have e (i j) : w i j * (records h a b i j).cross =
      2*(2*w i j*effect q (a i).up (b j).up) := by
    rw [records,(totals h _ _).2.2.1]
    unfold mix
    rw [← Int.mul_assoc,Int.mul_comm _ 4,← Int.mul_assoc,← Int.mul_assoc]
    rfl
  simp only [numerator,e,← Int.mul_add,← Int.mul_sub]
  let d := h.experiment
  have back : sq q (b true).down = sq q (b true).up := by
    unfold sq
    rw [(b true).undo.first d.toPairLaw,(b true).undo.last d.toPairLaw,Int.neg_neg]
  have pos (j) : 0 ≤ sq q (b j).up := h.sign _
  by_cases zero : sq q (b false).up + sq q (b true).up = 0
  · have flat (i j) : effect q (a i).up (b j).up = 0 := by
      have nil : sq q (b j).up = 0 := by
        have := pos true
        have := pos false
        cases j <;> omega
      have le := d.cauchy (a i).up (b j).up
      rw [nil,Int.mul_zero] at le
      have ge := Int.sq_nonneg (effect q (a i).up (b j).up)
      simp only [Int.pow_succ,Int.pow_zero,Int.one_mul] at ge
      have u := Int.mul_eq_zero.mp (Int.le_antisymm le ge)
      exact u.elim id id
    simp only [flat,Int.mul_zero,Int.add_zero,Int.sub_zero]
    have := Int.sq_nonneg W
    simp only [Int.pow_succ,Int.pow_zero,Int.one_mul] at this
    omega
  have l := scaled d _ _ _ _ _ _ (p false false) (p false true)
  have v := p true true
  rw [← back] at v
  have r := scaled d _ _ _ _ _ _ (p true false) v
  dsimp only at l r
  rw [back,(b true).undo.last d.toPairLaw,(b true).undo.last d.toPairLaw,
    Int.mul_neg,Int.mul_neg,← Int.sub_eq_add_neg,← Int.sub_eq_add_neg] at r
  simpa only [← Int.mul_add] using join _ _ _ _ _ (by have := pos false; have := pos true; omega) l r

def denominator (C : Box) :=
  ((C false false).size * (C false true).size) * ((C true false).size * (C true true).size)

def weights (C : Box) (i j : Bool) :=
  (C i (!j)).size * ((C (!i) false).size * (C (!i) true).size)

theorem allTotals (h : Routing q) (a b : Bool → Port q)
    (live : ∀ i j, 0 < (records h a b i j).size) :
    let c := records h a b
    let W := denominator c
    let T := numerator c (weights c)
    0 < W ∧ (∀ i j, weights c i j * (c i j).size = W) ∧ T*T ≤ 8*(W*W) := by
  intro c W T
  have scale (i j) : weights c i j * (c i j).size = W := by
    cases i <;> cases j <;>
      simp only [weights,W,denominator,Bool.not_true,Bool.not_false,Int.mul_assoc,
        Int.mul_comm,Int.mul_left_comm]
  exact ⟨Int.mul_pos (Int.mul_pos (live _ _) (live _ _)) (Int.mul_pos (live _ _) (live _ _)),
    scale,normalized h a b _ _ scale⟩

#print axioms normalized
#print axioms allTotals
end OperationalNetwork.Bell.Port
