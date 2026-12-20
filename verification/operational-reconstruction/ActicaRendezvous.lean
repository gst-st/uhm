import Std
set_option autoImplicit false

/-! A contact table on two recurrent streams. A return need not be the
least return. Determine which phase pairs can be tested on a single
autonomous run. No inverses or choice of negative time are used. -/
namespace UHM.Rendezvous

def Period {X : Type} (u : Nat → X) (p : Nat) := ∀ n, u (n+p) = u n

variable {X Y : Type} {u : Nat → X} {v : Nat → Y} {p q : Nat}

theorem Period.multiple (h : Period u p) (k : Nat) : Period u (p*k) := by
  induction k with
  | zero => intro n; simp
  | succ k ih =>
    intro n
    rw [Nat.mul_succ,← Nat.add_assoc,h,ih]

theorem Period.reduce (h : Period u p) (a : Nat) : u (a % p) = u a := by
  have t := h.multiple (a / p) (a % p)
  rw [Nat.mod_add_div] at t
  exact t.symm

theorem Period.gcd {p q : Nat} (h : Period u p) (k : Period u q) :
    Period u (Nat.gcd p q) := by
  by_cases zero : p = 0
  · subst p
    simpa using k
  rw [Nat.gcd_rec]
  have r : Period u (q % p) := by
    intro n
    have t := h.multiple (q / p) (n + q % p)
    rw [Nat.add_assoc,Nat.mod_add_div,k] at t
    exact t.symm
  exact r.gcd h
termination_by p
decreasing_by exact Nat.mod_lt _ (Nat.pos_of_ne_zero zero)

/-- Output tested on independent streams after shifting either start. -/
def meets (u : Nat → X) (v : Nat → Y) (G : X → Y → Prop) (a b : Nat) :=
  ∃ n, G (u (a+n)) (v (b+n))

variable (G : X → Y → Prop) (hp : Period u p) (hq : Period v q)

include hp hq in
/-- Advancing both starts cannot remove a meeting: move the witness
by enough common returns. No infinite trajectory is postulated here. -/
theorem advance (pos : 0 < p) (pos' : 0 < q) (a b d : Nat) :
    meets u v G (a+d) (b+d) ↔ meets u v G a b := by
  constructor
  · rintro ⟨n,h⟩
    exact ⟨d+n,by rwa [← Nat.add_assoc,← Nat.add_assoc]⟩
  rintro ⟨n,h⟩
  have bound : d ≤ p * (q * d) :=
    Nat.le_trans (Nat.le_mul_of_pos_left _ pos') (Nat.le_mul_of_pos_left _ pos)
  have right : Period v (p * (q * d)) := by
    rw [Nat.mul_left_comm]
    exact hq.multiple _
  refine ⟨n + (p * (q * d) - d),?_⟩
  rw [show a + d + (n + (p * (q * d) - d)) = a + n + p * (q * d) by omega,
      show b + d + (n + (p * (q * d) - d)) = b + n + p * (q * d) by omega,
      hp.multiple _,right]
  exact h

include hp hq in
theorem offset (pos : 0 < p) (pos' : 0 < q) (a : Nat) :
    Period (meets u v G a) (Nat.gcd p q) := by
  have left : Period (meets u v G a) p := by
    intro b
    have e := advance G hp hq pos pos' a b p
    have shift : meets u v G (a+p) (b+p) = meets u v G a (b+p) := by
      unfold meets
      simp only [Nat.add_right_comm a p,hp _]
    rw [shift] at e
    exact propext e
  refine left.gcd ?_
  intro b
  unfold meets
  simp only [Nat.add_right_comm b q,hq _]

include hp hq in
/-- A target somewhere on the two separate orbits need not lie on
the joint one. The congruence is both necessary and sufficient. -/
theorem criterion (pos : 0 < p) (pos' : 0 < q) :
    (∃ n, G (u n) (v n)) ↔
    ∃ i < p, ∃ j < q, i % Nat.gcd p q = j % Nat.gcd p q ∧ G (u i) (v j) := by
  constructor
  · rintro ⟨n,h⟩
    exact ⟨n%p,Nat.mod_lt _ pos,n%q,Nat.mod_lt _ pos',
      (Nat.mod_mod_of_dvd n (Nat.gcd_dvd_left _ _)).trans
        (Nat.mod_mod_of_dvd n (Nat.gcd_dvd_right _ _)).symm,
      by rwa [hp.reduce,hq.reduce]⟩
  rintro ⟨i,_,j,_,eq,h⟩
  have r := offset G hp hq pos pos' i
  have transfer : meets u v G i i = meets u v G i j := by
    rw [← r.reduce i,← r.reduce j,eq]
  have h' : meets u v G i i := transfer.symm ▸ (show meets u v G i j from ⟨0,h⟩)
  obtain ⟨n,yes⟩ := h'
  exact ⟨i+n,yes⟩

include hp hq in
theorem window (pos : 0 < p) (pos' : 0 < q) :
    (∃ n, G (u n) (v n)) ↔ ∃ n < Nat.lcm p q, G (u n) (v n) := by
  have one : Period u (Nat.lcm p q) := by
    obtain ⟨k,e⟩ := Nat.dvd_lcm_left p q
    rw [e]; exact hp.multiple _
  have two : Period v (Nat.lcm p q) := by
    obtain ⟨k,e⟩ := Nat.dvd_lcm_right p q
    rw [e]; exact hq.multiple _
  exact ⟨fun ⟨n,h⟩ => ⟨n%Nat.lcm p q,Nat.mod_lt _ (Nat.lcm_pos pos pos'),
    by rwa [one.reduce,two.reduce]⟩,fun ⟨n,_,h⟩ => ⟨n,h⟩⟩

include hp hq in
/-- No unknown relative offset can prevent contact exactly when all
residues of the common divisor are covered. -/
theorem every_offset (pos : 0 < p) (pos' : 0 < q) :
    (∀ b, meets u v G 0 b) ↔ ∀ b < Nat.gcd p q, meets u v G 0 b := by
  refine ⟨fun all b _ => all b,fun covered b => ?_⟩
  rw [← (offset G hp hq pos pos' 0).reduce b]
  exact covered _ (Nat.mod_lt _ (Nat.gcd_pos_of_pos_left _ pos))

end UHM.Rendezvous
