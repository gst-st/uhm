import ActicaOwnGoalPort
import ActicaOwnGoalSeparation
import ActicaIndividuationRepair
set_option autoImplicit false

namespace UHM.OwnGoal
open IndividuationBus

/-- Count all impulses, including the final write. The count is
computed in the proof and is never supplied to the controller. -/
def span (a : Cell) := a.period / divisor a

theorem lengthPos (a : Cell) (p : 0 < a.period) : 0 < span a :=
  Nat.div_gcd_pos_of_pos_left _ p

theorem lengthEq (a : Cell) : divisor a * span a = a.period := by
  rw [Nat.mul_comm]
  exact Nat.div_mul_cancel (Nat.gcd_dvd_left _ _)

theorem returns (a : Cell) (x k : Nat) (hx : x < a.period) :
    response a x k = x ↔ span a ∣ k := by
  have pos := Nat.gcd_pos_of_pos_left a.gain (Nat.zero_lt_of_lt hx)
  rw [← Nat.mul_dvd_mul_iff_left pos]
  change response a x k = x ↔ divisor a * span a ∣ divisor a * k
  rw [lengthEq,divisor,Nat.dvd_gcd_mul_iff_dvd_mul]
  change (x + a.gain*k) % a.period = x ↔ _
  constructor
  · intro e
    have q : (a.gain*k) % a.period = 0 := by
      have v := Nat.mod_add_div (x+a.gain*k) a.period
      rw [e] at v
      rw [← Nat.add_left_cancel v,Nat.mul_mod_right]
    exact Nat.dvd_of_mod_eq_zero q
  rintro ⟨i,h⟩
  rw [h,Nat.add_mul_mod_self_left,Nat.mod_eq_of_lt hx]

theorem iterPulse (a : Cell) (x : Nat) (hx : x < a.period) (k : Nat) :
    iterate (pulse a) x k = response a x k := by
  induction k with
  | zero => simp only [iterate,response,hear,Nat.mul_zero,Nat.add_zero,Nat.mod_eq_of_lt hx]
  | succ k ih =>
    rw [iterate,ih]
    simp only [pulse,response,hear,Nat.mod_add_mod,Nat.mul_succ,Nat.mul_zero,Nat.zero_add,Nat.add_assoc]

theorem nextPulse (a : Cell) (x : Nat) (hx : x < a.period) (k : Nat) :
    ready a x (iterate (pulse a) x k) ↔ span a ∣ k+1 := by
  rw [writes,← returns a x _ hx,← iterPulse a x hx]
  rfl

theorem preimage (a : Cell) (x z : Nat) (hx : x < a.period) (hz : z < a.period) :
    ready a x z ↔ z = back a x := (writes a x z).trans (inverse a x z hx hz)

/-- More generally any fixed number of wiring pulses can be
compensated. The least preparation is the additive inverse on the
orbit. This classifies timing without assuming one privileged lag. -/
theorem latency (a : Cell) (x k lag : Nat) (hx : x < a.period) :
    (issue x 2 none (iterate (pulse a) x (k+lag))).isSome = true ↔
    span a ∣ k+lag := by
  rw [direct,iterPulse a x hx,returns a x _ hx]

/-- A delayed port has precisely the same acceptance schedule as
direct writing iff its delay is invisible on the orbit. -/
theorem invisible (a : Cell) (x lag : Nat) (hx : x < a.period) :
    (∀ k, (issue x 2 none (iterate (pulse a) x (k+lag))).isSome = true ↔
      (issue x 2 none (iterate (pulse a) x k)).isSome = true) ↔ span a ∣ lag := by
  constructor
  · intro all
    have e := (all 0).mpr ((direct x x).mpr rfl)
    rw [latency a x 0 lag hx,Nat.zero_add] at e
    exact e
  intro h k
  rw [latency a x k lag hx,direct,iterPulse a x hx,returns a x _ hx]
  exact Nat.dvd_add_left h

end UHM.OwnGoal
