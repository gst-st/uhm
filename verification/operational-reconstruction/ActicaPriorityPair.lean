import ActicaPriorityTransfer
set_option autoImplicit false

namespace UHM.Priority

def levels (a b : Nat) (j : Bool) := if j then a else b

def routes (w : Bool → Bool) := [(true,w true),(false,w false)]

def returned (w : Bool → Bool) (a b x y : Nat) (j : Bool) :=
  max (levels x y j) (max (if w true = j then a+1 else 0) (if w false = j then b+1 else 0))

def settle (w : Bool → Bool) (a b x y : Nat) :=
  (returned w a b x y true, returned w a b x y false)

theorem realized (w : Bool → Bool) (a b x y : Nat) :
    ∃ n, Writes (levels a b) (routes w) (levels x y) n (returned w a b x y) ∧
      quiet (levels a b) (routes w) (returned w a b x y) := by
  obtain ⟨n,u,p,q⟩ := finish (Writes.empty (s:=levels a b) (edges:=routes w) (v:=levels x y))
  have eq : u = returned w a b x y := by
    funext j
    have iff_le (t : Nat) : u j ≤ t ↔ returned w a b x y j ≤ t := by
      rw [envelope p q]
      have part (i : Bool) (r : Nat) :
          (if w i = j then r+1 else 0) ≤ t ↔ (w i = j → r < t) := by
        constructor
        · intro le eq
          rw [ite_eq_left eq] at le
          exact le
        intro f
        by_cases eq : w i = j
        · rw [ite_eq_left eq]
          exact f eq
        rw [ite_eq_right eq]
        exact Nat.zero_le _
      rw [returned,Nat.max_le,Nat.max_le,part,part]
      constructor
      · rintro ⟨le,f⟩
        exact ⟨le,f _ List.mem_cons_self,f _ (List.mem_cons_of_mem _ List.mem_cons_self)⟩
      rintro ⟨le,l,r⟩
      refine ⟨le,?_⟩
      intro e mem
      rcases List.mem_cons.mp mem with rfl|other
      · exact l
      rcases List.mem_cons.mp other with rfl|bad
      · exact r
      exact False.elim (List.not_mem_nil bad)
    exact Nat.le_antisymm ((iff_le _).mpr (Nat.le_refl _)) ((iff_le _).mp (Nat.le_refl _))
  exact ⟨_,eq ▸ p,eq ▸ q⟩

theorem routed (w : Bool → Bool) {a b x y h : Nat} {i : Bool}
    (l : x ≤ h) (r : y ≤ h) (top : peak (levels a b) i h) :
    peak (levels (settle w a b x y).1 (settle w a b x y).2) (w i) (h+1) := by
  obtain ⟨_,p,q⟩ := realized w a b x y
  have eq : levels (settle w a b x y).1 (settle w a b x y).2 = returned w a b x y := by
    funext j
    cases j <;> rfl
  rw [eq]
  apply transfer p q _ top
  · cases i <;> simp [routes]
  · intro e mem src
    rcases List.mem_cons.mp mem with rfl|other
    · exact congrArg w src
    rcases List.mem_cons.mp other with rfl|bad
    · exact congrArg w src
    exact False.elim (List.not_mem_nil bad)
  intro j
  cases j
  · exact r
  exact l

end UHM.Priority
