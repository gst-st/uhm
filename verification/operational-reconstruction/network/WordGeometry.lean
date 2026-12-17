import JointResponse
set_option autoImplicit false

/-! A squared metric on future-distinguishability classes. All checks
use integer readings. The triangle below is written without square roots.
The criterion for observers tests words of length at most two only after
both response laws have been established independently. -/
namespace OperationalNetwork.WordResponse
variable {A : Type} {q r : List A → Int}

/-- Eliminate the component along x by an actual sequence of actions.
There is no division and no inverse matrix. -/
theorem Experiment.cauchy (h : Experiment q) (x y : List A) :
    effect q x y * effect q x y ≤ sq q x * sq q y := by
  have nonneg : 0 ≤ sq q x := h.positive x
  by_cases zero : 0 = sq q x
  · have same := (h.flat x).mp zero.symm
    have base := same []
    rw [List.append_nil,h.zero] at base
    rw [← zero,Int.zero_mul, effect,same,base]
    rw [Int.sub_zero,Int.sub_self,Int.mul_zero]
    exact Int.le_refl 0
  have pos : 0 < sq q x := by omega
  obtain ⟨u,s⟩ := h.signed y (sq q x)
  obtain ⟨v,t⟩ := h.signed x (-effect q x y)
  let z := u ++ v
  have row (w : List A) :
      effect q z w = sq q x * effect q y w - effect q x y * effect q x w := by
    rw [show z = u ++ v from rfl,h.left,s,t,Int.neg_mul,Int.sub_eq_add_neg]
  have orth : effect q x z = 0 := by
    rw [h.symm,row,h.symm y x,sq,Int.mul_comm,Int.sub_self]
  have vpos := h.positive z
  rw [row,orth,Int.mul_zero,Int.sub_zero,h.symm y z,row y,h.symm x y] at vpos
  apply Int.sub_nonneg.mp
  apply Int.le_of_mul_le_mul_left _ pos
  rw [Int.mul_zero]
  rw [h.symm x y]
  exact vpos

def separation (q : List A → Int) (x y : List A) :=
  sq q x + sq q y - 2 * effect q x y

theorem Experiment.distance (h : Experiment q) (x : List A) {y u : List A} (p : Undo q y u) :
    separation q x y = sq q (x ++ u) := by
  have k : sq q u = sq q y := by
    unfold sq
    rw [p.first h.toPairLaw,p.last h.toPairLaw,Int.neg_neg]
  rw [separation,h.plus,k,p.last h.toPairLaw]
  omega

theorem Experiment.zeroIff (h : Experiment q) (x y : List A) :
    separation q x y = 0 ↔ ∀ z, q (x ++ z) = q (y ++ z) := by
  obtain ⟨u,p⟩ := h.inverse y
  rw [h.distance (y := y) (u := u) x p, h.separate (y := y) (u := u) x p]
  rfl

theorem Experiment.congruent (h : Experiment q) {x u y v : List A}
    (i : ∀ z, q (x ++ z) = q (u ++ z)) (j : ∀ z, q (y ++ z) = q (v ++ z)) :
    separation q x y = separation q u v := by
  have left := (h.sameRows _ _).mpr i
  have right := (h.sameRows _ _).mpr j
  unfold separation sq
  rw [left,left,right,h.symm u x,left,h.symm v y,right,h.symm u y,right,h.symm v u]

theorem Experiment.nonnegative (h : Experiment q) (x y : List A) : 0 ≤ separation q x y := by
  obtain ⟨u,p⟩ := h.inverse y
  rw [h.distance (y := y) (u := u) x p]
  exact h.positive _

theorem Experiment.symmetric (h : Experiment q) (x y : List A) :
    separation q x y = separation q y x := by
  rw [separation,separation,h.symm x y,Int.add_comm]

/-- For nonnegative squares a,b,c, this is exactly √c ≤ √a + √b. -/
def Triangle (a b c : Int) :=
  c ≤ a + b ∨ (c-a-b) * (c-a-b) ≤ 4*a*b

