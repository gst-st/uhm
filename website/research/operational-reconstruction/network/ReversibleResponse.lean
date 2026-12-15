import ResponseOrder
set_option autoImplicit false

/-! A different experimental regime from idempotent shutters. The same
action can be repeated and undone. Counts are responses above a common
minimum. The third-difference law includes repeated and inverse actions.
There is no assumption of even response, a norm or amplitudes. -/
namespace OperationalNetwork.ReversibleResponse
open Lean.Grind (AddCommGroup)
open Lean.Grind.AddCommMonoid (add_assoc add_comm add_zero zero_add)
open Lean.Grind.AddCommGroup (sub_eq_add_neg neg_add_cancel)

variable {M : Type} [AddCommGroup M] {q : M → Int}

structure Law (q : M → Int) : Prop where
  zero : q 0 = 0
  positive : ∀ x, 0 ≤ q x
  third : ∀ x y z, q (x+y+z) + q x + q y + q z = q (x+y) + q (x+z) + q (y+z)

def cross (q : M → Int) (x y : M) := q (x+y) - q x - q y
def drift (q : M → Int) (x : M) := q x - q (-x)

theorem swap (x y : M) : cross q x y = cross q y x := by
  unfold cross
  rw [add_comm x y]
  omega

theorem Law.linear (h : Law q) (x y z : M) :
    cross q (x+y) z = cross q x z + cross q y z := by
  unfold cross
  have := h.third x y z
  omega

theorem Law.opposite (h : Law q) (x y : M) : cross q (-x) y = -cross q x y := by
  have e := h.linear (-x) x y
  rw [neg_add_cancel] at e
  unfold cross at *
  rw [zero_add, h.zero] at e
  omega

theorem Law.diagonal (h : Law q) (x : M) : cross q x x = q x + q (-x) := by
  have e := h.opposite x x
  unfold cross at *
  rw [neg_add_cancel, h.zero] at e
  omega

theorem Law.expand (h : Law q) (x y : M) : cross q (x+y) (x+y) =
    cross q x x + cross q y y + 2 * cross q x y := by
  rw [h.linear, swap x (x+y), h.linear, swap y (x+y), h.linear, swap y x]
  omega

theorem Law.additiveDrift (h : Law q) (x y : M) :
    drift q (x+y) = drift q x + drift q y := by
  have e := h.expand x y
  rw [h.diagonal,h.diagonal,h.diagonal] at e
  unfold drift
  unfold cross at e
  omega

/-- A squared-length law on the action group, independent of the odd response. -/
theorem Law.parallelogram (h : Law q) (x y : M) :
    cross q (x+y) (x+y) + cross q (x-y) (x-y) =
      2 * cross q x x + 2 * cross q y y := by
  rw [sub_eq_add_neg, h.expand, h.expand, h.opposite, swap y (-y), h.opposite, swap x (-y),
    h.opposite, swap y x]
  omega

/-- A nonzero constant negative increment along an unbounded sequence
of repetitions contradicts the lower bound. No Archimedean assumption
on the action group is needed. -/
private theorem nonfalling (h : Law q) (x : M) (zero : q x = 0) (back : q (-x) = 0) (z : M) :
    q z ≤ q (x+z) := by
  suffices all : ∀ n : Nat, ∀ t, q t ≤ n → q t ≤ q (x+t) from
    all (q z).toNat z (by omega)
  intro n
  induction n with
  | zero =>
    intro t le
    have := h.positive (x+t)
    omega
  | succ n ih =>
    intro t le
    by_cases a : q t ≤ q (x+t)
    · exact a
    have more := ih (x+t) (by omega)
    have e := h.third x t x
    have d := h.diagonal x
    unfold cross at d
    rw [add_comm (x+t) x, add_comm t x] at e
    omega

/-- Two observations decide equality of responses after all possible
continuations, even if reversing an action changes its response. -/
theorem Law.indistinguishable (h : Law q) (x y : M) :
    (∀ z, q (x+z) = q (y+z)) ↔ cross q (x-y) (x-y) = 0 := by
  let a := x-y
  have equal : a+y = x := by
    change x-y+y = x
    rw [sub_eq_add_neg,add_assoc,neg_add_cancel,add_zero]
  change _ ↔ cross q a a = 0
  rw [h.diagonal]
  constructor
  · intro all
    have shift (t : M) : q (a+t) = q t := by
      have e := all (-y+t)
      rw [← add_assoc,← add_assoc,add_comm y (-y),neg_add_cancel,zero_add] at e
      simpa only [a,sub_eq_add_neg] using e
    have s := shift 0
    have t := shift (-a)
    rw [add_zero,h.zero] at s
    rw [add_comm,neg_add_cancel,h.zero] at t
    omega
  intro eq z
  have left := h.positive a
  have right := h.positive (-a)
  have lo := nonfalling h a (by omega) (by omega) (y+z)
  have hi := nonfalling h (-a) (by omega) (by
    rw [Lean.Grind.AddCommGroup.neg_neg]; omega) (a+(y+z))
  rw [← add_assoc (-a) a,neg_add_cancel,zero_add] at hi
  rw [← add_assoc,equal] at lo hi
  omega

/-- Predict a difference of two readings reserved for the inverse
trial using forward readings only. No normalization by a fitted scale. -/
theorem Law.reverseTest (h : Law q) (a b c : M) :
    q (-a) - q (-a+(b+c)) =
      q (a+b) + q (a+c) - 2 * q a - q b - q c - q (b+c) := by
  have e := h.opposite a (b+c)
  rw [swap a (b+c),h.linear,swap b a,swap c a] at e
  unfold cross at e
  omega

