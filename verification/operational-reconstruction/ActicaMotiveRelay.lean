import ActicaMotiveExposure
import ActicaOwnGoalPort
set_option autoImplicit false

/-! One contact. Verification of the emitted word and payment precede
the loss. A working region can run an arbitrary later experiment.
When both work we follow just one, never counting extra descendants. -/
namespace UHM.Motive
open NecessityBirth OwnGoal
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.Autopoiema

def produceAt (x word : Nat) (copy : Bool) : Option Slots :=
  if copy then issue x 2 none word else some (initial x)

def retrieve (e : Event) (copy : Bool) (s : Slots) : Option Nat :=
  if e.load ≤ balance e copy then
    (if e.here then s.1 else none).or (if e.there then s.2 else none)
  else none

def relay (e : Event) (copy : Bool) (x word : Nat) :=
  (produceAt x word copy).bind (retrieve e copy)

theorem paid (e : Event) (x word : Nat) (s : Slots)
    (h : produceAt x word true = some s) :
    AutopoiemaBirthCriterion device srcRegion copyRegion (initial x) (2 : Nat) ∧
    s = filled x ∧ word = x ∧
    device.resContent (initial x) srcRegion + (e.spare+2) =
    device.resContent s srcRegion + device.resContent s copyRegion +
      device.stepCost (initial x) (some word) (2 : Nat) + balance e true := by
  have ⟨_,_,w,b⟩ := (accepted x 2 none word s).mp h
  subst s
  refine ⟨birth _,rfl,w,?_⟩
  change 1 + (e.spare+2) = 1+1+1+e.spare
  omega

theorem transmitted (e : Event) (a : Bool) (x : Nat) :
    relay e a x x = if pass e a then some x else none := by
  have born := (accepted x 2 none x (filled x)).mpr ⟨rfl,rfl,rfl,rfl⟩
  obtain ⟨h,t,s,k⟩ := e
  cases a <;> cases h <;> cases t <;>
    simp [relay,produceAt,born,retrieve,pass,initial,filled,balance,Option.or]

theorem arrives (e : Event) (x word : Nat) :
    relay e true x word = some x ↔ word = x ∧ pass e true = true := by
  constructor
  · intro h
    have ok : (issue x 2 none word).isSome = true := by
      change (issue x 2 none word).bind (retrieve e true) = some x at h
      cases eq : issue x 2 none word with
      | none => rw [eq] at h; contradiction
      | some _ => rfl
    have w := ((openPort _ _ _ _).mp ok).2.2
    rw [w,transmitted] at h
    refine ⟨w,?_⟩
    split at h
    · assumption
    contradiction
  rintro ⟨rfl,h⟩
  rw [transmitted,ite_eq_left h]

variable {A I Y : Type} (S : System Nat A I Y)

/-- The responding system is chosen before the query. All later
actions and observations run on the returned description. -/
def answer (c : Option Nat) (w : List A) (i : I) :=
  c.map fun x => S.read i (run S w x)

theorem future (i₀ : I) (e : Event) (a : Bool) (x : Nat) :
    (∀ w i, answer S (relay e a x x) w i = some (S.read i (run S w x))) ↔
      pass e a = true := by
  rw [transmitted]
  cases pass e a
  · exact iff_of_false (fun all => (show none ≠ some (S.read i₀ x) from by intro e; contradiction) (all [] i₀)) Bool.false_ne_true
  exact iff_of_true (fun _ _ => rfl) rfl

/-- The surviving region must carry a working control, not just an
observable marker. The two continuations need not be known at birth. -/
theorem responsive (e : Event) (a : Bool) (x : Nat)
    (u v : List A) (i : I) (h : S.read i (run S u x) ≠ S.read i (run S v x)) :
    answer S (relay e a x x) u i ≠ answer S (relay e a x x) v i ↔ pass e a = true := by
  rw [transmitted]
  cases pass e a
  · exact iff_of_false (fun no => no rfl) Bool.false_ne_true
  exact iff_of_true (fun eq => h (Option.some.inj eq)) rfl

end UHM.Motive
