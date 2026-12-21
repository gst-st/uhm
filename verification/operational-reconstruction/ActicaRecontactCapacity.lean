import ActicaRecontactTime
set_option autoImplicit false

namespace UHM.Recontact

/-- The passive slot has at most M possible decoded remainders on the
levels used. No continuity, ordering or injectivity of the encoder. -/
def Fits (M H n : Nat) :=
  ∃ (codes : List Nat) (g : Nat → Nat), codes.length ≤ M ∧
    ∀ i, i < n → g i ∈ codes ∧ Restores H i (g i)

private theorem cover (H n m : Nat) (codes : List Nat) (size : codes.length ≤ m)
    (a : Nat) (all : ∀ i, a ≤ i → i < n → ∃ r ∈ codes, r ≤ i ∧ i < r+H) :
    n ≤ a + m*H := by
  induction m generalizing codes a with
  | zero =>
    apply Nat.le_of_not_gt
    intro lt
    obtain ⟨_,h,_⟩ := all a (Nat.le_refl _) (by rw [Nat.zero_mul] at lt; exact lt)
    have empty := List.eq_nil_of_length_eq_zero (Nat.eq_zero_of_le_zero size)
    rw [empty] at h
    contradiction
  | succ m ih =>
    rw [Nat.succ_mul]
    by_cases lt : a < n
    · obtain ⟨r,h,lo,_⟩ := all a (Nat.le_refl _) lt
      obtain ⟨xs,ys,e⟩ := List.append_of_mem h
      rw [e,List.length_append,List.length_cons] at size
      have step : n ≤ a+H+m*H := by
        apply ih (xs ++ ys) (by rw [List.length_append]; omega) (a+H)
        intro i le hi
        obtain ⟨x,inCode,u,v⟩ := all i (by omega) hi
        refine ⟨x,?_,u,v⟩
        rw [e,List.mem_append,List.mem_cons] at inCode
        rw [List.mem_append]
        rcases inCode with h|h|h
        · exact .inl h
        · exact False.elim (by omega)
        exact .inr h
      omega
    omega

theorem cost (M H n : Nat) : Fits M H n ↔ n ≤ M*H := by
  constructor
  · rintro ⟨codes,g,size,h⟩
    rw [← Nat.zero_add (M*H)]
    apply cover H n M codes size
    intro i _ lt
    exact ⟨_,(h i lt).1,(window _ _ _).mp (h i lt).2⟩
  intro cap
  refine ⟨(List.range M).map (fun j => H*j), fun i => H*(i/H),?_,?_⟩
  · rw [List.length_map,List.length_range]
    exact Nat.le_refl _
  intro i lt
  have pos : 0 < H := Nat.pos_of_ne_zero fun e => by rw [e,Nat.mul_zero] at cap; omega
  have j : i/H < M := by
    apply Nat.lt_of_not_ge
    intro le
    have mul := Nat.mul_le_mul_left H le
    rw [Nat.mul_comm M H] at cap
    have := Nat.div_add_mod i H
    omega
  refine ⟨List.mem_map.mpr ⟨_,List.mem_range.mpr j,rfl⟩,(window _ _ _).mpr ?_⟩
  change H*(i/H) ≤ i ∧ i < H*(i/H)+H
  have := Nat.div_add_mod i H
  have rem := Nat.mod_lt i pos
  constructor <;> omega

theorem one (g : Nat → Nat) (n : Nat) :
    Events g (2*n+1) ↔ ∀ i, i < n → Restores 1 i (g i) := by
  rw [horizon]
  constructor
  · intro h i lt
    rw [window,h i lt]
    exact ⟨Nat.le_refl _,Nat.lt_succ_self _⟩
  intro h i lt
  have := (window _ _ _).mp (h i lt)
  omega

theorem erased (i : Nat) :
    Nat.repeat (coupled (fun _ => 0)) (i+2) (ready i) = ready (i+1) ∧
      ¬ Restores i i 0 := by
  refine ⟨automatic _ _ (Nat.zero_le _),?_⟩
  intro h
  have := (window _ _ _).mp h
  omega

end UHM.Recontact
