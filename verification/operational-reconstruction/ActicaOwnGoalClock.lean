import ActicaOwnGoalSource
set_option autoImplicit false

namespace UHM.OwnGoal
open IndividuationBus NecessityBirth

/-- One common decision bit. True sends one pulse from *each* side
through the calibrated bus. False holds both phases. A deadline may
even be known to whoever chooses the entire common word. -/
def togetherStep (p : Pair) (z : Phases) := packet p z 1 1

abbrev success (p : Pair) (x : Nat) (z : Phases) :=
  (release p x x z).1.isSome = true ∧ (release p x x z).2.isSome = true

def synchronous (p : Pair) (x n : Nat) :=
  ∃ w : List Bool, w.length = n ∧ success p x (play (togetherStep p) w (x,x))

theorem synchronized (p : Pair) (quiet : Private p) (x k : Nat)
    (start : valid p (x,x)) :
    success p x (iterate (togetherStep p) (x,x) k) ↔
      Nat.lcm (span p.1) (span p.2) ∣ k+1 := by
  have step (j : Nat) : iterate (togetherStep p) (x,x) j =
      (iterate (pulse p.1) x j,iterate (pulse p.2) x j) := by
    induction j with
    | zero => rfl
    | succ j ih => rw [iterate,ih,togetherStep,quiet]; rfl
  rw [step,success,release,quiet]
  rw [Nat.lcm_dvd_iff]
  exact and_congr (nextPulse p.1 x start.1 _) (nextPulse p.2 x start.2 _)

/-- Waiting, arbitrary memory and even advance knowledge of the
deadline cannot get a common binary word past the first joint return. -/
theorem sharedDeadline (p : Pair) (quiet : Private p) (x n : Nat)
    (start : valid p (x,x)) :
    synchronous p x n ↔ Nat.lcm (span p.1) (span p.2) ≤ n+1 := by
  have l := lengthPos p.1 (Nat.zero_lt_of_lt start.1)
  have r := lengthPos p.2 (Nat.zero_lt_of_lt start.2)
  have pos := Nat.lcm_pos l r
  rw [synchronous,← schedules (togetherStep p) (success p x) (x,x) n,
    attain (togetherStep p) (success p x) (x,x) n]
  constructor
  · rintro ⟨k,le,h⟩
    exact Nat.le_trans (Nat.le_of_dvd (Nat.succ_pos k)
      ((synchronized p quiet x k start).mp h)) (Nat.succ_le_succ le)
  intro le
  refine ⟨Nat.lcm (span p.1) (span p.2) - 1,by omega,
    (synchronized p quiet x _ start).mpr ?_⟩
  rw [Nat.sub_add_cancel pos]
  exact Nat.dvd_refl _

/-- Calibration cancels the common factor exactly once. -/
theorem product (m n : Nat) (pm : 0 < m) :
    let p := tune m n
    Nat.lcm (span p.1) (span p.2) = span p.1 * span p.2 := by
  dsimp only
  rw [residual]
  apply Nat.lcm_eq_mul_iff.mpr
  right; right
  change Nat.gcd (m / Nat.gcd m n) (n / Nat.gcd n m) = 1
  rw [Nat.gcd_comm n m]
  exact Nat.gcd_div_gcd_div_gcd_of_pos_left pm

/-- Counts include the last pulse, which is used for production.
Both policies have the same deadline and the very same two ports. -/
theorem comparison (m n x t : Nat) (left : x < m) (right : x < n) :
    let p := tune m n
    (synchronous p x t ↔ span p.1 * span p.2 ≤ t+1) ∧
    (release p x x (phasesAt p x t) = (some (filled x),some (filled x)) ↔
      max (span p.1) (span p.2) ≤ t+1) := by
  have start : valid (tune m n) (x,x) := ⟨left,right⟩
  exact ⟨(sharedDeadline _ (privateTune m n) x t start).trans
    (by rw [product m n (Nat.zero_lt_of_lt left)]),both _ (privateTune m n) x t start⟩

end UHM.OwnGoal
