import BellSilence
set_option autoImplicit false

/-! An ordered tuple of reports from one detector. The zero set is
unchanged for every arity. Its positive multiplicities need not obey
the transfer law. -/
namespace OperationalNetwork.Bell.Amplifier
open WordResponse Plane

def read (n : Nat) (w : List V) := energy (position w) ^ (n+1)

theorem inventory (n : Nat) : Inventory (read n) := by
  refine ⟨?_,fun _ => Int.pow_nonneg (positive _)⟩
  exact Int.zero_pow (Nat.succ_ne_zero _)

theorem complete (n : Nat) : Complete (read n) := by
  intro w e l r
  have z : energy (position w) = 0 := by
    have p := positive (position w)
    apply Int.le_antisymm _ p
    apply Int.le_of_not_gt
    exact fun h => (Int.ne_of_gt (Int.pow_pos h)) e
  have null (v : V) (eq : energy v = 0) : v = (0,0) := by
    have a := Int.sq_nonneg v.1
    have b := Int.sq_nonneg v.2
    simp only [Int.pow_succ,Int.pow_zero,Int.one_mul] at a b
    unfold energy at eq
    have l := Int.mul_eq_zero.mp (show v.1*v.1 = 0 by omega)
    have r := Int.mul_eq_zero.mp (show v.2*v.2 = 0 by omega)
    exact Prod.ext (l.elim id id) (r.elim id id)
  simp only [read,sum,null _ z,add,Int.add_zero]

def pin (n : Nat) (v : V) : Port (read n) where
  up := [v]
  down := [(-v.1,-v.2)]
  undo l r := by simp only [read,sum,position,add,Int.add_zero,Int.add_right_neg]

def a (n : Nat) (i : Bool) := pin n (if i then (0,1) else (1,0))
def b (n : Nat) (j : Bool) := pin n (1,if j then -1 else 1)
def record (n : Nat) : Box := fun i j => Port.events (inventory n) (a n i) (b n j)
def mass (n : Nat) := (5:Int)^(n+1)

theorem entries (n : Nat) (i j : Bool) :
    let c := record n i j
    let h := if i && j then 1 else mass n
    let l := if i && j then mass n else 1
    c.pp = h ∧ c.mm = h ∧ c.pm = l ∧ c.mp = l := by
  have unit : (1:Int)^(n+1) = 1 := Int.one_pow
  cases i <;> cases j <;> exact ⟨by first | rfl | exact unit,by first | rfl | exact unit,
    by first | rfl | exact unit,by first | rfl | exact unit⟩

theorem growth (n : Nat) : 4*(n:Int)+5 ≤ mass n := by
  induction n with
  | zero => decide
  | succ n ih =>
    unfold mass
    rw [Int.pow_succ,Int.natCast_succ]
    unfold mass at ih
    omega

theorem near (n : Nat) :
    let m := 2*n+1
    Complete (read m) ∧ ∃ D, Fair (record m) D ∧ NoSignal (record m) ∧
      0 < 4*D-score (record m) ∧ (n:Int)*(4*D-score (record m)) < D := by
  intro m
  have p : 8*(n:Int)+9 ≤ mass m := by
    have h := growth m
    change 4*(2*(n:Int)+1)+5 ≤ mass m at h
    omega
  have k : 4*(2*(mass m+1))-score (record m) = 16 := by
    simp only [score,Counts.cross,(entries m _ _).1,(entries m _ _).2.1,
      (entries m _ _).2.2.1,(entries m _ _).2.2.2,Bool.true_and,Bool.false_and,
      Bool.false_eq_true,↓reduceIte]
    omega
  refine ⟨complete m,2*(mass m+1),⟨by omega,?_⟩,?_,by omega,by rw [k]; omega⟩
  · intro i j
    simp only [Counts.size,(entries m _ _).1,(entries m _ _).2.1,
      (entries m _ _).2.2.1,(entries m _ _).2.2.2]
    split <;> omega
  constructor <;> intro i <;> cases i <;>
    simp [Counts.left,Counts.right,(entries m _ _).1,
      (entries m _ _).2.2.1,(entries m _ _).2.2.2] <;> omega

#print axioms near
end OperationalNetwork.Bell.Amplifier
