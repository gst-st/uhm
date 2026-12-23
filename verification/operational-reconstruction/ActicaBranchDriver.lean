import ActicaContactSymmetry
set_option autoImplicit false

/-! A closed exchange of units between two ports and a common store.
The preparation contains no command list, outcome table or random seed.
Only the *unequal* part of the two initial stocks is usable. -/
namespace UHM.BranchDriver

structure Stock where
  left : Nat
  right : Nat
  store : Nat
  deriving DecidableEq

def mirror (s : Stock) : Stock := ⟨s.right,s.left,s.store⟩
def mass (s : Stock) := s.left+s.right+s.store
def floor (s : Stock) := min s.left s.right
def width (s : Stock) := s.left-s.right + (s.right-s.left) + s.store

/-- The two ports test the very same strict comparison in opposite roles. -/
def allowed (s : Stock) (b : Bool) : Prop :=
  if b then s.left < s.right else s.right < s.left
def pick (s : Stock) : Option Bool :=
  if s.right < s.left then some false else if s.left < s.right then some true else none

theorem picks (s : Stock) (b : Bool) : pick s = some b ↔ allowed s b := by
  cases b <;> simp only [pick,allowed,Bool.false_eq_true,↓reduceIte] <;>
    split <;> simp_all <;> omega

theorem tie (s : Stock) : pick s = none ↔ mirror s = s := by
  rcases s with ⟨l,r,u⟩
  constructor
  · intro eq
    have low : ¬ r < l := fun h => by simp [pick,h] at eq
    have high : ¬ l < r := fun h => by simp [pick,low,h] at eq
    have same := Nat.le_antisymm (Nat.le_of_not_gt low) (Nat.le_of_not_gt high)
    subst r
    rfl
  · intro eq
    have same : l = r := congrArg Stock.right eq
    subst r
    simp [pick]

/-- Transfer one excess unit to the common store. On exhaustion
transfer the collected units to the other port. No refill at a tie. -/
def debit (a b z : Nat) : Stock :=
  if a = b+1 then ⟨b,b+(z+1),0⟩ else ⟨a-1,b,z+1⟩

def tick (s : Stock) : Stock :=
  match pick s with
  | none => s
  | some false => debit s.left s.right s.store
  | some true => mirror (debit s.right s.left s.store)

def advance (n : Nat) (s : Stock) := Nat.repeat tick n s

theorem exchange (s : Stock) :
    pick (mirror s) = (pick s).map Bool.not ∧ tick (mirror s) = mirror (tick s) := by
  have eq : pick (mirror s) = (pick s).map Bool.not := by
    unfold pick mirror
    dsimp
    split <;> split <;> first | rfl | omega
  refine ⟨eq,?_⟩
  rw [tick,eq,tick]
  cases pick s with
  | none => rfl
  | some b => cases b <;> rfl

theorem idle (s : Stock) (e : s.left = s.right) :
    pick s = none ∧ ∀ n, advance n s = s := by
  have h : pick s = none := by simp [pick,e]
  refine ⟨h,fun n => ?_⟩
  induction n with
  | zero => rfl
  | succ n ih =>
    change tick (advance n s) = s
    rw [ih,tick,h]

/-- This parametrization is used to prove the dynamics. The machine
itself works on the three stocks above, including at ties. -/
def port (b : Bool) (q a z : Nat) : Stock :=
  if b then ⟨q,q+a,z⟩ else ⟨q+a,q,z⟩

theorem represented (s : Stock) (e : s.left ≠ s.right) :
    ∃ b, 0 < width s ∧ s.store < width s ∧
      s = port b (floor s) (width s-s.store) s.store := by
  rcases s with ⟨l,r,z⟩
  by_cases h : l < r
  · refine ⟨true,?_⟩
    simp [width,floor,port] at *
    repeat' apply And.intro
    all_goals omega
  · refine ⟨false,?_⟩
    simp [width,floor,port] at *
    repeat' apply And.intro
    all_goals omega

theorem picksPort (b : Bool) (q a z : Nat) (ha : 0 < a) :
    pick (port b q a z) = some b := by
  apply (picks _ _).mpr
  cases b <;> simp [allowed,port,ha]

theorem spend (b : Bool) (q a z : Nat) :
    tick (port b q (a+2) z) = port b q (a+1) (z+1) := by
  rw [tick,picksPort _ _ _ _ (by omega)]
  cases b <;> simp [port,debit,mirror]

theorem turn (b : Bool) (q z : Nat) :
    tick (port b q 1 z) = port (!b) q (z+1) 0 := by
  rw [tick,picksPort _ _ _ _ (by decide)]
  cases b <;> simp [port,debit,mirror]

theorem conserve (s : Stock) :
    mass (tick s) = mass s ∧ floor (tick s) = floor s ∧ width (tick s) = width s := by
  rcases s with ⟨l,r,z⟩
  by_cases h : r < l
  · simp [tick,pick,h,debit,mass,floor,width]
    split <;> simp <;> (repeat' apply And.intro) <;> omega
  by_cases e : l < r
  · simp [tick,pick,h,e,mirror,debit,mass,floor,width]
    split <;> simp <;> (repeat' apply And.intro) <;> omega
  simp [tick,pick,h,e]

theorem append (i j : Nat) (s : Stock) :
    advance (i+j) s = advance j (advance i s) := by
  induction j with
  | zero => rfl
  | succ j ih => exact congrArg tick ih

theorem drain (b : Bool) (q a z i : Nat) (hi : i < a) :
    advance i (port b q a z) = port b q (a-i) (z+i) := by
  induction i with
  | zero => rfl
  | succ i ih =>
    change tick (advance i _) = _
    rw [ih (by omega),show a-i = a-(i+1)-1+2 by omega,spend]
    rw [show a-(i+1)-1+1 = a-(i+1) by omega,Nat.add_assoc]

theorem reversePort (b : Bool) (q a z : Nat) (ha : 0 < a) :
    advance a (port b q a z) = port (!b) q (z+a) 0 := by
  cases a with
  | zero => omega
  | succ a =>
    change tick (advance a _) = _
    rw [drain _ _ _ _ _ (by omega),show a+1-a = 1 by omega,turn,Nat.add_assoc]

theorem orbit (b : Bool) (q h : Nat) (pos : 0 < h) :
    advance (h+h) (port b q h 0) = port b q h 0 := by
  rw [append,reversePort _ _ _ _ pos,Nat.zero_add,reversePort _ _ _ _ pos,
      Bool.not_not,Nat.zero_add]

end UHM.BranchDriver