/-- The obstructed table requires a large asymmetry on the first
action in every nonnegative reversible extension with no third order. -/
theorem Law.inverseBound (h : Law q) (a b c : M)
    (one : q a = 4) (two : q b = 4) (three : q c = 4)
    (ab : q (a+b) = 14) (ac : q (a+c) = 14) (bc : q (b+c) = 2) :
    10 ≤ q (-a) := by
  have e := h.reverseTest a b c
  have := h.positive (-a+(b+c))
  omega

def offset (x : Int) := x * x - x

theorem offsetLaw : Law offset := by
  refine ⟨rfl,?_,?_⟩
  · intro x
    unfold offset
    have eq : x * x - x = x * (x-1) := by rw [Int.mul_sub,Int.mul_one]
    rw [eq]
    by_cases h : x ≤ 0
    · exact Int.mul_nonneg_of_nonpos_of_nonpos h (by omega)
    exact Int.mul_nonneg (by omega) (by omega)
  intro x y z
  simp only [offset,Int.mul_add,Int.add_mul]
  omega

theorem oneWayZero : offset 1 = 0 ∧ offset (-1) = 2 ∧
    ¬ ∀ z : Int, offset (1+z) = offset (0+z) := by
  refine ⟨rfl,rfl,fun h => ?_⟩
  exact (by decide : offset (1+(-1)) ≠ offset (0+(-1))) (h (-1))

/-! The lower bound is sharp on a genuinely reversible system. All
eight positive settings of the obstruction are retained. -/
namespace Extension

abbrev Inputs := Fin 3 → Int
local instance : AddCommGroup Inputs where
  zero := fun _ => 0
  add x y i := x i + y i
  neg x i := -(x i)
  sub x y i := x i - y i
  add_zero x := funext fun i => Int.add_zero (x i)
  add_assoc x y z := funext fun i => Int.add_assoc (x i) (y i) (z i)
  add_comm x y := funext fun i => Int.add_comm (x i) (y i)
  neg_add_cancel x := funext fun i => Int.add_left_neg (x i)
  sub_eq_add_neg _ _ := funext fun _ => Int.sub_eq_add_neg

private theorem linearForm {r : Int → Int} (h : Law r) (u : Inputs → Int)
    (z : u 0 = 0) (lin : ∀ x y, u (x+y) = u x + u y) : Law (fun x => r (u x)) := by
  refine ⟨z ▸ h.zero,fun x => h.positive _,?_⟩
  intro x y t
  simp only [lin]
  exact h.third _ _ _

private theorem sum {a b : Inputs → Int} (ha : Law a) (hb : Law b) :
    Law (fun x => a x + b x) := by
  refine ⟨by rw [ha.zero,hb.zero]; rfl,fun x => Int.add_nonneg (ha.positive x) (hb.positive x),?_⟩
  intro x y t
  have := ha.third x y t
  have := hb.third x y t
  omega

def sq (x : Int) := x*x
private theorem square : Law sq := by
  refine ⟨rfl,?_,?_⟩
  · intro x
    rcases Int.le_total 0 x with a|a
    · exact Int.mul_nonneg a a
    exact Int.mul_nonneg_of_nonpos_of_nonpos a a
  intro x y z
  simp only [sq,Int.mul_add,Int.add_mul]
  omega

def bond (x : Int) := offset x + offset x + sq x
def read (x : Inputs) := bond (x 0 + x 1) + bond (x 0 + x 2) +
    (sq (x 1 - x 2) + sq (x 1 - x 2) + sq (x 1 - x 2)) +
    offset (-(x 0)) + offset (x 1) + offset (x 2)

theorem law : Law read := by
  have pair (j : Fin 3) : Law (fun x : Inputs => bond (x 0 + x j)) := by
    have L : ∀ x y : Inputs, (x+y) 0 + (x+y) j = (x 0 + x j) + (y 0 + y j) := by
      intro x y
      change (x 0 + y 0) + (x j + y j) = _
      omega
    have a := linearForm offsetLaw (fun x => x 0 + x j) rfl L
    exact sum (sum a a) (linearForm square (fun x => x 0 + x j) rfl L)
  have b := linearForm square (fun x => x 1 - x 2) rfl (by
    intro x y
    change (x 1 + y 1) - (x 2 + y 2) = _
    omega)
  have c := linearForm offsetLaw (fun x => -(x 0)) rfl (by
    intro x y
    change -(x 0 + y 0) = _
    omega)
  have d (i : Fin 3) := linearForm offsetLaw (fun x => x i) rfl (fun _ _ => rfl)
  exact sum (sum (sum (sum (sum (pair 1) (pair 2)) (sum (sum b b) b)) c) (d 1)) (d 2)

def a : Inputs := fun i => if i = 0 then 1 else 0
def b : Inputs := fun i => if i = 1 then 1 else 0
def c : Inputs := fun i => if i = 2 then 1 else 0

open ResponseOrder.Obstruction
theorem sharp :
    Law read ∧ read 0 = table [] ∧ read a = table [0] ∧ read b = table [1] ∧
      read c = table [2] ∧ read (a+b) = table [0,1] ∧ read (a+c) = table [0,2] ∧
      read (b+c) = table [1,2] ∧ read (a+b+c) = table names ∧
      read (-a) = 10 ∧ read (-a+b+c) = 0 :=
  ⟨law,by decide⟩

end Extension

#print axioms Extension.sharp
#print axioms Law.additiveDrift
#print axioms Law.indistinguishable
#print axioms Law.inverseBound
#print axioms offsetLaw
end OperationalNetwork.ReversibleResponse
