import ActicaBellControl
import BellReadback
set_option autoImplicit false

/-! Connect exact event replay, the actual Actica evaluator and the
future-equivalence test of Autogeny. No Born rule or operator calculus. -/
namespace UHM.ActicaBell
open OperationalNetwork Bell WordResponse Plane
open MathFoundations.Autogeny.ActionObservation
open MathFoundations.Metatheory.DualActica13
open UHM.ObservableMetric
variable {A B X Y E : Type}

def bin : Cell V where
  q := counter.read
  pulse b := [if b then (1,0) else (-1,0)]
  dyn := (readingEq.symm ▸ experiment : Experiment counter.read)
  erase := by
    rw [readingEq]
    exact ⟨rfl,fun i => rfl, fun i => by simp [reading,position,add,← Int.add_assoc]⟩
  live := by decide

theorem fromReplay (f : Cell E) (S : Actica13Sig) (h : SatA4 S)
    (name : A → S.C.Obj) (sensor : S.C.Obj → Int) (o : S.C.Obj)
    {C : Box} {D : Int} (fair : Fair C D) (a b : Bool → List A)
    (dynamics : Laws (declared S name sensor o))
    (observed : ∀ i, Replay f ⟨(actual S name sensor o).read,a i,b⟩ (C i)) :
    score C * score C ≤ 8*D*D := by
  have k := transfer S h name sensor o
  have dyn := derive (actual S name sensor o) (k ▸ dynamics)
  apply sourceBound S h name sensor o fair (fun _ => []) a b dynamics
  exact (checked dyn.toPairLaw).mpr fun i => (readback f dyn).mp (observed i)

theorem fromFutures (f : Cell E) (l : Lab X A) (r : Lab Y B) (p : Laws l) (q : Laws r)
    {C : Box} {D : Int} (fair : Fair C D) (a : List A) (b : Bool → List A)
    (u : List B) (v : Bool → List B)
    (lc : Replay f ⟨l.read,a,b⟩ (C false)) (rc : Replay f ⟨r.read,u,v⟩ (C true))
    (same : Equivalent (right ⟨l.read,a,b⟩ ⟨r.read,u,v⟩) (false,[]) (true,[])) :
    score C * score C ≤ 8*D*D := by
  have d := derive l p
  have e := derive r q
  have m := (readback f d).mp lc
  have n := (readback f e).mp rc
  exact tsirelson fair d e m n ((diagnostic (Row.calibrate _ d (fair.2 false) m)
    (Row.calibrate _ e (fair.2 true) n)).mp same)

theorem separateReplay (f : Cell E) (i : Bool) :
    Replay f (Switch.row i) (Counter.pr i) :=
  (readback f (Switch.localLaw i)).mpr (Switch.fitRow i)

#print axioms bin
#print axioms fromReplay
#print axioms fromFutures
#print axioms separateReplay
end UHM.ActicaBell
