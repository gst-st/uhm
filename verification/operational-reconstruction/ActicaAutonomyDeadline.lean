import ActicaAutonomyFilter
set_option autoImplicit false

namespace UHM.AutonomySource
open Autonomy AutonomyClock

/-- The unmodified parent meets immediately on the first plan
and never on the second. One test suffices. -/
theorem equalPeriods (k h : Nat) (p : 0 < k) :
    factor k (h+1) (k+1) = 2 := by
  rw [rate,family,Nat.add_sub_cancel]
  have now : contact (clock (k+1) (k+1)) 0 sensor (k+1) (h+1) = true :=
    (timed _ _ (detects _ _) _ _).mpr ⟨0,Nat.succ_pos _,(wraps _ _ false _).mpr
      (Nat.dvd_refl _),rfl⟩
  rw [now]
  cases z : contact (clock (k+1) (k+1)) 0 sensor (k+2) (h+1) with
  | false => rfl
  | true =>
    obtain ⟨t,_,a,b⟩ := (timed _ _ (detects _ _) _ _).mp z
    have d := (docking _ _ (Nat.succ_pos k) (Nat.succ_pos k) (k+2)).mp ⟨t,a,b⟩
    rw [Nat.gcd_self] at d
    have one := Nat.dvd_sub d (Nat.dvd_refl (k+1))
    rw [show k+2-(k+1) = 1 by omega] at one
    exact False.elim (Nat.ne_of_gt (Nat.succ_lt_succ p) (Nat.eq_one_of_dvd_one one))

private theorem reduced (k h j : Nat) :
    contact (family (k+1) k) 0 sensor (k+j) h = true ↔
    ∃ q, (k+2)*q < h ∧ k ∣ j+2*q := by
  rw [family,show k+1+(k+1)-k = k+2 by omega,timed _ _ (detects _ _)]
  have cut (q : Nat) : Returns (clock k (k+2)) 0 false (k+j+(k+2)*q) ↔ k ∣ j+2*q := by
    rw [wraps,show k+j+(k+2)*q = k*(1+q)+(j+2*q) by
      rw [Nat.add_mul,Nat.mul_add,Nat.mul_one]; omega]
    exact (Nat.dvd_add_iff_right (Nat.dvd_mul_right k (1+q))).symm
  constructor
  · rintro ⟨t,lt,l,r⟩
    obtain ⟨q,rfl⟩ := (wraps _ _ true _).mp r
    exact ⟨q,lt,(cut q).mp l⟩
  rintro ⟨q,lt,v⟩
  exact ⟨_,lt,(cut q).mpr v,(wraps _ _ true _).mpr ⟨q,rfl⟩⟩

private theorem threshold (k h j n : Nat) (ok : k ∣ j+2*n)
    (early : ∀ q, k ∣ j+2*q → n ≤ q) :
    contact (family (k+1) k) 0 sensor (k+j) h = decide ((k+2)*n < h) := by
  apply Bool.eq_iff_iff.mpr
  rw [reduced,decide_eq_true_eq]
  exact ⟨fun ⟨q,lt,v⟩ => Nat.lt_of_le_of_lt (Nat.mul_le_mul_left _ (early q v)) lt,
    fun lt => ⟨n,lt,ok⟩⟩

/-- Even original period 2z+2. The two extra birth opportunities
open at different deadlines. Offset zero is the first test. -/
theorem evenPeriod (z h : Nat) :
    factor (2*z+1) h (2*z+1) =
      copies (decide ((2*z+3)*z < h)) (decide ((2*z+3)*(2*z) < h)) := by
  have first : 2*z+1 ∣ 1+2*z := by rw [Nat.add_comm]; exact Nat.dvd_refl _
  have second : 2*z+1 ∣ 2+2*(2*z) := by
    rw [show 2+2*(2*z) = (2*z+1)*2 by omega]
    exact Nat.dvd_mul_right _ _
  rw [rate,threshold _ _ _ _ first (fun q h => by have := Nat.le_of_dvd (by omega) h; omega),
    threshold _ _ _ _ second]
  intro q d
  have g : Nat.gcd (2*z+1) 2 = 1 := by
    rw [Nat.gcd_comm,Nat.gcd_rec 2,show (2*z+1)%2=1 by omega,Nat.gcd_one_left]
  rw [show 2+2*q = 2*(q+1) by omega,← Nat.dvd_gcd_mul_iff_dvd_mul,g,Nat.one_mul] at d
  exact Nat.le_of_succ_le_succ (Nat.le_of_dvd (Nat.succ_pos _) d)

/-- Odd original period 2z+3. No waiting rescues the fast plan. -/
theorem oddPeriod (z h : Nat) :
    factor (2*z+2) h (2*z+2) = copies false (decide ((2*z+4)*z < h)) := by
  have first : contact (family (2*z+2+1) (2*z+2)) 0 sensor (2*z+2+1) h = false := by
    cases e : contact (family (2*z+2+1) (2*z+2)) 0 sensor (2*z+2+1) h with
    | false => rfl
    | true =>
      obtain ⟨q,_,d⟩ := (reduced _ _ 1).mp e
      have div : 2 ∣ 2*z+2 := ⟨z+1,by omega⟩
      obtain ⟨r,eq⟩ := Nat.dvd_trans div d
      omega
  have second : 2*z+2 ∣ 2+2*z := by rw [Nat.add_comm]; exact Nat.dvd_refl _
  rw [rate,first,threshold _ _ _ _ second]
  intro q d
  have := Nat.le_of_dvd (by omega) d
  omega

end UHM.AutonomySource
