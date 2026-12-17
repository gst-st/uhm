import ActicaStart
import InquiryOrientation
import InquiryPhaseSpace
set_option autoImplicit false

/-! The two weight layers each carry one cyclic exchange repertoire.
Addresses below name exchanges of configurations. In contrast, the
construction of the fixed physical step uses four local contacts. -/
namespace UHM.InquirySource.WheelSource
open OperationalNetwork.Inquiry
open Wheel Orientation Start

abbrev Layer (r : Bool) := {z : Body // load z = sector r}

variable {r : Bool}

instance layerEq (r : Bool) : DecidableEq (Layer r) := fun x y =>
  if h : x.val = y.val then isTrue (Subtype.ext h)
  else isFalse (fun e => h (congrArg Subtype.val e))

def next (x : Layer r) : Layer r := ⟨tick x.val,(conserve x.val).trans x.property⟩
def prev (x : Layer r) : Layer r :=
  ⟨back x.val,by rw [← conserve, (inverse x.val).2,x.property]⟩

theorem left (x : Layer r) : prev (next x) = x := Subtype.ext (inverse x.val).1

theorem right (x : Layer r) : next (prev x) = x := Subtype.ext (inverse x.val).2

theorem different (x : Layer r) : next (next x) ≠ x :=
  fun h => long r _ x.property (congrArg Subtype.val h)

theorem project (x : Layer r) (n : Nat) :
    (Nat.repeat next n x).val = run n x.val := by
  induction n with
  | zero => rfl
  | succ n h => exact congrArg tick h

theorem whole (r : Bool) : Circuit (@next r) := by
  intro x y
  obtain ⟨i,_,hit⟩ := (Wheel.start r _).mp x.property
  obtain ⟨j,_,out⟩ := (orbit r _).mp y.property
  refine ⟨i+35*0+j,Subtype.ext ?_⟩
  rw [project,add,hit,out]

theorem same (r : Bool) : Start.Pair (@next r) :=
  paired ⟨fun _ _ h => (whole r).injective h,fun x => ⟨prev x,right x⟩⟩ different

theorem outcomes (x : Layer r) (n : Nat) :
    (Nat.repeat (Start.step (direct next)) n x).val = run n x.val ∧
    Nat.repeat (Start.step (shifted next)) n x = x := by
  obtain ⟨a,b⟩ := (same r).run x n
  exact ⟨(congrArg Subtype.val a).trans (project x n),b⟩

def indexed (p : Layer r → Layer r) (x : Layer r) := direct next (p x)

theorem test (p : Layer r → Layer r) (sep : Function.Injective p) (x : Layer r) :
    Circuit (Start.step (indexed p)) ↔
      Function.Injective (Start.step (indexed p)) ∧ Start.step (indexed p) x ≠ x :=
  autonomous_iff (whole r) left sep (fun _ => rfl) x
    (fun eq => different x ((congrArg next eq).trans eq))

theorem classify (p : Layer r → Layer r) (sep : Function.Injective p)
    (lossless : Function.Injective (Start.step (indexed p))) (x : Layer r) :
    Start.step (indexed p) = id ∨ Start.step (indexed p) = next ∨
      Start.step (indexed p) = prev :=
  trichotomy (whole r) left sep lossless (fun _ => rfl) x

/-- A single measurement in the calibrated direction rules out both
the identity and the global reversal. -/
theorem one_read (p : Layer r → Layer r) (sep : Function.Injective p)
    (lossless : Function.Injective (Start.step (indexed p))) (x : Layer r)
    (seen : Start.step (indexed p) x = next x) : Start.step (indexed p) = next := by
  rcases classify p sep lossless x with h|h|h
  · rw [h,id_eq] at seen
    exact False.elim (different x ((congrArg next seen.symm).trans seen.symm))
  · exact h
  · rw [h] at seen
    exact False.elim (different x ((congrArg next seen.symm).trans (right x)))

end UHM.InquirySource.WheelSource
