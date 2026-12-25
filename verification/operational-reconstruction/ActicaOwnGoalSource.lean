import ActicaOwnGoalWindow
import ActicaIndividuationOutcome
set_option autoImplicit false

namespace UHM.OwnGoal
open IndividuationBus IndividuationWorld NecessityBirth FreeLaw
open MathFoundations.Autogeny.Autopoiema

/-- An internal preview of the actual port. Neither an external
set point nor the orbit length occurs in this action. -/
def signal (a : Cell) (x z : Nat) := if ready a x z then 0 else 1

theorem localStep (a : Cell) (x z : Nat) (vz : z < a.period) :
    response a z (signal a x z) = seek a x z := by
  unfold signal seek pursue
  split
  · exact (show (z + a.gain*0) % a.period = z by
      rw [Nat.mul_zero,Nat.add_zero,Nat.mod_eq_of_lt vz])
  rfl

/-- Preserve the exact birth and calibration. Only active senders
change their policy. Each uses its own retained description.
In particular there is no lower-level request for phase zero. -/
def interactWithPort (op : Nat → Nat → Nat) : State → State → State
  | .seed a b, .seed s r => interact op (.seed a b) (.seed s r)
  | .running (some u,some v) p z, .running s q y =>
    let total := p.1.gain * signal p.1 u z.1 + p.2.gain * signal p.2 v z.2
    .running s q (hear q.1 y.1 total,hear q.2 y.2 total)
  | _, _ => .refused

def unfoldSource (op : Nat → Nat → Nat) (source : State) (k : Nat) :=
  iterate (fun w => (lift (interactWithPort op)).act w w) (embed source) k

theorem allocated (op : Nat → Nat → Nat) (s t : Slots) (r : Nat) (p : Pair) (v : Phases) :
    unfoldSource op (.seed s r) 1 = embed (.running t p v) ↔
    AutopoiemaBirthCriterion device srcRegion copyRegion s r ∧
    ∃ x, s = initial x ∧ t = filled x ∧ p = coupling op x ∧ v = (x,x) :=
  allocation op s t r p v

def phasesAt (p : Pair) (x t : Nat) := (track p.1 x t,track p.2 x t)

theorem source (op : Nat → Nat → Nat) (x : Nat) (p : Pair)
    (cal : p = coupling op x) (start : valid p (x,x)) :
    Joint (lift (interactWithPort op)) ∧
    AutopoiemaBirthCriterion device srcRegion copyRegion (initial x) (2 : Nat) ∧
    ∀ t, unfoldSource op (.seed (initial x) 2) (t+1) =
      embed (.running (filled x) p (phasesAt p x t)) := by
  have quiet : Private p := cal.symm ▸ privateTune _ _
  refine ⟨liftJoint _,birth x,?_⟩
  intro t
  induction t with
  | zero => exact (allocated op _ _ _ _ _).mpr ⟨birth x,x,rfl,rfl,cal,rfl⟩
  | succ t ih =>
    rw [unfoldSource,iterate]
    rw [unfoldSource] at ih
    rw [ih]
    change embed (State.running (filled x) p
      (packet p (phasesAt p x t) (signal p.1 x (track p.1 x t))
        (signal p.2 x (track p.2 x t)))) = _
    rw [quiet,phasesAt]
    dsimp only
    rw [localStep _ _ _ (bounded _ _ _ start.1),localStep _ _ _ (bounded _ _ _ start.2)]
    rfl

/-- At the time being tested each port has its own fresh blank and
payment. The joint physical packet writes both actual words. -/
def release (p : Pair) (x y : Nat) (z : Phases) :=
  let w := packet p z 1 1
  (issue x 2 none w.1, issue y 2 none w.2)

theorem releaseIff (p : Pair) (quiet : Private p) (x y : Nat) (z : Phases) :
    release p x y z = (some (filled x),some (filled y)) ↔
      ready p.1 x z.1 ∧ ready p.2 y z.2 := by
  unfold release
  rw [quiet,writes,writes]
  dsimp only
  constructor
  · intro h
    have eq := Prod.mk.inj h
    exact ⟨((accepted x 2 none _ _).mp eq.1).2.2.1,
      ((accepted y 2 none _ _).mp eq.2).2.2.1⟩
  rintro ⟨l,r⟩
  exact Prod.ext ((accepted _ _ _ _ _).mpr ⟨rfl,rfl,l,rfl⟩)
    ((accepted _ _ _ _ _).mpr ⟨rfl,rfl,r,rfl⟩)

theorem both (p : Pair) (quiet : Private p) (x t : Nat) (start : valid p (x,x)) :
    release p x x (phasesAt p x t) = (some (filled x),some (filled x)) ↔
      max (span p.1) (span p.2) ≤ t+1 := by
  rw [releaseIff p quiet,phasesAt]
  exact (and_congr (prepared p.1 x t start.1) (prepared p.2 x t start.2)).trans
    Nat.max_le.symm


end UHM.OwnGoal
