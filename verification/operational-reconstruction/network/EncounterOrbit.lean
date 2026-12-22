import ContactFormation
set_option autoImplicit false

/-! A comparison on a generated component. No assumption about the
period, the number of points or a preselected separating panel. -/
namespace UHM.ContactTransport.Mirror

variable {X : Type} (p : Mirror X)

inductive Reaches (p : Mirror X) (x : X) : X → Prop where
  | start : Reaches p x x
  | left {y} : Reaches p x y → Reaches p x (p.A y)
  | right {y} : Reaches p x y → Reaches p x (p.B y)

def Spans (x : X) := ∀ y, p.Reaches x y

theorem flipB (i : Int) (x : X) : p.B (p.shift i x) = p.shift (-i) (p.B x) := by
  rw [← p.seedB,row,row,p.reflect,← p.add,Int.add_comm, p.add]

/-- A return at one point propagates in both directions, since
conjugating the transport by either seed reverses it. -/
theorem propagate (i : Int) {x : X} (fix : p.shift i x = x) {y : X}
    (path : p.Reaches x y) : p.shift i y = y := by
  induction path with
  | start => exact fix
  | @left z _ ih =>
    have e := p.reflect i z
    rw [ih] at e
    calc
      _ = p.shift i (p.shift (-i) (p.A z)) := congrArg (p.shift i) e
      _ = p.A z := by rw [← p.add,Int.add_right_neg,p.zero]
  | @right z _ ih =>
    have e := p.flipB i z
    rw [ih] at e
    calc
      _ = p.shift i (p.shift (-i) (p.B z)) := congrArg (p.shift i) e
      _ = p.B z := by rw [← p.add,Int.add_right_neg,p.zero]

theorem localTest (i j : Int) (x : X) :
    p.row i x = p.row j x ↔ p.shift (i-j) x = x := by
  constructor
  · intro same
    rw [← p.product,← same,p.square]
  · intro fix
    rw [← p.product] at fix
    have h := congrArg (p.row i) fix
    rw [p.square] at h
    exact h.symm

theorem component (i j : Int) (x : X) :
    p.row i x = p.row j x ↔ ∀ y, p.Reaches x y → p.row i y = p.row j y :=
  ⟨fun same _ h => (p.localTest _ _ _).mpr (p.propagate _ ((p.localTest _ _ _).mp same) h),
   fun all => all x .start⟩

theorem separates (i j : Int) {x : X} (all : p.Spans x) :
    p.row i x = p.row j x ↔ p.row i = p.row j :=
  ⟨fun one => funext fun y => (p.component i j x).mp one y (all y),fun e => congrFun e _⟩

/-- One packet, launched one composite step ahead. Each subsequent
round advances it two more steps. The launch address never changes. -/
def flight (x : X) (n : Nat) := Nat.repeat (p.step ∘ p.step) n (p.step x)

theorem route (x : X) (n : Nat) :
    p.flight x n = p.shift (2*(n:Int)+1) x := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change p.step (p.step (p.flight x n)) = _
    rw [ih,show 2*((n+1:Nat):Int)+1=2*(n:Int)+1+1+1 by omega,← p.up,← p.up]

theorem returnTest (x : X) (n : Nat) :
    p.flight x n = x ↔ p.row (n+1) x = p.row (-(n:Int)) x := by
  rw [p.localTest,p.route,show (n:Int)+1- -n=2*(n:Int)+1 by omega]

/-- The two opposite headings can alternatively be moved one step
each. Their meeting has the same time, without comparing functions. -/
theorem meeting (x : X) (n : Nat) :
    p.shift (n+1) x = p.shift (-(n:Int)) x ↔ p.flight x n = x := by
  rw [p.route]
  constructor
  · intro h
    rw [show 2*(n:Int)+1=(n:Int)+(n+1) by omega,p.add,h,← p.add,Int.add_right_neg,p.zero]
  · intro h
    rw [show (n:Int)+1= - (n:Int)+(2*n+1) by omega,p.add,h]

end UHM.ContactTransport.Mirror

namespace UHM.ContactTransport.Encounter
open Recipe
variable {X : Type} {L : X → X → X} {a b : X} (e : Encounter L a b)

theorem point (x : X) (n : Nat) : e.frame.flight x n = x ↔
    L (line L a b n).2 x = L (line L b a n).2 x := by
  rw [builds,builds]
  change _ ↔ L ((adjacent n).2.make _ _) x = L ((adjacent n).2.make _ _) x
  rw [(e.represent _).1,(e.represent _).2,(indices n).2,
    show 1-((n:Int)+1)= -(n:Int) by omega]
  exact e.frame.returnTest x n

theorem oneProbe {x : X} (span : e.frame.Spans x) (n : Nat) :
    e.frame.flight x n = x ↔ L (line L a b n).2 = L (line L b a n).2 := by
  rw [e.meet,e.frame.route]
  have eq : 2*(n:Int)+1 = ↑(2*n+1:Nat) := by omega
  rw [eq]
  exact ⟨fun h y => e.frame.propagate _ h (span y),fun h => h x⟩

end UHM.ContactTransport.Encounter
