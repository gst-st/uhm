import ActicaWorkScale
set_option autoImplicit false

/-! Keep the load as part of the state. No wire is erased. -/
namespace UHM.Work.Port
open ReturnPort Powered Development Scale
open MathFoundations.Autogeny.ActionObservation

abbrev Joint := Body × Bool
def touch (p : Joint) : Joint := (contact p.1,p.2)
def exchange (p : Joint) : Joint := ((p.1.1,p.2),p.1.2)
def shuttle (p : Joint) := touch (exchange (touch p))
def advance (p : Joint) : Joint := (cycle p.1,p.2)
def deliver (p : Joint) := advance (shuttle p)
def reverse (p : Joint) := shuttle (advance (advance (advance p)))
def amount (p : Joint) := stock p.1 + p.2.toNat

theorem involution (p : Joint) : shuttle (shuttle p) = p := by
  have twice (u : Joint) : touch (touch u) = u :=
    congrArg (fun z => (z,u.2)) (returns u.1)
  rw [shuttle,shuttle,twice]
  exact twice p

theorem lossless (p : Joint) :
    reverse (deliver p) = p ∧ deliver (reverse p) = p := by
  have four (u : Joint) : advance (advance (advance (advance u))) = u := by
    simp only [advance,ReturnPort.reset]
  constructor
  · rw [reverse,deliver,four,involution]
  rw [deliver,reverse,involution,four]

theorem closed (p : Joint) : amount (deliver p) = amount p := by
  have h (u : Joint) : amount (touch u) = amount u := congrArg (· + u.2.toNat) (loan u.1)
  have wire (u : Joint) : amount (exchange u) = amount u := by
    simp only [amount,exchange,stock]
    omega
  have rotate (u : Joint) : amount (advance u) = amount u :=
    congrArg (· + u.2.toNat) (ReturnPort.conserved u.1)
  rw [deliver,rotate,shuttle,h,wire,h]

theorem observed (s : Body) :
    deliver (s,false) = (drain s,(contact s).2) := by
  rw [deliver,advance,reduce]
  rfl

theorem recharge (s : Body) :
    reverse (drain s,(contact s).2) = (s,false) ∧
    stock (drain s) + take s = stock s := by
  have bal := closed (s,false)
  rw [observed] at bal
  exact ⟨by rw [← observed]; exact (lossless _).1,bal⟩

theorem correct_slot (s : Body) (q : Bool) :
    reverse (drain s,q) = (s,false) ↔ q = (contact s).2 := by
  constructor
  · intro h
    have eq := (lossless (drain s,q)).2
    rw [h,observed] at eq
    exact (congrArg Prod.snd eq).symm
  rintro rfl
  exact (recharge _).1

/-- Positive delivery need not be optimal. Reverse restores access
to the lost option as well as returning the unit. -/
theorem opportunity :
    take bad = 1 ∧ capacity bad = 4 ∧ capacity (drain bad) = 2 ∧
    capacity (cycle bad) = 4 := by decide +kernel

theorem no_paid_growth {X O V : Type} {P : System X X O V} {R : X → X → Prop}
    {work : Work X} {x : Nat → X} {p : Nat → Bool}
    (W : Wired work P) (L : OrderLaw P R) (up : R (P.step (x 0) (x 0)) (x 0))
    (move : ∀ i, x (i+1) = (work (x i) (p i).toNat).getD (x i))
    (s : Nat → Body) (e : Nat → Offer Body)
    (allowed : ∀ i, e i ∈ table (s i)) (step : ∀ i, (e i).dst = s (i+1))
    (cost : ∀ i, (p i).toNat ≤ (e i).out) : ¬ Continues R x := by
  intro growing
  have recurs := ((stream (p := p) W L up move).mp growing).2
  obtain ⟨n,more⟩ := unbounded recurs (capacity (s 0)+1)
  have lim := port_limit s e allowed step cost n
  exact Nat.not_succ_le_self _ (Nat.le_trans more
    (Nat.le_trans (Nat.le_add_right _ _) lim))

end UHM.Work.Port
