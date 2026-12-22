import ActicaScaleLaw
import ActicaEffectSource
import TraceSimple
set_option autoImplicit false

/-! Controls on the actual Actica and Autogeny interfaces. The
dynamics under test is a declared payload sector. Depth, idle and
the command flag are not silently added to its context alphabet. -/
namespace UHM.ActicaScale
open LawInterval ScaleTail ActicaEffectSource
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.Autopoiema
open ActicaCountermodels (source)

namespace Realization
variable {X O : Type} (D : Dynamics X) (org : X → O) (fixed : ∀ x, org (D.update x) = org x)

def cell : Cell (Option X) (Option O) where
  table := ⟨none,fun a x => match a,x with
    | some i,some j => some (D.act i j)
    | _,z => z,fun _ => rfl⟩
  move := Option.map D.update
  org := Option.map org
  keeps p := by cases p <;> simp [fixed]

local notation "R" => (cell D org fixed)

/-- Reproducing an organizational invariant in the actual cell does
not constrain the horizontal product. Every named pulse here is paid. -/
theorem embed [DecidableEq X] :
    SatAll13Act (source (R).actions) ∧ SatA5_inj (source (R).actions) ∧
    SatTEpsHom (source (R).actions) ∧ Nonempty (SelfReproCert (R).plant) ∧
    (∀ a x, (R).plant.prod ((R).seed (some x)).val (0,false,some a) 1 =
      some ((R).seed (some (D.act a x))).val) ∧
    (∀ x, (R).view (SelfTrace.update (R).cert ((R).seed (some x))) = some (D.update x)) := by
  obtain ⟨u,v,w,c⟩ := (R).joint
  exact ⟨u,v,w,c,fun a x => ((R).paid (0,false,some a) ((R).seed (some x))).1,
    fun x => (R).next _⟩

end Realization

namespace Examples

def parity : Dynamics Bool := ⟨Bool.xor,id⟩
def gate : Dynamics Bool := ⟨Bool.and,id⟩

theorem parityLatin : Latin parity := by
  have e (a : Bool) : perm (Bool.xor a) := by
    constructor
    · intro x y h
      cases a <;> cases x <;> cases y <;> first | rfl | contradiction
    · intro x
      exact ⟨Bool.xor a x,by cases a <;> cases x <;> rfl⟩
  exact ⟨e,fun x => by
    change perm (fun i => Bool.xor i x)
    have eq : (fun i => Bool.xor i x) = Bool.xor x := by
      funext i; cases x <;> cases i <;> rfl
    rw [eq]; exact e x,⟨fun _ _ h => h,fun x => ⟨x,rfl⟩⟩⟩

theorem parityCommon : Common (step parity) := by
  apply (idle .renew (show Function.Injective (step parity .renew) from fun _ _ h => h)).mpr
  intro a
  cases a with
  | renew => exact parityLatin.2.2.1
  | left i => exact (parityLatin.1 i).1
  | right j => exact (parityLatin.2.1 j).1

theorem gateConflict : ¬ Common (step gate) := by
  intro h
  have e := obstruction gate .renew (fun _ _ h => h) h (x := false) (y := true)
    ⟨[.left false],rfl⟩
  exact Bool.false_ne_true e

/-- Same strict interface, output organization, reproduction, resource
and carrier. Only the product changes. -/
theorem opposite :
    (SatAll13Act (source (Realization.cell parity id (fun _ => rfl)).actions) ∧
      Common (step parity)) ∧
    (SatAll13Act (source (Realization.cell gate id (fun _ => rfl)).actions) ∧
      ¬ Common (step gate)) :=
  ⟨⟨(Realization.embed parity id (fun _ => rfl)).1,parityCommon⟩,
   ⟨(Realization.embed gate id (fun _ => rfl)).1,gateConflict⟩⟩

/-- Even self-application as the update does not fix the width. -/
def punctured (k : Nat) : Dynamics (TraceSimple.Addr k) := ⟨TraceSimple.act,id⟩

theorem diagonal (k : Nat) :
    Latin (punctured k) ∧ ∀ x, (punctured k).update x = (punctured k).act x x := by
  have e (a : TraceSimple.Addr k) : perm (TraceSimple.act a) := by
    constructor
    · intro x y eq
      exact (TraceSimple.undo a x).symm.trans
        ((congrArg (TraceSimple.act a) eq).trans (TraceSimple.undo a y))
    · exact fun x => ⟨_,TraceSimple.undo a x⟩
  refine ⟨⟨e,?_,⟨fun _ _ h => h,fun x => ⟨x,rfl⟩⟩⟩,fun x => (TraceSimple.self x).symm⟩
  intro x
  change perm (fun a => TraceSimple.act a x)
  rw [show (fun a => TraceSimple.act a x) = TraceSimple.act x from
    funext (fun a => TraceSimple.comm a x)]
  exact e x

/-- Each first pulse selects one bit. Later pulses leave it alone. -/
def copy (b : Bool) (p : Bool × Bool) : Bool × Bool :=
  let v := if b then p.2 else p.1
  (v,v)

theorem copies (a : Bool) (w : List Bool) (x : Bool × Bool) :
    run copy (a::w) x = copy a x := by
  have h (b : Bool) : run copy w (b,b) = (b,b) := by
    induction w with
    | nil => rfl
    | cons c w ih => cases c <;> exact ih
  exact h _

theorem sameImage (a : Bool) (w : List Bool) (p : Bool × Bool) :
    (∃ x, run copy (a::w) x = p) ↔ p.1 = p.2 := by
  constructor
  · rintro ⟨x,rfl⟩
    rw [copies]; rfl
  · rcases p with ⟨x,y⟩
    intro e
    change x = y at e
    subst y
    exact ⟨(x,x),by rw [copies]; cases a <;> rfl⟩

theorem incompatible : ¬ Common copy := by
  intro h
  obtain ⟨n,e⟩ := h (x := (false,false)) (y := (false,true)) ⟨[false],rfl⟩
  have bad := e (true :: List.replicate n true) (by simp)
  rw [copies,copies] at bad
  exact Bool.false_ne_true (congrArg Prod.fst bad)

/-- Without a finite state bound, all individual pairs may coalesce
with no common finite horizon. -/
def decay (_ : Unit) (x : Nat) := x-1

theorem decays (w : List Unit) (x : Nat) : run decay w x = x-w.length := by
  induction w generalizing x with
  | nil => rfl
  | cons a w ih =>
    change run decay w (x-1) = _
    rw [ih,List.length_cons]; omega

theorem unbounded : Common decay ∧ ¬ ∃ n, Flat decay n := by
  have h (x y : Nat) : Tail decay x y := by
    refine ⟨x+y,fun w le => ?_⟩
    rw [decays,decays]; omega
  refine ⟨fun x y _ => h x y,?_⟩
  rintro ⟨n,u⟩
  have e := ((flat ()).mp u (List.replicate n ()) (by simp) 0 (n+1)).mpr (h _ _)
  rw [decays,decays,List.length_replicate] at e
  omega

end Examples
end UHM.ActicaScale
