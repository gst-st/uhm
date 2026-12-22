import Std
set_option autoImplicit false

/-! A repeating binary signal with k marked readings in n steps
forces a divisor of every return interval. A repeated block attains
this divisor for each admissible stock. -/
namespace UHM.EndogenousCount

def tally (s : Nat → Bool) : Nat → Nat
  | 0 => 0
  | n+1 => tally s n + (s n).toNat

def Repeats (s : Nat → Bool) (p : Nat) := ∀ i, s (i+p) = s i

private theorem split (s : Nat → Bool) (n m : Nat) :
    tally s (n+m) = tally s n + tally (fun i => s (i+n)) m := by
  induction m with
  | zero => rfl
  | succ m ih =>
    rw [← Nat.add_assoc,tally,ih,tally,Nat.add_assoc,Nat.add_comm n m]

theorem shift {s : Nat → Bool} {n : Nat} (lap : Repeats s n) :
    tally (fun i => s (i+1)) n = tally s n := by
  have same := lap 0
  rw [Nat.zero_add] at same
  have eq := split s 1 n
  rw [Nat.add_comm 1 n,tally,tally,tally,Nat.zero_add,same,Nat.add_comm (tally s n)] at eq
  exact (Nat.add_left_cancel eq).symm

theorem Repeats.tally_mul {s : Nat → Bool} {n : Nat} (lap : Repeats s n) (m : Nat) :
    tally s (n*m) = tally s n * m := by
  induction m with
  | zero => rfl
  | succ m ih =>
    have same : (fun i => s (i+n)) = s := funext lap
    rw [Nat.mul_succ,Nat.add_comm,split,same,ih,Nat.mul_succ,Nat.add_comm]

/-- The n*p readings consist both of p laps of length n and of n
repetitions of the candidate period p. -/
theorem divides {s : Nat → Bool} {n k p : Nat} (pos : 0 < n) (lap : Repeats s n)
    (stock : tally s n = k) (back : Repeats s p) : n / Nat.gcd n k ∣ p := by
  rw [Nat.div_dvd_iff_dvd_mul (Nat.gcd_dvd_left n k) (Nat.gcd_pos_of_pos_left k pos),
    Nat.dvd_gcd_mul_iff_dvd_mul,← stock,← lap.tally_mul,Nat.mul_comm,back.tally_mul]
  exact Nat.dvd_mul_left _ _

private theorem block (w u : Nat) (fit : u ≤ w) :
    tally (fun i => decide (i % w < u)) w = u := by
  have count (t : Nat) (le : t ≤ w) :
      tally (fun i => decide (i % w < u)) t = min t u := by
    induction t with
    | zero => exact (Nat.zero_min _).symm
    | succ t ih =>
      rw [tally,ih (Nat.le_of_succ_le le),Nat.mod_eq_of_lt le]
      by_cases lt : t < u
      · rw [decide_eq_true lt,Bool.toNat_true,Nat.min_eq_left (Nat.le_of_lt lt),Nat.min_eq_left lt]
      · rw [decide_eq_false lt,Bool.toNat_false,Nat.add_zero,Nat.min_eq_right (by omega),
          Nat.min_eq_right (by omega)]
  exact (count w (Nat.le_refl _)).trans (Nat.min_eq_right fit)

/-- A block of k/g marked readings followed by (n-k)/g unmarked
readings repeats g times. Both constant signals are included. -/
theorem sharp {n k : Nat} (pos : 0 < n) (le : k ≤ n) :
    ∃ s : Nat → Bool, Repeats s n ∧ tally s n = k ∧ Repeats s (n / Nat.gcd n k) := by
  let g := Nat.gcd n k
  let w := n / g
  let u := k / g
  have length : w*g = n := Nat.div_mul_cancel (Nat.gcd_dvd_left n k)
  have stock : u*g = k := Nat.div_mul_cancel (Nat.gcd_dvd_right n k)
  have fit : u ≤ w := by
    apply Nat.le_of_mul_le_mul_right _ (Nat.gcd_pos_of_pos_left k pos)
    rwa [length,stock]
  let s := fun i => decide (i % w < u)
  have back : Repeats s w := by
    intro i
    unfold s
    rw [Nat.add_mod_right]
  refine ⟨s,?_,?_,back⟩
  · intro i
    unfold s
    rw [← length,Nat.add_mul_mod_self_left]
  · have one : tally s w = u := block w u fit
    rw [← length,back.tally_mul,one,stock]

#print axioms shift
#print axioms Repeats.tally_mul
#print axioms divides
#print axioms sharp
end UHM.EndogenousCount
