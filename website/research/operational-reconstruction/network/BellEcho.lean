import BellFork
set_option autoImplicit false

/-! A single clock that loses one bit, yet repeats every finite
prefix from either start at arbitrarily late times. The post-merge
stream is the parity of the exponent of two in a positive counter. -/
namespace OperationalNetwork.Bell.Echo
open Clock

def flash (i : Nat) : Bool :=
  if h : i > 0 then
    if i % 2 = 0 then !(flash (i/2)) else false
  else false
termination_by i
decreasing_by omega

theorem flip (i : Nat) (pos : i > 0) : flash (i*2) = !(flash i) := by
  rw [flash, dite_eq_left (by omega), ite_eq_left (by omega), show i*2/2 = i by omega]

theorem inside (k j : Nat) (lo : 0 < j) (hi : j < 2^k) :
    flash (2^k+j) = flash j := by
  induction k generalizing j with
  | zero => rw [Nat.pow_zero] at hi; omega
  | succ k ih =>
    rw [Nat.pow_succ] at *
    by_cases even : j % 2 = 0
    · have h := ih (j/2) (by omega) (by omega)
      rw [show 2^k*2+j = (2^k+j/2)*2 by omega,flip _ (by omega),h]
      exact (flip _ (by omega)).symm.trans (congrArg flash (by omega))
    have odd (i : Nat) (p : i % 2 ≠ 0) : flash i = false := by
      rw [flash,dite_eq_left (by omega),ite_eq_right p]
    rw [odd _ (by omega),odd _ even]

def pulse (b : Bool) (i : Nat) := if i = 0 then b else flash i

theorem repeatLater (b : Bool) (n : Nat) :
    ∃ d > n, ∀ i < n, pulse b (d+i) = pulse b i := by
  have hi := Nat.lt_two_pow_self (n := n)
  obtain ⟨k,large,e⟩ : ∃ k : Nat, n < 2^k ∧ flash (2^k) = b := by
    by_cases p : flash (2^n) = b
    · exact ⟨n,hi,p⟩
    exact ⟨n+1,by rw [Nat.pow_succ]; omega,by
      rw [Nat.pow_succ,flip _ (by omega)]
      cases a : flash (2^n) <;> cases b <;> simp_all⟩
  refine ⟨2^k,large,fun i bound => ?_⟩
  cases i with
  | zero => simp only [Nat.add_zero,pulse,ite_eq_right (show 2^k ≠ 0 by omega),e,ite_eq_left]
  | succ i =>
    unfold pulse
    rw [ite_eq_right (by omega),ite_eq_right (by omega),inside k (i+1) (by omega) (by omega)]

theorem agree {R : Type} (s t : Nat → R) (i j n : Nat)
    (h : ∀ k < n, s (i+k) = t (j+k)) : block s i n = block t j n := by
  induction n generalizing i j with
  | zero => rfl
  | succ n ih =>
    rw [block,block,show s i = t j from h 0 (by omega)]
    exact congrArg _ (ih _ _ fun k hk => by
      rw [Nat.add_assoc,Nat.add_assoc]
      exact h _ (by omega))

def tail (i : Nat) := flash (i+1)

theorem branches (n : Nat) :
    Fork.Echo (fun _ => True) tail [false,true] n := by
  intro b _ k hk
  obtain ⟨d,late,re⟩ := repeatLater b (k+1)
  refine ⟨d-1,trivial,?_⟩
  have front := re 0 (by omega)
  simp only [pulse,Nat.add_zero,ite_eq_right (show d ≠ 0 by omega),ite_eq_left] at front
  rw [block,show tail (d-1) = b by unfold tail; rw [Nat.sub_add_cancel (by omega),front]]
  apply congrArg
  apply agree
  intro j l
  have t := re (j+1) (by omega)
  unfold pulse at t
  rw [ite_eq_right (by omega),ite_eq_right (by omega)] at t
  unfold tail
  rw [show d-1+1+j+1 = d+(j+1) by omega,Nat.zero_add,t]

theorem unlimited {n : Nat} {c : List (List Bool)}
    (all : Fork.Covers (fun _ => True) tail n c) : n < c.length := by
  have b := Fork.budget (D := fun _ => True) trivial (fun _ _ => trivial)
    (by decide) (by decide) (branches n) all
  change 1+n*1 ≤ c.length at b
  omega

#print axioms repeatLater
#print axioms unlimited
end OperationalNetwork.Bell.Echo
