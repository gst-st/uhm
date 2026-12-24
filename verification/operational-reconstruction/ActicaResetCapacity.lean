import ActicaFibreCost
set_option autoImplicit false

/-! Count distinguishable states when a visible register returns to a
fixed value. Before the return there are h hidden states and o arbitrary
base-b symbols. Afterwards there are j hidden states and i free symbols.
The converses construct injections of finite sets only. -/
namespace UHM.ResetCapacity

theorem pigeonhole {n m : Nat} (f : Fin n → Fin m) (inj : Function.Injective f) :
    n ≤ m := by
  have once : ((List.finRange n).map f).Nodup :=
    List.Pairwise.map f (fun _ _ ne eq => ne (inj eq)) (List.nodup_finRange n)
  have sub : (List.finRange n).map f ⊆ List.finRange m := fun {_} _ => List.mem_finRange _
  simpa only [List.length_map,List.length_finRange] using FibreCost.fit once sub

theorem injectionIff {n m : Nat} :
    (∃ f : Fin n → Fin m, Function.Injective f) ↔ n ≤ m := by
  constructor
  · rintro ⟨f,inj⟩
    exact pigeonhole f inj
  intro le
  exact ⟨Fin.castLE le,fun _ _ eq => Fin.ext (congrArg (@Fin.val m) eq)⟩

variable {b h j i o : Nat}

/-- With unchanged hidden capacity, every arbitrary symbol needs an
output place. Positivity of h excludes an empty input space. -/
theorem budget (hb : 1 < b) (hh : 0 < h)
    (f : Fin (h*b^o) → Fin (h*b^i)) (inj : Function.Injective f) : o ≤ i := by
  have fits := Nat.le_of_mul_le_mul_left (pigeonhole f inj) hh
  have pos : 0 < b := Nat.lt_trans Nat.zero_lt_one hb
  apply Nat.le_of_not_lt
  intro lt
  have step : b^i < b^(i+1) := by
    rw [Nat.pow_succ]
    simpa only [Nat.mul_one] using Nat.mul_lt_mul_of_pos_left hb (Nat.pow_pos pos (n := i))
  exact Nat.not_lt_of_ge fits (Nat.lt_of_lt_of_le step (Nat.pow_le_pow_right pos lt))

theorem budgetIff (hb : 1 < b) (hh : 0 < h) :
    (∃ f : Fin (h*b^o) → Fin (h*b^i), Function.Injective f) ↔ o ≤ i := by
  constructor
  · rintro ⟨f,inj⟩
    exact budget hb hh f inj
  intro le
  exact injectionIff.mpr (Nat.mul_le_mul_left h
    (Nat.pow_le_pow_right (Nat.lt_trans Nat.zero_lt_one hb) le))

/-- Each excess symbol multiplies the required hidden capacity by b. -/
theorem storageIff (hb : 0 < b) (le : i ≤ o) :
    (∃ f : Fin (h*b^o) → Fin (j*b^i), Function.Injective f) ↔ h*b^(o-i) ≤ j := by
  have split : h*b^o = h*b^(o-i)*b^i := by
    rw [Nat.mul_assoc,← Nat.pow_add,Nat.sub_add_cancel le]
  rw [injectionIff,split]
  exact ⟨fun fits => Nat.le_of_mul_le_mul_right fits (Nat.pow_pos hb),
    Nat.mul_le_mul_right _⟩

theorem storage (hb : 0 < b) (le : i ≤ o)
    (f : Fin (h*b^o) → Fin (j*b^i)) (inj : Function.Injective f) : h*b^(o-i) ≤ j :=
  (storageIff hb le).mp ⟨f,inj⟩

end UHM.ResetCapacity
