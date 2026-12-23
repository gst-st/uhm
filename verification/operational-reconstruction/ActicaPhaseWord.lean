import ActicaContactAlgebra
import ActicaPhaseMeter
set_option autoImplicit false

/-! Signed pulse counts are programs on a single active preparation.
No faithfulness of their integer indexing is assumed. An external
two-register mix is just two instances of the internal contact. -/
namespace UHM.PhaseWord
open ContactAlgebra BornChannel PhaseMeter
open OperationalNetwork.SevenReadout (G sq)

variable {X : Type} (C : Contact X) (p : X)

def copies (n : Nat) := Nat.repeat (C.op p) n C.z

def multiples : Int → X
  | .ofNat n => copies C p n
  | .negSucc n => C.inv (copies C p (n+1))

theorem zero : multiples C p 0 = C.z := rfl
theorem one : multiples C p 1 = p := C.right _

theorem next (n : Int) :
    multiples C p (n+1) = C.op p (multiples C p n) := by
  cases n with
  | ofNat n => rfl
  | negSucc n =>
    cases n with
    | zero =>
      change C.z = C.op p (C.inv (C.op p C.z))
      rw [C.right,C.cancel]
    | succ n =>
      let v := copies C p (n+1)
      change C.inv v = C.op p (C.inv (C.op p v))
      apply C.cancelLeft v
      rw [C.cancel,← C.assoc,C.comm v p,C.cancel]

theorem concatenate (x y : Int) :
    multiples C p (x+y) = C.op (multiples C p x) (multiples C p y) := by
  let P (k : Int) := multiples C p (k+y) = C.op (multiples C p k) (multiples C p y)
  have step (k : Int) : P (k+1) ↔ P k := by
    unfold P
    rw [show k+1+y=k+y+1 by omega,next,next,C.assoc]
    exact ⟨C.cancelLeft _ _ _,congrArg _⟩
  have base : P 0 := by unfold P; rw [zero,Int.zero_add,C.left]
  refine propagate P ⟨base,(step 0).mpr base⟩ ?_ x
  intro k mid
  have lo := step (k-1)
  rw [Int.sub_add_cancel] at lo
  exact ⟨fun _ => (step k).mpr mid,fun _ => lo.mp mid⟩

theorem opposite (x : Int) : C.inv (multiples C p x) = multiples C p (-x) := by
  apply C.cancelLeft (multiples C p x)
  rw [C.cancel,← concatenate,Int.add_right_neg,zero]

theorem high (x y : Int) :
    C.h (multiples C p x) (multiples C p y) = multiples C p (x+y) := by
  rw [C.sum,concatenate]

theorem low (x y : Int) :
    C.f (multiples C p x) (multiples C p y) = multiples C p (x-y) := by
  rw [C.difference,opposite,← concatenate,Int.sub_eq_add_neg]

def send (z : G) := (multiples C p z.re,multiples C p z.im)

def parallel (u v : X × X) : (X × X) × (X × X) :=
  ((C.h u.1 v.1,C.h u.2 v.2),(C.f u.1 v.1,C.f u.2 v.2))

theorem route (u v : G) :
    parallel C (send C p u) (send C p v) =
      (send C p (plus u v),send C p (minus u v)) := by
  simp only [parallel,send,high,low,plus,minus]

theorem word (z : G) :
    C.spin (send C p z).1 (send C p z).2 = send C p (turn z) := by
  rw [C.quarter]
  exact Prod.ext (opposite _ _ _) rfl

theorem fold (j : Bool) : C.mix (send C p (axis j)) = send C p (pair j) := by
  change (C.h (multiples C p _) (multiples C p _),
    C.f (multiples C p _) (multiples C p _)) = _
  rw [high,low]
  cases j <;> rfl

end UHM.PhaseWord
