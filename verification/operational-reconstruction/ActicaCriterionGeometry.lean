import ActicaCriterionCost
set_option autoImplicit false

namespace UHM.Criterion

def finish (m : Nat) (r : Book) := wave m 0 ++ (m,0)::r

theorem line (x y : Nat) (e : Nat × Nat) (mem : e ∈ wave x y) :
    2*e.1+e.2 = 2*x+y := by
  induction x generalizing y with
  | zero => exact False.elim (List.not_mem_nil mem)
  | succ x ih =>
    rw [wave] at mem
    rcases List.mem_append.mp mem with a|b
    · rw [ih _ a]; omega
    have h := List.mem_singleton.mp b
    rw [h]
    change 2*x+(y+2) = 2*(x+1)+y
    omega

theorem complete_line (x y p : Nat) (le : p ≤ x) :
    (p,2*x+y-2*p) ∈ wave x y ++ [(x,y)] := by
  induction x generalizing y with
  | zero =>
    have z := Nat.eq_zero_of_le_zero le
    subst p
    simp [wave]
  | succ x ih =>
    rcases Nat.eq_or_lt_of_le le with eq|lt
    · subst p
      rw [show 2*(x+1)+y-2*(x+1) = y by omega]
      exact List.mem_append_right _ List.mem_cons_self
    have t := ih (y+2) (Nat.le_of_lt_succ lt)
    rw [wave,show 2*(x+1)+y = 2*x+(y+2) by omega]
    exact List.mem_append_left _ t

/-- The exchange coefficient is derived from the forced history. -/
def plane (r : Book) (n : Nat) := ∀ p q, can r p q ↔ 2*p+q ≤ n

theorem geometry {r : Book} {m : Nat} (h : valid ((m,0)::r)) :
    plane (finish m r) (2*m) := by
  intro p q
  constructor
  · rintro ⟨e,mem,a,b⟩
    rcases List.mem_append.mp mem with w|old
    · have := line m 0 e w
      omega
    have size : m = r.length := by rw [valid] at h; exact h.1
    have t := earlier h e old
    rw [List.length_cons] at t
    omega
  intro bound
  have mem := complete_line m 0 p (by omega)
  refine ⟨(p,2*m-2*p),?_,Nat.le_refl _,show q ≤ 2*m-2*p by omega⟩
  rw [finish,← List.singleton_append,← List.append_assoc]
  exact List.mem_append_left _ mem

theorem slope {r : Book} {n : Nat} (h : plane r n) (u v : Nat × Nat) :
    atLeast r u v ↔ 2*v.1+v.2 > n ∨ 2*u.1+u.2 ≤ 2*v.1+v.2 := by
  constructor
  · intro le
    rcases Nat.lt_or_ge n (2*v.1+v.2) with high|low
    · exact .inl high
    have test := (h _ _).mp (le 0 (n-(2*v.1+v.2)) ((h _ _).mpr (by omega)))
    exact .inr (by omega)
  intro order p q yes
  have := (h _ _).mp yes
  exact (h _ _).mpr (by omega)

theorem orientation {r : Book} {n : Nat} (h : plane r n) : favors r := by
  intro p q a
  have := (h _ _).mp a
  exact (h _ _).mpr (by omega)

/-- At the shortest possible horizon, exactly one history works. -/
theorem optimum {m : Nat} {extra r : Book}
    (good : valid (extra ++ (m,0)::r)) (budget : extra.length ≤ m) :
    favors (extra ++ (m,0)::r) ↔ extra = wave m 0 := by
  constructor
  · intro h
    have k := forced good h
    exact k.2 (Nat.le_antisymm k.1 budget)
  intro eq
  have base := suffix extra good
  rw [eq]
  exact orientation (geometry base)

theorem opposite {r : Book} {n : Nat} (h : plane r n) (pos : 0 < n) :
    ¬ favors (mirror r) := by
  intro bad
  have yes := (swap r (n-1+1) 0).mpr ((h 0 _).mpr (by omega))
  have no := (h 1 (n-1)).mp ((swap r _ _).mp (bad _ _ yes))
  omega

end UHM.Criterion
