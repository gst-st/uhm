import ActicaDelayPair
import ActicaPhaseExperiment
set_option autoImplicit false

/-! A returning clock can pass the comparison laws. It cannot sustain
the exact, nonzero, unbounded calibration of a phase meter. -/
namespace UHM.DelayPair
open ContactObservation PhaseWord PhaseFrame
open MathFoundations.Autogeny.ActionObservation
variable {X : Type} (T : X → X) (o : X) [DecidableEq X]

/-- Commands do not expose the hidden program lengths. -/
theorem endpoints (p q : Pair) (a : atTick T o p.1 = atTick T o q.1)
    (b : atTick T o p.2 = atTick T o q.2) :
    Equivalent (lab T o).primitive p q := by
  intro f hf
  induction hf generalizing p q with
  | seed u =>
    have g := advance T o a u.1
    have h := advance T o b u.2
    change (if atTick T o (p.1+u.1) = atTick T o (p.2+u.2) then (1:Int) else 0) =
      if atTick T o (q.1+u.1) = atTick T o (q.2+u.2) then 1 else 0
    rw [g,h]
  | pullback c f hf ih =>
    obtain ⟨d,v⟩ := c
    cases d
    · apply ih (cross v p) (cross v q)
      · simpa only [cross,Nat.add_comm v.1] using advance T o b v.1
      · simpa only [cross,Nat.add_comm v.2] using advance T o a v.2
    · exact ih (cross p v) (cross q v) (advance T o a _) (advance T o b _)

local notation "L" => OneContact.Source.lab (lab T o)
def start := prepare L (1,0)

theorem pulses (t : (lab T o).Tested) (n : Nat) :
    copies ((lab T o).contact t) (start T o) n = prepare L (n,0) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change ((lab T o).contact t).op _ (copies _ _ n) = _
    rw [ih]
    change prepare L (1+(0+n),0) = prepare L (n+1,0)
    rw [Nat.zero_add,Nat.add_comm 1]

def Meters := ∃ (t : (lab T o).Tested) (r : Signal L × Signal L → Int),
  Calibrated ((lab T o).contact t) (start T o) r

theorem free (h : Meters T o) : Function.Injective (atTick T o) := by
  obtain ⟨t,r,_,_,b,_⟩ := h
  intro i j e
  have q : prepare L (i,0) = prepare L (j,0) :=
    Quotient.sound (((lab T o).sameFutures _ _).mpr (endpoints T o (i,0) (j,0) e rfl))
  rw [← pulses T o t,← pulses T o t] at q
  exact Int.ofNat_inj.mp (faithful _ _ _ b (Int.ofNat i) (Int.ofNat j) q)

/-- An unbounded count can be recovered from coincidence tests alone.
The lift is an existence result, not a bounded-time decoder. -/
def scale (f : Function.Injective (atTick T o)) : Signal L → Int :=
  Quotient.lift (fun p => (p.1 : Int) - p.2) (by
    intro p q h
    have e := (lab T o).sameFutures p q |>.mp h
    have v := (read T o p q (p.2,p.1) e).mp (congrArg _ (Nat.add_comm _ _))
    have eq : q.1+p.2 = q.2+p.1 := f v
    omega)

def norm (f : Function.Injective (atTick T o)) (q : Signal L × Signal L) :=
  scale T o f q.1 * scale T o f q.1 + scale T o f q.2 * scale T o f q.2

theorem coordinates (f : Function.Injective (atTick T o)) (t : (lab T o).Tested) (i : Int) :
    scale T o f (multiples ((lab T o).contact t) (start T o) i) = i := by
  cases i with
  | ofNat n =>
    change scale _ _ _ (copies _ _ n) = _
    rw [pulses]
    exact Int.sub_zero _
  | negSucc n =>
    rw [multiples,pulses]
    change ((0+0 : Nat) : Int) - ((0+(n+1) : Nat) : Int) = _
    omega

theorem exactScale : Meters T o ↔ Function.Injective (atTick T o) := by
  refine ⟨free T o,fun f => ?_⟩
  have t := (criterion T o).mpr (fun i j e => congrArg _ (Nat.succ.inj (f e)))
  refine ⟨t,norm T o f,(exactTest _ _ _).mpr ⟨1,by decide,fun z => ?_⟩⟩
  simp only [reading,send,norm,coordinates,Int.one_mul]
  rfl

theorem cyclic : (lab Bool.not true).Tested ∧ ¬ Meters Bool.not true := by
  constructor
  · apply (criterion _ _).mpr
    intro i j e
    have q : (!(atTick Bool.not true i)) = (!(atTick Bool.not true j)) := e
    simpa only [Bool.not_not] using congrArg Bool.not q
  · intro h
    exact (by decide : (0 : Nat) ≠ 2) (free _ _ h rfl)

end UHM.DelayPair
