import ActicaBornChannel
set_option autoImplicit false

/-! The meter is not assumed to be phase invariant. Two axial sweeps
determine the whole grid up to three readings. A separate resource
test on the two possible addresses then resolves the remaining freedom. -/
namespace UHM.PhaseMeter
open BornChannel OperationalNetwork.SevenReadout

def transverse : G := ⟨0,1⟩
def axis (i : Bool) : G := if i then transverse else unit
def pair (j : Bool) : G := if j then ⟨1,-1⟩ else ⟨1,1⟩

def form (a b c : Int) (z : G) := a*(z.re*z.re) + b*(z.im*z.im) + c*(z.re*z.im)

variable (w : G → Int)

/-- The two independent responses and the mixed excess are all observable. -/
def excess := w (pair false) - w unit - w transverse

def Lines := ∀ (z : G) (i : Bool),
  w (plus z (axis i)) + w (minus z (axis i)) =
    w z + w z + (w (axis i) + w (axis i))

theorem forms (a b c : Int) : Lines (form a b c) := by
  intro z i
  cases i <;>
    simp only [form,plus,minus,axis,unit,transverse,Bool.false_eq_true,↓reduceIte,
      Int.add_mul,Int.sub_mul,Int.mul_add,Int.mul_sub,Int.mul_one,Int.one_mul,
      Int.mul_zero,Int.zero_mul] <;> omega

private theorem determine (q : G → Int) (sw : Lines w) (sq : Lines q)
    (origin : w ⟨0,0⟩ = q ⟨0,0⟩) (e : w unit = q unit)
    (f : w transverse = q transverse) (d : w (pair false) = q (pair false))
    (z : G) : w z = q z := by
  have vertical (x : Int) (p : w ⟨x,0⟩ = q ⟨x,0⟩) (r : w ⟨x,1⟩ = q ⟨x,1⟩) (y : Int) :
      w ⟨x,y⟩ = q ⟨x,y⟩ := by
    refine propagate (fun k => w ⟨x,k⟩ = q ⟨x,k⟩) ⟨p,r⟩ ?_ y
    intro k mid
    have v := sw ⟨x,k⟩ true
    have u := sq ⟨x,k⟩ true
    change w ⟨0,1⟩ = q ⟨0,1⟩ at f
    simp only [plus,minus,axis,transverse,↓reduceIte,Int.add_zero,Int.sub_zero] at v u
    constructor <;> intro g <;> omega
  refine propagate (fun k => w ⟨k,z.im⟩ = q ⟨k,z.im⟩)
    ⟨vertical 0 origin f _,vertical 1 e d _⟩ ?_ z.re
  intro k mid
  have v := sw ⟨k,z.im⟩ false
  have u := sq ⟨k,z.im⟩ false
  change w ⟨1,0⟩ = q ⟨1,0⟩ at e
  simp only [plus,minus,axis,unit,Bool.false_eq_true,↓reduceIte,Int.add_zero,Int.sub_zero] at v u
  constructor <;> intro g <;> omega

theorem classify (dark : w ⟨0,0⟩ = 0) (s : Lines w) (z : G) :
    w z = form (w unit) (w transverse) (excess w) z := by
  apply determine w _ s (forms _ _ _)
  · simp [form,dark]
  · simp [form,unit]
  · simp [form,transverse]
  · simp only [form,excess,pair,Bool.false_eq_true,↓reduceIte,Int.mul_one]
    omega

/-- At most a fixed initial stock may subsidize any number of
identical uses. Allow dissipation and do not demand a return. -/
def Passive (input output : Int) :=
  ∃ cap : Nat, ∀ k : Nat, (k : Int)*output ≤ cap + k*input

theorem budget (a b : Int) : Passive a b ↔ b ≤ a := by
  constructor
  · rintro ⟨cap,run⟩
    have h := run (cap+1)
    apply Int.le_of_not_gt
    intro eq
    have f := Int.mul_le_mul_of_nonneg_left (show a+1 ≤ b by omega)
      (show (0:Int) ≤ ((cap+1 : Nat) : Int) by omega)
    rw [Int.mul_add,Int.mul_one] at f
    omega
  · intro le
    refine ⟨0,fun n => ?_⟩
    rw [Int.natCast_zero,Int.zero_add]
    exact Int.mul_le_mul_of_nonneg_left le (by omega)

/-- Input address and the addressed contact can be chosen independently. -/
def Checks := ∀ i j, w (pair j) ≤ w (axis i) + w (axis i)

