import ActicaRegistration
import BellEcho
set_option autoImplicit false

/-! Both initial states enter the same counter after the first tick.
The counters are private. Every finite trial can recur even though
the initial distinction has actually been erased. -/
namespace UHM.ActicaBell.Unbounded
open MathFoundations.Autogeny.ActionObservation
open MathFoundations.Metatheory.DualActica13
open UHM.ActicaCountermodels
open OperationalNetwork Bell Echo Registration

def next (i : Nat) := if i < 2 then 2 else i+1

def board : Table Nat where
  idle := 0
  apply a i := if a = 0 then i else next i
  rest _ := rfl

def start (b : Bool) : Nat × Nat := (0, b.toNat)
def output (z : Nat × Nat) : Bool :=
  if z.2 < 2 then z.2 == 1 else flash (z.2-1)

def clock : System (Nat × Nat) Unit Unit Bool :=
  ⟨fun _ => ((source board).eval ((source board).ρ (0,1))).obj, fun _ => output⟩

theorem counter (b : Bool) (i : Nat) :
    Bell.orbit (clock.step ()) (i+1) (start b) = (0,i+2) := by
  induction i with
  | zero => cases b <;> rfl
  | succ i ih =>
    rw [Bell.orbit,ih]
    change (0,next (i+2)) = _
    unfold next
    rw [ite_eq_right (by omega)]

theorem emit (b : Bool) (i : Nat) :
    stream clock () output (start b) i = pulse b i := by
  cases i with
  | zero => cases b <;> rfl
  | succ i => simp [stream,output,counter,pulse]

private theorem future (w : List Unit) (x : Nat × Nat) (i : Nat) :
    run clock w (Bell.orbit (clock.step ()) i x) =
      Bell.orbit (clock.step ()) (i+w.length) x := by
  induction w generalizing i with
  | nil => rfl
  | cons a w ih =>
    cases a
    exact (ih (i+1)).trans (by rw [List.length_cons,show i+1+w.length = i+(w.length+1) by omega])

theorem recurrence (b : Bool) (n : Nat) : Again clock () (start b) n := by
  intro f obs
  obtain ⟨o,w,rfl⟩ := closure_has_word clock obs
  obtain ⟨d,large,t⟩ := repeatLater b (n+w.length)
  refine ⟨d-1,?_⟩
  apply Echo.agree
  intro i limit
  have r (j : Nat) : stream clock () (fun x => clock.read o (run clock w x)) (start b) j =
      pulse b (j+w.length) := by
    simp only [stream,future]
    exact emit b _
  rw [r,r,Nat.zero_add,Nat.sub_add_cancel (by omega),Nat.add_assoc]
  exact t _ (by omega)

theorem collision :
    SatAll13Act (source board) ∧ SatA5_inj (source board) ∧
    (∀ b n, Again clock () (start b) n) ∧
    ¬Equivalent clock (start false) (start true) ∧
    clock.step () (start false) = clock.step () (start true) ∧
    (∀ (n : Nat) (c : List (List Bool)),
      Fork.Covers All (stream clock () output (0,2)) n c → n < c.length) := by
  refine ⟨allThirteen _,injective _,recurrence,fun h => ?_,rfl,?_⟩
  · exact Bool.false_ne_true (h _ (Closure.seed ()))
  have e : stream clock () output (0,2) = tail := by
    funext i
    rw [← counter false 0,← Registration.shift,emit,pulse,Nat.add_comm]
    exact ite_eq_right (Nat.succ_ne_zero i)
  rw [e]
  exact fun _ _ h => unlimited h

#print axioms recurrence
#print axioms collision
end UHM.ActicaBell.Unbounded
