import ActicaDivisionProbe
import ActicaAccessMinimum
import ActicaAccessWitness
set_option autoImplicit false

/-! A refusal is an observed result, not a failed refund. The controller
keeps each successful debit until unwinding the probe. A failed refund
is an explicit fault. No balance is reset on the basis of the verdict. -/
namespace UHM.DivisionDevice
open StockScale DivisionProbe
variable {Q : Type} [Add Q]

structure Debit (Q : Type) [Add Q] where
  take : Q → Q → Option Q
  exact : ∀ d x u, take d x = some u ↔ x = d+u

def test (D : Debit Q) : List Q → Q → Q → Option (Bool × Q × Q)
  | [], x, y => some (true,x,y)
  | d::w, x, y =>
    match D.take d x with
    | none => some (false,x,y)
    | some u =>
      match test D w u (d+y) with
      | none => none
      | some (ok,r,t) =>
        match D.take d t with
        | none => none
        | some v => some (ok,d+r,v)

variable [Zero Q] (s : Scale Q) (D : Debit Q)

def release (w : List Q) (x y : Q) : Option Q :=
  match test D w x 0,test D w y 0 with
  | some (true,r,_),some (true,t,_) => some (r+t)
  | some (true,r,_),some (false,_,_) => some r
  | some (false,_,_),some (true,t,_) => some t
  | _,_ => none

include s

theorem accounting (w : List Q) (x y : Q) :
    ∃ ok, test D w x y = some (ok,x,y) ∧ (ok = true ↔ Fits w.sum x) := by
  induction w generalizing x y with
  | nil => exact ⟨true,rfl,iff_of_true rfl ⟨x,(s.empty _).symm⟩⟩
  | cons d w ih =>
    rw [List.sum_cons]
    cases k : D.take d x with
    | none =>
      refine ⟨false,by rw [test,k],iff_of_false Bool.false_ne_true ?_⟩
      rintro ⟨t,e⟩
      have found := (D.exact d x (w.sum+t)).mpr (e.trans (s.assoc _ _ _))
      rw [k] at found
      contradiction
    | some u =>
      have e := (D.exact d x u).mp k
      obtain ⟨ok,f,h⟩ := ih u (d+y)
      have refund := (D.exact d (d+y) y).mpr rfl
      refine ⟨ok,?_,?_⟩
      · simp only [test,k,f,refund,e.symm]
      rw [h,e]
      exact ⟨fun le => s.add (s.refl _) le,s.subtract⟩

theorem correct (w : List Q) (x y z : Q) :
    release D w x y = some z ↔ Outcome w x y z := by
  obtain ⟨i,first,p⟩ := accounting s D w x 0
  obtain ⟨j,second,q⟩ := accounting s D w y 0
  unfold release Outcome
  rw [first,second,pays s (w:=w) rfl x,pays s (w:=w) rfl y,← p,← q]
  cases i <;> cases j <;> simp [eq_comm]

theorem noDrop {w : List Q} {c x y : Q} (e : x+y = c+c) (h : w.sum = c) :
    ∃ z, release D w x y = some z := by
  obtain ⟨z,k⟩ := total s e h
  exact ⟨z,(correct s D _ _ _ _).mpr k⟩

/-- Actual readout set for the two temporary accounts. -/
def Output (G : Q → Prop) (c z : Q) :=
  ∃ x y, DivisionAccess.Reach G false (c+c) x y ∧
    ∃ w : List Q, (∀ d ∈ w, G d) ∧ w.sum = c ∧ release D w x y = some z

theorem operational (G : Q → Prop) : Output D G = Probe G := by
  funext c z
  apply propext
  unfold Output Probe
  simp only [correct s D]

open MathFoundations.Autogeny.ActionObservation
open MathFoundations.Autogeny.ActionReflection (atWord)

theorem capacity {X A I Y : Type} {S : System X A I Y} {o : X} {a b : Q} {n : Nat}
    {G : Q → Prop} [DecidableEq Y] (repl : Replicates G b) (pa : a ≠ 0)
    (lim : NecessityReturn.Levels a b n)
    (cs : List A) (menu : ∀ i, i ∈ cs) (is : List I) (tests : ∀ i, i ∈ is) :
    DivisionContact.Transfer S o (Output D G) a b ↔
      Necessity.Size S o n ∧ ∀ p, ∃ w, atWord S o (p++w) = atWord S o [] := by
  rw [operational s D]
  exact DivisionProbe.capacity s repl pa lim cs menu is tests

def natural : Debit Nat where
  take d x := if d ≤ x then some (x-d) else none
  exact d x u := by
    split
    · rw [Option.some.injEq]
      constructor <;> intro <;> omega
    exact iff_of_false (by intro h; contradiction) (by omega)

end UHM.DivisionDevice
