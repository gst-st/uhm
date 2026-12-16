import Std
set_option autoImplicit false

/-! Constructive finite iteration. A table may contain duplicate
representatives; its length is a proof bound, not a tuning parameter. -/
namespace OperationalNetwork.Inquiry
variable {X : Type}

abbrev Region (X : Type) := X → Bool
def Sub (p q : Region X) := ∀ x, p x = true → q x = true

private theorem compare (xs : List X) {p q : Region X} (inc : Sub p q) :
    (xs.filter p).length ≤ (xs.filter q).length ∧
    ((xs.filter q).length ≤ (xs.filter p).length → ∀ x ∈ xs, p x = q x) := by
  induction xs with
  | nil => exact ⟨Nat.le_refl _,fun _ _ h => False.elim (List.not_mem_nil h)⟩
  | cons a xs ih =>
    have mono := ih.1
    have atA := inc a
    rw [List.filter_cons,List.filter_cons]
    cases hp : p a <;> cases hq : q a <;>
      simp only [hp,hq,Bool.false_eq_true,↓reduceIte,List.length_cons] at atA ⊢
    · refine ⟨mono,fun h x m => ?_⟩
      rcases List.mem_cons.mp m with rfl|t
      · exact hp.trans hq.symm
      exact ih.2 h _ t
    · exact ⟨by omega,fun h => False.elim (by omega)⟩
    · exact False.elim (atA trivial)
    refine ⟨by omega,fun h x m => ?_⟩
    rcases List.mem_cons.mp m with rfl|t
    · exact hp.trans hq.symm
    exact ih.2 (by omega) _ t

theorem saturation (xs : List X) (full : ∀ x, x ∈ xs) (p : Nat → Region X)
    (inc : ∀ i, Sub (p i) (p (i+1)))
    (stay : ∀ i, p i = p (i+1) → p (i+1) = p (i+2)) :
    p xs.length = p (xs.length+1) := by
  let size := fun i => (xs.filter (p i)).length
  have step (n : Nat) : p n = p (n+1) ∨ n < size (n+1) := by
    have now := compare xs (inc n)
    by_cases h : size (n+1) ≤ size n
    · exact .inl (funext fun x => now.2 h x (full x))
    induction n with
    | zero => exact .inr (by omega)
    | succ n ih =>
      by_cases e : size (n+1) ≤ size n
      · exact .inl (stay n (funext fun x => (compare xs (inc n)).2 e x (full x)))
      rcases ih (compare xs (inc n)) e with z|z
      · exact .inl (stay n z)
      exact .inr (by omega)
  rcases step xs.length with h|h
  · exact h
  exact False.elim (Nat.not_lt_of_le (List.length_filter_le _ xs) h)

def members [DecidableEq X] (xs : List X) : Region X := fun x => decide (x ∈ xs)

theorem table [DecidableEq X] (xs : List X) (full : ∀ x, x ∈ xs) (p : Region X) :
    members (xs.filter p) = p := by
  funext x
  apply Bool.eq_iff_iff.mpr
  exact ⟨fun h => (List.mem_filter.mp (of_decide_eq_true h : x ∈ xs.filter p)).2,
    fun h => decide_eq_true (List.mem_filter.mpr ⟨full x,h⟩)⟩

/-- First true index up to n, returning n+1 if absent. -/
def first (f : Nat → Bool) : Nat → Nat
  | 0 => if f 0 then 0 else 1
  | n+1 =>
    let i := first f n
    if i ≤ n then i else if f (n+1) then n+1 else n+2

theorem earliest {f : Nat → Bool} {n : Nat} (hit : f n = true) :
    first f n ≤ n ∧ f (first f n) = true ∧ ∀ j ≤ n, f j = true → first f n ≤ j := by
  have spec (k : Nat) :
      (first f k ≤ k → f (first f k) = true) ∧ ∀ j ≤ k, f j = true → first f k ≤ j := by
    induction k with
    | zero =>
      rw [first]
      split
      next t => exact ⟨fun _ => t,fun _ _ _ => Nat.zero_le _⟩
      next t => exact ⟨fun h => False.elim (by omega),fun j e p => False.elim (t ((by omega : j = 0) ▸ p))⟩
    | succ k ih =>
      rw [first]
      split
      next le =>
        refine ⟨fun _ => ih.1 le,fun j h p => ?_⟩
        by_cases a : j ≤ k
        · exact ih.2 j a p
        omega
      next no =>
        have last (j : Nat) (h : j ≤ k+1) (p : f j = true) : j = k+1 := by
          by_cases a : j ≤ k
          · have := ih.2 j a p
            omega
          omega
        split
        next t => exact ⟨fun _ => t,fun j h p => Nat.le_of_eq (last j h p).symm⟩
        next t =>
          exact ⟨fun h => False.elim (by omega),fun j h p => False.elim (t (last j h p ▸ p))⟩
  have le := (spec n).2 n (Nat.le_refl _) hit
  exact ⟨le,(spec n).1 le,(spec n).2⟩

#print axioms saturation
#print axioms earliest
end OperationalNetwork.Inquiry