theorem rigidity (s : Lines w) (h : Checks w) :
    w transverse = w unit ∧ excess w = 0 := by
  have v := s unit true
  change w (pair false) + w (pair true) = w unit + w unit + (w transverse + w transverse) at v
  have a := h false false
  have b := h false true
  have c := h true false
  have d := h true true
  change w (pair false) ≤ w unit + w unit at a
  change w (pair true) ≤ w unit + w unit at b
  change w (pair false) ≤ w transverse + w transverse at c
  change w (pair true) ≤ w transverse + w transverse at d
  unfold excess
  constructor <;> omega

theorem criterion (dark : w ⟨0,0⟩ = 0) (s : Lines w) :
    Checks w ↔ ∀ z, w (turn z) = w z := by
  constructor
  · intro h z
    have f := classify w dark s
    obtain ⟨a,b⟩ := rigidity w s h
    rw [f (turn z),f z,a,b]
    simp [form,turn,Int.neg_mul_neg,Int.add_comm]
  · intro rot i j
    have e : w transverse = w unit := rot unit
    have d : w (pair false) = w (pair true) := rot (pair true)
    have v := s unit true
    change w (pair false) + w (pair true) = w unit + w unit + (w transverse + w transverse) at v
    cases i <;> cases j <;> simp only [axis,Bool.false_eq_true,↓reduceIte] <;> omega

/-- Joint sensitivity to the two independent defects. The same
allowance applies to each routing at the two unit inputs. -/
def size (x : Int) : Int := if x < 0 then -x else x
def deficit := size (w unit - w transverse) + size (excess w)

theorem tolerance (s : Lines w) (d : Int) :
    (∀ i j, w (pair j) ≤ w (axis i) + w (axis i) + d) ↔ deficit w ≤ d := by
  have v := s unit true
  change w (pair false) + w (pair true) = w unit + w unit + (w transverse + w transverse) at v
  unfold deficit size excess
  constructor
  · intro h
    have a := h false false
    have b := h false true
    have c := h true false
    have e := h true true
    simp only [axis,Bool.false_eq_true,↓reduceIte] at a b c e
    split <;> split <;> omega
  · intro h i j
    cases i <;> cases j <;> simp only [axis,Bool.false_eq_true,↓reduceIte] <;>
      split at h <;> split at h <;> omega

private theorem weight (x y : Int) : size (x*x-y*y) ≤ x*x+y*y ∧
    size (x*y+x*y) ≤ x*x+y*y := by
  have p (t : Int) : 0 ≤ t*t := by
    have h := Int.sq_nonneg t
    rw [Int.pow_succ,Int.pow_one] at h
    exact h
  have a := p (x+y)
  have b := p (x-y)
  simp only [Int.add_mul,Int.mul_add,Int.mul_sub,Int.sub_mul,Int.mul_comm y x] at a b
  have := p x
  have := p y
  unfold size
  constructor <;> split <;> omega

private theorem scale (a b t : Int) (h : size b ≤ t) :
    -(size a*t) ≤ a*b ∧ a*b ≤ size a*t := by
  have r : b ≤ t := by unfold size at h; split at h <;> omega
  have l : -b ≤ t := by unfold size at h; split at h <;> omega
  unfold size
  split
  · have m := Int.mul_le_mul_of_nonneg_left l (show 0 ≤ -a by omega)
    have n := Int.mul_le_mul_of_nonneg_left r (show 0 ≤ -a by omega)
    rw [Int.neg_mul_neg] at m
    rw [Int.neg_mul a b] at n
    constructor <;> omega
  · have m := Int.mul_le_mul_of_nonneg_left l (show 0 ≤ a by omega)
    have n := Int.mul_le_mul_of_nonneg_left r (show 0 ≤ a by omega)
    rw [Int.mul_neg] at m
    constructor <;> omega

/-- Exact axial balances, potentially imperfect address tests.
There is no bound on the size of a signal or the number of repeats. -/
theorem phaseError (dark : w ⟨0,0⟩ = 0) (s : Lines w) (z : G) :
    size (w z - w (turn z)) ≤ deficit w * sq z := by
  let x := z.re
  let y := z.im
  have eq : w z - w (turn z) = (w unit - w transverse)*(x*x-y*y) +
      excess w*(x*y+x*y) := by
    rw [classify w dark s z,classify w dark s (turn z)]
    simp only [form,turn,x,y,Int.neg_mul,Int.mul_neg,Int.mul_comm z.im z.re,
      Int.sub_mul,Int.mul_sub,Int.mul_add]
    omega
  have a := scale (w unit - w transverse) _ _ (weight x y).1
  have b := scale (excess w) _ _ (weight x y).2
  rw [eq,deficit,Int.add_mul]
  change size _ ≤ _ * (x*x+y*y) + _ * (x*x+y*y)
  rw [size]
  split <;> omega

