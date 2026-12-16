import Std
set_option autoImplicit false

/-! A four-site contact complements exactly the two-mark states. Integer
weights represent rational laws. Independence below uses the four output
marginals themselves, with the common denominator cleared. -/
namespace OperationalNetwork.Inquiry.Product

abbrev Four := Bool × Bool × Bool × Bool

def weight (q : Four) := q.1.toNat + q.2.1.toNat + q.2.2.1.toNat + q.2.2.2.toNat

def flip (q : Four) : Four := (!q.1,!q.2.1,!q.2.2.1,!q.2.2.2)

def step (q : Four) : Four := if weight q = 2 then flip q else q

theorem preserves (q : Four) : weight (step q) = weight q := by
  rcases q with ⟨x,y,z,t⟩
  cases x <;> cases y <;> cases z <;> cases t <;> rfl

theorem involutive (q : Four) : step (step q) = q := by
  rcases q with ⟨x,y,z,t⟩
  cases x <;> cases y <;> cases z <;> cases t <;> rfl

structure Bias where
  mark : Nat
  blank : Nat
  mark_pos : 0 < mark
  blank_pos : 0 < blank

def Bias.value (a : Bias) (x : Bool) := if x then a.mark else a.blank

def tensor (a b c d : Bool → Nat) (q : Four) :=
  a q.1 * b q.2.1 * c q.2.2.1 * d q.2.2.2

def input (a b c d : Bias) := tensor a.value b.value c.value d.value

/-- Each output cell has exactly one preimage, obtained by the same step. -/
def output (a b c d : Bias) (q : Four) := input a b c d (step q)

theorem transported (a b c d : Bias) (q : Four) :
    output a b c d (step q) = input a b c d q := by
  rw [output,involutive]

private def sumAt (x : Option Bool) (f : Bool → Nat) : Nat :=
  match x with
  | none => f false + f true
  | some i => f i

/-- A fixed bit selects a slice. Each unobserved bit is summed out. -/
def mass (w : Four → Nat) (i j k l : Option Bool) :=
  sumAt l fun t => sumAt k fun z => sumAt j fun y => sumAt i fun x => w (x,y,z,t)

def total (w : Four → Nat) := mass w none none none none

def marginals (w : Four → Nat) :=
  tensor (fun x => mass w (some x) none none none)
    (fun y => mass w none (some y) none none)
    (fun z => mass w none none (some z) none)
    (fun t => mass w none none none (some t))

def Independent (w : Four → Nat) :=
  0 < total w ∧ ∀ q, total w ^ 3 * w q = marginals w q

theorem total_step (w : Four → Nat) : total (fun q => w (step q)) = total w := by
  simp [total,mass,sumAt,step,weight,flip]
  ac_rfl

private theorem sum_right (x : Option Bool) (f : Bool → Nat) (n : Nat) :
    sumAt x (fun b => f b * n) = sumAt x f * n := by
  cases x with
  | none => exact (Nat.add_mul _ _ _).symm
  | some => rfl

private theorem sum_left (x : Option Bool) (n : Nat) (f : Bool → Nat) :
    sumAt x (fun b => n * f b) = n * sumAt x f := by
  cases x with
  | none => exact (Nat.mul_add _ _ _).symm
  | some => rfl

private theorem mass_input (a b c d : Bias) (i j k l : Option Bool) :
    mass (input a b c d) i j k l =
      sumAt i a.value * sumAt j b.value * sumAt k c.value * sumAt l d.value := by
  simp only [mass,input,tensor,sum_right,sum_left]

theorem total_output (a b c d : Bias) :
    total (output a b c d) = (a.blank+a.mark)*(b.blank+b.mark)*(c.blank+c.mark)*(d.blank+d.mark) := by
  unfold output
  rw [total_step,total,mass_input]
  rfl

theorem input_independent (a b c d : Bias) : Independent (input a b c d) := by
  have pos (u : Bias) : 0 < sumAt none u.value := Nat.add_pos_left u.blank_pos u.mark
  constructor
  · rw [total,mass_input]
    exact Nat.mul_pos (Nat.mul_pos (Nat.mul_pos (pos a) (pos b)) (pos c)) (pos d)
  intro q
  simp only [total,marginals,tensor,mass_input,Nat.pow_succ,Nat.pow_zero,Nat.one_mul]
  unfold input tensor
  simp only [sumAt]
  ac_rfl

/-! Three visible minors. Fix the two remaining positions at zero and
compare the first bit with each of the other bits. -/

inductive Side where | second | third | fourth
  deriving DecidableEq, Repr

def empty : Four := (false,false,false,false)
def first : Four := (true,false,false,false)

def single : Side → Four
  | .second => (false,true,false,false)
  | .third => (false,false,true,false)
  | .fourth => (false,false,false,true)

def pair (p : Side) : Four := (true,(single p).2)

