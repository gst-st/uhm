import ActicaIndividuationTree
set_option autoImplicit false

/-! Two associations of three equal inputs under one operation.
Their numerical distinction and the common factors of the resulting
periods are separate tests. -/
namespace UHM.IndividuationLinear
open IndividuationTree

def act (d x y : Nat) := d*x+y
def older (d x : Nat) := act d (act d x x) x
def younger (d x : Nat) := act d x (act d x x)

theorem expanded (d x : Nat) :
    older d x = (d*d+d+1)*x ∧ younger d x = (2*d+1)*x := by
  simp only [older,younger,act,Nat.two_mul,Nat.add_mul,Nat.mul_add,Nat.one_mul,
    Nat.mul_assoc,Nat.add_assoc,and_self]

theorem active (d x : Nat) (pd : 0 < d) (px : 0 < x) :
    1 < older d x ∧ 1 < younger d x := by
  obtain ⟨l,r⟩ := expanded d x
  rw [l,r]
  exact ⟨Nat.lt_of_lt_of_le (by omega) (Nat.le_mul_of_pos_right _ px),
    Nat.lt_of_lt_of_le (by omega) (Nat.le_mul_of_pos_right _ px)⟩

theorem identity (d : Nat) :
    4*(d*d+d+1) = (2*d+1)*(2*d+1)+3 := by
  rw [Nat.two_mul]
  simp only [Nat.mul_add,Nat.add_mul,Nat.one_mul,Nat.mul_one]
  omega

/-- A common divisor of the two coefficients divides three.
The residue d = 1 modulo three is exactly where both absorb it. -/
private theorem coefficients (d : Nat) :
    Nat.gcd (d*d+d+1) (2*d+1) = if d%3 = 1 then 3 else 1 := by
  have a := Nat.gcd_dvd_left (d*d+d+1) (2*d+1)
  have b := Nat.gcd_dvd_right (d*d+d+1) (2*d+1)
  have small := Nat.dvd_sub (Nat.dvd_mul_left_of_dvd a 4)
    (Nat.dvd_mul_left_of_dvd b (2*d+1))
  rw [identity,Nat.add_sub_cancel_left] at small
  split
  · rename_i e
    apply Nat.dvd_antisymm small
    apply Nat.dvd_gcd
    · apply Nat.dvd_of_mod_eq_zero
      rw [Nat.add_mod,Nat.add_mod (d*d) d,Nat.mul_mod d d,e]
    apply Nat.dvd_of_mod_eq_zero
    omega
  rename_i ne
  have bound := Nat.dvd_gcd small b
  rw [Nat.gcd_rec 3 (2*d+1)] at bound
  by_cases h : (2*d+1)%3 = 1
  · rw [h,Nat.gcd_one_left] at bound
    exact Nat.eq_one_of_dvd_one bound
  rw [show (2*d+1)%3 = 2 by omega,show Nat.gcd 2 3 = 1 by decide] at bound
  exact Nat.eq_one_of_dvd_one bound

theorem periodGcd (d x : Nat) :
    Nat.gcd (older d x) (younger d x) = if d%3 = 1 then 3*x else x := by
  obtain ⟨l,r⟩ := expanded d x
  rw [l,r,Nat.gcd_mul_right,coefficients]
  split
  · rfl
  exact Nat.one_mul _

theorem coprimeAll (d x : Nat) :
    Nat.gcd (older d x) (younger d x) = 1 ↔ x = 1 ∧ d%3 ≠ 1 := by
  rw [periodGcd]
  split
  · rename_i e
    exact iff_of_false (by omega) (fun h => h.2 e)
  rename_i ne
  exact ⟨fun h => ⟨h,ne⟩,And.left⟩

/-- The degenerate case d = 0, x = 1 has coprime periods but
neither display changes. Include activity to exclude it. -/
theorem activeCoprime (d x : Nat) :
    ((1 < older d x ∧ 1 < younger d x) ∧ Nat.gcd (older d x) (younger d x) = 1) ↔
      0 < d ∧ x = 1 ∧ d%3 ≠ 1 := by
  rw [coprimeAll]
  constructor
  · rintro ⟨⟨live,_⟩,rfl,ne⟩
    refine ⟨Nat.pos_of_ne_zero ?_,rfl,ne⟩
    rintro rfl
    exact Nat.lt_irrefl 1 live
  rintro ⟨pd,rfl,ne⟩
  exact ⟨active d 1 pd Nat.zero_lt_one,rfl,ne⟩

theorem coprime (d x : Nat) (pd : 0 < d) (px : 0 < x) :
    Nat.gcd (older d x) (younger d x) = 1 ↔ x = 1 ∧ d%3 ≠ 1 :=
  ⟨fun h => ((activeCoprime d x).mp ⟨active d x pd px,h⟩).2,
    fun h => ((activeCoprime d x).mpr ⟨pd,h⟩).2⟩

theorem variety (d x : Nat) (pd : 0 < d) (px : 0 < x) :
    Variety (act d) x id 3 ↔ d ≠ 1 := by
  rw [three]
  change older d x ≠ younger d x ↔ _
  obtain ⟨l,r⟩ := expanded d x
  rw [l,r]
  constructor
  · rintro ne rfl
    exact ne rfl
  intro ne e
  have k := Nat.eq_of_mul_eq_mul_right px e
  exact ne ((Nat.mul_eq_right (Nat.ne_of_gt pd)).mp (show d*d = d by omega))

theorem uniform (x n : Nat) : ¬ Variety (act 1) x id n := by
  have law : Associative (act 1) x := by
    intro a b c _ _ _
    simp only [act,Nat.one_mul,Nat.add_assoc]
  rintro ⟨p,q,l,r,ne⟩
  exact ne ((criterion _ _).mpr law p q (l.trans r.symm))

/-- Receiving one more copy in the left slot adds the same fixed
quantity on both sides. A distinction, once present, persists. -/
theorem allMasses (d x n : Nat) (pd : 0 < d) (px : 0 < x) :
    Variety (act d) x id n ↔ 3 ≤ n ∧ d ≠ 1 := by
  constructor
  · intro h
    exact ⟨lower _ _ _ h,by rintro rfl; exact uniform x n h⟩
  rintro ⟨bound,ne⟩
  induction bound with
  | refl => exact (variety d x pd px).mpr ne
  | step _ ih =>
    obtain ⟨p,q,hp,hq,dif⟩ := ih
    refine ⟨.app (.var ()) p,.app (.var ()) q,?_,?_,?_⟩
    · rw [size,size,hp,Nat.add_comm]
    · rw [size,size,hq,Nat.add_comm]
    intro e
    exact dif (Nat.add_left_cancel (n:=d*x) e)

end UHM.IndividuationLinear
