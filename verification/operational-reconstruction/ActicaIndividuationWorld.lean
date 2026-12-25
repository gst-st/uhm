import ActicaIndividuationOrigin
import ActicaIndividuationLimit
import ActicaAutonomyMod
set_option autoImplicit false

/-! One initial description and one paid production. Each following
self-application has access only to the two current emissions at the
channel, and to a local phase at each comparator. No target trajectory,
population of types, second input stream or clock schedule is supplied. -/
namespace UHM.IndividuationWorld
open NecessityBirth IndividuationBus IndividuationOrigin FreeLaw
open MathFoundations.Autogeny.Autopoiema

inductive State where
  | seed (s : Slots) (supply : Nat)
  | running (s : Slots) (p : Pair) (x : Phases)
  | refused

variable (act : Nat → Nat → Nat)

/-- Each recurrent step is one packet. A successful production hands
the original common reading to both new phases. -/
def interact : State → State → State
  | .seed a _, .seed s r =>
    match device.prodStep s (device.desc a) r with
    | none => .refused
    | some t =>
      match exchange act (record act s t) with
      | none => .refused
      | some p => .running t p (t.1.getD 0,t.2.getD 0)
  | .running _ p x, .running s q y =>
    let sum := p.1.gain * request 0 x.1 + p.2.gain * request 0 x.2
    .running s q (hear q.1 y.1 sum,hear q.2 y.2 sum)
  | _, _ => .refused

def generate (z : State) (k : Nat) :=
  iterate (fun w => (lift (interact act)).act w w) (embed z) k

def coupling (x : Nat) := tune (first act x) (second act x)

/-- Every accepted allocation has a real paid birth, a derived
pair, and equal starting phases. The converse includes every supply. -/
theorem allocation (s t : Slots) (r : Nat) (p : Pair) (v : Phases) :
    generate act (.seed s r) 1 = embed (.running t p v) ↔
    AutopoiemaBirthCriterion device srcRegion copyRegion s r ∧
    ∃ x, s = initial x ∧ t = filled x ∧ p = coupling act x ∧ v = (x,x) := by
  have start : generate act (.seed s r) 1 =
      embed (interact act (.seed s r) (.seed s r)) := rfl
  rw [start]
  constructor
  · intro h
    have z := Option.some.inj (congrArg Prod.snd h)
    rw [interact] at z
    split at z
    · contradiction
    rename_i out u
    obtain ⟨x,rfl,_,rfl,rfl⟩ := (production _ _ _ _).mp u
    change State.running (filled x) (coupling act x) (x,x) = .running t p v at z
    cases z
    exact ⟨birth x,x,rfl,rfl,rfl,rfl⟩
  rintro ⟨b,x,rfl,rfl,rfl,rfl⟩
  have k := ((birthIff _ _).mp b).2
  have eq : device.prodStep (initial x) (device.desc (initial x)) (2 : Nat) =
      some (filled x) := (production _ _ _ _).mpr ⟨x,rfl,rfl,rfl,rfl⟩
  rw [k,interact,eq]
  rfl

theorem execution (x : Nat) :
    Joint (lift (interact act)) ∧
    AutopoiemaBirthCriterion device srcRegion copyRegion (initial x) (2 : Nat) ∧
    mature act (initial x) 2 = some (coupling act x) ∧
    ∀ k, generate act (.seed (initial x) 2) (k+1) =
      embed (.running (filled x) (coupling act x)
        (iterate (regulate (coupling act x) (0,0)) (x,x) k)) := by
  refine ⟨liftJoint _,birth x,created act x,?_⟩
  intro k
  induction k with
  | zero => exact (allocation act _ _ _ _ _).mpr ⟨birth x,x,rfl,rfl,rfl,rfl⟩
  | succ k ih =>
    change (lift (interact act)).act (generate act (.seed (initial x) 2) (k+1))
      (generate act (.seed (initial x) 2) (k+1)) = _
    rw [ih]
    rfl

/-- A bridge to the one-button experiment. The controller here
actually performs feedback. Local there asks for a word to exist. -/
theorem bridge (x : Nat) (l : 1 < first act x) (r : 1 < second act x) :
    Full (coupling act x) ↔
    ReceiverFactors.Local (AutonomyClock.clock (first act x) (second act x)) 0 := by
  rw [coupling,tuned _ _ l r,AutonomyClock.independent _ _ (Nat.zero_lt_of_lt l)
    (Nat.zero_lt_of_lt r)]

theorem distinct (x : Nat) (l : 1 < first act x) (r : 1 < second act x)
    (ok : Full (coupling act x)) : IndividuationTree.Variety act x id 3 := by
  apply (IndividuationTree.three act x id).mpr
  change first act x ≠ second act x
  have h := (tuned _ _ l r).mp ok
  intro eq
  rw [← eq,Nat.gcd_self] at h
  exact Nat.ne_of_gt l h

/-- Identical participation histories on both sides eliminate
the possibility of full control of nontrivial phases. -/
theorem erased (x : Nat) (live : 1 < act x x) :
    exchange act (filled x) = some (tune (act x x) (act x x)) ∧
    ¬ Full (tune (act x x) (act x x)) := by
  rw [tuned _ _ live live,Nat.gcd_self]
  exact ⟨rfl,Nat.ne_of_gt live⟩

end UHM.IndividuationWorld