/-- Matched calibration in integer response units. Strict positivity
at the two diagonals is necessary; a merely nonnegative response
would also admit the rank-one boundary cases. -/
def Matched := Lines w ∧ w ⟨0,0⟩ = 0 ∧ w unit = 1 ∧ w transverse = 1 ∧
    0 < w (pair false) ∧ 0 < w (pair true)

theorem alternatives : Matched w ↔
    ∃ k : Int, -1 ≤ k ∧ k ≤ 1 ∧ w = form 1 1 k := by
  constructor
  · rintro ⟨s,d,a,b,u,v⟩
    have e := s unit true
    change w (pair false) + w (pair true) = w unit + w unit + (w transverse + w transverse) at e
    refine ⟨excess w,?_,?_,funext fun z => ?_⟩
    · unfold excess; omega
    · unfold excess; omega
    · rw [classify w d s z,a,b]
  · rintro ⟨k,h,g,rfl⟩
    refine ⟨forms 1 1 k,?_,?_,?_,?_,?_⟩ <;>
      simp only [form,unit,transverse,pair,Bool.false_eq_true,↓reduceIte,
        Int.mul_zero,Int.mul_one,Int.mul_neg] <;> omega

theorem hidden (h : Matched w) (z v : G) :
    sq z ≤ 2*w z ∧ w ⟨z.re,0⟩ = sq ⟨z.re,0⟩ ∧ w ⟨0,z.im⟩ = sq ⟨0,z.im⟩ ∧
    w z + w (turn z) = 2*sq z ∧
    Buffered (2*(w z + w v)) (w (plus z v) + w (minus z v)) := by
  obtain ⟨k,lo,hi,rfl⟩ := (alternatives w).mp h
  refine ⟨?_,?_,?_,?_,(noLeak _ _).mpr ?_⟩
  · have a := (weight z.re z.im).2
    unfold size at a
    have b : k = -1 ∨ k = 0 ∨ k = 1 := by omega
    rcases b with rfl|rfl|rfl <;>
      simp only [sq,form,Int.one_mul,Int.neg_mul,Int.zero_mul] <;> split at a <;> omega
  · simp only [sq,form,Int.one_mul,Int.mul_zero,Int.add_zero]
  · simp only [sq,form,Int.one_mul,Int.zero_mul,Int.mul_zero,Int.add_zero]
  · simp only [sq,form,turn,Int.neg_mul,Int.mul_neg,
      Int.mul_comm z.im z.re,Int.one_mul]
    omega
  · simp only [form,plus,minus,Int.sub_mul,Int.mul_sub,Int.add_mul,Int.mul_add,Int.one_mul]
    omega

/-- A single held-out pair distinguishes all three responses. -/
theorem withheld (h : Matched w) :
    let a := w ⟨2,1⟩
    let b := w ⟨-1,2⟩
    a + b = 10 ∧ (a = b ↔ Checks w) ∧ (a = 3 ∨ a = 5 ∨ a = 7) := by
  obtain ⟨k,lo,hi,rfl⟩ := (alternatives w).mp h
  have b : k = -1 ∨ k = 0 ∨ k = 1 := by omega
  unfold Checks
  rcases b with rfl|rfl|rfl <;> decide

/-- Four nonnegative anisotropic controls, one for each missing route. -/
def omitRoute (i j : Bool) := form (if i then 2 else 1) (if i then 1 else 2)
  (if j then -1 else 1)

theorem sharp (i j : Bool) :
    Lines (omitRoute i j) ∧
    (∀ z, sq z ≤ 2 * omitRoute i j z) ∧
    (∀ u v, omitRoute i j (pair v) ≤ omitRoute i j (axis u) + omitRoute i j (axis u)
      ↔ (u,v) ≠ (i,j)) ∧
    omitRoute i j (turn unit) ≠ omitRoute i j unit := by
  refine ⟨forms _ _ _,?_,?_,?_⟩
  · intro z
    have e := (weight z.re z.im).2
    unfold size at e
    have p := Int.sq_nonneg z.re
    have q := Int.sq_nonneg z.im
    rw [Int.pow_succ,Int.pow_one] at p q
    cases i <;> cases j <;>
      simp only [sq,omitRoute,form,Bool.false_eq_true,↓reduceIte,Int.one_mul,Int.neg_mul] <;>
      split at e <;> omega
  · revert i j; decide
  · revert i j; decide

end UHM.PhaseMeter
