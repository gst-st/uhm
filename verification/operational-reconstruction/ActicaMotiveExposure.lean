import ActicaValueSign
set_option autoImplicit false

/-! A contact leaves two places accessible or inaccessible, and
imposes a further load before a reply. The stock before the decision
is spare + 2, so both alternatives are available. A is a policy bit,
not a utility. No distribution on contacts is used. -/
namespace UHM.Motive
open InternalValue

structure Event where
  here : Bool
  there : Bool
  spare : Nat
  load : Nat
deriving DecidableEq, Repr

def balance (e : Event) (a : Bool) := if a then e.spare else e.spare + 2

/-- Will there still be a carrier for a further query? -/
def pass (e : Event) (a : Bool) :=
  (e.here || (a && e.there)) && decide (e.load ≤ balance e a)

def gain (e : Event) := e.here = false ∧ e.there = true ∧ e.load ≤ e.spare
def loss (e : Event) := e.here = true ∧ e.spare < e.load ∧ e.load ≤ e.spare + 2

theorem positive (e : Event) :
    pass e true = true ∧ pass e false = false ↔ gain e := by
  obtain ⟨h,t,s,k⟩ := e
  cases h <;> cases t <;> simp [pass,balance,gain] <;> omega

theorem negative (e : Event) :
    pass e false = true ∧ pass e true = false ↔ loss e := by
  obtain ⟨h,t,s,k⟩ := e
  cases h <;> cases t <;> simp [pass,balance,loss,and_comm]

/-- Index tests by natural numbers so that the existing strict
opportunity order compares all contexts without aggregating them.
A finite nonempty menu may repeat entries. -/
def options (env : Nat → Event) (a : Bool) (i : Nat) := pass (env i) a = true

def decisive (e : Event) (a : Bool) := pass e a = true ∧ pass e (!a) = false

theorem preference (env : Nat → Event) (a : Bool) :
    More (options env a) (options env (!a)) ↔
      (∀ i, ¬ decisive (env i) (!a)) ∧ ∃ j, decisive (env j) a := by
  constructor
  · rintro ⟨keep,i,y,n⟩
    refine ⟨fun j bad => ?_,i,y,Bool.eq_false_iff.mpr n⟩
    obtain ⟨ok,no⟩ := bad
    rw [Bool.not_not] at no
    exact Bool.false_ne_true (no.symm.trans (keep j ok))
  rintro ⟨safe,j,h⟩
  refine ⟨?_,j,h.1,fun bad => Bool.false_ne_true (h.2.symm.trans bad)⟩
  intro i ok
  unfold options
  rw [← Bool.not_eq_false]
  intro bad
  exact safe i ⟨ok,by rw [Bool.not_not]; exact bad⟩

/-- The four observable pairs occur even at fixed spare and with a
working alternative carrier. -/
def probe (s : Nat) (copy keep : Bool) : Event :=
  ⟨keep,true,s,if copy then s else s+1⟩

theorem allPairs (s : Nat) (copy keep : Bool) :
    (pass (probe s copy keep) true, pass (probe s copy keep) false) = (copy,keep) := by
  cases copy <;> cases keep <;> simp [pass,balance,probe] <;> omega

end UHM.Motive
