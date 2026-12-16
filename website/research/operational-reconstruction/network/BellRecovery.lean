import BellCycles
set_option autoImplicit false

/-! Orbit on a finite observable quotient. Representatives need not be
decidable or computably obtainable from a state. Reconstructibility
of the preceding class rules out every transient, at a bounded delay. -/
namespace OperationalNetwork.Bell.Recovery
variable {X : Type} (R : X → X → Prop) (eq : Equivalence R)

/- Consume one class at a time. This list can contain redundancies. -/
include eq in
theorem collision (catalog : List X) (s : Nat → X)
    (covers : ∀ i, ∃ x ∈ catalog, R (s i) x) :
    ∃ i j, i < j ∧ j ≤ catalog.length ∧ R (s i) (s j) := by
  have aux (m k : Nat) (l : List X) (size : l.length = m)
      (cover : ∀ n, (∃ x ∈ l, R (s n) x) ∨ ∃ i < k, R (s i) (s n)) :
      ∃ i j, i < j ∧ j ≤ k+m ∧ R (s i) (s j) := by
    induction m generalizing k l with
    | zero =>
      rcases cover k with ⟨x,h,_⟩|⟨i,t,e⟩
      · rw [List.length_eq_zero_iff.mp size] at h
        exact False.elim (List.not_mem_nil h)
      exact ⟨i,k,t,Nat.le_refl _,e⟩
    | succ m ih =>
      rcases cover k with ⟨x,h,e⟩|⟨i,t,e⟩
      · obtain ⟨a,b,rfl⟩ := List.append_of_mem h
        rw [show k+(m+1) = k+1+m by omega]
        apply ih (k+1) (a ++ b)
        · simp only [List.length_append,List.length_cons] at size ⊢
          omega
        intro n
        rcases cover n with ⟨y,u,d⟩|⟨i,t,v⟩
        · rcases List.mem_append.mp u with left|right
          · exact .inl ⟨y,List.mem_append_left _ left,d⟩
          rcases List.mem_cons.mp right with rfl|right
          · exact .inr ⟨k,Nat.lt_succ_self _,eq.trans e (eq.symm d)⟩
          exact .inl ⟨y,List.mem_append_right _ right,d⟩
        exact .inr ⟨i,Nat.lt_succ_of_lt t,v⟩
      exact ⟨i,k,t,Nat.le_add_right _ _,e⟩
  simpa only [Nat.zero_add] using aux catalog.length 0 catalog rfl (fun i => .inl (covers i))

include eq in
theorem bounded (catalog : List X) (s : Nat → X)
    (covers : ∀ i, ∃ x ∈ catalog, R (s i) x)
    (reflect : ∀ i j, R (s (i+1)) (s (j+1)) → R (s i) (s j)) :
    ∃ k < catalog.length, R (s (k+1)) (s 0) := by
  obtain ⟨i,j,lt,le,d⟩ := collision R eq catalog s covers
  have back (n m : Nat) (e : R (s n) (s (n+m))) : R (s 0) (s m) := by
    induction n with
    | zero => rwa [Nat.zero_add] at e
    | succ n ih =>
      rw [show n+1+m = n+m+1 by omega] at e
      exact ih (reflect _ _ e)
  have hit := back i (j-i) (by rwa [show i+(j-i)=j by omega])
  exact ⟨j-i-1,by omega,by rw [show j-i-1+1 = j-i by omega]; exact eq.symm hit⟩

#print axioms bounded
end OperationalNetwork.Bell.Recovery
