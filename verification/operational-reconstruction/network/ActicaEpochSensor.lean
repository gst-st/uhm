import ActicaEpochRing
import ActicaRetentionSensor
set_option autoImplicit false

/-! Compile every comparison of two occupied slots to a sweep of one
contact. An empty slot is a register tag and requires no probe. The
control may reuse the same object because the sweep restores it. -/
namespace OperationalNetwork.Actica.Temporal.Epoch
open Retention Sensor Wire Autonomy
variable {A R : Type} {G : Arena A} {lit : A → Bool} {key : R → A}

structure Contact (G : Arena A) (lit : A → Bool) (key : R → A) : Prop where
  separates : ∀ x y z, (Sensor.scan G lit (key x) (key y) z).1 = false ↔ x = y

namespace Contact

def compare (d : Contact G lit key) (z : A) : DecidableEq R := fun x y =>
  match h : (Sensor.scan G lit (key x) (key y) z).1 with
  | false => .isTrue ((d.separates x y z).mp h)
  | true => .isFalse fun eq => Bool.noConfusion (h.symm.trans ((d.separates x y z).mpr eq))

theorem reuse (z : A) (x y : R) : (Sensor.scan G lit (key x) (key y) z).2 = z :=
  restored ..

def device (d : Contact G lit key) (z : A) (w : Nat) (test : Nat → Bool) :=
  @window R (d.compare z) w test

theorem agrees [eq : DecidableEq R] (d : Contact G lit key) (z : A) (w : Nat)
    (test : Nat → Bool) : d.device z w test = window w test := by
  have unique : d.compare z = eq := funext fun _ => funext fun _ => Subsingleton.elim _ _
  unfold device
  rw [unique]

/-- No pre-existing decision procedure on the alphabet is required. -/
theorem realize {X I : Type} [DecidableEq X] (d : Contact G lit key) (z : A)
    (O : Opening I X R) (event : X → Bool) (states : List X) (full : ∀ x, x ∈ states)
    (lines : List I) (all : ∀ i, i ∈ lines) :
    (∃ (S : Type) (D : Detector R S), D.Blind ∧ ∃ b, D.Settles O event b) ↔
      ∃ test, (d.device z (bound states+1) test).Settles O event (bound states) := by
  letI : DecidableEq R := d.compare z
  constructor
  · intro ok
    have sep := (realizableIff O event states full lines all).mp ok
    exact ⟨_,compile O event states full lines all _ sep⟩
  rintro ⟨test,yes⟩
  exact ⟨List R,d.device z (bound states+1) test,anonymous _ _,_,yes⟩
end Contact

def pin (b : Bool) : Triangle.A := (b,0)

theorem trianglePin : Contact Triangle.G Example.contact pin := by
  refine ⟨fun x y z => ?_⟩
  rw [Example.resolves]
  exact ⟨fun h => congrArg Prod.fst h,fun h => congrArg pin h⟩

def instrument (z : Triangle.A) := trianglePin.device z 3 (fun c => decide (c = 3))

theorem originFromContact (z : Triangle.A) (flip : Site → Bool) :
    (instrument z).Settles (lamps flip) origin 2 := by
  rw [instrument,trianglePin.agrees]
  exact finds flip

theorem orderFromContact (z : Triangle.A) (flip : Site → Bool)
    (x : Ring) (live : x ≠ 0) (start : Site → Nat) (wait : Nat) :
    ∃ t ≥ wait, ∀ old,
      publish slots (profile (instrument z) (lamps flip) x start old (t+5)) = some [2,1,0] := by
  rw [instrument,trianglePin.agrees]
  exact recoveredOrder flip x live start wait

#print axioms Contact.realize
#print axioms originFromContact
#print axioms orderFromContact
end OperationalNetwork.Actica.Temporal.Epoch