theorem Experiment.triangle (h : Experiment q) (x y z : List A) :
    Triangle (separation q x y) (separation q y z) (separation q x z) := by
  obtain ⟨u,hu⟩ := h.inverse y
  obtain ⟨v,hv⟩ := h.inverse z
  have a : Undo q y u := hu
  have b : Undo q z v := hv
  have gain : separation q x z - separation q x y - separation q y z =
      2 * effect q (x ++ u) (y ++ v) := by
    rw [h.left,a.first h.toPairLaw,h.right,h.right,b.last h.toPairLaw,b.last h.toPairLaw]
    unfold separation sq
    omega
  right
  rw [gain,h.distance x a,h.distance y b]
  have four := Int.mul_le_mul_of_nonneg_left (h.cauchy (x ++ u) (y ++ v)) (by decide : (0:Int) ≤ 4)
  rw [Int.mul_assoc 4]
  apply Int.le_trans _ four
  apply Int.le_of_eq
  rw [show (4:Int) = 2*2 by rfl]
  ac_rfl

variable {B I : Type} {s : List B → Int}

/-- The same public test may require different private programs.
p and t convert the squared readings, rather than the distances. -/
def Small (q : List A → Int) (s : List B → Int) (p t : Int)
    (f : I → List A) (g : I → List B) :=
  (∀ i, p * sq q (f i) = t * sq s (g i)) ∧
  ∀ i j, p * sq q (f i ++ f j) = t * sq s (g i ++ g j)

def Common (q : List A → Int) (s : List B → Int) (p t : Int)
    (f : I → List A) (g : I → List B) :=
  ∀ x y : List I, p * separation q (x.flatMap f) (y.flatMap f) =
    t * separation s (x.flatMap g) (y.flatMap g)

variable {p t : Int} {f : I → List A} {g : I → List B}

theorem Small.allPairs (c : Small q s p t f g) (h : Experiment q) (k : Experiment s)
    (x y : List I) :
    p * effect q (x.flatMap f) (y.flatMap f) = t * effect s (x.flatMap g) (y.flatMap g) := by
  have one (i j : I) : p * effect q (f i) (f j) = t * effect s (g i) (g j) := by
    have e := c.2 i j
    rw [h.plus,k.plus,Int.mul_add,Int.mul_add t,Int.mul_add,Int.mul_add t,
        c.1 i,c.1 j,Int.mul_left_comm p 2,Int.mul_left_comm t 2] at e
    omega
  have row (i : I) : p * effect q (f i) (y.flatMap f) = t * effect s (g i) (y.flatMap g) := by
    induction y with
    | nil => simp [effect,h.zero,k.zero]
    | cons j y ih =>
      rw [List.flatMap_cons,List.flatMap_cons,h.right,k.right,Int.mul_add,Int.mul_add t,one,ih]
  induction x with
  | nil => simp [effect,h.zero,k.zero]
  | cons i x ih =>
    rw [List.flatMap_cons,List.flatMap_cons,h.left,k.left,Int.mul_add,Int.mul_add t,row,ih]

theorem sharedIff (h : Experiment q) (k : Experiment s) :
    Small q s p t f g ↔ Common q s p t f g := by
  constructor
  · intro c x y
    unfold separation sq
    rw [Int.mul_sub,Int.mul_sub t,Int.mul_add,Int.mul_add t,Int.mul_left_comm p 2,
        Int.mul_left_comm t 2,c.allPairs h k x x,c.allPairs h k y y,c.allPairs h k x y]
  intro c
  have singleton (x : List I) : p * sq q (x.flatMap f) = t * sq s (x.flatMap g) := by
    simpa [separation,sq,effect,h.zero,k.zero] using c x []
  exact ⟨fun i => by simpa using singleton [i],fun i j => by simpa using singleton [i,j]⟩

/-- Distinguishability transfers even if a witness continuation uses
commands private to one observer. No shared code for that witness is needed. -/
theorem Small.futures (c : Small q s p t f g) (h : Experiment q) (k : Experiment s)
    (left : 0 < p) (right : 0 < t) (x y : List I) :
    (∀ z, q (x.flatMap f ++ z) = q (y.flatMap f ++ z)) ↔
    (∀ z, s (x.flatMap g ++ z) = s (y.flatMap g ++ z)) := by
  rw [← h.zeroIff,← k.zeroIff]
  have eq := (sharedIff h k).mp c x y
  constructor
  · intro zero
    apply Int.eq_of_mul_eq_mul_left (Int.ne_of_gt right)
    rw [← eq,zero,Int.mul_zero,Int.mul_zero]
  intro zero
  apply Int.eq_of_mul_eq_mul_left (Int.ne_of_gt left)
  rw [eq,zero,Int.mul_zero,Int.mul_zero]

#print axioms sharedIff
#print axioms Small.futures
#print axioms Experiment.triangle
#print axioms Experiment.zeroIff
end OperationalNetwork.WordResponse
