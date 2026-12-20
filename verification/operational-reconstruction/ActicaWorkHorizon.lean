import ActicaWork
set_option autoImplicit false

namespace UHM.Work
variable {X : Type} {T : Menu X} {x : X} {n : Nat}

/-- Every strict increase has a witness chain. Delete its head from
the space available to the tail. Returning to it would pay a net gain.
The list need not be duplicate-free and no equality oracle is used. -/
private theorem depth (safe : passive T) (rise : value T n x < value T (n+1) x)
    (xs : List X)
    (room : ∀ y w c k, Route T x y w c k →
      value T (n+1) x + c ≤ w + value T (n+1) y → y ∈ xs) :
    n+2 ≤ xs.length := by
  induction n generalizing x xs with
  | zero =>
    obtain ⟨e,he,eq⟩ := choose (Nat.lt_of_le_of_lt (Nat.zero_le _) rise)
    have base : value T 0 e.dst = 0 := rfl
    have mem := room x 0 0 0 (.stop _) (by omega)
    obtain ⟨l,r,rfl⟩ := List.append_of_mem mem
    have h := room e.dst _ _ _ (.take he (.stop _)) (by omega)
    have other : e.dst ∈ l ++ r := by
      apply List.mem_append.mpr
      rcases List.mem_append.mp h with m|m
      · exact .inl m
      rcases List.mem_cons.mp m with back|m
      · have ret : Route T x e.dst (e.out+0) (e.supplied+0) 1 := .take he (.stop _)
        rw [back] at ret
        have cut := safe x _ _ _ ret
        exact False.elim (by omega)
      exact .inr m
    have len := List.length_pos_of_mem other
    simp only [List.length_append,List.length_cons] at len ⊢
    omega
  | succ n ih =>
    obtain ⟨e,he,eq⟩ := choose (Nat.lt_of_le_of_lt (Nat.zero_le _) rise)
    have prev := edge he n
    have next : value T n e.dst < value T (n+1) e.dst := by omega
    have mem := room x 0 0 0 (.stop _) (by omega)
    obtain ⟨l,r,rfl⟩ := List.append_of_mem mem
    have tail : n+2 ≤ (l ++ r).length := by
      apply ih next
      intro y w c k p ok
      have total : value T (n+1+1) x + (e.supplied + c) ≤
          (e.out + w) + value T (n+1) y := by omega
      have inc := mono T (n+1) y
      have all := room y _ _ _ (.take he p) (by omega)
      apply List.mem_append.mpr
      rcases List.mem_append.mp all with h|h
      · exact .inl h
      rcases List.mem_cons.mp h with back|h
      · subst y
        have cut := safe x _ _ _ (.take he p)
        exact False.elim (by omega)
      exact .inr h
    simp only [List.length_append,List.length_cons] at tail ⊢
    omega

theorem fixed (xs : List X) (full : ∀ y, y ∈ xs) (safe : passive T) :
    store T (value T (xs.length-1)) := by
  apply stable.mpr
  intro z
  apply Nat.le_of_not_gt
  intro rise
  have mem := List.length_pos_of_mem (full z)
  have long := depth safe rise xs (fun y _ _ _ _ _ => full y)
  omega

theorem reconstruction (xs : List X) (full : ∀ y, y ∈ xs) :
    passive T ↔ ∃ E, store T E ∧ ∀ F, store T F → ∀ z, E z ≤ F z :=
  ⟨fun h => ⟨_,fixed xs full h,fun _ cert => least cert _⟩,
    fun ⟨_,h,_⟩ => no_gain h⟩

/-- A self-edge paying a positive net amount is already a positive
cycle. An observed debit in a passive complete table certifies motion. -/
theorem displaced (safe : passive T) {e : Offer X} (he : e ∈ T x)
    (gain : e.supplied < e.out) : e.dst ≠ x := by
  intro eq
  have p : Route T x e.dst (e.out+0) (e.supplied+0) 1 := .take he (.stop _)
  rw [eq] at p
  exact Nat.not_le_of_lt gain (safe _ _ _ _ p)

/-- Reversible signed exchanges force equality on each edge. -/
theorem exchange {E : X → Nat} {e : Offer X} (h : store T E) (he : e ∈ T x)
    (back : ⟨x,e.supplied,e.out⟩ ∈ T e.dst) :
    e.out + E e.dst = e.supplied + E x := by
  have l := h x e he
  have r : e.supplied + E x ≤ e.out + E e.dst := h _ _ back
  exact Nat.le_antisymm l r

/-- Escape through infinitely many distinct states can avoid every
cycle test. Each transition makes one more unit available. -/
def ray (x : Nat) : List (Offer Nat) := [⟨x+1,1,0⟩]

theorem escape : passive ray ∧ ¬ ∃ E, store ray E := by
  have line {i j a b t} (p : Route ray i j a b t) : j = i+a := by
    induction p with
    | stop => rfl
    | @take x y w c n e he _ ih =>
      have eq := List.mem_singleton.mp he
      subst e
      dsimp at *
      omega
  constructor
  · intro i w c k p
    have := line p
    omega
  rintro ⟨E,h⟩
  have le (i : Nat) : i + E i ≤ E 0 := by
    induction i with
    | zero => simp
    | succ i ih =>
      have step : 1 + E (i+1) ≤ 0 + E i := h i _ List.mem_cons_self
      omega
  have := le (E 0+1)
  omega

end UHM.Work
