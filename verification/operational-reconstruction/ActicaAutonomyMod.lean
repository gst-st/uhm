import ActicaAutonomyPeriod
set_option autoImplicit false

/-! Calibrate the general return experiment on a single pulse
counter. Waiting for a joint return realizes either period as a
loading delay. Closure of the actual delay set then gives the gcd. -/
namespace UHM.AutonomyClock
open Autonomy

def sensor (_ : Bool) : Unit := ()

theorem detects (m n : Nat) : Detects (clock m n) 0 sensor := by
  intro i k
  rw [ticks,Nat.zero_add,Returns,orbit,orbit,classes]
  rfl

theorem wraps (m n : Nat) (i : Bool) (k : Nat) :
    Returns (clock m n) 0 i k ↔ (if i then n else m) ∣ k := by
  rw [Returns,orbit,orbit,classes,pulses,pulses,List.length_replicate,
    List.length_replicate,Nat.zero_mod,Nat.dvd_iff_mod_eq_zero]

theorem loop (m n : Nat) (pm : 0 < m) (pn : 0 < n) :
    Loop (clock m n) 0 (Nat.lcm m n) :=
  ⟨Nat.lcm_pos pm pn,(wraps m n false _).mpr (Nat.dvd_lcm_left m n),
    (wraps m n true _).mpr (Nat.dvd_lcm_right m n)⟩

theorem active (m n : Nat) (pm : 1 < m) (pn : 1 < n) : Active (clock m n) 0 := by
  intro i h
  have d := Nat.eq_one_of_dvd_one ((wraps m n i 1).mp h)
  cases i
  · exact Nat.ne_of_gt pm d
  exact Nat.ne_of_gt pn d

theorem docking (m n : Nat) (pm : 0 < m) (pn : 0 < n) (d : Nat) :
    Dock (clock m n) 0 d ↔ Nat.gcd m n ∣ d := by
  constructor
  · rintro ⟨t,l,r⟩
    have first := Nat.dvd_trans (Nat.gcd_dvd_left m n) ((wraps m n false _).mp l)
    have second := Nat.dvd_trans (Nat.gcd_dvd_right m n) ((wraps m n true _).mp r)
    simpa only [Nat.add_sub_cancel] using Nat.dvd_sub first second
  rintro ⟨q,rfl⟩
  have left : Dock (clock m n) 0 m :=
    ⟨0,(wraps m n false _).mpr (Nat.dvd_refl _),rfl⟩
  have right : Dock (clock m n) 0 n := by
    have cycle := loop m n pm pn
    have le := Nat.le_of_dvd cycle.1 (Nat.dvd_lcm_right m n)
    exact ⟨Nat.lcm m n - n,by rw [Nat.add_sub_of_le le]; exact cycle.2.1,
      (wraps m n true _).mpr (Nat.dvd_sub (Nat.dvd_lcm_right m n) (Nat.dvd_refl _))⟩
  exact repeatDock _ _ (divisor _ _ left right) q

/-- The executable contact test is complete in one joint period. -/
theorem test (m n : Nat) (pm : 0 < m) (pn : 0 < n) (d : Nat) :
    contact (clock m n) 0 sensor d (Nat.lcm m n) = true ↔ Nat.gcd m n ∣ d :=
  (within _ _ (detects m n) (loop m n pm pn) (Nat.le_refl _) d).trans (docking m n pm pn d)

/-- Shifting one unit from one equal period to the other preserves
their sum. The new periods have a common factor precisely for odd m. -/
theorem redistribute (m : Nat) (p : 1 < m) :
    ReceiverFactors.Local (clock (m-1) (m+1)) 0 ↔ m%2 = 0 := by
  rw [independent (m-1) (m+1) (by omega) (Nat.succ_pos _),show m+1 = 2+(m-1) by omega,
    Nat.gcd_add_self_right,Nat.gcd_comm,Nat.gcd_rec 2 (m-1)]
  rcases Nat.mod_two_eq_zero_or_one (m-1) with e|e
  · rw [e,Nat.gcd_zero_left]
    exact iff_of_false (by decide) (by omega)
  rw [e,Nat.gcd_one_left]
  exact iff_of_true rfl (by omega)

end UHM.AutonomyClock
