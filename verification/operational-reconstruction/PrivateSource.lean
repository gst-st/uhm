import PrivateObservation
import SelectionControls
set_option autoImplicit false

/-! Two independent private protocols. The first uses only a measured
disagreement and a stream of successful commands. The second works from
any preparation by permitting attempts. Neither reads another sensor. -/
namespace UHM.PrivateSource
open UHM.EndogenousActions UHM.FreeLayer UHM.GeneratedClosure UHM.DualNovelty
open UHM.OrderOrganization UHM.SuccessfulMemory UHM.PrivateObservation
open UHM.EndogenousExamples UHM.SelectionControls
open MathFoundations.Autogeny.ActionObservation
open MathFoundations.Metatheory.DualActica13
open OperationalNetwork.Refusal

variable {X : Type} {m : X → X → X} {x y p q : X}

def Moves (m : X → X → X) : List X → X → Prop
  | [], _ => True
  | u :: w, x => u ≠ x ∧ Moves m w (m u x)

theorem availability [DecidableEq X] (law : Laws m) (x y : X) :
    (∀ u, m u x ≠ x ↔ m u y ≠ y) ↔ x = y := by
  refine ⟨fun eq => ?_,by rintro rfl u; exact Iff.rfl⟩
  exact law.faithful x y y ((Decidable.not_not.mp (mt (eq x).mpr (fun h => h (law.self x)))).trans
    (law.self y).symm)

variable [DecidableEq X] (c : Census X) (law : Laws m) (diff : p ≠ q)

def forecastSuccess (c : Census X) (m : X → X → X) (l : List X) :
    (X → Bool) → List X → List Bool
  | mem, [] => [c.states.any mem]
  | mem, u :: w => c.states.any mem :: forecastSuccess c m l (tick c m l u mem) w

include c law diff in
theorem fromDisagreement (start : agree m p q x = false) (w : List X) (ok : Moves m w x) :
    forecastSuccess c m (history c m [p,q]) (fun _ => false) w =
      trace m (agree m p q) w x := by
  obtain ⟨d,h,a⟩ := derive c law
  let L := history c m [p,q]
  have st : Stage m L := (generated c d h a [p,q]).1
  have old : x ∈ L := Decidable.byContradiction fun far =>
    Bool.false_ne_true (start.symm.trans ((outsideIff c law diff _).mpr far))
  have zero : (fun _ : X => false) = code c m L x := by
    funext u
    by_cases hu : u ∈ L
    · simp [SuccessfulMemory.code,hu]
    simp [SuccessfulMemory.code,hu,(testSpec c d h a st hu).2.1 x old]
  rw [zero]
  clear start old zero
  have read (y : X) : c.states.any (code c m L y) = agree m p q y := by
    rw [reads c law st,comparison c law diff]
  induction w generalizing x with
  | nil => rw [forecastSuccess,trace,read]
  | cons u w ih =>
    rw [forecastSuccess,trace,read,update c law st u x ok.1,ih ok.2]

/-- All distinct comparators can listen to the same fixed experiment,
each with its own private record. The failure of bit-only updating
occurs on the very same sources that satisfy the thirteen act clauses. -/
theorem widerSource {k : Nat} (large : 4 ≤ k) :
    SatAll13Act (ActicaCountermodels.source (ActicaRealization.table (@step k))) ∧
    Count (Point k) (2^k - 1) ∧
    ∀ p q : Point k, p ≠ q →
      let f := agree step p q
      let s := schedule (census k)
      let O := UHM.UniversalProbe.observe step f
      ¬ Predicts step f ∧
      (∀ x y, Equivalent O x y ↔ x = y) ∧
      (∀ x, run O s x = x ∧ identify (census k) step f (trace step f s x) = some x ∧
        ∀ w, forecast (census k) step f (trace step f s x) w = some (trace step f w x)) ∧
      ∀ x, f x = false → ∀ w, Moves step w x →
        forecastSuccess (census k) step (history (census k) step [p,q]) (fun _ => false) w =
          trace step f w x := by
  obtain ⟨sat,_,_,_,_,_,_,_,no⟩ := VariationLimits.independence large
  refine ⟨sat,(size k _).mpr rfl,?_⟩
  intro p q ne
  let frame := laws (by omega) ne
  let c := census k
  obtain ⟨z,ok⟩ := (wider large ne).2.2.2 p q ne
  have varies : ∃ a b, agree step p q a ≠ agree step p q b := by
    refine ⟨p,z,fun eq => ?_⟩
    have miss := (outsideIff c frame ne p).mp (eq.trans ok)
    rw [line c frame ne] at miss
    exact miss (by simp)
  refine ⟨mt (sectorSize c frame ne ok).2.mp no,?_,?_,?_⟩
  · intro x y
    exact UniversalProbe.quotient c (direct k) (checks k) (active (by omega)) _ varies
  · intro x
    have back := restore (agree step p q) c frame (cycleWords c.states) x
    refine ⟨back,decodes _ c frame varies x,fun w => ?_⟩
    exact (predicts _ c frame varies x w).trans (congrArg (fun y => some (trace step
      (agree step p q) w y)) back)
  exact fun _ hx w moves => fromDisagreement c frame ne hx w moves

theorem fifteen : Count (Point 4) 15 ∧ (schedule (census 4)).length = 900 ∧
    SatAll13Act (ActicaCountermodels.source (ActicaRealization.table (@step 4))) ∧
    ¬ ComparisonAccess.Local (@step 4) := by
  have W := wider (show 4 ≤ 4 by decide) (show (0 : Point 4) ≠ 1 by decide)
  refine ⟨(size 4 _).mpr rfl,?_,W.1,W.2.1⟩
  rw [PrivateObservation.length]
  rfl

open Lean Elab Command in
run_cmd
  for decl in [``availability, ``fromDisagreement, ``widerSource, ``fifteen] do
    for ax in ← collectAxioms decl do
      unless [`propext, `Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"
#print axioms availability
#print axioms fromDisagreement
#print axioms widerSource
#print axioms fifteen
end UHM.PrivateSource
