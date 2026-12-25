import ActicaIndividuationLinear
import ActicaIndividuationBus
set_option autoImplicit false

/-! The inherited description is the required reading *after* one
emission. Its unique preimage is the local phase from which to emit. -/
namespace UHM.OwnGoal
open IndividuationLinear IndividuationBus

def back (a : Cell) (x : Nat) :=
  (x + (a.period - a.gain % a.period)) % a.period

theorem below (a : Cell) (x : Nat) (p : 0 < a.period) : back a x < a.period :=
  Nat.mod_lt _ p

theorem inverse (a : Cell) (x z : Nat) (hx : x < a.period) (hz : z < a.period) :
    response a z 1 = x ↔ z = back a x := by
  have h := Nat.sub_add_cancel (Nat.le_of_lt (Nat.mod_lt a.gain (show 0 < a.period by omega)))
  unfold response hear back
  rw [Nat.mul_one,← Nat.add_mod_mod]
  constructor
  · intro e
    rw [← e,Nat.mod_add_mod,Nat.add_assoc,Nat.add_comm (a.gain % a.period),h,
      Nat.add_mod_right,Nat.mod_eq_of_lt hz]
  intro e
  rw [e,Nat.mod_add_mod,Nat.add_assoc,h,Nat.add_mod_right,Nat.mod_eq_of_lt hx]

theorem fixed (a : Cell) (x : Nat) (hx : x < a.period) :
    back a x = x ↔ a.period ∣ a.gain := by
  rw [eq_comm,← inverse a x x hx hx]
  unfold response hear
  rw [Nat.mul_one]
  constructor
  · intro e
    have h := congrArg (fun z => (a.period - x + z) % a.period) e
    rw [Nat.add_mod_mod,← Nat.add_assoc,Nat.sub_add_cancel (Nat.le_of_lt hx),
      Nat.add_mod_left,Nat.mod_self] at h
    exact Nat.dvd_of_mod_eq_zero h
  intro h
  rw [← Nat.add_mod_mod,Nat.mod_eq_zero_of_dvd h,Nat.add_zero,Nat.mod_eq_of_lt hx]

theorem backScale (k : Nat) (a : Cell) (x : Nat) :
    back ⟨k*a.period,k*a.gain⟩ (k*x) = k * back a x := by
  change (k*x + (k*a.period - k*a.gain % (k*a.period))) % (k*a.period) = _
  rw [Nat.mul_mod_mul_left,← Nat.mul_sub,← Nat.mul_add,Nat.mul_mod_mul_left]
  rfl

theorem linearScale (d x : Nat) :
    back ⟨older d x,younger d x⟩ x = x * back ⟨older d 1,younger d 1⟩ 1 ∧
    back ⟨younger d x,older d x⟩ x = x * back ⟨younger d 1,older d 1⟩ 1 := by
  obtain ⟨l,r⟩ := expanded d x
  obtain ⟨a,b⟩ := expanded d 1
  rw [l,r,a,b,Nat.mul_comm _ x,Nat.mul_comm (2*d+1) x]
  simp only [Nat.mul_one]
  constructor
  · simpa only [Nat.mul_one] using backScale x ⟨d*d+d+1,2*d+1⟩ 1
  simpa only [Nat.mul_one] using backScale x ⟨2*d+1,d*d+d+1⟩ 1

private theorem separateUnit (d : Nat) (pd : 1 < d) :
    back ⟨older d 1,younger d 1⟩ 1 ≠ back ⟨younger d 1,older d 1⟩ 1 := by
  by_cases two : d = 2
  · subst d
    decide
  obtain ⟨l,r⟩ := expanded d 1
  rw [l,r,Nat.mul_one,Nat.mul_one]
  let m := d*d+d+1
  let n := 2*d+1
  have bound : 2*n ≤ 1+m := by
    have := Nat.mul_le_mul_right d (show 3 ≤ d by omega)
    unfold n m
    omega
  have big : 1 < n := by unfold n; omega
  have left : back ⟨m,n⟩ 1 = 1+(m-n) := by
    change (1+(m-n%m))%m = _
    rw [Nat.mod_eq_of_lt (show n < m by omega),Nat.mod_eq_of_lt (by omega)]
  have right : back ⟨n,m⟩ 1 < n := below _ _ (by change 0 < n; omega)
  exact Nat.ne_of_gt (Nat.lt_of_lt_of_le right (by rw [left]; omega))

theorem separation (d x : Nat) (pd : 0 < d) (px : 0 < x) :
    back ⟨older d x,younger d x⟩ x ≠ back ⟨younger d x,older d x⟩ x ↔ 1 < d := by
  constructor
  · intro ne
    by_cases one : d = 1
    · subst d
      obtain ⟨l,r⟩ := expanded 1 x
      rw [l,r] at ne
      exact False.elim (ne rfl)
    omega
  intro h
  obtain ⟨l,r⟩ := linearScale d x
  rw [l,r]
  exact fun eq => separateUnit d h (Nat.mul_left_cancel px eq)

/-- A common divisor of the periods may survive calibration, but
neither period can divide the other once the associations differ. -/
theorem displaced (d x : Nat) (pd : 1 < d) (px : 0 < x) :
    back ⟨older d x,younger d x⟩ x ≠ x ∧ back ⟨younger d x,older d x⟩ x ≠ x := by
  obtain ⟨l,r⟩ := expanded d x
  have left : 3*x < older d x := by
    rw [l]
    have := Nat.le_mul_of_pos_left d (show 0 < d by omega)
    exact Nat.mul_lt_mul_of_pos_right (by omega) px
  have right : 3*x < younger d x := by
    rw [r]
    exact Nat.mul_lt_mul_of_pos_right (by omega) px
  have small : Nat.gcd (older d x) (younger d x) ≤ 3*x := by
    rw [periodGcd]
    split <;> omega
  constructor
  · intro e
    have h : older d x ∣ younger d x :=
      (fixed ⟨older d x,younger d x⟩ x (by change x < older d x; omega)).mp e
    rw [Nat.gcd_eq_left h] at small
    exact Nat.not_le_of_gt left small
  intro e
  have h : younger d x ∣ older d x :=
    (fixed ⟨younger d x,older d x⟩ x (by change x < younger d x; omega)).mp e
  rw [Nat.gcd_eq_right h] at small
  exact Nat.not_le_of_gt right small

end UHM.OwnGoal