theorem probes (p : Side) :
    step empty = empty ∧ step first = first ∧ step (single p) = single p ∧
    step (pair p) = flip (pair p) := by
  cases p <;> exact ⟨rfl,rfl,rfl,rfl⟩

def MinorZero (w : Four → Nat) (p : Side) :=
  w empty * w (pair p) = w first * w (single p)

private theorem tensor_minor (a b c d : Bool → Nat) (p : Side) :
    MinorZero (tensor a b c d) p := by
  cases p <;> simp only [MinorZero,tensor,empty,pair,single,first] <;> ac_rfl

theorem Independent.minor {w : Four → Nat} (h : Independent w) (p : Side) :
    MinorZero w p := by
  have pos : 0 < total w ^ 3 := Nat.pow_pos h.1
  unfold MinorZero
  apply Nat.mul_left_cancel (Nat.mul_pos pos pos)
  rw [Nat.mul_mul_mul_comm,h.2,h.2,Nat.mul_mul_mul_comm,h.2,h.2]
  exact tensor_minor _ _ _ _ p

/-- Equality of the two mark-to-blank ratios after clearing denominators. -/
def Same (a b : Bias) := a.mark * b.blank = b.mark * a.blank

def Aligned (a b c d : Bias) := Same a b ∧ Same a c ∧ Same a d

theorem input_pos (a b c d : Bias) (q : Four) : 0 < input a b c d q := by
  have pos (u : Bias) (i : Bool) : 0 < u.value i := by
    cases i
    · exact u.blank_pos
    exact u.mark_pos
  exact Nat.mul_pos (Nat.mul_pos (Nat.mul_pos (pos _ _) (pos _ _)) (pos _ _)) (pos _ _)

private theorem cancel_common {x y u v m : Nat} (hm : 0 < m)
    (a : x = u * m) (b : y = v * m) : x = y ↔ u = v := by
  rw [a,b,Nat.mul_right_cancel_iff hm]

private theorem singles_iff (a b c d : Bias) :
    let w := input a b c d
    (w first = w (single .second) ∧ w first = w (single .third) ∧ w first = w (single .fourth))
      ↔ Aligned a b c d := by
  dsimp only [Aligned,Same]
  refine and_congr (cancel_common (Nat.mul_pos c.blank_pos d.blank_pos) ?_ ?_)
    (and_congr (cancel_common (Nat.mul_pos b.blank_pos d.blank_pos) ?_ ?_)
      (cancel_common (Nat.mul_pos b.blank_pos c.blank_pos) ?_ ?_))
  all_goals simp [input,tensor,first,single,Bias.value] <;> ac_rfl

/-- Products of singleton weights on the two complementary positions. -/
private def opposite (w : Four → Nat) : Side → Nat
  | .second => w (single .third) * w (single .fourth)
  | .third => w (single .second) * w (single .fourth)
  | .fourth => w (single .second) * w (single .third)

private theorem complementary (a b c d : Bias) (p : Side) :
    input a b c d empty * input a b c d (flip (pair p)) = opposite (input a b c d) p := by
  cases p <;> simp [input,tensor,empty,pair,single,flip,opposite] <;> ac_rfl

private theorem minor_iff (a b c d : Bias) (p : Side) :
    MinorZero (output a b c d) p ↔
      input a b c d first * input a b c d (single p) = opposite (input a b c d) p := by
  obtain ⟨u,v,w,z⟩ := probes p
  unfold MinorZero output
  rw [u,v,w,z,complementary,eq_comm]

/-- Adding two pair equations allows cancellation of a positive sum. -/
private theorem cancel_sum {x y z t : Nat} (pos : 0 < y)
    (a : x*y = z*t) (b : x*z = y*t) : x = t := by
  apply Nat.mul_right_cancel (Nat.add_pos_left pos z)
  rw [Nat.mul_add,Nat.mul_add,a,b]
  ac_rfl

theorem minors_iff (a b c d : Bias) :
    (∀ p, MinorZero (output a b c d) p) ↔ Aligned a b c d := by
  refine Iff.trans ?_ (singles_iff a b c d)
  constructor
  · intro h
    have s := (minor_iff _ _ _ _ .second).mp (h _)
    have t := (minor_iff _ _ _ _ .third).mp (h _)
    have u := (minor_iff _ _ _ _ .fourth).mp (h _)
    simp only [opposite] at s t u
    have v := input_pos a b c d (single .second)
    have w := input_pos a b c d (single .third)
    exact ⟨cancel_sum w (t.trans (Nat.mul_comm _ _)) (u.trans (Nat.mul_comm _ _)),
      cancel_sum v (s.trans (Nat.mul_comm _ _)) u,cancel_sum v s t⟩
  rintro ⟨s,t,u⟩ p
  rw [minor_iff]
  cases p <;> simp only [opposite,← s,← t,← u]

