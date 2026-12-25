import ActicaIndividuationLinear
set_option autoImplicit false

/-! Simultaneous returns from a common displacement are impossible
within the stated window. The time bound is the shorter period
after removing the common scale, without a coprimality assumption. -/
namespace UHM.IndividuationLinear

private theorem cancel {x m n t : Nat} (px : 0 < x)
    (h : m*x ∣ x+n*x*t) : m ∣ 1+n*t := by
  apply Nat.dvd_of_mul_dvd_mul_right px
  rw [Nat.add_mul,Nat.one_mul,Nat.mul_right_comm n t x]
  exact h

/-- The product of the two divisibilities removes the quadratic
term. In this time window the only possible positive multiple is mn. -/
private theorem multiple {m n t : Nat} (pm : 0 < m) (le : n ≤ m) (time : t < n)
    (l : m ∣ 1+n*t) (r : n ∣ 1+m*t) : 1+(m+n)*t = m*n := by
  have h := Nat.mul_dvd_mul l r
  have e : (1+n*t)*(1+m*t) = 1+(m+n)*t + m*n*(t*t) := by
    rw [Nat.add_mul,Nat.one_mul,Nat.mul_add (n*t),Nat.mul_one,
      Nat.mul_mul_mul_comm n t m t,Nat.mul_comm n m,Nat.add_mul m n t]
    omega
  rw [e] at h
  have divides := (Nat.dvd_add_iff_left (Nat.dvd_mul_right (m*n) (t*t))).mpr h
  apply Nat.eq_of_dvd_of_lt_two_mul (by omega) divides
  have lt := Nat.mul_lt_mul_of_pos_left time pm
  have order := Nat.mul_le_mul_right t le
  rw [Nat.add_mul,Nat.two_mul]
  omega

theorem noCoincidence (d x t : Nat) (pd : 1 < d) (px : 0 < x) (time : t < 2*d+1)
    (l : older d x ∣ x + younger d x*t) (r : younger d x ∣ x + older d x*t) : False := by
  obtain ⟨a,b⟩ := expanded d x
  rw [a,b] at l r
  have lower := Nat.le_mul_of_pos_left d (show 0 < d by omega)
  have eq := multiple (by omega) (by omega) time (cancel px l) (cancel px r)
  let L := d*d+d+1
  let R := 2*d+1
  have sum : d+1 ∣ L+R := by
    refine ⟨d+2,?_⟩
    unfold L R
    rw [Nat.add_mul,Nat.one_mul,Nat.mul_add]
    omega
  have prod : d+1 ∣ L*R+1 := by
    have e : L = d*(d+1)+1 := by rw [Nat.mul_add,Nat.mul_one]
    have right : d+1 ∣ R+1 := ⟨2,by unfold R; omega⟩
    rw [e,Nat.add_mul,Nat.one_mul,Nat.add_assoc]
    exact Nat.dvd_add (Nat.dvd_mul_right_of_dvd (Nat.dvd_mul_left _ _) _) right
  have twice : d+1 ∣ 2+(L+R)*t := by
    rw [show 2+(L+R)*t = 1+(L+R)*t+1 by omega,eq]
    exact prod
  have onlyTwo := (Nat.dvd_add_iff_left (Nat.dvd_mul_right_of_dvd sum t)).mpr twice
  exact Nat.not_le_of_gt pd (Nat.le_of_succ_le_succ (Nat.le_of_dvd (by decide) onlyTwo))

end UHM.IndividuationLinear
