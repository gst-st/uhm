import ActicaAimMachine
set_option autoImplicit false

namespace UHM.Aim
open LearningLoop Recontact InternalValue

/-- The index is for the observer only. Each level takes one
engagement, one closing step and exactly m - g m intermediate steps. -/
def elapsed (g : Nat → Nat) : Nat → Nat
  | 0 => 0
  | m+1 => elapsed g m + (m-g m) + 2

def clear (g : Nat → Nat) (w : Nat → Bool) (m : Nat) :=
  ∀ k < m, total g w k ≤ k

variable {g : Nat → Nat} {w : Nat → Bool} {m : Nat}

theorem trace {x t : Nat} (atStart : path g w t = (ready m,x)) (go : x ≤ m)
    (j : Nat) (enough : g m+j ≤ m) :
    path g w (t+j+1) = (spent m (g m+j),x+tally w (g m) j) := by
  induction j with
  | zero =>
    change micro g w (path g w t) = _
    rw [atStart,depart,(conducts _ _).mpr go,(Priority.alternatives g m).1]
    rfl
  | succ j ih =>
    change micro g w (path g w (t+j+1)) = _
    rw [ih (by omega),middle g w _ _ _ (by omega),tally,Nat.add_assoc x]
    rfl

theorem arrives (low : ∀ k, g k ≤ k) (h : clear g w m) :
    path g w (elapsed g m) = (ready m,total g w m) := by
  induction m with
  | zero => rfl
  | succ m ih =>
    have atStart := ih (fun k le => h k (Nat.lt_succ_of_lt le))
    have endOfRecovery := trace atStart (h m (Nat.lt_succ_self _)) (m-g m)
      (Nat.le_of_eq (Nat.add_sub_cancel' (low m)))
    rw [Nat.add_sub_cancel' (low m)] at endOfRecovery
    change micro g w (path g w (elapsed g m + (m-g m) + 1)) = _
    rw [endOfRecovery,closing,total]

theorem switch_iff (low : ∀ k, g k ≤ k) :
    First g w m ↔ clear g w m ∧
      (path g w (elapsed g m+1)).1 = Priority.outcome g m false := by
  have eq (h : clear g w m) :
      path g w (elapsed g m+1) =
        (Priority.outcome g m (localPort m (total g w m)),total g w m) :=
    congrArg (micro g w) (arrives low h)
  constructor
  · rintro ⟨cut,h⟩
    refine ⟨h,?_⟩
    rw [eq h,(reroutes _ _).mpr cut]
  rintro ⟨h,f⟩
  rw [eq h] at f
  refine ⟨(reroutes _ _).mp ?_,h⟩
  cases v : localPort m (total g w m) with
  | false => rfl
  | true =>
    rw [v,(Priority.alternatives g m).1,(Priority.alternatives g m).2] at f
    exact False.elim (Nat.succ_ne_self _ (congrArg Pair.main f))

theorem final (low : ∀ k, g k ≤ k) (first : First g w m) (n : Nat) :
    path g w (elapsed g m+1+n) = (Priority.outcome g m false,total g w m) := by
  induction n with
  | zero =>
    change micro g w (path g w (elapsed g m)) = _
    rw [arrives low first.2,depart,(reroutes _ _).mpr first.1]
  | succ n ih =>
    change micro g w (path g w (elapsed g m+1+n)) = _
    rw [ih,halt]

theorem elapsed_ge (g : Nat → Nat) (m : Nat) : m ≤ elapsed g m := by
  induction m with
  | zero => exact Nat.zero_le _
  | succ m ih => rw [elapsed]; omega

theorem reaches_or_first (g : Nat → Nat) (w : Nat → Bool) (m : Nat) :
    clear g w m ∨ ∃ k < m, First g w k := by
  induction m with
  | zero => exact .inl (fun k h => False.elim (Nat.not_lt_zero _ h))
  | succ m ih =>
    rcases ih with clearBefore|⟨k,l,f⟩
    · rcases Nat.lt_or_ge m (total g w m) with crossed|go
      · exact .inr ⟨m,Nat.lt_succ_self _,crossed,clearBefore⟩
      left
      intro k lt
      rcases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ lt) with before|eq
      · exact clearBefore k before
      exact eq.symm ▸ go
    exact .inr ⟨k,Nat.lt_succ_of_lt l,f⟩

/-- Progress is measured on the original physical pair. A register
changing by itself would not count. -/
def sustained (g : Nat → Nat) (w : Nat → Bool) :=
  ∀ n, (path g w (n+1)).1 ≠ (path g w n).1

theorem sustained_iff (low : ∀ k, g k ≤ k) :
    sustained g w ↔ ∀ m, total g w m ≤ m := by
  constructor
  · intro moves i
    rcases reaches_or_first g w (i+1) with h|⟨j,_,first⟩
    · exact h i (Nat.lt_succ_self _)
    exact False.elim (moves (elapsed g j+1)
      (congrArg Prod.fst ((final low first 1).trans (final low first 0).symm)))
  intro no n
  have h (i : Nat) : clear g w i := fun j _ => no j
  obtain ⟨m,l,k⟩ : ∃ m, elapsed g m ≤ n ∧ n < elapsed g (m+1) := by
    suffices b : ∀ i, n < elapsed g i → ∃ m, elapsed g m ≤ n ∧ n < elapsed g (m+1) from
      b (n+1) (Nat.lt_of_lt_of_le (Nat.lt_succ_self _) (elapsed_ge g _))
    intro i
    induction i with
    | zero => exact fun e => False.elim (Nat.not_lt_zero _ e)
    | succ i ih =>
      intro e
      rcases Nat.lt_or_ge n (elapsed g i) with lt|ge
      · exact ih lt
      exact ⟨i,ge,e⟩
  have startAt := arrives low (h m)
  rw [elapsed] at k
  rcases Nat.eq_or_lt_of_le l with eq|lt
  · subst n
    change (micro g w (path g w (elapsed g m))).1 ≠ _
    rw [startAt,depart,(conducts _ _).mpr (no _),(Priority.alternatives g m).1]
    exact fun e => Bool.false_ne_true (congrArg Pair.awake e)
  let j := n - (elapsed g m+1)
  have e : n = elapsed g m+j+1 := by omega
  have a := low m
  have p := trace startAt (no _) j (by omega)
  rw [e]
  change (micro g w (path g w (elapsed g m+j+1))).1 ≠ _
  rw [p]
  rcases Nat.eq_or_lt_of_le (show g m+j ≤ m by omega) with eq|less
  · rw [eq,closing]
    exact fun f => Bool.false_ne_true (congrArg Pair.awake f.symm)
  rw [middle g w _ _ _ less]
  exact fun f => Nat.succ_ne_self _ (congrArg Pair.peer f)

end UHM.Aim