/-- On this family, zero minors imply preservation of every cell, even
when the four pairs of integer weights are different multiples. -/
theorem stationary {a b c d : Bias} (h : Aligned a b c d) :
    output a b c d = input a b c d := by
  have fixed (p : Side) : output a b c d (pair p) = input a b c d (pair p) := by
    have out := (minors_iff a b c d).mpr h p
    have src := (input_independent a b c d).minor p
    have one : output a b c d (single p) = input a b c d (single p) := by
      rw [output,(probes p).2.2.1]
    unfold MinorZero at out src
    rw [one] at out
    apply Nat.mul_left_cancel (input_pos a b c d empty)
    exact out.trans src.symm
  funext q
  rcases q with ⟨x,y,z,t⟩
  cases x <;> cases y <;> cases z <;> cases t <;>
    first | rfl | exact fixed .second | exact fixed .third | exact fixed .fourth
          | exact (fixed .second).symm | exact (fixed .third).symm | exact (fixed .fourth).symm

theorem independent_iff (a b c d : Bias) :
    Independent (output a b c d) ↔ Aligned a b c d := by
  constructor
  · intro h
    exact (minors_iff a b c d).mp h.minor
  intro h
  rw [stationary h]
  exact input_independent a b c d

/-- Read only the vacancy, the four singletons and three pairs.
These minors test slices with two positions held blank. -/
def detect (w : Four → Nat) : Option Side :=
  [Side.second,.third,.fourth].find? fun p =>
    decide (w empty * w (pair p) ≠ w first * w (single p))

theorem detect_none (w : Four → Nat) : detect w = none ↔ ∀ p, MinorZero w p := by
  rw [detect,List.find?_eq_none]
  simp only [decide_eq_true_eq,ne_eq,Decidable.not_not]
  exact ⟨fun h p => h p (by cases p <;> decide),fun h p _ => h p⟩

/-- A detected minor rules out independence for any input table. -/
theorem detected {w : Four → Nat} {p : Side} (hit : detect w = some p) :
    w empty * w (pair p) ≠ w first * w (single p) ∧ ¬ Independent w := by
  unfold detect at hit
  have yes := List.find?_some hit
  have bad := of_decide_eq_true yes
  exact ⟨bad,fun h => bad (h.minor p)⟩

theorem detect_iff (a b c d : Bias) :
    detect (output a b c d) = none ↔ Independent (output a b c d) := by
  rw [detect_none,minors_iff,independent_iff]

theorem witness (a b c d : Bias) (h : ¬ Aligned a b c d) :
    let w := output a b c d
    ∃ p, detect w = some p ∧ w empty * w (pair p) ≠ w first * w (single p) := by
  intro w
  cases hit : detect w with
  | none => exact False.elim (h ((minors_iff _ _ _ _).mp ((detect_none w).mp hit)))
  | some p => exact ⟨p,rfl,(detected hit).1⟩

/-- Each of the three tests can be the only one detecting dependence.
Give odds 2 to the tested pair and odds 1 to the other positions. -/
theorem irredundant (p : Side) :
    ∃ a b c d : Bias, let w := output a b c d
      detect w = some p ∧ w empty * w (pair p) = 1 ∧ w first * w (single p) = 4 ∧
      ∀ q, q ≠ p → MinorZero w q := by
  let high : Bias := ⟨2,1,by decide,by decide⟩
  let low : Bias := ⟨1,1,by decide,by decide⟩
  cases p
  case' second => refine ⟨high,high,low,low,rfl,rfl,rfl,?_⟩
  case' third => refine ⟨high,low,high,low,rfl,rfl,rfl,?_⟩
  case' fourth => refine ⟨high,low,low,high,rfl,rfl,rfl,?_⟩
  all_goals
    intro q h
    cases q <;> first | rfl | exact False.elim (h rfl)

/-- Completeness requires the contact family. Doubling only the all-mark
cell of the uniform law changes all marginals but escapes these slices. -/
theorem outside :
    ∃ w : Four → Nat, (∀ q, 0 < w q) ∧ detect w = none ∧ ¬ Independent w := by
  let w : Four → Nat := fun q => if q = (true,true,true,true) then 2 else 1
  refine ⟨w,fun q => ?_,rfl,fun h => ?_⟩
  · unfold w
    split <;> decide
  exact (by decide : 17 ^ 3 * 1 ≠ 8 * 8 * 8 * 8) (h.2 empty)

#print axioms preserves
#print axioms involutive
#print axioms transported
#print axioms total_step
#print axioms sum_right
#print axioms sum_left
#print axioms mass_input
#print axioms total_output
#print axioms input_independent
#print axioms probes
#print axioms tensor_minor
#print axioms Independent.minor
#print axioms input_pos
#print axioms cancel_common
#print axioms singles_iff
#print axioms complementary
#print axioms minor_iff
#print axioms cancel_sum
#print axioms minors_iff
#print axioms stationary
#print axioms independent_iff
#print axioms detect_none
#print axioms detected
#print axioms detect_iff
#print axioms witness
#print axioms irredundant
#print axioms outside
end OperationalNetwork.Inquiry.Product
