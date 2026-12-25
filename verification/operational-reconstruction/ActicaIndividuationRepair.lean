import ActicaIndividuationBus
import ActicaAutonomyClock
set_option autoImplicit false

namespace UHM.IndividuationBus

def divisor (a : Cell) := Nat.gcd a.period a.gain

theorem conserved (a : Cell) (x k : Nat) :
    response a x k % divisor a = x % divisor a := by
  unfold response hear divisor
  rw [Nat.mod_mod_of_dvd _ (Nat.gcd_dvd_left _ _)]
  obtain ⟨u,h⟩ := Nat.gcd_dvd_right a.period a.gain
  exact (congrArg (fun z => (x+z*k)%Nat.gcd a.period a.gain) h).trans
    (by rw [Nat.mul_assoc,Nat.add_mul_mod_self_left])

/-- The obstruction is complete. A duration is a number of identical
emissions, not a command specifying the target residue. -/
theorem possible (a : Cell) (pm : 0 < a.period) (pg : 0 < a.gain)
    (x y : Nat) (hx : x < a.period) (hy : y < a.period) :
    (∃ k < a.period, response a x k = y) ↔ x % divisor a = y % divisor a := by
  constructor
  · rintro ⟨k,_,rfl⟩
    exact (conserved a x k).symm
  intro eq
  obtain ⟨t,_,m,g⟩ := (AutonomyClock.window a.period a.gain y x pm pg).mpr eq.symm
  let s := t + a.period*a.gain
  have le : x ≤ s := Nat.le_trans (Nat.le_of_lt hx)
    (Nat.le_trans (Nat.le_mul_of_pos_right _ pg) (Nat.le_add_left _ _))
  have same : s % a.gain = x % a.gain := by
    rw [show s = t + a.period*a.gain from rfl,Nat.add_mul_mod_self_right,g]
  obtain ⟨k,cut⟩ := Nat.dvd_of_mod_eq_zero (Nat.sub_mod_eq_zero_of_mod_eq same)
  have step : x + a.gain*k = s := by rw [← cut,Nat.add_sub_of_le le]
  refine ⟨k % a.period,Nat.mod_lt _ pm,?_⟩
  unfold response hear
  rw [← Nat.add_mod_mod, Nat.mul_mod_mod, Nat.add_mod_mod,step]
  unfold s
  rw [Nat.add_mul_mod_self_left,m,Nat.mod_eq_of_lt hy]

/-- Each cell compares its own reading with a stored reference. The
same rule acts once on mismatch and emits nothing on agreement. -/
def request (y x : Nat) := if x = y then 0 else 1
def correct (a : Cell) (y x : Nat) := response a x (request y x)

theorem rest (a : Cell) (y : Nat) (hy : y < a.period) : correct a y y = y := by
  simp only [correct,request,ite_true,response,hear,Nat.mul_zero,Nat.add_zero,Nat.mod_eq_of_lt hy]

theorem stays (a : Cell) (x y : Nat) (hy : y < a.period) {k h : Nat}
    (eq : iterate (correct a y) x k = y) (time : k ≤ h) :
    iterate (correct a y) x h = y := by
  induction time with
  | refl => exact eq
  | step _ ih => rw [iterate,ih,rest a y hy]

private theorem trajectory (a : Cell) (x y : Nat) (hx : x < a.period) (hy : y < a.period)
    (k : Nat) : iterate (correct a y) x k = y ∨
      iterate (correct a y) x k = response a x k := by
  induction k with
  | zero => exact .inr (Nat.mod_eq_of_lt hx).symm
  | succ k ih =>
    rw [iterate]
    rcases ih with stopped | moving
    · rw [stopped,rest a y hy]
      exact .inl rfl
    rw [moving]
    by_cases done : response a x k = y
    · rw [done,rest a y hy]
      exact .inl rfl
    right
    rw [correct,request,ite_eq_right done]
    unfold response hear
    rw [Nat.mul_one,Nat.mod_add_mod,Nat.mul_succ,Nat.add_assoc]

theorem repair (a : Cell) (pm : 0 < a.period) (pg : 0 < a.gain)
    (x y : Nat) (hx : x < a.period) (hy : y < a.period)
    (h : Nat) (time : a.period ≤ h+1) :
    iterate (correct a y) x h = y ↔ x % divisor a = y % divisor a := by
  constructor
  · intro done
    have inv (k : Nat) : iterate (correct a y) x k % divisor a = x % divisor a := by
      induction k with
      | zero => rfl
      | succ k ih => rw [iterate,correct,conserved,ih]
    exact (inv h).symm.trans (congrArg (· % divisor a) done)
  intro fit
  obtain ⟨k,lt,hit⟩ := (possible a pm pg x y hx hy).mpr fit
  exact stays a x y hy ((trajectory a x y hx hy k).elim id (fun r => r.trans hit))
    (Nat.le_of_lt_succ (Nat.lt_of_lt_of_le lt time))

end UHM.IndividuationBus
