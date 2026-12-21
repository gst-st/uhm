import ActicaLearningTrials
set_option autoImplicit false

/-! A pulse permits at most one use of the plant. Each round has
three reserved slots, even when a self-contact is unnecessary. -/
namespace UHM.LearningLoop
open MathFoundations.Autogeny.ActionObservation
open OperationalNetwork.Inquiry.Iteration
open Powered ReturnPort

/-- Use the record as a signal. Queries concern the original load, even
though that load may already have changed. -/
theorem reuse (w t b : Nat) (old : b < t) :
    refused b (after w t).count = refused b w := by
  apply Bool.eq_iff_iff.mpr
  rw [record,bit,bit]
  constructor <;> intro h <;> omega

/-- The stored value becomes the least handle that would move any
fresh copy of the original load, as soon as success has been seen. -/
theorem acquire (w t : Nat) (found : w < t) :
    let r := (after w t).count
    hit r w ≠ w ∧ ∀ b, hit b w ≠ w → r ≤ b := by
  rw [record,Nat.min_eq_right (Nat.le_of_lt found)]
  constructor
  · unfold hit
    rw [ite_eq_left (Nat.le_refl _)]
    exact Nat.succ_ne_self _
  intro b acts
  exact Nat.le_of_not_gt fun lt => acts (ite_eq_right (Nat.not_le_of_gt lt))

inductive Stage where
  | ready (x : State)
  | sensed (b s r : Nat) (prev refusal : Bool)
  | routed (b s r : Nat) (prev refusal : Bool)

open Stage

def advance : Stage → Stage
  | ready x => sensed x.handle (hit x.handle x.load) x.count x.prev (refused x.handle x.load)
  | sensed b s r p q => routed (if q then hit b b else b) s r p q
  | routed b s r p q => ready ⟨b,s,if q && p then hit r r else r,q⟩

theorem serializes (x : State) : advance (advance (advance (ready x))) = ready (tick x) := rfl

def machine : System Stage Stage Unit Stage := ⟨fun _ x => advance x,fun _ x => x⟩
def work : Work Stage := fun x r => if r = 0 then none else some (advance x)
theorem wired : Wired work machine := fun _ => ⟨rfl,rfl⟩

theorem slots (w n : Nat) :
    name machine.step (ready (start w)) (3*n) = ready (after w n) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [Nat.mul_succ,name,name,name,ih]
    rfl

theorem account (w n : Nat) (s : Body) :
    history work (ready (start w),s) (3*n) = (ready (after w (n*quota s)),s) := by
  rw [Powered.run wired,Nat.mul_assoc,slots]

def output (s : Body) (w n : Nat) : Nat :=
  match (history work (ready (start w),s) (3*n)).1 with
  | ready x => x.count
  | sensed _ _ r _ _ | routed _ _ r _ _ => r

theorem measured (s : Body) (w n : Nat) : output s w n = min (n*quota s) w := by
  unfold output
  rw [account]
  exact record _ _

/-- Every distinguishable pair is eventually distinguished permanently
at the aligned sampling points, precisely in the active window. -/
theorem sustained (s : Body) :
    (∀ w v, w ≠ v → ∃ k, ∀ n, k ≤ n → output s w n ≠ output s v n) ↔
    2 ≤ available s ∧ available s ≤ 4 := by
  rw [← covers]
  constructor
  · intro h
    obtain ⟨k,hk⟩ := h 0 1 (by decide)
    apply Nat.pos_of_ne_zero
    intro eq
    apply hk k (Nat.le_refl _)
    rw [measured,measured,eq,Nat.mul_zero]
    rfl
  intro pos w v ne
  refine ⟨max w v,fun n le => ?_⟩
  have en := Nat.le_mul_of_pos_right n pos
  rw [measured,measured]
  omega

end UHM.LearningLoop
