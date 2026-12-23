import ActicaOrganizationClock
set_option autoImplicit false

/-! The registers carry a question and a possible answer. A column
uses n−1 interventions B, then one ordinary move A, without a reset
at the boundary. The question period is absent from the algorithm. -/
namespace UHM.Organization.JointTour
open ContactTransport ContactLearning Accumulation
variable {X : Type} (L : X → X → X) (d r q : X × X) (n : Nat)

def move (p : X × X) (home : Bool) : X × X :=
  if home then (effect L d p.1,effect L r p.2) else (p.1,effect L q p.2)

def step (s : (X × X) × Nat) :=
  let home := decide (s.2+1 = n)
  (move L d r q s.1 home,if home then 0 else s.2+1)

def atStep (x y : X) (i : Nat) :=
  Nat.repeat (step L d r q n) i ((x,y),0)

def site (x y : X) (i j : Nat) :=
  (run L d x i,run L q (run L q (run L r y i) ((n-1)*i)) j)

variable {L d r q n} {x y : X} {i : Nat}

private theorem inside
    (start : atStep L d r q n x y (n*i) = (site L d r q n x y i 0,0))
    (j : Nat) (small : j < n) :
    atStep L d r q n x y (n*i+j) = (site L d r q n x y i j,j) := by
  induction j with
  | zero => exact start
  | succ j ih =>
    change step L d r q n (atStep L d r q n x y (n*i+j)) = _
    rw [ih (by omega)]
    have ne : j+1 ≠ n := by omega
    simp only [step,decide_eq_false ne,move,Bool.false_eq_true,ite_false]
    rfl

private theorem commute (h : Flat L) (q r : X × X) (y : X) (k : Nat) :
    effect L r (run L q y k) = run L q (effect L r y) k := by
  induction k with
  | zero => rfl
  | succ k ih =>
    change effect L r (effect L q (run L q y k)) = effect L q _
    rw [h r q,ih]
    rfl

theorem boundary (h : Flat L) (pos : 0 < n) (d r q : X × X) (x y : X) (i : Nat) :
    atStep L d r q n x y (n*i) = (site L d r q n x y i 0,0) := by
  induction i with
  | zero => rfl
  | succ i ih =>
    rw [Nat.mul_succ,show n*i+n = n*i+(n-1)+1 by omega]
    change step L d r q n (atStep L d r q n x y (n*i+(n-1))) = _
    rw [inside ih _ (by omega)]
    simp only [step,decide_eq_true (show n-1+1 = n by omega),move,ite_true,site]
    rw [Nat.mul_succ (n-1),later q _ ((n-1)*i),commute h q r,commute h q r]
    rfl

theorem position (h : Flat L) (d r q : X × X) (x y : X) (i j : Nat) (small : j < n) :
    atStep L d r q n x y (n*i+j) = (site L d r q n x y i j,j) :=
  inside (boundary h (by omega) d r q x y i) j small

end UHM.Organization.JointTour
