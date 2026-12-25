import ActicaAutonomyMod
import ActicaAutonomySource
set_option autoImplicit false

/-! Fix the sum of two periods. A parent carries the first period x.
The environment never checks x against a target or computes a gcd. -/
namespace UHM.AutonomySource
open Autonomy AutonomyClock AutonomyBirth AutonomyLine ReceiverFactors

def family (m x : Nat) := clock x (m+m-x)

def factor (k h x : Nat) :=
  count (spawn (family (k+1)) 0 sensor) x [quick k h,single k h]

theorem share (k h x n : Nat) (ps : List Nat) :
    ∃ ys, turns (spawn (family (k+1)) 0 sensor) (quick k h) (single k h) ps (2*n) =
      FreeLaw.embed (false,ys) ∧ number x ys = number x ps * factor k h x ^ n :=
  ⟨_,repeatCount _ (inherited _ _ _) _ _ _ _ _⟩

def copies (a b : Bool) : Nat := (if a then 2 else 1)*(if b then 2 else 1)

theorem rate (k h x : Nat) :
    factor k h x = copies (contact (family (k+1) x) 0 sensor (k+1) h)
      (contact (family (k+1) x) 0 sensor (k+2) h) := by
  rw [factor,growth (inherited _ _ _)]
  simp only [hits,List.countP_cons,List.countP_nil,success]
  rw [show lag (quick k h) = k+1 from AutonomyStock.fastLag k,
    show lag (single k h) = k+2 from AutonomyStock.slowLag k]
  generalize family (k+1) x = s
  change 2 ^ ((0 + if contact s 0 sensor (k+2) h then 1 else 0) +
    if contact s 0 sensor (k+1) h then 1 else 0) = _
  cases contact s 0 sensor (k+1) h <;> cases contact s 0 sensor (k+2) h <;> rfl

theorem classify (k h x : Nat) (l : 0 < x) (r : 0 < k+1+(k+1)-x)
    (time : Nat.lcm x (k+1+(k+1)-x) ≤ h) :
    let g := Nat.gcd x (k+1+(k+1)-x)
    factor k h x = copies (decide (g ∣ k+1)) (decide (g ∣ k+2)) := by
  have test (d : Nat) : contact (family (k+1) x) 0 sensor d h =
      decide (Nat.gcd x (k+1+(k+1)-x) ∣ d) := by
    apply Bool.eq_iff_iff.mpr
    rw [decide_eq_true_eq]
    exact (within _ _ (detects _ _) (loop _ _ l r) time d).trans (docking _ _ l r d)
  rw [rate,test,test]

theorem maximum (k h x : Nat) (l : 0 < x) (r : 0 < k+1+(k+1)-x)
    (time : Nat.lcm x (k+1+(k+1)-x) ≤ h) :
    factor k h x = 4 ↔ Local (family (k+1) x) 0 :=
  AutonomyBirth.criterion (family (k+1)) 0 sensor x (detects _ _) (loop _ _ l r)
    (quick k h) (single k h)
    ((AutonomyStock.slowLag k).trans (congrArg Nat.succ (AutonomyStock.fastLag k).symm))
    time time

/-- A unit of period is moved from the first to the second port.
For every m=k+1 ≥ 3 the two groups remain active in both variants.
The slow plan can always meet on the redistributed pair. -/
theorem shiftOne (k h : Nat) (p : 1 < k) (a : k+1 ≤ h) (b : Nat.lcm k (k+2) ≤ h) :
    factor k h (k+1) = 2 ∧ factor k h k = (if (k+1)%2 = 0 then 4 else 2) := by
  have q := Nat.succ_pos k
  have eq : k+1+(k+1)-k = k+2 := by omega
  constructor
  · rw [classify k h _ q (by omega) (by rw [Nat.add_sub_cancel,Nat.lcm_self]; exact a),
      Nat.add_sub_cancel,Nat.gcd_self]
    have bad : ¬ (k+1) ∣ (k+2) := fun h =>
      Nat.ne_of_gt (show 1 < k+1 by omega) (Nat.eq_one_of_dvd_one (by
        have one := Nat.dvd_sub h (Nat.dvd_refl (k+1))
        rwa [show k+2-(k+1) = 1 by omega] at one))
    simp only [decide_eq_true (Nat.dvd_refl _),decide_eq_false bad]
    rfl
  have l : 0 < k := Nat.lt_trans Nat.zero_lt_one p
  have r : 0 < k+1+(k+1)-k := by omega
  have time : Nat.lcm k (k+1+(k+1)-k) ≤ h := by rw [eq]; exact b
  have iffFour := maximum k h k l r time
  have red : Local (clock k (k+2)) 0 ↔ (k+1)%2 = 0 := redistribute (k+1) (by omega)
  rw [family,eq,red] at iffFour
  split
  · exact iffFour.mpr (by assumption)
  rename_i odd
  have ne := mt iffFour.mp odd
  rw [classify k h _ l r time,eq,decide_eq_true (Nat.gcd_dvd_right _ _)] at ne ⊢
  generalize decide (Nat.gcd k (k+2) ∣ k+1) = ok at ne ⊢
  cases ok
  · rfl
  exact False.elim (ne rfl)

end UHM.AutonomySource
