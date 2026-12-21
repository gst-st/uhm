import ActicaAimThreshold
import ActicaAimRun
set_option autoImplicit false

namespace UHM.Aim

variable {g h : Nat → Nat} {w : Nat → Bool} {m n : Nat}

private theorem split_window (w : Nat → Bool) (a b n : Nat) :
    tally w a (b+n) = tally w a b + tally w (a+b) n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [← Nat.add_assoc b n 1,tally,ih,tally]
    simp only [Nat.add_assoc]

/-- Greater retention removes a prefix of each recovery window. -/
theorem retention_total (le : ∀ i, g i ≤ h i) (w : Nat → Bool) (m : Nat) :
    total h w m ≤ total g w m := by
  induction m with
  | zero => exact Nat.le_refl 0
  | succ m ih =>
    rw [total,total]
    apply Nat.add_le_add ih
    have a := le m
    rcases Nat.le_total (h m) m with b|b
    · have eq := split_window w (g m) (h m-g m) (m-h m)
      rw [show h m-g m+(m-h m) = m-g m by omega,Nat.add_sub_of_le a] at eq
      rw [eq]
      exact Nat.le_add_left _ _
    rw [Nat.sub_eq_zero_of_le b,tally]
    exact Nat.zero_le _

/-- A crossing under greater retention forces one by the same level
under lesser retention, including when the latter rank is unknown. -/
theorem retention_first (le : ∀ i, g i ≤ h i) (later : First h w m) :
    ∃ k ≤ m, First g w k := by
  rcases reaches_or_first g w (m+1) with bound|⟨k,l,f⟩
  · exact False.elim (Nat.not_le_of_gt later.1
      (Nat.le_trans (retention_total le w m) (bound m (Nat.lt_succ_self _))))
  exact ⟨k,Nat.le_of_lt_succ l,f⟩

theorem rank_order (le : ∀ i, g i ≤ h i) (a : First g w n) (b : First h w m) :
    n ≤ m :=
  Nat.le_of_not_gt fun rev =>
    Nat.not_le_of_gt b.1 (Nat.le_trans (retention_total le w m) (a.2 m rev))

/-- At a fixed level the elapsed step count varies in the opposite
direction. Actual arrival also requires clearance through earlier levels. -/
theorem elapsed_order (le : ∀ i, g i ≤ h i) (m : Nat) :
    elapsed h m ≤ elapsed g m := by
  induction m with
  | zero => exact Nat.le_refl 0
  | succ m ih =>
    rw [elapsed,elapsed]
    have := le m
    omega

private theorem finite_first (yes : m < total g w m)
    (prior : ((List.range m).all fun k => decide (total g w k ≤ k)) = true) :
    First g w m :=
  ⟨yes,fun k l => of_decide_eq_true (List.all_eq_true.mp prior k (List.mem_range.mpr l))⟩

/-- Two valid sources with the same ports. The lower crossing rank
is reached later on the step clock, even counting the switch itself. -/
theorem timing_reversal :
    let g := fun _ : Nat => 0
    let h := fun k : Nat => k-2
    let w := fun t : Nat => decide (4 ≤ t)
    (∀ k, g k ≤ h k ∧ h k ≤ k) ∧ First g w 7 ∧ First h w 8 ∧
    elapsed g 7 = 35 ∧ elapsed h 8 = 29 ∧ elapsed h 8+1 < elapsed g 7+1 := by
  refine ⟨fun k => ⟨Nat.zero_le _,Nat.sub_le _ _⟩,?_,?_,rfl,rfl,by decide⟩
  · apply finite_first <;> decide
  · apply finite_first <;> decide

end UHM.Aim
