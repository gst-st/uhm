import ActicaPriorityClosure
set_option autoImplicit false

namespace UHM.Priority
open LearningLoop InternalValue

/-- A and B are met by separate copies of the same receiver. -/
def scope (x t : Nat) := hit x t ≠ t

def beats (x y : Nat) := hit x y ≠ y ∧ hit y x = x

theorem contact (x y : Nat) : beats x y ↔ y < x := by
  constructor
  · intro h
    exact Nat.lt_of_not_ge (fun le => (response _ _).mpr le h.2)
  intro l
  exact ⟨(response _ _).mpr (Nat.le_of_lt l),ite_eq_right (Nat.not_le_of_gt l)⟩

theorem distinction (x y : Nat) : beats x y ↔ More (scope x) (scope y) := by
  rw [contact]
  constructor
  · intro lt
    exact ⟨fun n h => (response _ _).mpr (Nat.le_trans ((response _ _).mp h) (Nat.le_of_lt lt)),
      x,(response _ _).mpr (Nat.le_refl _),mt (response _ _).mp (Nat.not_le_of_gt lt)⟩
  rintro ⟨_,n,yes,no⟩
  exact Nat.lt_of_lt_of_le (Nat.lt_of_not_ge (mt (response _ _).mpr no)) ((response _ _).mp yes)

variable {I J : Type}

def first (v : I → Nat) (i : I) := ∀ j, j ≠ i → beats (v i) (v j)

def peak (s : I → Nat) (i : I) (h : Nat) :=
  s i = h ∧ ∀ j, j ≠ i → s j < h

theorem peak_first {s : I → Nat} {i : I} {h : Nat} (top : peak s i h) : first s i := by
  intro j ne
  rw [contact,top.1]
  exact top.2 j ne

theorem unique [DecidableEq I] {s : I → Nat} {a b : I} (u : first s a) (v : first s b) :
    a = b := by
  by_cases e : a = b
  · exact e
  exact False.elim (Nat.lt_asymm ((contact _ _).mp (u b (Ne.symm e))) ((contact _ _).mp (v a e)))

/-- No weights or imposed order. At the next level the leading
set is the relational image of the leading returns. -/
theorem frontier [DecidableEq J] {s : I → Nat} {edges : List (I × J)}
    {v w : J → Nat} {n h : Nat} (p : Writes s edges v n w) (done : quiet s edges w)
    (old : ∀ j, v j ≤ h) (cap : ∀ i, s i ≤ h) (j : J) :
    w j ≤ h+1 ∧ (w j = h+1 ↔ ∃ e ∈ edges, e.2 = j ∧ s e.1 = h) := by
  refine ⟨(envelope p done j _).mpr ⟨Nat.le_succ_of_le (old j),
    fun e _ _ => Nat.lt_succ_of_le (cap e.1)⟩,?_⟩
  constructor
  · intro eq
    have find (ls : List (I × J)) :
        (∀ e ∈ ls, e.2 = j → s e.1 < h) ∨ ∃ e ∈ ls, e.2 = j ∧ s e.1 = h := by
      induction ls with
      | nil => exact .inl fun _ bad => False.elim (List.not_mem_nil bad)
      | cons e ls ih =>
        by_cases good : e.2 = j ∧ s e.1 = h
        · exact .inr ⟨_,List.mem_cons_self,good⟩
        rcases ih with all|⟨f,mem,a⟩
        · left
          intro f mem dest
          rcases List.mem_cons.mp mem with rfl|inList
          · exact Nat.lt_of_le_of_ne (cap _) (fun e => good ⟨dest,e⟩)
          exact all _ inList dest
        exact .inr ⟨f,List.mem_cons_of_mem _ mem,a⟩
    rcases find edges with all|found
    · have := (envelope p done j h).mpr ⟨old j,all⟩
      exact False.elim (Nat.not_succ_le_self _ (eq ▸ this))
    exact found
  rintro ⟨e,mem,dest,eq⟩
  have lt := done e mem
  rw [dest,eq] at lt
  exact Nat.le_antisymm
    ((envelope p done j _).mpr ⟨Nat.le_succ_of_le (old j),
      fun f _ _ => Nat.lt_succ_of_le (cap f.1)⟩) lt

/-- A unique old maximum and a single destination suffice. The
other outputs may be routed arbitrarily. -/
theorem transfer [DecidableEq I] [DecidableEq J] {s : I → Nat} {edges : List (I × J)}
    {v w : J → Nat} {i : I} {j : J} {n h : Nat}
    (p : Writes s edges v n w) (done : quiet s edges w)
    (old : ∀ k, v k ≤ h) (lead : peak s i h)
    (connected : (i,j) ∈ edges) (only : ∀ e ∈ edges, e.1 = i → e.2 = j) :
    peak w j (h+1) := by
  have cap (k : I) : s k ≤ h := by
    by_cases e : k = i
    · rw [e,lead.1]; exact Nat.le_refl _
    exact Nat.le_of_lt (lead.2 k e)
  have bound := frontier p done old cap
  refine ⟨(bound j).2.mpr ⟨_,connected,rfl,lead.1⟩,?_⟩
  intro k ne
  suffices no : w k ≠ h+1 from Nat.lt_of_le_of_ne (bound k).1 no
  intro eq
  obtain ⟨e,mem,dest,high⟩ := (bound k).2.mp eq
  by_cases same : e.1 = i
  · exact ne (dest.symm.trans (only _ mem same))
  exact Nat.ne_of_lt (lead.2 _ same) high

end UHM.Priority
