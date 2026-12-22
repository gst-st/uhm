import ActicaEncounter
import OrbitSeparation
set_option autoImplicit false

/-! Autogeny of a feasible observation under the same action on
both outputs. The cost unit is one elementary application per port.
The certificate is not given a period or an equality of routes. -/
namespace UHM.ActicaOrbit
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.AutReal2 MathFoundations.Autogeny.Autopoiema
open ActicaContactFormation ContactTransport OrbitSupport OrbitImage

variable {X : Type} [DecidableEq X] (L : X → X → X)

structure Entry (X : Type) where
  first : X
  second : X
  actor : X
  mark : X
  probe : X

def present (r : Entry X) (a : X) : Entry X :=
  {r with mark := InquirySource.Loom.eval L a r.mark,
          probe := InquirySource.Loom.eval L a r.probe}

abbrev record : AutRealObj where
  S := Entry X
  P := X
  R := Nat
  O := X × X × X × Bool
  ev t r := some (present L r t)
  prod r t n := if 2 ≤ n then some (present L r t) else none
  desc := Entry.actor
  sem r := (r.first,r.second,r.actor,decide (r.mark = r.probe))
  Valid r := Seen L r.first r.second r.mark r.probe
  Goal r := r.mark = r.probe
  Admissible _ _ n := 2 ≤ n
  kappa _ _ _ := 2
  tau _ _ _ := 2
  Obs := X × X
  obs r := (r.mark,r.probe)
  baseTier := .linAct
  grade n := 2 ≤ n
  grade_mono h hm := Nat.le_trans hm h

theorem realization :
    SatAll13Act (source L) ∧ SatA5_inj (source L) ∧
    ∀ (r : Entry X) (t : X),
      (record L).prod r t 1 = none ∧
      (record L).prod r t 2 = some {r with mark := L t r.mark,probe := L t r.probe} :=
  ⟨(base L).1,(base L).2.1,fun _ _ => ⟨rfl,rfl⟩⟩

theorem feasible (c : SelfReproCert (record L)) : Closed L := by
  intro z s d x seen t
  let r := Entry.mk z s t d x
  have adm : 2 ≤ c.witnessRes r := c.admissible r seen
  obtain ⟨next,e,valid,_⟩ := c.defined_next r seen
  change (if 2 ≤ (c.witnessRes r : Nat) then some (present L r t) else none) = some next at e
  rw [ite_eq_left adm] at e
  cases Option.some.inj e
  exact valid

def reproduce (h : Closed L) (rev : Rows L) : SelfReproCert (record L) where
  witnessRes _ := 2
  admissible _ _ := Nat.le_refl _
  defined_next r v := by
    refine ⟨present L r r.actor,rfl,h _ _ _ _ v r.actor,?_⟩
    suffices decide (L r.actor r.mark = L r.actor r.probe) = decide (r.mark = r.probe)
      from congrArg (fun v => (r.first,r.second,r.actor,v)) this
    apply Bool.eq_iff_iff.mpr
    simp only [decide_eq_true_eq]
    exact ⟨fun u => (rev r.actor).1 u,congrArg (L r.actor)⟩

variable {L} (xs : List X) (full : ∀ x, x ∈ xs)

include xs full in
theorem exactRecord (mov : Active L) : Nonempty (SelfReproCert (record L)) ↔ Closed L :=
  ⟨fun ⟨c⟩ => feasible L c,fun h => ⟨reproduce L h (rows h xs full mov)⟩⟩

include xs full in
theorem branch (mov : Active L) :
    Nonempty (SelfReproCert (record L)) ↔ Repeats L ∨ Quiet L :=
  (exactRecord xs full mov).trans (sharp xs full mov)

include xs full in
theorem transition (mov : Active L) (order : OrderEffect L) :
    Nonempty (SelfReproCert (record L)) ↔ Repeats L :=
  (exactRecord xs full mov).trans (sourceTest xs full mov order)

variable {a b : X}

def Observable (L : X → X → X) (a b : X) :=
  Active L ∧ OrderEffect L ∧ Nonempty (SelfReproCert (record L)) ∧
  Connected (Bond L a b) ∧ Thin (Bond L a b)

include xs full in
theorem entrance (ne : a ≠ b) :
    Observable L a b ↔ Function.Injective L ∧ Generates L a b := by
  rw [OrbitSupport.complete xs full ne]
  exact ⟨fun ⟨m,o,c,h⟩ => ⟨m,o,(exactRecord xs full m).mp c,h⟩,
    fun ⟨m,o,c,h⟩ => ⟨m,o,(exactRecord xs full m).mpr c,h⟩⟩

include xs full in
theorem result (ne : a ≠ b) (obs : Observable L a b) :
    Function.Injective L ∧ Repeats L ∧ Nonempty (SelfReproCert (plant L)) ∧
    ∃ e : Encounter L a b, e.frame.Spans a ∧
      (∀ d, EncounterRecurrence.Returns (EncounterScan.turn e.frame) d) ∧
      (∀ z s, EncounterGeneration.Trial L e.twiceA e.twiceB z s) ∧
      ∃ m : Nat, 0 < m ∧ m % 2 = 1 ∧
        (∀ i j : Int, point e i = point e j ↔ i % m = j % m) ∧
        (∀ i j : Int, L (point e i) (point e j) = point e (2*i-j)) ∧
        Function.Injective (fun k : Fin m => point e k.val) ∧
        Function.Surjective (fun k : Fin m => point e k.val) := by
  obtain ⟨faith,e,span⟩ := (entrance xs full ne).mp obs
  obtain ⟨m,pos,odd,per⟩ := lengthLaw e span
  obtain ⟨inj,onto⟩ := periodSize e faith span pos per
  refine ⟨faith,returns xs full e.toLaw,
    ⟨certify L e.consistency⟩,e,span,EncounterScan.spin e.frame xs full,?_,
    m,pos,odd,?_,reflectPoint e (e.honest faith a),inj,onto⟩
  · intro z s
    have rev : Rows L := fun t => ⟨e.cancel t,e.onto t⟩
    exact (EncounterScan.component e.frame xs full (rowPair rev (z,s)) a).mpr
      (fun x _ => e.moves s z x)
  · intro i j
    rw [samePoint e span,per,Int.emod_eq_emod_iff_emod_sub_eq_zero,Int.dvd_iff_emod_eq_zero]

end UHM.ActicaOrbit
