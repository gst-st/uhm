import Std
set_option autoImplicit false

/-! One port of a recorded word. A contact takes stock before it gives
anything back. The order of contacts is fixed throughout. Feasibility
at another stock says nothing about a controller choosing this word. -/
namespace UHM.StockWord

structure Contact where
  take : Nat
  give : Nat

/-- The witness is the stock between withdrawal and deposit. -/
def Runs : List Contact → Nat → Nat → Prop
  | [], x, y => x = y
  | c :: w, x, y => ∃ t, x = c.take + t ∧ Runs w (c.give + t) y

/-- Only the unmatched part of the middle exchange crosses the boundary. -/
def Contact.compose (a b : Contact) : Contact :=
  ⟨a.take + (b.take - a.give), b.give + (a.give - b.take)⟩

def summary : List Contact → Contact
  | [] => ⟨0,0⟩
  | c :: w => c.compose (summary w)

theorem runs_append (u v : List Contact) (x y : Nat) :
    Runs (u ++ v) x y ↔ ∃ z, Runs u x z ∧ Runs v z y := by
  induction u generalizing x with
  | nil => simp [Runs]
  | cons c u ih =>
    simp only [List.cons_append,Runs,ih]
    constructor
    · rintro ⟨t,e,z,p,q⟩
      exact ⟨z,⟨t,e,p⟩,q⟩
    · rintro ⟨z,⟨t,e,p⟩,q⟩
      exact ⟨t,e,z,p,q⟩

theorem Contact.assoc (a b c : Contact) :
    (a.compose b).compose c = a.compose (b.compose c) := by
  simp only [compose,Contact.mk.injEq]
  constructor <;> omega

theorem summary_append (u v : List Contact) :
    summary (u ++ v) = (summary u).compose (summary v) := by
  induction u with
  | nil => simp [summary,Contact.compose]
  | cons c u ih => rw [List.cons_append,summary,ih,summary,Contact.assoc]

/-- Exactly one common surplus passes through the whole word. -/
theorem exactRun (w : List Contact) (x y : Nat) :
    Runs w x y ↔ ∃ t, x = (summary w).take + t ∧ y = (summary w).give + t := by
  induction w generalizing x with
  | nil => simp [Runs,summary,eq_comm]
  | cons c w ih =>
    simp only [Runs,ih,summary,Contact.compose]
    constructor
    · rintro ⟨r,h,s,e,k⟩
      exact ⟨min r s,by omega,by omega⟩
    · rintro ⟨t,h,k⟩
      exact ⟨(summary w).take - c.give + t,by omega,
        c.give - (summary w).take + t,by omega,by omega⟩

variable {w : List Contact} {x y : Nat}

theorem feasible (w : List Contact) (x : Nat) :
    (∃ y, Runs w x y) ↔ (summary w).take ≤ x := by
  constructor
  · rintro ⟨y,h⟩
    obtain ⟨_,e,_⟩ := (exactRun w x y).mp h
    omega
  · intro h
    obtain ⟨t,e⟩ := Nat.exists_eq_add_of_le h
    exact ⟨_,(exactRun w x _).mpr ⟨t,e,rfl⟩⟩

theorem balanced (h : Runs w x x) : (summary w).take = (summary w).give := by
  obtain ⟨_,p,q⟩ := (exactRun w x x).mp h
  omega

theorem returns (h : Runs w x x) (z : Nat) :
    Runs w z z ↔ (summary w).take ≤ z := by
  rw [exactRun,← balanced h]
  simp only [and_self]
  exact ⟨fun ⟨_,e⟩ => Nat.le.intro e.symm,Nat.exists_eq_add_of_le⟩

/-- A real cut in the execution. The chosen contact sees exactly its
withdrawal on entry and leaves exactly its deposit on exit. -/
def Exhausts (w : List Contact) (x y : Nat) : Prop :=
  ∃ u c v, w = u ++ c :: v ∧ Runs u x c.take ∧ Runs v c.give y

/-- The empty word needs zero and has no contact. For a nonempty
word the minimum is attained inside at least one contact. -/
theorem tight (h : Runs w x y) (ne : w ≠ []) :
    (summary w).take = x ↔ Exhausts w x y := by
  constructor
  · induction w generalizing x with
    | nil => exact False.elim (ne rfl)
    | cons c w ih =>
      intro e
      obtain ⟨t,p,q⟩ := h
      cases t with
      | zero => exact ⟨[],c,w,rfl,p,q⟩
      | succ t =>
        simp only [summary,Contact.compose] at e
        have full : (summary w).take = c.give + (t+1) := by omega
        have more : w ≠ [] := by
          rintro rfl
          simp [summary] at full
        obtain ⟨u,d,v,rfl,left,right⟩ := ih q more full
        exact ⟨c :: u,d,v,rfl,⟨_,p,left⟩,right⟩
  · rintro ⟨u,c,v,rfl,left,_⟩
    have bound := (feasible _ _).mp ⟨y,h⟩
    obtain ⟨t,p,q⟩ := (exactRun _ _ _).mp left
    rw [summary_append,summary] at bound ⊢
    simp only [Contact.compose] at bound ⊢
    omega

private theorem occurs (w : List Contact) :
    (0 < (summary w).take → ∃ c ∈ w, 0 < c.take) ∧
    (0 < (summary w).give → ∃ c ∈ w, 0 < c.give) := by
  induction w with
  | nil => simp [summary]
  | cons c w ih =>
    simp only [summary,Contact.compose]
    constructor
    · intro pos
      by_cases p : 0 < c.take
      · exact ⟨c,List.mem_cons_self,p⟩
      obtain ⟨d,m,q⟩ := ih.1 (by omega)
      exact ⟨d,List.mem_cons_of_mem _ m,q⟩
    · intro pos
      by_cases p : 0 < c.give
      · exact ⟨c,List.mem_cons_self,p⟩
      obtain ⟨d,m,q⟩ := ih.2 (by omega)
      exact ⟨d,List.mem_cons_of_mem _ m,q⟩

/-- A positive minimum for a returning word requires both directions
of exchange. The two witnesses may be the same contact. -/
theorem turnover (h : Runs w x x) (pos : 0 < (summary w).take) :
    (∃ c ∈ w, 0 < c.take) ∧ (∃ c ∈ w, 0 < c.give) :=
  ⟨(occurs w).1 pos,(occurs w).2 ((balanced h) ▸ pos)⟩

end UHM.StockWord
