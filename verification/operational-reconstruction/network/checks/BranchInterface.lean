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
