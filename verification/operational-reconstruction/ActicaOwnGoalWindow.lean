import ActicaOwnGoalValue
import ActicaOwnGoalOrbit
set_option autoImplicit false

namespace UHM.OwnGoal
open IndividuationBus InternalValue

/-- All preparation budgets allowing a paid birth. The opportunity
includes the blank place and both units, independently of preparation. -/
def budgets (a : Cell) (x z : Nat) := window (pulse a) (ready a x) z

theorem missing (a : Cell) (x r z n : Nat) (slot : Option Nat)
    (short : slot ≠ none ∨ r ≠ 2) :
    ¬window (pulse a) (fun v => (issue x r slot (pulse a v)).isSome = true) z n := by
  rintro ⟨k,_,h⟩
  obtain ⟨blank,paid,_⟩ := (openPort _ _ _ _).mp h
  exact short.elim (fun e => e blank) (fun e => e paid)

theorem threshold (a : Cell) (x n : Nat) (hx : x < a.period) :
    budgets a x x n ↔ span a ≤ n+1 := by
  have sp := lengthPos a (Nat.zero_lt_of_lt hx)
  constructor
  · rintro ⟨k,le,h⟩
    exact Nat.le_trans (Nat.le_of_dvd (Nat.succ_pos k) ((nextPulse a x hx k).mp h))
      (Nat.succ_le_succ le)
  intro le
  refine ⟨span a - 1,by omega,(nextPulse a x hx _).mpr ?_⟩
  rw [Nat.sub_add_cancel sp]
  exact Nat.dvd_refl _

/-- Even if the original all-zero comparator was unreachable, the
precondition of the actual inherited production belongs to its orbit. -/
theorem accessible (a : Cell) (x z : Nat) (hx : x < a.period) (hz : z < a.period)
    (pg : 0 < a.gain) :
    (∃ n, budgets a x z n) ↔ z % divisor a = x % divisor a := by
  constructor
  · rintro ⟨_,k,_,ok⟩
    have eq := (writes a x _).mp ok
    change iterate (pulse a) z (k+1) = x at eq
    rw [iterPulse a z hz] at eq
    exact (conserved a z (k+1)).symm.trans (congrArg (· % divisor a) eq)
  intro fit
  obtain ⟨k,_,h⟩ := (possible a (Nat.zero_lt_of_lt hx) pg z x hz hx).mpr fit
  rw [← iterPulse a z hz] at h
  cases k with
  | zero =>
    change z = x at h
    subst z
    exact ⟨span a,(threshold a x _ hx).mpr (Nat.le_succ _)⟩
  | succ j => exact ⟨j,j,Nat.le_refl _,(writes a x _).mpr h⟩

def seek (a : Cell) (x : Nat) := pursue (pulse a) (ready a x)
def track (a : Cell) (x t : Nat) := iterate (seek a x) x t

theorem prepared (a : Cell) (x t : Nat) (hx : x < a.period) :
    ready a x (track a x t) ↔ span a ≤ t+1 :=
  (attain (pulse a) (ready a x) x t).trans (threshold a x t hx)

theorem bounded (a : Cell) (x t : Nat) (hx : x < a.period) :
    track a x t < a.period := by
  induction t with
  | zero => exact hx
  | succ t ih =>
    change seek a x (track a x t) < a.period
    unfold seek pursue
    split
    · exact ih
    exact Nat.mod_lt _ (Nat.zero_lt_of_lt hx)

/-- Compare the very same next pulse at different points of the
generated run. Cost means a shared limit on preparation opportunities. -/
theorem helps (a : Cell) (x t : Nat) (hx : x < a.period) :
    More (budgets a x (pulse a (track a x t))) (budgets a x (track a x t)) ↔
      t+1 < span a := by
  rw [budgets,budgets,advance,prepared a x t hx]
  refine ⟨fun h => Nat.lt_of_not_ge h.1,fun lt => ⟨Nat.not_le_of_gt lt,?_⟩⟩
  refine ⟨span a,(attain _ _ _ _).mp ?_⟩
  have cat (j : Nat) : iterate (seek a x) (track a x t) j = track a x (t+j) := by
    induction j with
    | zero => rfl
    | succ j ih => exact congrArg (seek a x) ih
  change ready a x (iterate (seek a x) (track a x t) (span a))
  rw [cat,prepared a x _ hx]
  omega

theorem hurts (a : Cell) (x t : Nat) (hx : x < a.period) :
    More (budgets a x (track a x t)) (budgets a x (pulse a (track a x t))) ↔
      span a ≤ t+1 ∧ 1 < span a := by
  rw [budgets,budgets,retreat]
  have p := lengthPos a (Nat.zero_lt_of_lt hx)
  have atHome : ready a x x ↔ span a = 1 :=
    (nextPulse a x hx 0).trans Nat.dvd_one
  constructor
  · rintro ⟨h,bad⟩
    rw [(writes _ _ _).mp h,atHome] at bad
    exact ⟨(prepared a x t hx).mp h,Nat.lt_of_le_of_ne p (Ne.symm bad)⟩
  rintro ⟨le,gt⟩
  have h := (prepared a x t hx).mpr le
  refine ⟨h,?_⟩
  rw [(writes _ _ _).mp h,atHome]
  exact Nat.ne_of_gt gt

end UHM.OwnGoal
