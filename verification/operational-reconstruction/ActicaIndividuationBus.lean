import ActicaFreeLaw
set_option autoImplicit false

/-! Two receivers see exactly the same scalar total. Neither a destination nor a
test for a peer's identity occurs in the action. The integers are counts of
cyclic steps. Independence is claimed at the boundaries of completed packets. -/
namespace UHM.IndividuationBus

structure Cell where
  period : Nat
  gain : Nat
deriving DecidableEq

abbrev Pair := Cell × Cell
abbrev Phases := Nat × Nat

def hear (a : Cell) (x s : Nat) := (x+s) % a.period

def response (a : Cell) (x k : Nat) := hear a x (a.gain*k)

def packet (p : Pair) (x : Phases) (i j : Nat) : Phases :=
  let total := p.1.gain*i + p.2.gain*j
  (hear p.1 x.1 total,hear p.2 x.2 total)

/-- Neither coordinate can be affected by changing the other emission.
The requested counts are interventions, including silence on either side. -/
def Private (p : Pair) := ∀ x i j,
  packet p x i j = (response p.1 x.1 i,response p.2 x.2 j)

theorem silence (p : Pair) : Private p ↔
    p.2.period ∣ p.1.gain ∧ p.1.period ∣ p.2.gain := by
  constructor
  · intro h
    have a := congrArg Prod.snd (h (0,0) 1 0)
    have b := congrArg Prod.fst (h (0,0) 0 1)
    simp only [packet,hear,response,Nat.mul_one,Nat.mul_zero,Nat.add_zero,Nat.zero_add,
      Nat.zero_mod] at a b
    exact ⟨Nat.dvd_of_mod_eq_zero a,Nat.dvd_of_mod_eq_zero b⟩
  rintro ⟨⟨u,left⟩,⟨v,right⟩⟩ x i j
  apply Prod.ext
  · change (x.1+(p.1.gain*i+p.2.gain*j))%p.1.period = (x.1+p.1.gain*i)%p.1.period
    rw [← Nat.add_assoc,right,Nat.mul_assoc,Nat.add_mul_mod_self_left]
  change (x.2+(p.1.gain*i+p.2.gain*j))%p.2.period = (x.2+p.2.gain*j)%p.2.period
  rw [Nat.add_comm (p.1.gain*i),← Nat.add_assoc,left,Nat.mul_assoc,Nat.add_mul_mod_self_left]

/-- Each side emits its cyclic length once. Both hear the same total,
subtract their own contribution and store the residual for later use. -/
def tune (m n : Nat) : Pair :=
  let sum := m+n
  (⟨m,sum-m⟩,⟨n,sum-n⟩)

theorem residual (m n : Nat) : tune m n = (⟨m,n⟩,⟨n,m⟩) := by
  simp only [tune,Nat.add_sub_cancel_left,Nat.add_sub_cancel]

theorem privateTune (m n : Nat) : Private (tune m n) := by
  rw [residual,silence]
  exact ⟨Nat.dvd_refl _,Nat.dvd_refl _⟩

/-- Calibrating by subtraction produces the least positive cross-silent
gains at the given periods. No claim of optimality for other encodings. -/
theorem minimal (p : Pair) (h : Private p) (l : 0 < p.1.gain) (r : 0 < p.2.gain) :
    let q := tune p.1.period p.2.period
    q.1.gain ≤ p.1.gain ∧ q.2.gain ≤ p.2.gain := by
  rw [residual]
  obtain ⟨a,b⟩ := (silence p).mp h
  exact ⟨Nat.le_of_dvd l a,Nat.le_of_dvd r b⟩

/-- Controls can depend on the current local sensor at each step. -/
def cycle (p : Pair) (f g : Nat → Nat) (x : Phases) :=
  packet p x (f x.1) (g x.2)

def iterate {X : Type} (f : X → X) (x : X) : Nat → X
  | 0 => x
  | k+1 => f (iterate f x k)

theorem independent {p : Pair} (h : Private p) (f g : Nat → Nat) (x : Phases) (k : Nat) :
    iterate (cycle p f g) x k =
    (iterate (fun a => response p.1 a (f a)) x.1 k,
     iterate (fun b => response p.2 b (g b)) x.2 k) := by
  induction k with
  | zero => rfl
  | succ k ih =>
    rw [iterate,cycle,h,ih]
    rfl

/-- Exposing the raw signal as a sensor destroys the local boundary.
Equality must hold for every peer choice including a one-packet change. -/
theorem leak (p : Pair) (pos : 0 < p.2.gain) (i : Nat) :
    p.1.gain*i + p.2.gain*0 ≠ p.1.gain*i + p.2.gain*1 := by
  rw [Nat.mul_zero,Nat.mul_one]
  exact fun h => Nat.ne_of_lt pos (Nat.add_left_cancel h)

end UHM.IndividuationBus
