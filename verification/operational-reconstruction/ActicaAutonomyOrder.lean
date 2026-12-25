import ActicaAutonomyDeadline
set_option autoImplicit false

/-! Reverse the redistribution without changing the two deliveries.
The earlier exposure is still on the left. -/
namespace UHM.AutonomySource
open Autonomy AutonomyClock

private theorem first (k h : Nat) :
    contact (family (k+1) (k+2)) 0 sensor (k+1) h = true ↔
    ∃ q, k*q < h ∧ k+2 ∣ 1+2*q := by
  rw [family,show k+1+(k+1)-(k+2) = k by omega,timed _ _ (detects _ _)]
  have cut (q : Nat) : Returns (clock (k+2) k) 0 false (k+1+k*q) ↔ k+2 ∣ 1+2*q := by
    have d : k+2 ∣ (k+1+k*q)+(1+2*q) := by
      refine ⟨q+1,?_⟩
      rw [Nat.mul_succ,Nat.add_mul]
      omega
    rw [wraps]
    exact ⟨fun a => (Nat.dvd_add_iff_right a).mpr d,fun b => (Nat.dvd_add_iff_left b).mpr d⟩
  constructor
  · rintro ⟨t,lt,l,r⟩
    obtain ⟨q,rfl⟩ := (wraps _ _ true _).mp r
    exact ⟨q,lt,(cut q).mp l⟩
  rintro ⟨q,lt,v⟩
  exact ⟨_,lt,(cut q).mpr v,(wraps _ _ true _).mpr ⟨q,rfl⟩⟩

private theorem second (k h : Nat) :
    contact (family (k+1) (k+2)) 0 sensor (k+2) (h+1) = true := by
  rw [family,show k+1+(k+1)-(k+2) = k by omega,timed _ _ (detects _ _)]
  exact ⟨0,Nat.succ_pos _,(wraps _ _ false _).mpr (Nat.dvd_refl _),rfl⟩

theorem evenReverse (z h : Nat) :
    factor (2*z+1) (h+1) (2*z+3) =
      copies (decide ((2*z+1)*(z+1) < h+1)) true := by
  rw [rate,second]
  apply congrArg (fun t => copies t true)
  apply Bool.eq_iff_iff.mpr
  rw [first,decide_eq_true_eq]
  constructor
  · rintro ⟨q,lt,d⟩
    have bound := Nat.le_of_dvd (by omega) d
    exact Nat.lt_of_le_of_lt (Nat.mul_le_mul_left _ (show z+1 ≤ q by omega)) lt
  exact fun lt => ⟨z+1,lt,by rw [show 1+2*(z+1) = 2*z+1+2 by omega]; exact Nat.dvd_refl _⟩

theorem oddReverse (z h : Nat) : factor (2*z+2) (h+1) (2*z+4) = 2 := by
  rw [rate,second]
  cases e : contact (family (2*z+2+1) (2*z+4)) 0 sensor (2*z+2+1) (h+1) with
  | false => rfl
  | true =>
    obtain ⟨q,_,d⟩ := (first (2*z+2) _).mp e
    have div : 2 ∣ 2*z+2+2 := ⟨z+2,by omega⟩
    obtain ⟨r,eq⟩ := Nat.dvd_trans div d
    omega

/-- Strict advantage in one orientation only, over a nonempty
interval of deadlines for every even original period at least four. -/
theorem distinguishes (z h : Nat) (p : 0 < z) (l : (2*z+1)*(z+1) < h+1)
    (r : h+1 ≤ (2*z+3)*(2*z)) :
    factor (2*z+1) (h+1) (2*z+1) = 2 ∧ factor (2*z+1) (h+1) (2*z+2) = 2 ∧
    factor (2*z+1) (h+1) (2*z+3) = 4 := by
  have e : (2*z+1)*(z+1) = (2*z+3)*z+1 := by
    rw [Nat.mul_succ,Nat.add_mul,Nat.add_mul]
    omega
  have fast : (2*z+3)*z < h+1 := Nat.lt_trans (by rw [e]; exact Nat.lt_succ_self _) l
  rw [evenPeriod,evenReverse,equalPeriods _ _ (by omega),decide_eq_true fast,
    decide_eq_false (Nat.not_lt_of_ge r),decide_eq_true l]
  exact ⟨rfl,rfl,rfl⟩

/-- The separating interval is never empty. At the first extra
exposure of the reverse orientation, only that variant doubles twice. -/
theorem onset (z : Nat) (p : 0 < z) :
    let h := (2*z+1)*(z+1)+1
    factor (2*z+1) h (2*z+1) = 2 ∧ factor (2*z+1) h (2*z+2) = 2 ∧
    factor (2*z+1) h (2*z+3) = 4 := by
  refine distinguishes z _ p (Nat.lt_succ_self _) ?_
  rw [Nat.mul_succ,Nat.add_mul,Nat.add_mul,Nat.mul_left_comm (2*z) 2]
  omega

end UHM.AutonomySource
