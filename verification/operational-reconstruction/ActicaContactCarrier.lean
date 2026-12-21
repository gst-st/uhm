import ActicaContactHosts
import ActicaBondMachine
set_option autoImplicit false

/-! The service law determines the previously free pair gap in units of
external stock. A reusable shared unit and a temporary deposit are controls. -/
namespace UHM.ContactCarrier
open ContactRow ContactSupply ContactField ContactOrder
open BondCell BondPress BondMachine

theorem reading (k : Nat) :
    BondWork.gap (load k) = difference (fee (device k)) vacant false true := by
  rw [signal]
  unfold BondWork.gap load
  split <;> omega

theorem identify {P : Type} [DecidableEq P] (a b : List P) (ha : a ≠ []) (hb : b ≠ []) :
    0 < BondWork.gap (load (seats a b)) ↔
       ∃ r, (∀ i ∈ a, i = r) ∧ (∀ j ∈ b, j = r) := by
  rw [reading,signal,← shared a b ha hb]
  split <;> simp [*]

/-- Each half-patch has the same host capacity, with no transfer of
hosts across halves. This is an endpoint lower bound. -/
theorem preparation (k : Nat) (h : k = 1) (x : Triple Patch) (fresh : Fresh x) :
    BondWork.block (load k) x + 1 ≤ BondWork.block (load k) (execute press x) := by
  have e : BondWork.gap (load k) = 1 := by rw [reading,signal,h]; rfl
  have a := BondWork.paid (load k) x fresh (by omega)
  rw [e] at a
  exact a

theorem supply {P : Type} [DecidableEq P] (a b : List P) (ha : a ≠ []) (hb : b ≠ [])
    (conflict : ∃ r, (∀ i ∈ a, i = r) ∧ (∀ j ∈ b, j = r))
    (xs : List (Triple Patch))
    (init : ∀ x ∈ xs, Equilibrated (load (seats a b)) x.1 ∧
      Equilibrated (load (seats a b)) x.2.1 ∧ Equilibrated (load (seats a b)) x.2.2)
    (p : Patch) (h : charge p = 2) (n : Nat) :
    output p (xs.map port) n = if n+1 < 2^(xs.length+1)
      then some (mode (ReturnQueue.q BondCapture.forward BondCapture.backward p n)) else none :=
  (from_bonds _ ((identify a b ha hb).mpr conflict) xs init p h).2 n

/-- One unit opens a common service for any positive number of requests.
Only the first activation takes it and only the last release returns it. -/
def sharedLoad (n : Nat) : Int := if n = 0 then 0 else 1

def common (x : State Bool) (i : Bool) : Row :=
  if x (!i) then (0,0) else if x i then (0,1) else (1,0)

def deposit (x : State Bool) (i : Bool) : Row :=
  if i && x false then (1,1) else (0,0)

private theorem decompose (x : State Bool) :
    x = fun i => if i then x true else x false := by
  funext i; cases i <;> rfl

theorem sharing :
    Reversible common ∧ Exact (fee common) (fun x => sharedLoad (count x)) ∧
    difference (fee common) vacant false true = -1 ∧ BondWork.gap sharedLoad = -1 := by
  refine ⟨?_,?_,rfl,rfl⟩
  · intro x i
    rw [decompose x]
    cases i <;> cases x true <;> cases x false <;> rfl
  intro x i
  rw [decompose x]
  cases i <;> cases x true <;> cases x false <;> rfl

theorem blockage :
    Reversible deposit ∧ Exact (fee deposit) (fun _ => 0) ∧
    (∀ x i, fee deposit x i = 0) ∧
    run deposit single 0 [true,false] = none ∧
    run deposit single 0 [false,true] = some (toggle (toggle single false) true,0) := by
  have h (x : State Bool) (i : Bool) : fee deposit x i = 0 := by
    unfold fee deposit
    split <;> rfl
  refine ⟨?_,fun x i => h x i,h,rfl,rfl⟩
  intro x i
  cases i <;> cases e : x false <;> simp [deposit,toggle,e]

/-- A zero-energy order preference can be reversed without changing the
fee of any single transition. Both tables are reversible. -/
def opposite (x : State Bool) (i : Bool) : Row :=
  if !i && !x true then (1,1) else (0,0)

theorem opposite_order :
    Reversible opposite ∧ fee opposite = fee deposit ∧
    run opposite single 0 [false,true] = none ∧
    run opposite single 0 [true,false] = some (toggle (toggle single true) false,0) := by
  refine ⟨?_,?_,rfl,rfl⟩
  · intro x i
    cases i <;> cases e : x true <;> simp [opposite,toggle,e]
  funext x i
  rw [blockage.2.2.1]
  unfold fee opposite
  split <;> rfl

end UHM.ContactCarrier
