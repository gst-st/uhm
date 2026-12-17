import Std
set_option autoImplicit false

/-! Count the available frame-target pairs by deleting a single
occurrence for each input. No equality test on values or functions
and no simultaneous choice of witnesses is required. -/
namespace OperationalNetwork.Inquiry.Windows

private theorem pack {X S : Type} (R : X → S → Prop)
    (unique : ∀ x y s, R x s → R y s → x = y)
    (inputs : List X) (slots : List S) (nd : inputs.Nodup)
    (hit : ∀ x ∈ inputs, ∃ s ∈ slots, R x s) :
    inputs.length ≤ slots.length := by
  induction inputs generalizing slots with
  | nil => exact Nat.zero_le _
  | cons x xs ih =>
    obtain ⟨miss,tail⟩ := List.nodup_cons.mp nd
    obtain ⟨s,hs,rx⟩ := hit x List.mem_cons_self
    obtain ⟨l,r,rfl⟩ := List.append_of_mem hs
    have rest (y : X) (hy : y ∈ xs) : ∃ t ∈ l ++ r, R y t := by
      obtain ⟨t,ht,ry⟩ := hit y (List.mem_cons_of_mem x hy)
      refine ⟨t,List.mem_append.mpr ?_,ry⟩
      rcases List.mem_append.mp ht with h|h
      · exact .inl h
      rcases List.mem_cons.mp h with rfl|h
      · exact False.elim (miss (unique y x _ ry rx ▸ hy))
      exact .inr h
    have le := ih (l ++ r) tail rest
    simp only [List.length_cons,List.length_append] at le ⊢
    omega

variable {V : Type}

private def slots (frames : List (V → V)) (targets : List V) :=
  frames.flatMap fun f => targets.map (f,·)

private theorem count (frames : List (V → V)) (targets : List V) :
    (slots frames targets).length = frames.length * targets.length := by
  unfold slots
  induction frames with
  | nil => simp
  | cons f fs ih =>
    rw [List.flatMap_cons,List.length_append,List.length_map,ih,List.length_cons,
      Nat.succ_mul,Nat.add_comm]

/-- Each frame can send at most one distinct input to each target.
Repeated frames or targets only loosen the bound. -/
theorem bound (inputs targets : List V) (frames : List (V → V)) (nd : inputs.Nodup)
    (inj : ∀ f ∈ frames, Function.Injective f)
    (hit : ∀ x ∈ inputs, ∃ f ∈ frames, f x ∈ targets) :
    inputs.length ≤ frames.length * targets.length := by
  rw [← count]
  refine pack (fun x s => Function.Injective s.1 ∧ s.1 x = s.2) ?_ inputs _ nd ?_
  · intro x y s hx hy
    exact hx.1 (hx.2.trans hy.2.symm)
  intro x hx
  obtain ⟨f,hf,ht⟩ := hit x hx
  exact ⟨(f,f x),List.mem_flatMap.mpr ⟨f,hf,List.mem_map.mpr ⟨f x,ht,rfl⟩⟩,inj f hf,rfl⟩

#print axioms bound
end OperationalNetwork.Inquiry.Windows
