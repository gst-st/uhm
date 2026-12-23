import ActicaBranchClass
import ActicaSymmetry
set_option autoImplicit false

/-! The actual contact grant factors through the first-difference
selector from Diakrisis. Neither stock counts nor a winner label
are supplied to the two-port sensor. -/
namespace UHM.BranchInterface
open Diakrisis.ActicaSymmetry Diakrisis.ActicaSymmetry.Branch
open MathFoundations.Autogeny.ActionObservation BranchDriver BranchExecution ContactBalance

def sense : System (Stock × Bool) Bool Unit Bool :=
  ⟨fun b x => (x.1,b),fun _ x =>
    if x.2 then decide (x.1.left < x.1.right) else decide (x.1.right < x.1.left)⟩

def query : Probe (Stock × Bool) Bool Unit Bool := .read () [true] id

def signal (s : Stock) := log sense exchangeBits [query] (s,false)

theorem sequential (s : Stock) :
    signal s = [(sense.read () (run sense [true] (s,false)),
        sense.read () (run sense [true,false] (s,false)))] := rfl

theorem agrees (s : Stock) : first (signal s) = pick s := by
  change first [(decide (s.left < s.right),decide (s.right < s.left))] = _
  by_cases a : s.left < s.right
  · simp [a,show ¬s.right < s.left by omega,first,pick]
  by_cases b : s.right < s.left
  · simp [a,b,first,pick]
  simp [a,b,first,pick]

theorem obstructed (s : Stock) : (signal s).map Prod.swap = signal s ↔ mirror s = s := by
  rw [← firstFixed,agrees,tie]

theorem actual (s : Stock) (t : Plan) (lag : Nat) (p : t.pending ≠ []) :
    self lag (some (s,t)) =
      (first (signal s)).map (fun b => (advance lag s,grant b t)) := by
  rw [agrees]
  cases a : pick s with
  | some b => exact (stepSelf lag s t b a p).1
  | none =>
    change resolve lag (some (s,t)) (some (s,t)) = none
    simp [resolve,a]

end UHM.BranchInterface

namespace UHM.FirstDistinction
open Diakrisis.ActicaSymmetry.Genesis ActicaCountermodels
open FreeLaw (lift embed Joint)
open MathFoundations.Metatheory.Diakrisis13
open MathFoundations.Autogeny.ActionObservation

def gate (b y : Bool) := b && !y

/-- Even the designated mathematical anchor need not manufacture the
very activation that changes it. The same witness realizes A-6 through
A-8. It is an available object in the source, outside the one-input closure. -/
theorem anchor {X : Type} (op : X → X → X) :
    let S := lift op
    let e : Nat × Option X := (0,none)
    let A : Nat × Option X := (1,none)
    Joint S ∧ S.IsAnchor e ∧ FreeLaw.Common S A ∧
    (∀ t, eval S.act e t = e) ∧
    ¬ ObjEquiv S.EndCat (S.ρ ((S.eval A).obj e)) (S.ρ e) := by
  refine ⟨FreeLaw.liftJoint op,rfl,FreeLaw.vertical _,(rigidity _ _).mpr rfl,fun h => ?_⟩
  exact Nat.one_ne_zero (congrArg Prod.fst ((equivalentLevel _ _).mp h))

/-- A single thirteen-condition source. Each of its two local
preparations is active and each command changes the same test object
even up to equivalence of realizations. -/
theorem active : Joint (lift gate) ∧
    ∀ b, (lift gate).IsA ((lift gate).ρ (embed b)) ∧
      ¬ ObjEquiv (lift gate).EndCat
        ((lift gate).ρ ((lift gate).act (embed b) (embed true)))
        ((lift gate).ρ (embed true)) := by
  refine ⟨FreeLaw.liftJoint gate,fun b =>
    ⟨(ActicaRealization.realized gate).2.2.1 b,fun e => ?_⟩⟩
  have bad : embed (gate b true) = embed true := (equivalentLevel _ _).mp e
  cases b <;> contradiction

/-- The initial object is all that changes. The readout is an
existing fixed-point probe of the full action system. -/
def probe := (full (ActicaRealization.table gate)).read (embed false)

theorem dichotomy (b : Bool) :
    ((∃ t, eval (lift gate).act (embed b) t ≠ embed b) ↔ b = true) ∧
    ((∃ t, probe (eval (lift gate).act (embed b) t) ≠ probe (embed b)) ↔ b = true) := by
  have e : (lift gate).act (embed b) (embed b) = embed false := by cases b <;> rfl
  constructor
  · rw [structural,e]
    cases b <;> decide
  · rw [visible]
    constructor
    · rintro ⟨w,sep⟩
      cases b with
      | false => exact False.elim (sep rfl)
      | true => rfl
    · rintro rfl
      exact ⟨[],by decide⟩

end UHM.FirstDistinction
