import ActicaCriterionOrder
set_option autoImplicit false

namespace UHM.Criterion

/-- Newest first. A record accounts for both the part rebuilt before
the last pulse and the part retained in that same episode. -/
def wave : Nat → Nat → Book
  | 0, _ => []
  | x+1, y => wave x (y+2) ++ [(x,y+2)]

theorem length (x y : Nat) : (wave x y).length = x := by
  induction x generalizing y with
  | zero => rfl
  | succ x ih => rw [wave,List.length_append,ih]; rfl

theorem history {r : Book} {x y : Nat} (h : valid ((x,y)::r)) :
    valid (wave x y ++ (x,y)::r) := by
  induction x generalizing y r with
  | zero => exact h
  | succ x ih =>
    rw [wave,List.append_assoc,List.singleton_append]
    apply ih
    have e : x+1+y = r.length := by rw [valid] at h; exact h.1
    rw [valid]
    exact ⟨by simp only [List.length_cons]; omega,h⟩

/-- A still-unsupported exchange requires a later actual episode.
No coordinate can be supplied by a different witness. -/
theorem later {x y : Nat} {extra r : Book}
    (ok : valid (extra ++ (x+1,y)::r))
    (h : favors (extra ++ (x+1,y)::r)) :
    ∃ (a b : Book) (u v : Nat),
      extra = a ++ (u,v)::b ∧ x ≤ u ∧ y < v := by
  have old := suffix extra ok
  rw [valid] at old
  change x+1+y = r.length ∧ valid r at old
  have yes : can (extra ++ (x+1,y)::r) (x+1) y :=
    ⟨(x+1,y),List.mem_append_right _ List.mem_cons_self,Nat.le_refl _,Nat.le_refl _⟩
  obtain ⟨⟨u,v⟩,mem,l,t⟩ := h _ _ yes
  change x ≤ u at l
  change y+1 ≤ v at t
  rcases List.mem_append.mp mem with more|past
  · obtain ⟨a,b,e⟩ := List.append_of_mem more
    exact ⟨a,b,u,v,e,l,t⟩
  rcases List.mem_cons.mp past with eq|inside
  · have same : v = y := congrArg Prod.snd eq
    exact False.elim (by omega)
  have le : u+v < r.length := earlier old.2 _ inside
  exact False.elim (by omega)

/-- A sharp cost from any cut, including cuts inside a reversal.
Equality forces the entire intervening history. -/
theorem forced {x y : Nat} {extra r : Book}
    (ok : valid (extra ++ (x,y)::r))
    (h : favors (extra ++ (x,y)::r)) :
    x ≤ extra.length ∧ (x = extra.length → extra = wave x y) := by
  suffices aux : ∀ (n : Nat) (s t : Book) (p q : Nat), s.length ≤ n →
      valid (s ++ (p,q)::t) → favors (s ++ (p,q)::t) →
      p ≤ s.length ∧ (p = s.length → s = wave p q) from
    aux _ _ _ _ _ (Nat.le_refl _) ok h
  intro n
  induction n with
  | zero =>
    intro s t p q le good target
    cases p with
    | zero => exact ⟨Nat.zero_le _,fun _ => List.eq_nil_of_length_eq_zero (Nat.eq_zero_of_le_zero le)⟩
    | succ p =>
      obtain ⟨a,b,u,v,e,_,_⟩ := later good target
      rw [e,List.length_append,List.length_cons] at le
      exact False.elim (by omega)
  | succ n ih =>
    intro s t p q le good target
    cases p with
    | zero => exact ⟨Nat.zero_le _,fun e => List.eq_nil_of_length_eq_zero e.symm⟩
    | succ p =>
      have eq := suffix s good
      rw [valid] at eq
      change p+1+q = t.length ∧ valid t at eq
      obtain ⟨a,b,u,v,e,l,_⟩ := later good target
      have size : s.length = a.length+(b.length+1) := by
        rw [e,List.length_append,List.length_cons]
      rw [e,List.append_assoc,List.cons_append] at good target
      obtain ⟨bound,force⟩ := ih a _ u v (by omega) good target
      refine ⟨by omega,?_⟩
      intro tight
      have emp : b = [] := List.eq_nil_of_length_eq_zero (by omega)
      subst b
      have row := suffix a good
      rw [valid] at row
      have sum : u+v = t.length+1 := row.1
      have ev : v = q+2 := by omega
      have eu : u = p := by omega
      have only := force (by omega)
      rw [e,only,ev,eu]
      rfl

theorem boundary {x y : Nat} {r : Book}
    (ok : valid ((x,y)::r)) (h : favors ((x,y)::r)) : x = 0 :=
  Nat.eq_zero_of_le_zero (forced (extra:=[]) ok h).1

end UHM.Criterion
